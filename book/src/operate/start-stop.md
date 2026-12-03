# Start and stop actions of the appliance

The appliance is one systemd service, `epicsarchiverap-maven.service`, that owns the four Tomcat instances. This page lists the actions that start, stop and restart it, the order of the instances, and what the control script `archappl.bash` reports. The [glossary](../appendix/glossary.md) explains the terms of this page.

## Actions through systemd

Each target runs from the repository checkout that installed the appliance. The targets `sd_start`, `sd_stop` and `sd_restart` run `systemctl` with `sudo`; `sd_status` runs `systemctl status` without it.

| Target | What it does |
| :--- | :--- |
| `make sd_start` | Starts the service and its health timer |
| `make sd_stop` | Stops the service; the unit waits up to `SYSTEMD_TIMEOUT_STOP_SECONDS` (300 seconds by default) for the ordered stop of the four instances, which includes the consolidation of data that the extract, transform, load (ETL) component performs on shutdown. The health timer keeps running, and its scheduled check skips the stopped appliance with `SKIP appliance-inactive` |
| `make sd_restart` | Restarts the service and starts the health timer again |
| `make sd_status` | Shows the state of the service |

`make sd_start` returns when systemd accepts the start. The four instances need time before the health check reports `PRESENT`, and it can report `STARTING` meanwhile; [Check the health of the appliance](health.md) describes the check. While the service is stopped, no PV is archived.

## Output of the status target

The target pipes `systemctl status -l` through `cat -b`, which numbers every non-blank line. The following lines are an excerpt of the `systemctl status` output on a running appliance, shown without those numbers. The `Invocation` and `Docs` lines, the resource lines `Tasks`, `Memory` and `CPU`, and the Java command lines of the four instances are left out:

```text
● epicsarchiverap-maven.service - EPICS Archiver Appliance for als
     Loaded: loaded (/opt/epicsarchiverap-maven/archappl.bash; enabled; preset: enabled)
     Active: active (running) since Wed 2026-12-02 08:41:01 PST; 3min 13s ago
   Main PID: 6365 (bash)
     CGroup: /system.slice/epicsarchiverap-maven.service
             ├─6365 /bin/bash /opt/epicsarchiverap-maven/archappl.bash service
             ├─6389 /bin/cat
             ├─6390 /usr/lib/jvm/java-21-openjdk-amd64/bin/java ...
```

The service runs `archappl.bash service` as its main process. Each of the four instances is one `java` process in the same control group, started with its own `/bin/cat` helper process.

## The order of the instances

The unit runs `archappl.bash service` as its main process. The script starts the instances in the first order below and stops them in the second.

| Action | Order |
| :--- | :--- |
| Start | `mgmt`, `engine`, `etl`, `retrieval` |
| Stop | `engine`, `retrieval`, `etl`, `mgmt` |

Each instance writes to the journal through its own `systemd-cat` with the identifier `archappl-<component>`, as [Journal identifiers of the components](logs.md) lists.

When an instance or its `systemd-cat` helper ends, the service stops the other instances in the stop order and ends with a failure status. The journal shows the first sign as `archappl-<component>: process <pid> is gone`. The unit has `Restart=no`, so the appliance stays down until you run `make sd_restart`.

## Settings of the service unit

`make sd_install` renders the unit from `site-template/systemd/epicsarchiverap-maven.service.in`.

| Setting | Value | Effect |
| :--- | :--- | :--- |
| `After`, `Requires` | `mariadb.service` with the MariaDB backend, and each unit of `SYSTEMD_SERVICES` | The appliance starts after these units, and systemd stops it when one of them is stopped. With SQLite the unit names no database service |
| `Type` | `simple` | The launcher `archappl.bash service` is the main process. systemd 239 has no `Type=exec` |
| `KillMode` | `mixed` | A stop sends `SIGTERM` to the launcher alone, which stops the instances in the stop order. Processes that remain after `TimeoutStopSec` receive `SIGKILL` |
| `TimeoutStopSec` | `SYSTEMD_TIMEOUT_STOP_SECONDS` | 300 seconds by default. A stop that reaches the limit ends the consolidation of ETL early |
| `Restart` | `no` | systemd does not start a failed appliance again |
| `Alias` | `archappl.service` | An enabled unit also answers to this name |

The unit has no `ExecStop` line: the launcher handles the stop signal itself.

## Actions on the health monitor

The health monitor is the pair `epicsarchiverap-maven-health.timer` and `epicsarchiverap-maven-health.service`. An enabled timer starts at boot and with the appliance service. The targets below act on the monitor alone; none of them stops or disables the appliance service.

| Target | What it does |
| :--- | :--- |
| `make sd_health_stop` | Stops the timer and a running check. A unit that is not installed is skipped |
| `make sd_health_disable` | Runs `sd_health_stop`, then removes the enable links of the timer |
| `make sd_health_clean` | Runs `sd_health_disable`, then removes the two unit files and reloads systemd |

A stop that fails ends the target before anything is removed. `make sd_install`, `make sd_enable` and `make sd_start`, in this order, install, enable and start the monitor again.

## Actions of the control script without systemd

The actions `startup`, `shutdown` and `restart` of `archappl.bash` start and stop the instances without systemd. The targets `make start` and `make stop` call `startup` and `shutdown` of the installed script. Do not use these actions while the systemd unit manages the appliance.

## Exit statuses and messages

| Situation | Exit status | Message on standard error |
| :--- | :--- | :--- |
| An instance script of `startup` fails | non-zero; the other instances run as well | `startup ERROR <component> status=<n>` |
| An instance script of `shutdown` fails | non-zero; the other instances run as well, and the `temp/<component>.pid` file of the failed one stays | `shutdown ERROR <component> status=<n>` |
| The shutdown part of `restart` fails | non-zero; no instance is started | `restart ERROR shutdown failed; no instance was started` |
| The common loader or a selected configuration file is unavailable or invalid (`startup`, `shutdown`, `restart`, `service`) | non-zero; no instance is touched | A diagnostic names the path, followed by `ERROR: configuration preflight failed; no instance was touched` |

The orders and the timeout come from `scripts/archappl.bash`, `configure/RULES_SYSTEMD` and `configure/CONFIG_SYSTEMD`. The checks of `tests/phase1-logic.bash` assert the statuses and messages: they run the shipped script from a copy beside instance scripts that record their calls and exit with a chosen status.
