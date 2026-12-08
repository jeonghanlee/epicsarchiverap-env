# Upgrade test result: environment 2.0.1 to 2.0.2 on Rocky Linux 8.10

Test date: 2026-12-08. The plan is `docs/reports/upgrade-2.0.2-test-plan-20261208.md`; the procedure is `book/src/install/upgrade-maintenance.md`. Times are UTC.

## Result

The upgrade from the environment tag `2.0.1` (source tag `2026-10`, commit `e0a8e66e`) to the environment tag `2.0.2` (source tag `2026-11`, commit `0f6d1cca`) passed every check of the pass condition. The two follow-up checks passed. The upgrade needed one deviation from the procedure: the package `lsof` was installed on the guest, because the backup step refused to run without it. The other deviations, listed under Deviations from the plan, concern the test tools and not the procedure.

The guest was one Rocky Linux 8.10 guest with 2 vCPU, 4 GiB of memory and 30 GiB of disk, with the SQLite backend. EPICS Base was the tag `1.5.0` of `EPICS-env-distribution`, directory `rocky-8.10/7.0.10`.

## Timeline

| Step | Start | End | Result |
| :--- | :--- | :--- | :--- |
| Install of the tag `2.0.1` | 08:17:30 | 08:23:24 | exit 0 |
| Baseline (soft IOC, registration, samples) | 08:24:05 | 08:26:30 | 2 PVs `Being archived` |
| Stop of the appliance for the backup | 08:27:08 | 08:27:25 | no JVM left |
| Install of the tag `2.0.2` | 08:27:37 | 08:28:56 | exit 0 |
| Verification | 08:29:19 | 08:29:27 | all checks passed |
| Installer PV test | 09:10:32 | 09:12:50 | `PASS`, exit 0 |
| Restore of the backup | 09:13:28 | 09:14:13 | passed |

The appliance stopped at 08:27:08, and the installer started it again before the installer ended at 08:28:56. The time of the restart is not recorded, so the interval without storage is at most 1 minute 48 seconds. Samples that the IOC emitted in that interval are not stored.

## Checks

| Check | Observed |
| :--- | :--- |
| Installer of the tag `2.0.1` | exit 0, `Installation completed. All required installation checks passed.`, `version.txt` and `site-template/.versions` name `e0a8e66e` |
| `--inspect` before the upgrade | `installation present`; `program` and `configuration` changed; `systemd`, `schema` and `storage` unchanged; `build needed` |
| `dbBackup` | wrote `archappl.sqlite_20261208T082725Z.sqlite3`; `PRAGMA integrity_check` printed `ok`; the file holds 2 PV rows |
| Installer of the tag `2.0.2` | exit 0, `Installation completed. All required installation checks passed.` |
| Units and health | appliance unit and health timer `active`; the health command exited 0 |
| Startup APIs | `mgmt`, `engine`, `etl` and `retrieval` returned `STARTUP_COMPLETE` |
| `getApplianceInfo` | `version` `Archiver Appliance Version 0f6d1cca`, `identity` `appliance0` as in the baseline; `site-template/.versions` lists `0f6d1cca…` |
| Site values | `mgmt/conf/context.xml` and the `ARCHAPPL_` keys of `archappl.conf` equal the record taken before the upgrade; the stores and the database file belong to `tomcat:tomcat`; `config.d` is empty |
| PV count and states | 2 PVs, both `Being archived`, as in the baseline |
| Samples | the changing PV stored 24 samples after the restart of the appliance; the fixed interval of the baseline returned 31 samples of the changing PV and 1 of the fixed PV, equal to the baseline |
| Final `--inspect` | every installable layer `unchanged`; `build not-needed` |
| Installer PV test (follow-up 1) | `PV acquisition, storage and retrieval: PASS`; exit 0; the test PV stays registered and paused |
| Restore (follow-up 2) | see below |

## Restore

`dbRestore` of the backup of 08:27:25 refused while the database existed, with `Restore requires an absent database and absent side files` (exit 2). After `dbBackup` of the current database and `make DB_BACKEND=sqlite db.drop`, `dbRestore` exited 0. The restored file passed `PRAGMA integrity_check` with 2 PV rows. The four startup APIs returned `STARTUP_COMPLETE` 45 seconds after the stop of the appliance, the health command exited 0, and the registrations were the 2 PVs of the baseline; the registration of the test PV of the installer PV test was gone. The baseline interval returned the same samples, and the changing PV stored 70 samples after the start. The restored database file has the mode 600; the installed file had the mode 644. Its owner is `tomcat:tomcat`.

## Findings

1. **`lsof` is missing on a host installed by the tag `2.0.1`.** The package list of the tag `2.0.1` for Rocky Linux 8 lacks `lsof`, and the tag `2.0.2` adds it. `dbBackup` stopped with `Required executable missing: lsof` after the appliance had stopped, and the installer of the tag `2.0.2` requires `lsof` too (`scripts/install-local-common.bash`, `check_host`). The upgrade runs with `--skip-packages`, so nothing installs it. The procedure now has a host tool check in step 3.
2. **The plan named the wrong place of `.versions`.** The file is `site-template/.versions` in the checkout, not in the installed tree. The plan is corrected.
3. **Both installers need a terminal.** The installer of the tag `2.0.1` stops with `Non-interactive stdin; use --yes` without one. The test answered the questions over `ssh -tt` with `expect`, and did not use `--yes`.
4. **A checkout of a tag does not meet the procedure.** The tag gives a detached HEAD, and the procedure requires the branch `maven`. The test used `git checkout -B maven 2.0.1`.

## Deviations from the plan

The first item is the deviation from the procedure; the others concern the test tools.

- `lsof` was installed with `dnf` before the second run of the backup step.
- Two runs of the `expect` driver stopped on errors of the driver. The first stopped before the installer of the tag `2.0.1` printed output. The second stopped after the installer printed its first question and received the answer `N`, and before any installation step. The guest held no installation directory and no installer process afterwards, and the third run is the one in the timeline.
- One comparison of check 3 (the context file) failed through an error of the verification script and was run again with the same inputs. Its result is in the table.
- The installer log is the `expect` log, not a `tee` log.

## Not covered

The restore of the installed application tree and of the stores was not run. The two PVs of the test do not represent the number or the kinds of PVs of a deployed appliance. A deployed host that was installed by the tag `2.0.1` has not been checked for `lsof`.

## Evidence

The installer logs, the files of the baseline, the verification and the restore, the backup file with its checksum `e6c750d04783fb9daca07684b2e2e15f01cb6ac0ba830e47eb006522db0f286a`, and the scripts of the test are in the ignored directory `work/upg` of the checkout that ran the test. The guest archive has the SHA-256 `3196c06018a3157a7ecc8ef34a650e6277c6f704295b3085c6cff88e34ce03f3`.
