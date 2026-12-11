#!/bin/bash
# Runs the upgrade procedure of book/src/install/upgrade-maintenance.md step by step or all at once.
# Each step ends with its checks; a failed check stops the run. The script sends no answer to the installer.
set -euo pipefail
export PATH='/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin'
unset BASH_ENV ENV MAKEFLAGS MFLAGS GNUMAKEFLAGS
export LC_ALL=C TZ=UTC
umask 022

SCRIPT_PATH=$(realpath -- "${BASH_SOURCE[0]}")
readonly SCRIPT_PATH
readonly REPO="${SCRIPT_PATH%/*/*}"
readonly RUNS_TOP="$REPO/work/upgrade"
readonly -a LAYERS=(program configuration systemd schema storage)
readonly -a STEP_TITLES=(
    ''
    'Record the installation and its baseline'
    'Select the environment and source commits'
    'Select the installer and check the host tools'
    'Plan and inspect the update'
    'Stop the appliance and take the recovery backup'
    'Apply the update with the installer'
    'Verify the upgraded appliance')

# Options and the state of one run. The state variables are kept in run.env of the run directory.
run_dir=''
backend=''
socket=''
env_commit=''
src_commit=''
changing_pv=''
storage_covered=0
declare -a pvs=()
installer=''
layers=''
apply_end_utc=''
interval_from=''
interval_to=''
# Names resolved from the checkout.
appliance_unit=''
health_timer=''
health_service=''
install_root=''
service_user=''
api_host=''
mgmt_base=''
engine_base=''
etl_base=''
retrieval_base=''
db_backend=''
declare -a options=()
failures=0

function usage {
    printf '%s\n' \
        'Usage: scripts/upgrade-local.bash [options] list' \
        '       scripts/upgrade-local.bash [options] step <1-7>' \
        '       scripts/upgrade-local.bash [options] all' \
        '' \
        'Options:' \
        '  --backend <name>             sqlite (default), mariadb-uds or mariadb-tcp' \
        '  --socket <path>              Unix socket of the existing MariaDB (mariadb-uds only)' \
        '  --environment-commit <hash>  Approved full commit of this repository (step 2)' \
        '  --source-commit <hash>       Approved full commit of the application source (step 2)' \
        '  --pv <name>                  Representative PV; give at least two (step 1)' \
        '  --changing-pv <name>         One of the --pv names whose value changes (step 1)' \
        '  --storage-covered            The STS, MTS and LTS storage has a snapshot or copy (step 5)' \
        '  --run-dir <path>             Run directory; default is work/upgrade/<UTC time>, and later steps use' \
        '                               work/upgrade/latest' \
        '  -h, --help                   Print this text' \
        '' \
        'The installer asks two questions in step 6. Answer both of them yourself; the script sends no answer.'
}

function die {
    printf 'ERROR: %s\n' "$1" >&2
    exit 2
}

function pass { printf 'PASS  %s\n' "$1"; }

function fail {
    printf 'FAIL  %s: %s\n' "$1" "$2"
    failures=$((failures + 1))
}

function utc_now { date -u +%Y-%m-%dT%H:%M:%SZ; }

function api_get { curl -q --noproxy '*' -fsS --max-time 15 "$@"; }

# Joins the arguments after the first with the first.
function join_by {
    local separator="$1" out='' item
    shift
    for item in "$@"; do out+="${out:+$separator}$item"; done
    printf '%s' "$out"
}

# Runs a command; a failure is recorded as a failed check.
function must {
    local name="$1"
    shift
    if "$@"; then return 0; fi
    fail "$name" "command failed: $*"
    return 1
}

function safe_name { printf '%s' "${1//[^A-Za-z0-9_.-]/_}"; }

function parse_options {
    while (( $# )); do
        case "$1" in
            --backend) (( $# >= 2 )) || die '--backend needs a value'; backend="$2"; shift 2 ;;
            --socket) (( $# >= 2 )) || die '--socket needs a value'; socket="$2"; shift 2 ;;
            --environment-commit) (( $# >= 2 )) || die '--environment-commit needs a value'; env_commit="$2"; shift 2 ;;
            --source-commit) (( $# >= 2 )) || die '--source-commit needs a value'; src_commit="$2"; shift 2 ;;
            --pv) (( $# >= 2 )) || die '--pv needs a value'; pvs+=("$2"); shift 2 ;;
            --changing-pv) (( $# >= 2 )) || die '--changing-pv needs a value'; changing_pv="$2"; shift 2 ;;
            --storage-covered) storage_covered=1; shift ;;
            --run-dir) (( $# >= 2 )) || die '--run-dir needs a value'; run_dir="$2"; shift 2 ;;
            -h|--help) usage; exit 0 ;;
            --) shift; break ;;
            -*) die "Unknown option: $1" ;;
            *) break ;;
        esac
    done
    REST=("$@")
}

# Writes the state of the run so that a later step needs no repeated options.
function save_state {
    {
        printf 'backend=%q\n' "$backend"
        printf 'socket=%q\n' "$socket"
        printf 'env_commit=%q\n' "$env_commit"
        printf 'src_commit=%q\n' "$src_commit"
        printf 'changing_pv=%q\n' "$changing_pv"
        printf 'installer=%q\n' "$installer"
        printf 'layers=%q\n' "$layers"
        printf 'apply_end_utc=%q\n' "$apply_end_utc"
        printf 'interval_from=%q\n' "$interval_from"
        printf 'interval_to=%q\n' "$interval_to"
        printf 'pvs=('
        printf ' %q' "${pvs[@]}"
        printf ' )\n'
    } > "$run_dir/run.env"
}

# Loads the state of the run, then applies the options given on this command line over it.
function load_state {
    local cli_backend="$backend" cli_socket="$socket" cli_env="$env_commit" cli_src="$src_commit"
    local cli_changing="$changing_pv" cli_covered="$storage_covered"
    local -a cli_pvs=("${pvs[@]}")
    [[ -f "$run_dir/run.env" ]] || die "No run state in $run_dir; run step 1 first"
    # shellcheck disable=SC1091
    source "$run_dir/run.env"
    [[ -z "$cli_backend" ]] || backend="$cli_backend"
    [[ -z "$cli_socket" ]] || socket="$cli_socket"
    [[ -z "$cli_env" ]] || env_commit="$cli_env"
    [[ -z "$cli_src" ]] || src_commit="$cli_src"
    [[ -z "$cli_changing" ]] || changing_pv="$cli_changing"
    storage_covered="$cli_covered"
    if (( ${#cli_pvs[@]} )); then pvs=("${cli_pvs[@]}"); fi
}

function new_run_dir {
    if [[ -z "$run_dir" ]]; then run_dir="$RUNS_TOP/$(date -u +%Y%m%dT%H%M%SZ)"; fi
    [[ ! -e "$run_dir/results.tsv" ]] || die "The run directory $run_dir already holds results; use another --run-dir"
    mkdir -p "$run_dir/pre" "$run_dir/baseline" "$run_dir/after" "$run_dir/recovery"
    run_dir=$(realpath -- "$run_dir")
    mkdir -p "$RUNS_TOP"
    ln -sfn "$run_dir" "$RUNS_TOP/latest"
}

function use_run_dir {
    if [[ -z "$run_dir" ]]; then
        [[ -L "$RUNS_TOP/latest" ]] || die 'No run directory; run step 1 first or pass --run-dir'
        run_dir=$(realpath -- "$RUNS_TOP/latest")
    fi
    [[ -d "$run_dir" ]] || die "No run directory $run_dir"
    mkdir -p "$run_dir/pre" "$run_dir/baseline" "$run_dir/after" "$run_dir/recovery"
}

function record_result {
    printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$(utc_now)" "$3" >> "$run_dir/results.tsv"
}

# Prints the last recorded status of a step, or nothing when it has none.
function last_status {
    [[ -f "$run_dir/results.tsv" ]] || return 0
    awk -F'\t' -v step="$1" '$1 == step { status = $2 } END { if (status != "") print status }' "$run_dir/results.tsv"
}

function make_value { make -s -C "$REPO" "print-$1"; }

function resolve_names {
    appliance_unit=$(make_value SYSTEMD_FILENAME)
    health_timer=$(make_value SYSTEMD_HEALTH_TIMER)
    health_service=$(make_value SYSTEMD_HEALTH_SERVICE)
    install_root=$(make_value AA_INSTALL_LOCATION)
    service_user=$(make_value AA_USERID)
    api_host=$(make_value ARCHAPPL_HOST_IPADDR)
    mgmt_base="http://$api_host:$(make_value ARCHAPPL_MGMT_PORT)/mgmt/bpl"
    engine_base="http://$api_host:$(make_value ARCHAPPL_ENGINE_PORT)/engine/bpl"
    etl_base="http://$api_host:$(make_value ARCHAPPL_ETL_PORT)/etl/bpl"
    retrieval_base="http://$api_host:$(make_value ARCHAPPL_RETRIEVAL_PORT)/retrieval/bpl"
}

function select_installer {
    case "$backend" in
        sqlite)
            db_backend=sqlite
            installer=scripts/install-local-sqlite.bash
            options=(--skip-packages --tomcat existing) ;;
        mariadb-uds)
            [[ -n "$socket" ]] || die 'mariadb-uds needs --socket'
            db_backend=mariadb
            installer=scripts/install-local-mariadb-uds.bash
            options=(--skip-packages --tomcat existing --existing-db --socket "$socket") ;;
        mariadb-tcp)
            db_backend=mariadb
            installer=scripts/install-local-mariadb-tcp.bash
            options=(--skip-packages --tomcat existing --existing-db) ;;
        *) die "Unknown backend: $backend (sqlite, mariadb-uds or mariadb-tcp)" ;;
    esac
}

function utc_ms { date -u -d "@$1" +%Y-%m-%dT%H:%M:%S.000Z; }

# Prints the file of one PV and one interval to $2.
function fetch_interval {
    local pv="$1" out="$2"
    api_get --get --data-urlencode "pv=$pv" --data-urlencode "from=$interval_from" --data-urlencode "to=$interval_to" \
        "${retrieval_base%/bpl}/data/getData.json" > "$out"
}

function sample_count { jq '.[0].data | length' "$1"; }

# Writes the PV state lines, sorted by name, of the representative PVs to $1.
function fetch_pv_states {
    api_get --get --data-urlencode "pv=$(join_by , "${pvs[@]}")" "$mgmt_base/getPVStatus" \
        | jq -c 'sort_by(.pvName)[] | {pvName, status}' > "$1"
}

function storage_paths {
    make_value ARCHAPPL_SHORT_TERM_FOLDER
    make_value ARCHAPPL_MEDIUM_TERM_FOLDER
    make_value ARCHAPPL_LONG_TERM_FOLDER
    if [[ "$db_backend" == sqlite ]]; then make_value ARCHAPPL_SQLITE_FILE; fi
}

# Prints the checksum of every file of config.d, which the appliance reads as site overrides.
function config_d_record {
    sudo find "$install_root/config.d" -type f -exec sha256sum {} + 2>/dev/null | sed "s#$install_root/config.d/##" | sort -k2 || :
}

function owners_of_storage {
    local path
    while IFS= read -r path; do
        stat -c '%U:%G %n' "$path"
    done < <(storage_paths)
}

# ---- Step 1: record the installation and its baseline --------------------------------------------------------

function step_1 {
    local branch pv name version_file units unit count now
    local -a tracked_changes=()
    [[ -n "$backend" ]] || backend=sqlite
    select_installer
    resolve_names
    version_file="$install_root/mgmt/webapps/mgmt/ui/comm/version.txt"
    branch=$(git -C "$REPO" branch --show-current)
    if [[ "$branch" == maven ]]; then pass 'branch is maven'; else fail 'branch' "the branch is '$branch', not maven"; fi
    mapfile -t tracked_changes < <(git -C "$REPO" status --porcelain)
    if (( ${#tracked_changes[@]} == 0 )); then pass 'checkout is clean'; else fail 'checkout' "${#tracked_changes[@]} changed or untracked paths"; fi
    if [[ -f "$version_file" ]]; then pass 'installation present'; else fail 'installation' "no $version_file"; fi
    if (( ${#pvs[@]} >= 2 )); then pass 'two or more representative PVs'; else fail 'PVs' 'give at least two --pv names'; fi
    if [[ -n "$changing_pv" ]] && printf '%s\n' "${pvs[@]}" | grep -qxF -- "$changing_pv"; then
        pass 'changing PV is one of the PVs'
    else
        fail 'changing PV' '--changing-pv must name one of the --pv names'
    fi
    if (( failures )); then return 0; fi
    {
        git -C "$REPO" rev-parse HEAD
        git -C "$REPO" status --short --branch
        printf 'SRC_TAG=%s\n' "$(make_value SRC_TAG)"
        printf 'installed version file: %s\n' "$(head -1 "$version_file")"
    } > "$run_dir/pre/installed-state.txt"
    cp -- "$REPO/site-template/.versions" "$run_dir/pre/versions" 2>/dev/null || :
    for name in "$REPO/../RELEASE.local" "$REPO/../CONFIG_SITE.local" "$REPO/configure/RELEASE.local" "$REPO/configure/CONFIG_SITE.local"; do
        if [[ -f "$name" ]]; then cp -- "$name" "$run_dir/pre/$(safe_name "${name#"$REPO"/}")"; else printf 'absent\n' > "$run_dir/pre/$(safe_name "${name#"$REPO"/}").absent"; fi
    done
    units=("$appliance_unit" "$health_service" "$health_timer")
    for unit in "${units[@]}"; do
        systemctl cat "$unit" > "$run_dir/pre/unit-$unit.txt" 2>&1 || printf 'absent\n' > "$run_dir/pre/unit-$unit.absent"
    done
    systemctl is-enabled "$appliance_unit" "$health_timer" > "$run_dir/pre/enablement.txt" 2>&1 || :
    # The redirect belongs to the checkout owner on purpose: the record stays readable by the owner only.
    # shellcheck disable=SC2024
    ( umask 077; sudo cat "$install_root/mgmt/conf/context.xml" > "$run_dir/pre/context.xml" )
    # shellcheck disable=SC2024
    sudo grep -E '^(export )?ARCHAPPL_' "$install_root/archappl.conf" > "$run_dir/pre/archappl-keys.txt" || :
    owners_of_storage > "$run_dir/pre/storage-owner.txt"
    config_d_record > "$run_dir/pre/config-d.txt"
    api_get "$mgmt_base/getApplianceInfo" | jq -r .identity > "$run_dir/pre/identity.txt"
    api_get "$mgmt_base/getAllPVs" | jq 'length' > "$run_dir/pre/pv-count.txt"
    fetch_pv_states "$run_dir/pre/pv-states.txt"
    now=$(date -u +%s)
    interval_from=$(utc_ms $((now - 40)))
    interval_to=$(utc_ms $((now - 10)))
    for pv in "${pvs[@]}"; do fetch_interval "$pv" "$run_dir/baseline/interval-$(safe_name "$pv").json"; done
    save_state
    count=$(sample_count "$run_dir/baseline/interval-$(safe_name "$changing_pv").json")
    if [[ -s "$run_dir/pre/installed-state.txt" && -s "$run_dir/pre/context.xml" && -s "$run_dir/pre/archappl-keys.txt" ]]; then
        pass 'installed state, context.xml and ARCHAPPL_ keys recorded'
    else
        fail 'record' 'installed-state.txt, context.xml or archappl-keys.txt is empty'
    fi
    if [[ "$(wc -l < "$run_dir/pre/pv-states.txt")" -eq ${#pvs[@]} ]]; then pass 'state of every representative PV recorded'; else fail 'PV states' 'a --pv name has no state'; fi
    if (( count > 0 )); then pass "baseline interval holds $count samples of the changing PV"; else fail 'baseline interval' 'no sample of the changing PV; wait for samples and run step 1 again'; fi
    printf 'Baseline interval %s to %s; PV count %s\n' "$interval_from" "$interval_to" "$(cat "$run_dir/pre/pv-count.txt")"
}

# ---- Step 2: select the environment and source commits -------------------------------------------------------

function step_2 {
    local head file tmp
    [[ "$env_commit" =~ ^[0-9a-f]{40}$ ]] || die '--environment-commit must be a full 40-digit commit hash'
    [[ "$src_commit" =~ ^[0-9a-f]{40}$ ]] || die '--source-commit must be a full 40-digit commit hash'
    must 'git fetch' git -C "$REPO" fetch origin || return 0
    if git -C "$REPO" merge --ff-only "$env_commit"; then pass 'fast-forward merge'; else fail 'merge' "cannot fast-forward to $env_commit"; return 0; fi
    head=$(git -C "$REPO" rev-parse HEAD)
    if [[ "$head" == "$env_commit" ]]; then pass 'HEAD equals the approved environment commit'; else fail 'HEAD' "HEAD is $head"; fi
    file="$REPO/configure/RELEASE.local"
    tmp="$REPO/configure/.RELEASE.local.tmp"
    if [[ -f "$file" ]]; then
        { grep -v '^SRC_TAG' "$file" || :; } > "$tmp"
    else
        : > "$tmp"
    fi
    printf 'SRC_TAG:=%s\n' "$src_commit" >> "$tmp"
    mv -- "$tmp" "$file"
    if [[ "$(make_value SRC_TAG)" == "$src_commit" ]]; then pass 'SRC_TAG resolves to the approved source commit'; else fail 'SRC_TAG' "resolves to $(make_value SRC_TAG)"; fi
    save_state
}

# ---- Step 3: select the installer and check the host tools ---------------------------------------------------

function step_3 {
    local tool
    local -a tools=(curl jq unzip sha512sum systemctl timeout flock script pgrep)
    select_installer
    if [[ -f "$REPO/$installer" ]]; then pass "installer $installer"; else fail 'installer' "$installer does not exist"; fi
    if [[ "$db_backend" == sqlite ]]; then tools+=(sqlite3 lsof runuser); else tools+=(mysql mysqldump gzip); fi
    for tool in "${tools[@]}"; do
        if command -v "$tool" > /dev/null; then pass "tool $tool"; else fail "tool $tool" "missing; install it with the host package manager and run this step again"; fi
    done
    save_state
}

# ---- Step 4: plan and inspect --------------------------------------------------------------------------------

# Prints the state field of one line of the inspection output.
function inspect_state {
    awk -v name="$1" '$1 == name { print $2; exit }' "$2"
}

function step_4 {
    local layer state plan_rc=0 inspect_rc=0 text=''
    select_installer
    bash "$REPO/$installer" --plan "${options[@]}" > "$run_dir/plan.txt" 2>&1 || plan_rc=$?
    if (( plan_rc == 0 )); then pass '--plan exit 0'; else fail '--plan' "exit $plan_rc; see $run_dir/plan.txt"; fi
    bash "$REPO/$installer" --inspect "${options[@]}" > "$run_dir/inspect.txt" 2>&1 || inspect_rc=$?
    if (( inspect_rc == 0 )); then pass '--inspect exit 0'; else fail '--inspect' "exit $inspect_rc; see $run_dir/inspect.txt"; return 0; fi
    sed -n '/^installation /,$p' "$run_dir/inspect.txt" | cut -c1-200
    state=$(inspect_state installation "$run_dir/inspect.txt")
    if [[ "$state" == present ]]; then pass 'installation present'; else fail 'installation' "state is '$state', not present"; fi
    for layer in "${LAYERS[@]}"; do
        state=$(inspect_state "$layer" "$run_dir/inspect.txt")
        case "$state" in
            changed) text+="${text:+, }$layer" ;;
            unchanged) : ;;
            *) fail "layer $layer" "state is '$state'; read the reason in $run_dir/inspect.txt" ;;
        esac
    done
    layers="$text"
    if [[ -n "$layers" ]]; then pass "changed layers: $layers"; else pass 'no layer differs: steps 5 and 6 do not apply'; fi
    save_state
}

# ---- Step 5: stop the appliance and take the recovery backup -------------------------------------------------

function unit_exists { systemctl cat "$1" > /dev/null 2>&1; }

function step_5 {
    local unit state before after backup_file integrity out rc=0
    local -a health_units=() dumps=()
    if [[ -z "$layers" ]]; then
        [[ "$(last_status 4)" == pass ]] || die 'Run step 4 first'
        printf 'No layer changes: nothing to stop or back up.\n'
        return 0
    fi
    select_installer
    resolve_names
    if (( storage_covered )); then
        pass 'storage snapshot or copy confirmed with --storage-covered'
    else
        fail 'storage' 'confirm that every STS, MTS and LTS filesystem has a snapshot or copy, then give --storage-covered'
        return 0
    fi
    for unit in "$health_timer" "$health_service"; do
        if unit_exists "$unit"; then health_units+=("$unit"); fi
    done
    before=$(pgrep -fc "catalina.base=$install_root" || :)
    printf 'Appliance JVMs before the stop: %s\n' "$before"
    if (( ${#health_units[@]} )); then sudo systemctl stop "${health_units[@]}"; fi
    sudo systemctl stop "$appliance_unit"
    printf 'NOTE  the appliance and its health units are stopped; they stay stopped if a check below fails\n'
    # A health unit that the stop ended during its check is left in the state failed; it is stopped. The appliance unit must be inactive.
    for unit in "${health_units[@]}" "$appliance_unit"; do
        state=$(systemctl is-active "$unit" || :)
        if [[ "$state" == inactive ]]; then
            pass "$unit inactive"
        elif [[ "$state" == failed && "$unit" != "$appliance_unit" ]]; then
            pass "$unit stopped (state failed)"
        else
            fail "$unit" "not inactive after the stop (state $state)"
        fi
    done
    after=$(pgrep -fc "catalina.base=$install_root" || :)
    if (( after == 0 )); then pass 'no appliance JVM left'; else fail 'JVMs' "$after appliance JVMs still run; the appliance stays stopped"; return 0; fi
    must 'make db.conf (the appliance stays stopped)' make -C "$REPO" DB_BACKEND="$db_backend" db.conf || return 0
    # The SQLite dbBackup prints its file. The MariaDB dbBackup prints nothing and writes one dump into the directory it is given.
    if [[ "$db_backend" == sqlite ]]; then
        out=$(cd "$REPO" && sudo env DB_BACKEND="$db_backend" ./scripts/mariadb_setup.bash dbBackup) || rc=$?
    else
        out=$(cd "$REPO" && sudo env DB_BACKEND="$db_backend" ./scripts/mariadb_setup.bash dbBackup "$run_dir/recovery") || rc=$?
    fi
    printf '%s\n' "$out" > "$run_dir/recovery/dbBackup.out"
    if (( rc == 0 )); then pass 'dbBackup exit 0'; else fail 'dbBackup' "exit $rc; the appliance stays stopped; see $run_dir/recovery/dbBackup.out"; return 0; fi
    if [[ "$db_backend" == sqlite ]]; then
        backup_file=$(printf '%s\n' "$out" | awk 'NF { line = $0 } END { print line }')
    else
        mapfile -t dumps < <(sudo find "$run_dir/recovery" -maxdepth 1 -type f -name '*.sql.gz')
        if (( ${#dumps[@]} != 1 )); then fail 'backup file' "expected one *.sql.gz file in $run_dir/recovery, found ${#dumps[@]}"; return 0; fi
        backup_file=${dumps[0]}
    fi
    if sudo test -s "$backup_file"; then pass "backup file $backup_file"; else fail 'backup file' "no file '$backup_file'"; return 0; fi
    if [[ "$db_backend" == sqlite ]]; then
        integrity=$(sudo sqlite3 "$backup_file" 'PRAGMA integrity_check' || :)
        if [[ "$integrity" == ok ]]; then pass 'PRAGMA integrity_check ok'; else fail 'integrity_check' "printed '$integrity'"; fi
    else
        if sudo gzip -t "$backup_file"; then pass 'gzip -t of the dump'; else fail 'dump' 'gzip -t failed'; fi
    fi
    if [[ "${backup_file%/*}" != "$run_dir/recovery" ]]; then sudo cp -- "$backup_file" "$run_dir/recovery/"; fi
    sudo tar --acls --xattrs --numeric-owner -cpf "$run_dir/recovery/install-tree.tar" -C / "${install_root#/}"
    for unit in "$appliance_unit" "$health_service" "$health_timer"; do
        sudo cp -a "/etc/systemd/system/$unit" "$run_dir/recovery/" 2>/dev/null || :
    done
    sudo cp -a "/etc/systemd/system/$appliance_unit.d" "$run_dir/recovery/" 2>/dev/null || :
    sudo chown -R "$(id -un):$(id -gn)" "$run_dir/recovery"
    ( cd "$run_dir/recovery" && sha256sum -- install-tree.tar "$(basename -- "$backup_file")" > recovery.sha256 )
    if ( cd "$run_dir/recovery" && sha256sum -c recovery.sha256 > /dev/null ); then pass 'recovery set copied and checksummed'; else fail 'recovery set' 'checksum check failed'; fi
}

# ---- Step 6: apply the update with the installer -------------------------------------------------------------

function step_6 {
    local rc=0 cmd typescript asked
    if [[ -z "$layers" ]]; then
        [[ "$(last_status 4)" == pass ]] || die 'Run step 4 first'
        printf 'No layer changes: the installer has nothing to apply.\n'
        return 0
    fi
    [[ "$(last_status 5)" == pass ]] || die 'Step 5 has not passed; the backup must exist before the installer runs'
    [[ -t 0 ]] || die 'Step 6 needs a terminal on stdin: the installer asks its questions there'
    select_installer
    typescript="$run_dir/install.typescript"
    printf 'Layers of the inspection: %s\n' "$layers"
    printf 'The installer asks two questions. Answer them yourself. Confirm the apply question only when its layers equal the layers above.\n'
    cmd=$(printf '%q ' bash "$REPO/$installer" "${options[@]}")
    script -qefc "$cmd" "$typescript" || rc=$?
    apply_end_utc=$(utc_now)
    save_state
    tr -d '\r' < "$typescript" > "$run_dir/install.log"
    if (( rc == 0 )); then pass 'installer exit 0'; else fail 'installer' "exit $rc; see $run_dir/install.log and the recovery section of the procedure"; return 0; fi
    asked=$(grep -o 'Apply the changes ([^)]*)' "$run_dir/install.log" | head -1 | sed 's/^Apply the changes (\(.*\))$/\1/' || :)
    if [[ "$asked" == "$layers" ]]; then pass "layers of the apply question equal the inspection: $asked"; else fail 'apply question' "layers asked '$asked', inspected '$layers'"; fi
    if grep -q 'Installation completed. All required installation checks passed.' "$run_dir/install.log"; then
        pass 'installation completed message'
    else
        fail 'completion message' 'Installation completed. All required installation checks passed. not found'
    fi
}

# ---- Step 7: verify the upgraded appliance -------------------------------------------------------------------

function check_startup_state {
    local name="$1" base="$2" status
    status=$(api_get "$base/startupState" | jq -r .status || :)
    if [[ "$status" == STARTUP_COMPLETE ]]; then pass "$name startupState STARTUP_COMPLETE"; else fail "$name startupState" "status '$status'"; fi
}

function step_7 {
    local info identity count since since_epoch pv out missing unit inspect_rc=0 layer state
    resolve_names
    select_installer
    # Check 1: installer result, units, health, startup APIs.
    if [[ -n "$layers" ]]; then
        if [[ "$(last_status 6)" == pass ]]; then pass 'step 6 passed'; else fail 'step 6' 'did not pass'; fi
    fi
    for unit in "$appliance_unit" "$health_timer"; do
        if [[ "$(systemctl is-active "$unit" || :)" == active ]]; then pass "$unit active"; else fail "$unit" 'not active'; fi
    done
    # shellcheck disable=SC2024
    if sudo -u "$service_user" -- "$install_root/archappl.bash" health > "$run_dir/after/health.txt" 2>&1; then
        pass 'health command exit 0'
    else
        fail 'health' "see $run_dir/after/health.txt"
    fi
    check_startup_state mgmt "$mgmt_base"
    check_startup_state engine "$engine_base"
    check_startup_state etl "$etl_base"
    check_startup_state retrieval "$retrieval_base"
    # Check 2: version and identity.
    info=$(api_get "$mgmt_base/getApplianceInfo" || :)
    printf '%s\n' "$info" > "$run_dir/after/getApplianceInfo.json"
    if [[ "$(printf '%s' "$info" | jq -r .version)" == *"${src_commit:0:8}"* ]]; then
        pass "getApplianceInfo version names ${src_commit:0:8}"
    else
        fail 'version' "getApplianceInfo version is '$(printf '%s' "$info" | jq -r .version)'"
    fi
    identity=$(printf '%s' "$info" | jq -r .identity)
    if [[ "$identity" == "$(cat "$run_dir/pre/identity.txt")" ]]; then pass "identity $identity as in the baseline"; else fail 'identity' "now '$identity'"; fi
    if grep -q "$src_commit" "$REPO/site-template/.versions"; then pass '.versions names the source commit'; else fail '.versions' 'the source commit is not listed'; fi
    # Check 3: site values.
    if diff <(sudo cat "$install_root/mgmt/conf/context.xml") "$run_dir/pre/context.xml" > /dev/null; then pass 'context.xml equals the record'; else fail 'context.xml' 'differs from the record'; fi
    missing=$(sudo grep -E '^(export )?ARCHAPPL_' "$install_root/archappl.conf" | grep -vxFf - "$run_dir/pre/archappl-keys.txt" || :)
    if [[ -z "$missing" ]]; then pass 'recorded ARCHAPPL_ lines are still present'; else fail 'archappl.conf' "recorded lines missing: $missing"; fi
    if [[ "$(owners_of_storage)" == "$(cat "$run_dir/pre/storage-owner.txt")" ]]; then pass 'storage and database owners equal the record'; else fail 'storage owners' 'differ from the record'; fi
    out=$(config_d_record)
    if [[ "$out" == "$(cat "$run_dir/pre/config-d.txt")" ]]; then pass 'config.d overrides equal the record'; else fail 'config.d' 'differs from the record'; fi
    # Check 4: PV count and states.
    count=$(api_get "$mgmt_base/getAllPVs" | jq 'length')
    if [[ "$count" == "$(cat "$run_dir/pre/pv-count.txt")" ]]; then pass "PV count $count as in the baseline"; else fail 'PV count' "now $count"; fi
    fetch_pv_states "$run_dir/after/pv-states.txt"
    if cmp -s "$run_dir/pre/pv-states.txt" "$run_dir/after/pv-states.txt"; then pass 'PV states equal the baseline'; else fail 'PV states' "see $run_dir/after/pv-states.txt"; fi
    # Check 5: new samples and the fixed historical interval.
    if [[ -n "$apply_end_utc" ]]; then since=$(date -u -d "$apply_end_utc" +%Y-%m-%dT%H:%M:%S.000Z); else since=$(utc_ms $(( $(date -u +%s) - 60 ))); fi
    # The retrieval also returns the last sample before the start of the range, so only samples stamped at or after since count.
    since_epoch=$(date -u -d "$since" +%s)
    count=0
    for _ in $(seq 1 30); do
        api_get --get --data-urlencode "pv=$changing_pv" --data-urlencode "from=$since" \
            --data-urlencode "to=$(utc_ms "$(date -u +%s)")" "${retrieval_base%/bpl}/data/getData.json" > "$run_dir/after/since-start.json" || :
        count=$(jq --argjson since "$since_epoch" '[.[0].data[]? | select(.secs >= $since)] | length' "$run_dir/after/since-start.json" 2> /dev/null || printf '0')
        if (( count > 0 )); then break; fi
        sleep 3
    done
    if (( count > 0 )); then pass "$changing_pv stored $count samples since $since"; else fail 'new samples' "no sample of $changing_pv since $since"; fi
    for pv in "${pvs[@]}"; do
        fetch_interval "$pv" "$run_dir/after/interval-$(safe_name "$pv").json"
        if cmp -s <(jq -S . "$run_dir/baseline/interval-$(safe_name "$pv").json") <(jq -S . "$run_dir/after/interval-$(safe_name "$pv").json"); then
            pass "fixed interval of $pv equals the baseline"
        else
            fail "interval of $pv" 'differs from the baseline'
        fi
    done
    # Check 6: the installer PV test, when it ran.
    if [[ -f "$run_dir/install.log" ]]; then
        if grep -q 'PV acquisition, storage and retrieval: PASS' "$run_dir/install.log"; then
            pass 'installer PV test PASS'
        elif grep -q 'Optional PV verification FAILED' "$run_dir/install.log"; then
            fail 'installer PV test' 'FAILED; see its retained evidence'
        else
            printf 'INFO  the installer PV test was not run\n'
        fi
    fi
    # Check 7: final inspection.
    bash "$REPO/$installer" --inspect "${options[@]}" > "$run_dir/after/inspect-final.txt" 2>&1 || inspect_rc=$?
    if (( inspect_rc != 0 )); then fail 'final --inspect' "exit $inspect_rc"; return 0; fi
    for layer in "${LAYERS[@]}"; do
        state=$(inspect_state "$layer" "$run_dir/after/inspect-final.txt")
        if [[ "$state" == unchanged ]]; then pass "final inspection: $layer unchanged"; else fail "final inspection: $layer" "state is '$state'"; fi
    done
}

# ---- Dispatcher ----------------------------------------------------------------------------------------------

function list_steps {
    local n
    for n in 1 2 3 4 5 6 7; do printf '%s  %s\n' "$n" "${STEP_TITLES[$n]}"; done
}

# Runs one step, prints its title and checks, and records its result.
function run_step {
    local n="$1" rc=0 status=pass
    [[ "$n" =~ ^[1-7]$ ]] || die "Step must be 1 to 7, not '$n'"
    printf '== Step %s: %s\n' "$n" "${STEP_TITLES[$n]}"
    failures=0
    "step_$n" || rc=$?
    if (( rc != 0 || failures > 0 )); then status=fail; fi
    record_result "$n" "$status" "failed checks: $failures"
    printf '== Step %s: %s (%s failed checks)\n' "$n" "$status" "$failures"
    [[ "$status" == pass ]]
}

function main {
    local cmd n
    REST=()
    parse_options "$@"
    (( ${#REST[@]} )) || { usage >&2; exit 2; }
    cmd="${REST[0]}"
    cd "$REPO"
    case "$cmd" in
        list) list_steps ;;
        step)
            (( ${#REST[@]} == 2 )) || die 'step needs a number from 1 to 7'
            n="${REST[1]}"
            [[ "$n" =~ ^[1-7]$ ]] || die "Step must be 1 to 7, not '$n'"
            if [[ "$n" == 1 ]]; then new_run_dir; else use_run_dir; load_state; fi
            run_step "$n" || exit 1 ;;
        all)
            new_run_dir
            for n in 1 2 3 4 5 6 7; do
                if [[ "$n" != 1 ]]; then load_state; fi
                run_step "$n" || { printf 'Stopped at step %s. Results: %s/results.tsv\n' "$n" "$run_dir"; exit 1; }
            done
            printf 'All steps passed. Results: %s/results.tsv\n' "$run_dir" ;;
        *) die "Unknown command: $cmd" ;;
    esac
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then main "$@"; fi
