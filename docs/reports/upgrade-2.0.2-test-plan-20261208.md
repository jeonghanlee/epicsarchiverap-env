# Upgrade test plan: environment 2.0.1 to 2.0.2 on Rocky Linux 8.10

Status: plan, not run. Plan date: 2026-12-08.

## Scope

The test upgrades one installed appliance from the environment tag `2.0.1` to the environment tag `2.0.2` with the procedure `book/src/install/upgrade-maintenance.md`, and checks the result with the verification section of that page. The appliance uses the SQLite backend on Rocky Linux 8.10.

The test starts from the state of a deployed appliance: the environment checkout is the tag `2.0.1`, the installed source is the commit of the source tag `2026-10`, and the setting `SRC_TAG` resolves to that commit, not to the tag name, because the file `../RELEASE.local` of the site sets it.

**Out of scope:** a restore of the backup, the MariaDB installers, other operating systems, the site settings and the PV registrations of the deployed appliance, a change of Java or Tomcat, and any change of a production host.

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

One guest, one installation of the start version, one upgrade. Expected duration is about two hours.

## Steps

1. **Prepare the guest.** Take EPICS Base as the Subject table states, and let the installer of the tag `2.0.1` install the host packages. Check that no appliance is installed: the directory `AA_INSTALL_LOCATION` and the appliance unit do not exist. Work as an ordinary account that owns the checkout and uses `sudo`.
2. **Install the start version.** Clone the environment repository from its origin, and run `git checkout -B maven 2.0.1`, so that the checkout is clean and on the branch `maven` as the procedure requires. Write `SRC_TAG:=e0a8e66ed09e840ab8ed67dae81b25474605db08` to `../RELEASE.local`, and run `scripts/install-local-sqlite.bash` of the tag `2.0.1`. Require exit 0, and require `version.txt` under `AA_INSTALL_LOCATION` and the installed `.versions` to name `e0a8e66`.
3. **Record the baseline.** Start a soft IOC from a database file of the test with two records, a `calc` record that scans every second and an `ao` record that is not written. Run `softIoc -S -d <file>` of the EPICS Base with the loopback settings `EPICS_CA_ADDR_LIST=127.0.0.1` and `EPICS_CA_AUTO_ADDR_LIST=NO`, as `scripts/verify-local-pv.bash` does. Register both PVs with the management API `archivePV`, and wait until the changing PV has stored samples. Record the PV count and states, the recent samples, and the retrieval of one fixed historical interval.
4. **Upgrade by the procedure.** Follow `upgrade-maintenance.md` in its order:
   1. record the installed version, the installed `.versions` and the site inputs;
   2. run `git fetch origin`, then advance the environment checkout to `a477b3f` with `merge --ff-only`;
   3. change `SRC_TAG` in `../RELEASE.local` to `0f6d1ccaf756d2364142134bc539d0109a3cbfa1`, and confirm it with `make -s print-SRC_TAG`;
   4. run `--plan` and `--inspect` while the appliance runs, and read the changed layers;
   5. stop the health timer, the health service and the appliance, run `dbBackup`, and copy the installed tree and the three stores;
   6. run the installer with the same options as the inspection.
5. **Verify.** Run the seven checks of the verification section of `upgrade-maintenance.md`.

## Checks and pass condition

The test passes when all of these hold:

- the installer exits with 0 and prints `Installation completed. All required installation checks passed.`;
- the appliance unit and the health timer are `active`, and the health command exits 0;
- the four startup APIs return `STARTUP_COMPLETE`;
- `getApplianceInfo` reports the version `0f6d1cc` and the appliance identity of the baseline;
- the site values, the database connection, the storage paths and ownership, and the `config.d` overrides equal the record of step 4.1;
- the PV count and states equal the baseline;
- the changing PV stores new samples after the startup, and the historical interval of the baseline returns the same samples;
- the final `--inspect` reports no unexplained difference of an installable layer;
- `dbBackup` produced a readable backup file before the installer ran.

The optional PV test of the installer (check 6 of the verification section) is answered `N`, because the two PVs of the baseline cover acquisition and retrieval; the result reports it as not run.

A check that is not run, or whose result is not observed, is reported as not run; it is not counted as passed.

## Inputs that are not the deployed ones

The two PVs, the site settings of the guest and the credentials are test inputs, not those of a deployed appliance. The PV pair covers a changing and a fixed PV, and it does not cover the number or the kinds of PVs of a deployed appliance.

## Deviations to record

The installer asks for confirmation, and the procedure forbids `--yes`. The test answers the questions through the terminal input of the installer, or states the deviation in the result, after the input method of the installer is read. The record names the method and every answer.

## Evidence

Per run: the installer logs of both installations, the files of the baseline and of the verification, the backup file and its checksum, and the exit status of each step. The result states which checks passed, failed or were not run.
