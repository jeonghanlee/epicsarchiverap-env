# Upgrade test plan: environment 2.0.1 to 2.0.2 on Rocky Linux 8.10

Status: executed once on 2026-12-08; this text carries the corrections that run found. Plan date: 2026-12-08.

## Scope

The test upgrades one installed appliance from the environment tag `2.0.1` to the environment tag `2.0.2` with the procedure `book/src/install/upgrade-maintenance.md`, and checks the result with the verification section of that page. The appliance uses the SQLite backend on Rocky Linux 8.10.

The test starts from the state of a deployed appliance: the environment checkout is the tag `2.0.1`, the installed source is the commit of the source tag `2026-10`, and the setting `SRC_TAG` resolves to that commit, not to the tag name, because the file `../RELEASE.local` of the site sets it.

**Out of scope:** the restore of the installed application tree and of the stores, the MariaDB installers, other operating systems, the site settings and the PV registrations of the deployed appliance, a change of Java or Tomcat, and any change of a production host.

## Subject

| Item | Value |
| :--- | :--- |
| Start environment | the tag `2.0.1`, commit `e906960f25efdae80f8bd6272519cde23606f393` |
| Start source | the tag `2026-10`, commit `e0a8e66ed09e840ab8ed67dae81b25474605db08` |
| Target environment | the tag `2.0.2`, commit `a477b3f89a1a3a154257bbdb5da3ffebdb9027d0` |
| Target source | the tag `2026-11`, commit `0f6d1ccaf756d2364142134bc539d0109a3cbfa1` |
| Fast-forward | `e906960` is an ancestor of `a477b3f`, so `git merge --ff-only` reaches the target |
| Guest | one fresh Rocky Linux 8.10 guest, 2 vCPU, 4 GiB of memory, 30 GiB of disk |
| EPICS Base | the tag `1.5.0` of `EPICS-env-distribution`, directory `rocky-8.10/7.0.10`, taken with a sparse clone as `book/src/install/prepare-epics-base.md` describes; no compilation |

## Size

One guest, one installation of the start version, one upgrade. The installations and the upgrade took about 15 minutes in the run, and the two follow-up checks about 20 minutes more; reserve 2 hours of guest time.

## Steps

1. **Prepare the guest.** Work as an ordinary account that owns the checkout and uses `sudo` without a password. Take EPICS Base as the Subject table states. Check that no appliance is installed: the directory `AA_INSTALL_LOCATION` (`/opt/epicsarchiverap-maven`) and the appliance unit do not exist.
2. **Install the start version.**
   1. Clone the environment repository from its origin and run `git checkout -B maven 2.0.1`, so that the checkout is clean and on the branch `maven` as the procedure requires. Require that `git rev-parse HEAD` prints the start commit.
   2. Write `SRC_TAG:=e0a8e66ed09e840ab8ed67dae81b25474605db08` to `RELEASE.local` in the parent directory of the checkout, and require that `make -s print-SRC_TAG` prints that commit.
   3. Run `bash scripts/install-local-sqlite.bash` of the tag `2.0.1` with no option. The installer reads its answers from a terminal and stops with `Non-interactive stdin; use --yes` without one (see Terminal input). It asks two questions: the optional PV test `Run the PV acquisition/storage/retrieval test after installation? [y/N]`, answered `N`, and the confirmation `Install packages, build, prepare the database, replace the appliance and start it? [y/N]`, answered `y`.
   4. Require exit 0 and `Installation completed. All required installation checks passed.` Require that `mgmt/webapps/mgmt/ui/comm/version.txt` under `AA_INSTALL_LOCATION` names `e0a8e66e`, that `site-template/.versions` of the checkout lists `e0a8e66ed09e840ab8ed67dae81b25474605db08` as `SRC SITE VERSION`, and that `getApplianceInfo` reports a `version` with `e0a8e66e`.
3. **Record the baseline.**
   1. Write a database file with two records: a `calc` record `UPG:counter` with `SCAN` of one second, `INPA` pointing to itself (`NPP NMS`) and `CALC` of `A+1`, and an `ao` record `UPG:fixed` with the value 42.
   2. Start `softIoc -S -d <file>` of the EPICS Base with `EPICS_CA_ADDR_LIST=127.0.0.1` and `EPICS_CA_AUTO_ADDR_LIST=NO` (and the matching `EPICS_CAS_*` loopback settings), as `scripts/verify-local-pv.bash` does, and read both PVs with `caget`.
   3. Register both PVs with a JSON POST to the management API `archivePV`, `samplingmethod` `MONITOR` and `samplingperiod` `1.0`. Poll `getPVStatus` until both PVs report `Being archived`, then wait 45 seconds.
   4. Record `getAllPVs` (the count), `getPVStatus` (the states), and `getData.json` of both PVs for one fixed interval of 30 seconds that ended at least 10 seconds before the recording. Keep the start and the end of that interval in a file, and record a recent interval too.
4. **Upgrade by the procedure.** Follow `upgrade-maintenance.md` in its order:
   1. record the installed version, the installed `.versions`, the site inputs, the unit files and their enablement, and `mgmt/conf/context.xml`;
   2. run `git fetch origin`, then advance the environment checkout to `a477b3f` with `merge --ff-only`, and require that `git rev-parse HEAD` prints that commit;
   3. change `SRC_TAG` in `RELEASE.local` to `0f6d1ccaf756d2364142134bc539d0109a3cbfa1`, and confirm it with `make -s print-SRC_TAG`;
   4. select the installer `scripts/install-local-sqlite.bash` with the options `--skip-packages --tomcat existing`, run the host tool check of step 3 of the procedure and install each tool it reports as missing (see Host packages), then run `--plan` and `--inspect` with those options while the appliance runs. Expect `installation present`, the layers `program` and `configuration` changed, `build needed`, and the layers `systemd`, `schema` and `storage` unchanged;
   5. stop the health timer, the health service and the appliance, require that no JVM of the appliance runs, run `make DB_BACKEND=sqlite db.conf` and `sudo env DB_BACKEND=sqlite ./scripts/mariadb_setup.bash dbBackup`, and copy the installed tree (`tar --acls --xattrs --numeric-owner`), the unit files, the inputs of step 4.1 and the three stores. `dbBackup` writes `archappl.sqlite_<UTC time>.sqlite3` in the folder `/arch/config/archappl.sqlite.backups`; require that `sqlite3` reads it read-only and that `PRAGMA integrity_check;` prints `ok`;
   6. run the installer of the tag `2.0.2` with the same options as the inspection. It asks the optional PV test question `Run the PV acquisition/storage/retrieval test? [y/N]`, answered `N`, and the confirmation `Apply the changes (<changed layers>), build first and start the appliance? [y/N]`, answered `y`, after the changed layers equal those of step 4.4.
5. **Verify.** Run the seven checks of the verification section of `upgrade-maintenance.md`. Compare the context file and the `ARCHAPPL_` keys of `archappl.conf` with the record of step 4.1, and compare the interval of step 3.4 and the PV states with the baseline.

## Host packages

The package list of the tag `2.0.1` for Rocky Linux 8 does not contain `lsof`; the list of the tag `2.0.2` does, and it is the only difference. `dbBackup` refuses to run without `lsof` (`Required executable missing: lsof`), and the installer of the tag `2.0.2` requires `sqlite3`, `lsof` and `runuser` for SQLite. The upgrade uses `--skip-packages`, so a host installed by the tag `2.0.1` lacks `lsof` unless something else installed it. Run the host tool check of step 3 of the procedure in step 4.4, before the appliance stops, and install each tool it reports as missing.

## Checks and pass condition

The test passes when all of these hold:

- the installer exits with 0 and prints `Installation completed. All required installation checks passed.`;
- the appliance unit and the health timer are `active`, and the health command exits 0;
- the four startup APIs return `STARTUP_COMPLETE`;
- `getApplianceInfo` reports the version `0f6d1cca` and the appliance identity of the baseline, and `site-template/.versions` lists the target source commit;
- the site values, the database connection, the storage paths and ownership, and the `config.d` overrides equal the record of step 4.1;
- the PV count and states equal the baseline;
- the changing PV stores new samples after the startup, and the interval of the baseline returns the same samples;
- the final `--inspect` reports no unexplained difference of an installable layer;
- `dbBackup` produced a readable backup file before the installer ran.

## Follow-up checks

Both run on the upgraded appliance after the checks above, and each has its own result.

1. **Optional PV test of the installer (check 6 of the verification section).** Export `EPICS_BASE` (the `base` directory of the Subject table) and `EPICS_HOST_ARCH=linux-x86_64`, and run the installer of the tag `2.0.2` again with the options of step 4.4. All layers are unchanged, so it applies nothing. Answer `y` to `Run the PV acquisition/storage/retrieval test? [y/N]` and `1` to the cleanup menu `Select [1/2]:` (stop the IOC, leave the test PV paused). The check passes when the output has `PV acquisition, storage and retrieval: PASS` and the installer exits with 0. The test PV stays registered and paused, so the PV count differs from the baseline afterwards.
2. **Restore of the backup of step 4.5.** Stop the health timer, the health service and the appliance, and require that no JVM runs. Take `<stamp>` from the name of the backup of step 4.5 (`archappl.sqlite_<stamp>.sqlite3`). Run `dbBackup` to keep the current database, and run `sudo env DB_BACKEND=sqlite ./scripts/mariadb_setup.bash dbRestore <stamp>` while the database exists; require that it refuses with `Restore requires an absent database and absent side files`. Run `make DB_BACKEND=sqlite db.drop`, and run the same `dbRestore` command again. Start the appliance and the health timer. The check passes when `integrity_check` prints `ok` on the restored file, the four startup APIs return `STARTUP_COMPLETE`, the health command exits 0, the registrations equal the baseline (the test PV of follow-up check 1 is absent), the interval of step 3.4 returns the same samples, and the changing PV stores new samples after the start. Record the owner, the mode and the time between the stop and the readiness of the four APIs.

Neither check restores the installed application tree or the stores.

A check that is not run, or whose result is not observed, is reported as not run; it is not counted as passed.

## Inputs that are not the deployed ones

The two PVs, the site settings of the guest and the credentials are test inputs, not those of a deployed appliance. The PV pair covers a changing and a fixed PV, and it does not cover the number or the kinds of PVs of a deployed appliance.

## Terminal input

Both installers need a terminal on standard input, and the procedure forbids `--yes`. The test runs each installer over `ssh -tt` under `expect`, and `expect` sends the answers named in the steps when it sees the question. The installer output is the `expect` log, not a `tee` log. The result names this method and every answer.

## Evidence

Per run: the installer logs of both installations, the files of the baseline and of the verification, the backup file and its checksum, the exit status of each step, and the times at which the appliance was stopped and started again. The result states which checks passed, failed or were not run, and lists every deviation from these steps, such as an installed package.
