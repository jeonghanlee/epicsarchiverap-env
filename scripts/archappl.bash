#!/usr/bin/env bash
#
#  author  : Jeong Han Lee
#  version : 0.0.3


declare -g SC_RPATH;
#declare -g SC_NAME;
declare -g SC_TOP;
declare -g SC_TIME;

SC_RPATH="$(realpath "$0")";
#SC_NAME=${0##*/};
SC_TOP="${SC_RPATH%/*}"
SC_TIME="$(date +%y%m%d%H%M)"


# All runtime values (JAVA_HOME, CATALINA_HOME, CATALINA_OPTS, ARCHAPPL_*,
# EPICS_CA_*) come from the installed archappl.conf and config.d overrides.

declare -g conf_status=0
# shellcheck source-path=SCRIPTDIR
# shellcheck source=archappl-config.bash
. "${SC_TOP}/archappl-config.bash" || conf_status=1

if [[ ${1:-} != health ]]; then
    if (( conf_status == 0 )); then
        case "${1:-}" in
            startup|shutdown|restart|service)
                archappl_load_configuration "${SC_TOP}" preflight || conf_status=$?
                ;;
            status)
                JAVA_HOME=""
                CATALINA_HOME=""
                archappl_load_configuration "${SC_TOP}" health || conf_status=$?
                ;;
            *) archappl_load_configuration "${SC_TOP}" || conf_status=$? ;;
        esac
    fi

    # Enable core dumps in case the JVM fails
    ulimit -c unlimited
fi

# shutdown_services is not the same as startup_services
# Order is matter. Please don't change their order.
startup_services=("mgmt" "engine" "etl" "retrieval")
shutdown_services=("engine" "retrieval" "etl" "mgmt")

function pushdd { builtin pushd "$@" > /dev/null || exit; }
function popdd  { builtin popd  > /dev/null || exit; }

# An action that runs instances must not run them without the environment
# that archappl.conf supplies.
function require_configuration
{
    if (( conf_status != 0 )); then
        printf '%s\n' 'ERROR: configuration preflight failed; no instance was touched' >&2
        exit 1
    fi
}

function get_ip
{
    local src
    src=$(ip -4 route get 8.8.8.8 2> /dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "src") {print $(i + 1); exit}}')
    printf '%s' "${src:-${HOSTNAME}}"
}

# shellcheck disable=SC2120
function startup_archappl
{
    local archappl_top="$1";shift;

    if [ -z "$archappl_top" ]; then
	    archappl_top="${SC_TOP}"
    fi

    # shutdown_services is not the same as startup_services
    # Order is matter
    local failed=0 status existing_pid
    for service in "${startup_services[@]}"; do
        pushdd "${archappl_top}/${service}"
        # The pid file is removed before the start; name a live process that it still holds.
        existing_pid=$(cat -- "temp/${service}.pid" 2> /dev/null || true)
        if [[ ${existing_pid} =~ ^[1-9][0-9]*$ ]] && kill -0 "${existing_pid}" 2> /dev/null; then
            printf '%s\n' "startup WARNING ${service} pid=${existing_pid} is still running; its pid file is removed" >&2
        fi
        rm -rf "temp/${service}.pid"
        bash bin/startup.sh
        status=$?
        popdd
        if (( status != 0 )); then
            printf '%s\n' "startup ERROR ${service} status=${status}" >&2
            failed=1
        fi
    done
    return "${failed}"
}

# shellcheck disable=SC2120
function shutdown_archappl
{
    local archappl_top="$1";shift;

    if [ -z "$archappl_top" ]; then
	    archappl_top="${SC_TOP}"
    fi

    # shutdown_services is not the same as startup_services
    # Order is matter
    local failed=0 status
    for service in "${shutdown_services[@]}"; do
        pushdd "${archappl_top}/${service}"
        bash bin/shutdown.sh
        status=$?
        # A pid file stays when the stop failed, so the process that still runs is found by it.
        if (( status == 0 )); then
            rm -rf "temp/${service}.pid"
        fi
        popdd
        if (( status != 0 )); then
            printf '%s\n' "shutdown ERROR ${service} status=${status}" >&2
            failed=1
        fi
    done
    return "${failed}"
}

# shellcheck disable=SC2120
function status_archappl
{

    local archappl_top="$1";shift;

    if [ -z "$archappl_top" ]; then
	    archappl_top="${SC_TOP}"
    fi

    local ip_addr="";
    # An archappl.conf installed before it carried the mgmt port falls back
    # to the shipped default.
    local mgmt_port="${ARCHAPPL_MGMT_PORT:-17665}";
    ip_addr=$(get_ip);

    printf ">>> Current Time %s\n" "${SC_TIME}"
    printf ">>> Archiver Appliance Status"
    printf "    http://%s:%s/mgmt/ui/index.html\n" "${HOSTNAME}" "${mgmt_port}";
    printf "                        OR\n";
    printf "    http://%s:%s/mgmt/ui/index.html\n" "${ip_addr}" "${mgmt_port}";
    printf "                         OR\n";
    printf "    http://%s:%s/mgmt/ui/index.html\n" "localhost" "${mgmt_port}";
    
    printf "\n";
    printf ">>> Consult Service Logs (journald, one identifier per instance)\n";

    for service in "${startup_services[@]}"; do
        printf "  journalctl -t archappl-%s\n" "${service}";
    done

    printf '%s\n' '>>> Process and storage health'
    health_archappl "${JAVA_HOME:-}" "${CATALINA_HOME:-}"
}


function status_storage
{
    local all="${1:-}" rc=0
    local -a options=(--total --human-readable --time)
    if [[ "$all" == all ]]; then options+=(--all); fi
    printf "\n>>>> Storage Status at %s\n\n" "${SC_TIME}";
    # ARCHAPPL_STORAGE_TOP is defined in archappl.conf
    sudo -- du "${options[@]}" -- "${ARCHAPPL_STORAGE_TOP}" || rc=$?
    printf "\n";
    return "$rc"
}

# Read one bounded PID value without deleting the file or signalling its process.
function health_pid {
    local file="$1" value="" fd resolved parent
    # Resolve symlinks before inspecting ancestors: -e alone also fails on EACCES.
    if ! resolved=$(realpath -m -- "$file" 2>/dev/null); then
        printf '%s\n' 'unreadable-pid-path'
        return 2
    fi
    parent="${resolved%/*}"
    while [[ -n $parent ]]; do
        if [[ -d $parent && ! -x $parent ]]; then
            printf '%s\n' 'inaccessible-pid-directory'
            return 2
        fi
        parent="${parent%/*}"
    done
    if [[ ! -e "$file" && ! -L "$file" ]]; then
        printf '%s\n' 'missing-pid-file'
        return 1
    fi
    if [[ ! -f "$file" || ! -r "$file" ]] || ! { exec {fd}< "$file"; } 2>/dev/null; then
        printf '%s\n' 'unreadable-pid-file'
        return 2
    fi
    # Success means a NUL or 64 characters were read; neither is a valid PID file.
    if IFS= read -r -d '' -n 64 value <&"$fd"; then
        exec {fd}<&-
        printf '%s\n' 'invalid-pid-file'
        return 1
    fi
    exec {fd}<&-
    value="${value%$'\n'}"
    value="${value%$'\r'}"
    if [[ ! $value =~ ^[1-9][0-9]{0,9}$ ]]; then
        printf '%s\n' 'invalid-pid-file'
        return 1
    fi
    printf '%s\n' "$value"
}

# Return a live process's start time; inaccessible observations are distinct from absence.
function health_process_start {
    local pid="$1" line=""
    local -a fields=()
    if ! IFS= read -r line 2>/dev/null < "/proc/$pid/stat"; then
        if [[ ! -d /proc/$pid ]]; then
            printf '%s\n' 'missing-process'
            return 1
        fi
        printf '%s\n' 'unreadable-process-state'
        return 2
    fi
    # comm is parenthesized and may contain spaces or closing parentheses.
    read -r -a fields <<< "${line##*) }"
    if [[ ${#fields[@]} -lt 20 || ! ${fields[19]} =~ ^[0-9]+$ ]]; then
        printf '%s\n' 'invalid-process-state'
        return 2
    fi
    case "${fields[0]}" in
        Z|X|x) printf '%s\n' 'dead-process'; return 1 ;;
        R|S|D|T|t|I|P|W|K) ;;
        *) printf '%s\n' 'unknown-process-state'; return 2 ;;
    esac
    printf '%s\n' "${fields[19]}"
}

# Age of a process in hundredths of a second, from its /proc start time in clock ticks.
function health_process_age {
    local ticks="$1" hz up
    hz=$(getconf CLK_TCK 2>/dev/null) || hz=100
    if [[ ! $hz =~ ^[1-9][0-9]*$ ]]; then hz=100; fi
    if ! read -r up _ 2>/dev/null < /proc/uptime || [[ ! $up =~ ^[0-9]+\.[0-9]{2}$ ]]; then return 1; fi
    up="${up/./}"
    printf '%s\n' $(( 10#$up - 10#$ticks * 100 / hz ))
}

# A start older than the bound, or one whose age cannot be read, no longer counts as starting.
function health_starting_expired {
    local age
    age=$(health_process_age "$1") || return 0
    (( age >= 100 * 10#$starting_limit ))
}

# Name the start-chain stage of a PID that has not executed Java yet. The launcher records the
# PID of bin/run.sh, which becomes catalina.sh and then Java by exec. The first stage names the
# instance only in its command line, the second only in CATALINA_BASE of its environment.
function health_starting_stage {
    local pid="$1" base="$2" home="$3" index=1 value
    local -a args=() vars=()
    mapfile -d '' -t args 2>/dev/null < "/proc/$pid/cmdline" || return 1
    if [[ ${args[0]:-} == env || ${args[0]##*/} == env ]]; then index=2; fi
    if (( ${#args[@]} > index )) && value=$(realpath -e -- "${args[index]}" 2>/dev/null) &&
        [[ $value == "${base}/bin/run.sh" ]]; then
        printf '%s\n' 'run-script'
        return 0
    fi
    if (( ${#args[@]} == 3 )) && [[ ${args[2]} == run ]] &&
        value=$(realpath -e -- "${args[1]}" 2>/dev/null) && [[ $value == "${home}/bin/catalina.sh" ]]; then
        mapfile -d '' -t vars 2>/dev/null < "/proc/$pid/environ" || return 1
        for value in "${vars[@]}"; do
            if [[ $value == CATALINA_BASE=* ]]; then
                value=$(realpath -e -- "${value#*=}" 2>/dev/null) || return 1
                if [[ $value == "$base" ]]; then
                    printf '%s\n' 'catalina-script'
                    return 0
                fi
                return 1
            fi
        done
    fi
    return 1
}

# Verify executable and complete Tomcat identity arguments between state observations.
# Returns 3 with the start-chain stage while the PID has not executed Java yet.
function health_process_identity {
    local pid="$1" base="$2" java="$3" home="$4"
    local start finish exe exe_again stage attempt arg value index rc=0 bases=0 homes=0 bootstrap=0
    local -a args=()
    start=$(health_process_start "$pid") || rc=$?
    if (( rc )); then printf '%s\n' "$start"; return "$rc"; fi
    for (( attempt=0; attempt<3; attempt++ )); do
        if ! exe=$(readlink -e "/proc/$pid/exe" 2>/dev/null); then
            # The file of a running executable can be gone, as after a package update under a running JVM.
            exe=$(readlink "/proc/$pid/exe" 2>/dev/null) || exe=""
            if [[ $exe == *' (deleted)' ]]; then
                printf '%s\n' 'deleted-process-executable'
            else
                printf '%s\n' 'unreadable-process-executable'
            fi
            return 2
        fi
        if [[ $exe == "$java" ]]; then break; fi
        if stage=$(health_starting_stage "$pid" "$base" "$home"); then
            if health_starting_expired "$start"; then
                printf '%s\n' 'startup-timeout'
                return 1
            fi
            printf '%s\n' "$stage"
            return 3
        fi
        # The PID may have advanced to its next stage between the reads; look again before judging.
        exe_again=$(readlink -e "/proc/$pid/exe" 2>/dev/null) || exe_again=""
        if [[ $exe_again == "$exe" ]]; then
            printf '%s\n' 'wrong-java-executable'
            return 1
        fi
    done
    if [[ $exe != "$java" ]]; then
        printf '%s\n' 'process-changed-during-inspection'
        return 2
    fi
    if ! mapfile -d '' -t args 2>/dev/null < "/proc/$pid/cmdline"; then
        printf '%s\n' 'unreadable-process-arguments'
        return 2
    fi
    # Only VM options before the main class establish system properties.
    # Consume option operands so a classpath/module path is never a main class.
    for (( index=1; index<${#args[@]}; index++ )); do
        arg="${args[index]}"
        case "$arg" in
            -cp|-classpath|--class-path|-p|--module-path|--upgrade-module-path|\
            --add-modules|--limit-modules|--add-reads|--add-exports|--add-opens|\
            --patch-module|--enable-native-access|--source)
                index=$((index + 1)) ;;
            -jar|-m|--module|--module=*) break ;;
            -Dcatalina.base=*)
                bases=$((bases + 1))
                value=$(realpath -e -- "${arg#*=}" 2>/dev/null) || value=""
                if [[ $value != "$base" ]]; then
                    printf '%s\n' 'wrong-instance-base'; return 1
                fi ;;
            -Dcatalina.home=*)
                homes=$((homes + 1))
                value=$(realpath -e -- "${arg#*=}" 2>/dev/null) || value=""
                if [[ $value != "$home" ]]; then
                    printf '%s\n' 'wrong-tomcat-home'; return 1
                fi ;;
            -*) ;;
            *)
                if [[ $arg == org.apache.catalina.startup.Bootstrap ]] &&
                    (( index == ${#args[@]} - 2 )) && [[ ${args[index+1]} == start ]]; then
                    bootstrap=1
                fi
                break ;;
        esac
    done
    if (( bases != 1 || homes != 1 || bootstrap != 1 )); then
        printf '%s\n' 'wrong-tomcat-identity'
        return 1
    fi
    finish=$(health_process_start "$pid") || rc=$?
    if (( rc )); then printf '%s\n' "$finish"; return "$rc"; fi
    if [[ $start != "$finish" ]]; then
        printf '%s\n' 'process-changed-during-inspection'
        return 2
    fi
    printf '%s\n' "$start"
}

function health_instance {
    local name="$1" java="$2" home="$3" base file pid again start finish
    local rc=0
    base="${SC_TOP}/${name}"
    file="${base}/temp/${name}.pid"
    if { [[ -d $base && ! -x $base ]] || [[ -d $base/temp && ! -x $base/temp ]]; }; then
        printf '%s pid=- ERROR inaccessible-instance-directory\n' "$name"
        return 2
    fi
    pid=$(health_pid "$file") || rc=$?
    if (( rc )); then
        printf '%s pid=- %s %s\n' "$name" "$([[ $rc == 2 ]] && printf ERROR || printf FAIL)" "$pid"
        return "$rc"
    fi
    base=$(realpath -e -- "$base" 2>/dev/null) || rc=2
    if (( rc == 0 )); then
        start=$(health_process_identity "$pid" "$base" "$java" "$home") || rc=$?
    else
        start='unreadable-instance-path'
    fi
    if (( rc == 3 )); then
        # Still in the start chain: only the PID file has to stay stable.
        again=$(health_pid "$file") || again=""
        if [[ $again != "$pid" ]]; then start='pid-file-changed-during-inspection'; rc=2; fi
    fi
    if (( rc == 0 )); then
        finish=$(health_process_identity "$pid" "$base" "$java" "$home") || rc=$?
        if (( rc )); then
            start="$finish"
        elif [[ $start != "$finish" ]]; then
            start='process-changed-during-inspection'; rc=2
        fi
    fi
    if (( rc == 0 )); then
        again=$(health_pid "$file") || rc=2
        if (( rc )) || [[ $again != "$pid" ]]; then
            start='pid-file-changed-during-inspection'; rc=2
        fi
    fi
    case "$rc" in
        0) printf '%s pid=%s PRESENT verified-process-presence\n' "$name" "$pid" ;;
        1) printf '%s pid=%s FAIL %s\n' "$name" "$pid" "$start" ;;
        3) printf '%s pid=%s STARTING %s\n' "$name" "$pid" "$start" ;;
        *) printf '%s pid=%s ERROR %s\n' "$name" "$pid" "$start" ;;
    esac
    return "$rc"
}

# Prints one storage line for a configured path: the store's
# mount, its usage and the alarm threshold, then PRESENT, FAIL storage-threshold
# at or above the threshold, or ERROR when df cannot read the store or the
# threshold is not a percent. Returns 0, 1 or 2 like an instance check.
function health_storage_path {
    local top="$1" threshold="${ARCHAPPL_STORAGE_ALARM_PERCENT:-85}"
    local line="" use="" mount=""
    if [[ ! $threshold =~ ^[0-9]{1,3}$ ]] || (( 10#$threshold < 1 || 10#$threshold > 100 )); then
        printf 'storage path=%s mount=- use=- threshold=%s ERROR storage-invalid-threshold\n' "${top:--}" "$threshold"
        return 2
    fi
    threshold=$((10#$threshold))
    if [[ -n $top ]]; then
        line=$(df -P -- "$top" 2>/dev/null | sed -n '2p')
    fi
    if [[ -n $line ]]; then
        read -r _ _ _ _ use mount <<< "$line"
        use="${use%\%}"
    fi
    if [[ ! $use =~ ^[0-9]{1,3}$ || -z $mount ]]; then
        printf 'storage path=%s mount=- use=- threshold=%s%% ERROR storage-unreadable\n' "${top:--}" "$threshold"
        return 2
    fi
    if (( 10#$use >= threshold )); then
        printf 'storage path=%s mount=%s use=%s%% threshold=%s%% FAIL storage-threshold\n' "$top" "$mount" "$use" "$threshold"
        return 1
    fi
    printf 'storage path=%s mount=%s use=%s%% threshold=%s%% PRESENT\n' "$top" "$mount" "$use" "$threshold"
    return 0
}

# Checks the archive root and every configured tier, including separate mounts.
# Older configurations without tier paths retain the archive-root check.
function health_storage {
    local path rc result=0
    local -a paths=("${ARCHAPPL_STORAGE_TOP:-}")
    for path in "${ARCHAPPL_SHORT_TERM_FOLDER:-}" "${ARCHAPPL_MEDIUM_TERM_FOLDER:-}" "${ARCHAPPL_LONG_TERM_FOLDER:-}"; do
        if [[ -n $path ]]; then paths+=("$path"); fi
    done
    for path in "${paths[@]}"; do
        rc=0
        health_storage_path "$path" || rc=$?
        if (( rc > result )); then result=$rc; fi
    done
    return "$result"
}

function health_archappl {
    local JAVA_HOME="" CATALINA_HOME="" java="" home="" error="" service rc
    local failed=0 errored=0 starting=0 starting_limit
    local loaded=0 storage_rc=-1 verdict
    # shellcheck disable=SC1091,SC1090
    if [[ $OSTYPE != linux* ]]; then
        error='linux-process-inspection-required'
    elif (( conf_status == 2 )); then
        error='configuration-load-failed'
    elif (( conf_status != 0 )); then
        error='unreadable-or-invalid-configuration'
    elif (( $# == 2 )); then
        # Status already evaluated the common environment in health mode.
        JAVA_HOME="$1"
        CATALINA_HOME="$2"
    elif archappl_load_configuration "${SC_TOP}" health; then
        :
    else
        rc=$?
        if (( rc == 2 )); then error='configuration-load-failed'; else error='unreadable-or-invalid-configuration'; fi
    fi
    if [[ -z $error ]]; then
        if [[ $JAVA_HOME != /* || $CATALINA_HOME != /* ]] ||
            ! java=$(realpath -e -- "${JAVA_HOME}/bin/java" 2>/dev/null) ||
            ! home=$(realpath -e -- "$CATALINA_HOME" 2>/dev/null) || [[ ! -x $java || ! -d $home ]]; then
            error='invalid-runtime-paths'
        fi
    fi
    # A start counts only for a bound below the scheduled startup allowance of 60 seconds.
    starting_limit="${ARCHAPPL_HEALTH_STARTING_SECONDS:-10}"
    if [[ -z $error ]] && { [[ ! $starting_limit =~ ^[0-9]{1,2}$ ]] || (( 10#$starting_limit < 1 || 10#$starting_limit > 59 )); }; then
        error='starting-invalid-bound'
    fi
    # The configuration was read when no error occurred before the runtime paths.
    if [[ -z $error || $error == invalid-runtime-paths || $error == starting-invalid-bound ]]; then loaded=1; fi
    for service in "${startup_services[@]}"; do
        rc=0
        if [[ -n $error ]]; then
            printf '%s pid=- ERROR %s\n' "$service" "$error"
            rc=2
        else
            health_instance "$service" "$java" "$home" || rc=$?
        fi
        case "$rc" in
            0) ;;
            1) failed=1 ;;
            3) starting=1 ;;
            *) errored=1 ;;
        esac
    done
    # The store is known once the configuration loads; without it the store
    # path is unknown, and a non-Linux host has no storage line at all.
    if (( loaded )); then
        storage_rc=0
        health_storage || storage_rc=$?
    elif [[ $error == unreadable-or-invalid-configuration || $error == configuration-load-failed ]]; then
        printf 'storage path=- ERROR %s\n' "$error"
        storage_rc=2
    fi
    if (( storage_rc == 2 || errored )); then
        printf '%s\n' 'health ERROR inspection-incomplete'
        return 2
    fi
    if (( failed || storage_rc == 1 )); then
        verdict='health FAIL'
        if (( failed )); then verdict+=' one-or-more-invalid-instances'; fi
        if (( failed && storage_rc == 1 )); then verdict+=';'; fi
        if (( storage_rc == 1 )); then verdict+=' storage-threshold'; fi
        printf '%s\n' "$verdict"
        return 1
    fi
    if (( starting )); then
        printf '%s\n' 'health STARTING instances-starting; application-readiness-not-checked'
        return 1
    fi
    printf '%s\n' 'health PRESENT all-four-processes-verified; application-readiness-not-checked'
    return 0
}

# These properties identify a start/stop transition even when ActiveState repeats.
function health_unit_snapshot {
    systemctl show --no-pager --property=LoadState,ActiveState,SubState,Result,MainPID,InvocationID,InactiveExitTimestampMonotonic,InactiveEnterTimestampMonotonic,ActiveEnterTimestampMonotonic,ExecMainStartTimestampMonotonic "$1" 2>/dev/null
}

function health_systemd {
    local unit="$1" self="$2" allowance="$3" before after own key value output="" state="unknown"
    local now started rc=2
    local -A appliance=() monitor=()
    if [[ ! $unit =~ ^[a-zA-Z0-9_.@:-]+\.service$ || ! $self =~ ^[a-zA-Z0-9_.@:-]+\.service$ ||
          ! $allowance =~ ^[0-9]{1,6}$ ]]; then
        printf '%s\n' 'scheduled ERROR invalid-arguments'
        return 2
    fi
    if ! own=$(health_unit_snapshot "$self") || ! before=$(health_unit_snapshot "$unit"); then
        printf '%s\n' 'scheduled ERROR unreadable-unit-state'
        return 2
    fi
    while IFS='=' read -r key value; do
        if [[ $key =~ ^[a-zA-Z]+$ ]]; then monitor[$key]="$value"; fi
    done <<< "$own"
    while IFS='=' read -r key value; do
        if [[ $key =~ ^[a-zA-Z]+$ ]]; then appliance[$key]="$value"; fi
    done <<< "$before"
    now="${monitor[ExecMainStartTimestampMonotonic]:-}"
    if [[ ${monitor[LoadState]:-} != loaded || ${monitor[ActiveState]:-} != activating ||
          ${monitor[MainPID]:-} != "$$" || ! $now =~ ^[1-9][0-9]{0,14}$ ||
          ${appliance[LoadState]:-} != loaded || -z ${appliance[SubState]:-} ||
          -z ${appliance[Result]:-} ]]; then
        printf '%s\n' 'scheduled ERROR invalid-unit-or-invocation-state'
        return 2
    fi
    state="${appliance[ActiveState]:-unknown}"
    case "$state" in
        inactive)
            if [[ ${appliance[Result]:-} == success ]]; then
                output='SKIP appliance-inactive'; rc=3
            else output='FAIL appliance-stop-failed'; rc=1; fi ;;
        deactivating) output='SKIP appliance-stopping'; rc=3 ;;
        failed) output='FAIL appliance-failed'; rc=1 ;;
        active|activating)
            started="${appliance[InactiveExitTimestampMonotonic]:-}"
            if [[ ! $started =~ ^[1-9][0-9]{0,14}$ ]]; then
                output='ERROR invalid-start-timestamp'; rc=2
            elif (( started > now )); then
                output='SKIP appliance-started-during-check'; rc=3
            elif (( now - started < 10#$allowance * 1000000 )); then
                output='SKIP startup-allowance'; rc=3
            elif [[ $state == activating ]]; then
                output='FAIL startup-allowance-exceeded'; rc=1
            else
                rc=0
                output=$(health_archappl) || rc=$?
            fi ;;
        *) output='ERROR unknown-appliance-state'; rc=2 ;;
    esac
    if ! after=$(health_unit_snapshot "$unit"); then
        printf '%s\n' 'scheduled ERROR unreadable-final-unit-state'
        return 2
    fi
    if [[ $before != "$after" ]]; then
        printf '%s\n' 'scheduled SKIP appliance-transition; retry-next-tick'
        return 3
    fi
    printf 'scheduled appliance=%s state=%s\n%s\n' "$unit" "$state" "$output"
    return "$rc"
}

# Service mode: this shell is the unit's main process and owns the four
# Tomcats. Each instance runs in the foreground behind its own systemd-cat,
# which reads a FIFO so that both are ordinary children: bash 4.4 wakes
# wait -n on a child's exit but not on a finished process substitution.
# The instance's PID is the wrapper's, which execs catalina.sh run and then
# java, and it is written to temp/<service>.pid for status, health and the
# interactive shutdown. A dead JVM or a dead systemd-cat both end the
# service: the survivors stop in order and the launcher exits non-zero.
declare -A service_jvm_pids=()
declare -A service_cat_pids=()
declare -g service_stop_requested=0

function service_fifo
{
    printf '%s/%s/temp/%s.log.fifo' "$1" "$2" "$2"
}

function service_start_instance
{
    local archappl_top="$1";shift;
    local service="$1";shift;
    local base fifo pidfile
    base="${archappl_top}/${service}"
    fifo=$(service_fifo "${archappl_top}" "${service}")
    pidfile="${base}/temp/${service}.pid"
    rm -f "${pidfile}" "${fifo}"
    if ! mkfifo -m 600 "${fifo}"; then
        printf 'archappl-%s: cannot create %s\n' "${service}" "${fifo}" >&2
        return 1
    fi
    systemd-cat --identifier="archappl-${service}" --level-prefix=true < "${fifo}" &
    service_cat_pids[${service}]=$!
    "${base}/bin/run.sh" > "${fifo}" 2>&1 &
    service_jvm_pids[${service}]=$!
    printf '%s\n' "${service_jvm_pids[${service}]}" > "${pidfile}"
    printf 'archappl-%s: started pid %s\n' "${service}" "${service_jvm_pids[${service}]}"
}

# Every JVM and every systemd-cat must still be alive; wait -n has reaped the
# one that ended, so kill -0 fails for it.
function service_alive
{
    local service pid
    for service in "${startup_services[@]}"; do
        for pid in "${service_jvm_pids[${service}]:-}" "${service_cat_pids[${service}]:-}"; do
            if [[ -z ${pid} ]] || ! kill -0 "${pid}" 2>/dev/null; then
                printf 'archappl-%s: process %s is gone\n' "${service}" "${pid:-none}" >&2
                return 1
            fi
        done
    done
}

# SIGTERM starts Tomcat's shutdown hook; the wait loop survives a signal that
# interrupts the wait builtin while the JVM is still stopping.
function service_stop_instance
{
    local archappl_top="$1";shift;
    local service="$1";shift;
    local pid="${service_jvm_pids[${service}]:-}"
    if [[ -n ${pid} ]] && kill -0 "${pid}" 2>/dev/null; then
        printf 'archappl-%s: stopping pid %s\n' "${service}" "${pid}"
        kill -TERM "${pid}" 2>/dev/null
        while kill -0 "${pid}" 2>/dev/null; do
            wait "${pid}" 2>/dev/null || true
        done
    fi
    if [[ -n ${service_cat_pids[${service}]:-} ]]; then
        wait "${service_cat_pids[${service}]}" 2>/dev/null || true
    fi
    rm -f "${archappl_top}/${service}/temp/${service}.pid" "$(service_fifo "${archappl_top}" "${service}")"
    unset "service_jvm_pids[${service}]" "service_cat_pids[${service}]"
}

# shellcheck disable=SC2120
function service_archappl
{
    local archappl_top="$1";shift;
    local service rc=0

    if [ -z "$archappl_top" ]; then
	    archappl_top="${SC_TOP}"
    fi

    trap 'service_stop_requested=1' TERM INT
    for service in "${startup_services[@]}"; do
        if ! service_start_instance "${archappl_top}" "${service}"; then
            rc=1
            break
        fi
    done
    while (( rc == 0 && service_stop_requested == 0 )); do
        wait -n 2>/dev/null || true
        if (( service_stop_requested )); then
            break
        fi
        if ! service_alive; then
            rc=1
        fi
    done
    for service in "${shutdown_services[@]}"; do
        service_stop_instance "${archappl_top}" "${service}"
    done
    trap - TERM INT
    return "${rc}"
}

# Reads or sets one application logger's level on one component through the
# mgmt BPL (getLogLevel, setLogLevel); mgmt forwards the other components'
# requests. Arguments are checked before any request; exit 2 marks a usage or
# host problem, exit 1 a failed or refused request.
function loglevel_archappl
{
    local component="$1";shift;
    local logger="$1";shift;
    local level="$1";shift;
    local action url reply status rc=0

    case "${component}" in
        mgmt|engine|etl|retrieval) ;;
        *) printf 'loglevel: component must be one of: %s\n' "${startup_services[*]}" >&2; return 2 ;;
    esac
    if [[ -z ${logger} ]]; then
        logger="root"
    fi
    if [[ ! ${logger} =~ ^[A-Za-z0-9_.-]+$ ]]; then
        printf 'loglevel: invalid logger name: %s\n' "${logger}" >&2
        return 2
    fi
    action="getLogLevel"
    if [[ -n ${level} ]]; then
        level="${level^^}"
        case "${level}" in
            OFF|FATAL|ERROR|WARN|INFO|DEBUG|TRACE|ALL) ;;
            *) printf 'loglevel: level must be one of: OFF FATAL ERROR WARN INFO DEBUG TRACE ALL\n' >&2; return 2 ;;
        esac
        action="setLogLevel"
    fi
    if ! command -v curl > /dev/null 2>&1; then
        printf '%s\n' 'loglevel: curl is required and was not found in PATH' >&2
        return 2
    fi
    if [[ ! ${ARCHAPPL_MGMT_PORT:-} =~ ^[0-9]+$ ]]; then
        printf 'loglevel: ARCHAPPL_MGMT_PORT is missing from %s/archappl.conf\n' "${SC_TOP}" >&2
        return 2
    fi
    url="http://localhost:${ARCHAPPL_MGMT_PORT}/mgmt/bpl/${action}?component=${component}&logger=${logger}"
    if [[ -n ${level} ]]; then
        url+="&level=${level}"
    fi
    reply=$(curl -sS -w '\n%{http_code}' "${url}" 2>&1) || rc=$?
    status="${reply##*$'\n'}"
    reply="${reply%$'\n'*}"
    reply="${reply%$'\n'}"
    if (( rc )); then
        printf 'loglevel: request to %s failed: %s\n' "${url}" "${reply}" >&2
        return 1
    fi
    if [[ ${status} != 200 ]]; then
        printf 'loglevel: %s returned HTTP %s\n' "${action}" "${status}" >&2
        if [[ -n ${reply} ]]; then
            printf '%s\n' "${reply}" >&2
        fi
        return 1
    fi
    printf '%s\n' "${reply}"
}

function usage
{
    {
        echo "";
        echo "Usage    : $0  args"
        echo "";
        echo "              possible args";
        echo "";
        echo "               startup   : startup all services in order";
        echo "               shutdown  : shutdown all services in order ";
        echo "               service   : run all services in the foreground (systemd main process)";
        echo "               restart   : shutdown and startup";
        echo "               storage   : show the storage status (storage all: list files as well as directories)";
        echo "               status    : show summary for status";      
        echo "               health    : verify all four JVM processes and the store usage (Linux)";
        echo "               health --systemd <unit> <own_unit> <allowance>";
        echo "                         : the scheduled check run by the health timer";
        echo "               loglevel <component> [<logger> [<level>]]";
        echo "                         : read or set an application logger level at runtime";
        echo "               help      : this screen";
        echo "";
        echo " bash $0 startup "
        echo ""
    } 1>&2;
    exit 1;
}



case "$1" in
    health)
        if [[ $# == 1 ]]; then
            health_archappl
        elif [[ $# == 5 && $2 == --systemd ]]; then
            health_systemd "$3" "$4" "$5"
        else
            printf '%s\n' 'health ERROR invalid-arguments'
            exit 2
        fi
        exit $?
        ;;
    startup)
	    require_configuration
	    startup_archappl
	    exit $?
	    ;;
    shutdown)
	    require_configuration
	    shutdown_archappl
	    exit $?
	    ;;
    service)
	    require_configuration
	    # shellcheck disable=SC2119
	    service_archappl
	    exit $?
	    ;;
    restart)
	    require_configuration
	    if ! shutdown_archappl; then
	        printf '%s\n' 'restart ERROR shutdown failed; no instance was started' >&2
	        exit 1
	    fi
	    startup_archappl
	    exit $?
	    ;;
    loglevel)
	    require_configuration
	    loglevel_archappl "${2:-}" "${3:-}" "${4:-}"
	    exit $?
	    ;;
    status)
	    status_archappl 
	    ;;
    storage)
	    case "$2" in
	        all) status_storage "$2" ;;
	    *)       status_storage      ;;
	    esac
	    ;;
    help)
        usage;
        ;;
    *)
	    usage;
    ;;
esac
