# Work Register

Release line: 2.0.3
Milestone index: 2.0.3
Canonical path: `docs/milestone-2.0.3.md`
Canonical branch or ref: maven
Git upstream: origin/maven
Remote tracker: none; no GitHub milestone 2.0.3 and no open issue (observed 2026-12-08T17:37Z via `gh api repos/jeonghanlee/epicsarchiverap-env/milestones?state=all&per_page=100` and `gh issue list --state open`)

Next session entry point: in `docs/milestone-2.0.3.md`, every assigned row (M1 to M12 and G1) is Complete. M2 closed on 2026-12-14 under D10 without the measured run (`pp` stays off LTS). The finished notice of the test guest of M2 was sent on 2026-12-14, stating that its disk and state are not needed, and the provider shut the guest off on 2026-12-15T01:23Z; its removal is the provider's decision. The Backlog holds M13, Conditional until `SRC_TAG` moves to a source release that contains `f45797ed`. This register is the reset of the register of the closed release 2.0.2 (the commit under History). Its surviving rows are M2 (LTS `pp`, from M5 of the closed register, moved to the Milestone section on 2026-12-11) and M3 (from M10 of the closed register, moved to the Milestone section on 2026-12-08); the rows of the release 2.0.2 and its completed Backlog row stay in that commit.

## Milestone

Assigned work: 12 M rows and 1 G row, all Complete. No row is In progress, Blocked or Ready. The Backlog holds M13 (Conditional), outside this tally.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Operations | M1 | Script the upgrade procedure with a check after each step | Milestone | Complete | No | D1, D2, D3, D6 | `scripts/upgrade-local.bash` runs the steps of `book/src/install/upgrade-maintenance.md` one by one or all together, checks the result of each step, and a run on a Rocky 8 guest from the tag `2.0.1` to the tag `2.0.2` passes; [detail](#m1---script-the-upgrade-procedure-with-a-check-after-each-step) |
| Runtime | M3 | Move the Tomcat of the environment from 9.0.122 to 9.0.124 | Milestone | Complete | No | | `configure/CONFIG_TOMCAT` sets `TOMCAT_MINOR_VER:=0.124` and every page that names the version of that file agrees; [detail](#m3---move-the-tomcat-of-the-environment-from-90122-to-90124) |
| Operations | M4 | Check the upgrade script and the Tomcat download with answers typed by the operator | Milestone | Complete | No | M1, M3, D6 | a run of `all` from an installed tag `2.0.1` to the current environment commit, started from a checkout that lacks the script, passes every check with both installer questions typed by the operator, and a first installation of that commit downloads Tomcat 9.0.124 and passes the SHA-512 comparison of the installer; [detail](#m4---check-the-upgrade-script-and-the-tomcat-download-with-answers-typed-by-the-operator) |
| Operations | M5 | Make the new-sample check of the upgrade script count only samples after the apply | Milestone | Complete | No | M1, M4 | step 7 of `scripts/upgrade-local.bash` passes its new-sample check only when the changing PV has a sample stamped at or after the `since` time, and a run with the soft IOC stopped for more than 60 seconds fails that check; [detail](#m5---make-the-new-sample-check-of-the-upgrade-script-count-only-samples-after-the-apply) |
| Operations | M6 | Run the upgrade script with the MariaDB backends | Milestone | Complete | No | M1, M5, M7 | `all` of `scripts/upgrade-local.bash` passes every check from an installed tag `2.0.1` to the head of `origin/maven` with `--backend mariadb-uds` and with `--backend mariadb-tcp` on a Rocky 8 guest; [detail](#m6---run-the-upgrade-script-with-the-mariadb-backends) |
| Operations | M7 | Make step 5 of the upgrade script find the MariaDB dump | Milestone | Complete | No | M1 | step 5 of `scripts/upgrade-local.bash` with a MariaDB backend writes the dump into the run directory, finds it and passes its `gzip -t` check; [detail](#m7---make-step-5-of-the-upgrade-script-find-the-mariadb-dump) |
| Operations | M8 | Make step 5 of the upgrade script accept a health unit that the stop left failed | Milestone | Complete | No | M1, M7 | step 5 of `scripts/upgrade-local.bash` passes its unit check for a health unit in the state `failed` after the stop, still fails it for a health unit that is not stopped, and the two book pages say so; [detail](#m8---make-step-5-of-the-upgrade-script-accept-a-health-unit-that-the-stop-left-failed) |
| Operations | M9 | Name a deleted Java executable in the health check | Milestone | Complete | No | | `archappl.bash health` reports a process whose executable file was deleted as `deleted-process-executable`, still reports a process it may not read as `unreadable-process-executable`, and the health pages name the result and the restart; [detail](#m9---name-a-deleted-java-executable-in-the-health-check) |
| Operations | M10 | State four host conditions in the upgrade procedure | Milestone | Complete | No | | `book/src/install/upgrade-maintenance.md` states the sudo right to the service account, the way to upgrade a checkout that root owns, the space of the build, and the health failure of an appliance that runs a deleted Java executable; [detail](#m10---state-four-host-conditions-in-the-upgrade-procedure) |
| Operations | M11 | Show two unit and dump checks of step 5 failing | Milestone | Complete | No | M7, M8 | on a Rocky 8 guest, step 5 of `scripts/upgrade-local.bash` prints `FAIL` for a MariaDB dump that `gzip -t` rejects and for an appliance unit that the stop leaves in the state `failed`; [detail](#m11---show-two-unit-and-dump-checks-of-step-5-failing) |
| Operations | M12 | Show step 5 with a large dump and with the timer firing at the stop | Milestone | Complete | No | M7, M8, M11 | on a Rocky 8 guest, step 5 of `scripts/upgrade-local.bash` passes with a MariaDB dump of 600,000 added rows, and passes when the health timer started the check that the stop ends; [detail](#m12---show-step-5-with-a-large-dump-and-with-the-timer-firing-at-the-stop) |
| Storage | G1 | The maven project chooses the design of the fix of the `pp` cache retrieval defects and lands the fix | External gate | Complete | No | | the maven session names the design its owner chose and, for that design, the fixed commit on its master with the test of the defects passing; [detail](#g1---the-maven-project-chooses-the-design-of-the-fix-of-the-pp-cache-retrieval-defects-and-lands-the-fix) |
| Storage | M2 | LTS retrieval pre-processing (`pp`) | Milestone | Complete | No | D4, D5, D7, D8, D9, D10, G1 | D7 resumes this work on 2026-12-11; Ready means the plan is accepted and the guest is requested, and no measurement has run. After T1 to T3 have run on the archive that the plan builds, a dated decision records the measured values and, for each policy, either names the operator and interval to add, when the owner accepts the measured values in place of the evidence that D4 names, or states that `pp` stays out until an operating installation supplies that evidence; [detail](#m2---lts-retrieval-pre-processing-pp) |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | The next release line of this repository is 2.0.3. Its register is `docs/milestone-2.0.3.md`; the register of 2.0.2 is closed, and its last state is the commit named under History. | 2026-12-08 |
| D2 | The script never uses `--yes` and never sends the answer of the apply question of the installer. The operator types that answer after the script shows the layers of the inspection beside the layers of the question. | 2026-12-08 |
| D3 | The upgrade script is a Bash script in `scripts/`, and the book documents the detailed procedure and the script together. | 2026-12-08 |
| D4 | Leave LTS pre-processing undecided until an operating installation supplies measured disk growth and real retrieval patterns. Production storage architecture is outside the test-environment scope. | 2026-09-21 |
| D5 | Defer the LTS pre-processing work and keep it in the Backlog because the expected use of LTS `pp` is unknown. Retain the reviewed measurement-plan draft and its required inputs. Further work requires a new dated resumption decision. No runtime measurement or policy change is authorized. | 2026-11-09 |
| D6 | The operator types the answers of both installer questions, the PV test question and the apply question. The script sends no answer, does not use `--yes`, and needs no `expect`; it runs the installer in a terminal that records its output, and checks that record after the run. | 2026-12-08 |
| D7 | Resume the LTS pre-processing work for the Default and VerySlow policies and move it from the Backlog to the Milestone section. The deferral of D5 is lifted. D4 still holds: no policy change is made before measured disk growth and real retrieval patterns exist. The inputs of the plan are decided on the same day. No runtime measurement or policy change is authorized. | 2026-12-11 |
| D8 | Accept the absolute floor F, the tolerance G and the size of the test as the test contract of the LTS pre-processing work states them: one rehearsal, one measured run, no rerun, and 15 checks. No runtime measurement or policy change is authorized, and the plan still needs its own acceptance. | 2026-12-11 |
| D9 | For the fix of the `pp` cache retrieval defects, this repository agrees with the design that computes consolidated operators (the mean family, `optimized` and the others that build bins) from raw data without reading their cache files, uses the cache file of a non-consolidated operator per partition with raw data where it is missing, and stops ETL from writing cache files of consolidated operators or logs that they are ignored. The choice is the maven project's. If the fork is fixed with that design, LTS pre-processing gives no retrieval benefit to measure, and the LTS pre-processing work closes without the measured run, with `pp` kept off the LTS of the Default and VerySlow policies. If the maven project chooses to read consolidated cache files, the measured run of the plan goes on the fixed build. The maven project designs, tests and lands the fix; this repository does not edit the fork. | 2026-12-14 |
| D10 | The maven project replaced the design that D9 agrees with: retrieval computes every operator from the raw files and reads no cache file, ETL writes no cache file, and the Default policy of the fork has no `pp` entry. This repository agrees. The consequence of D9 holds for this design: the LTS pre-processing work closes without the measured run, with `pp` kept off the LTS of the Default and VerySlow policies, after this repository has built the fixed commit. | 2026-12-14 |

### Assignment History

| Work Identity | From Canonical | To Canonical | Target Commit | Authority Moved At |
| --- | --- | --- | --- | --- |
| 2.0.3 / M3 | `docs/milestone-2.0.3.md`, section Backlog | `docs/milestone-2.0.3.md`, section Milestone | this synchronization commit | this synchronization commit |
| 2.0.3 / M2 | `docs/milestone-2.0.3.md`, section Backlog | `docs/milestone-2.0.3.md`, section Milestone | this synchronization commit | this synchronization commit |

### Milestone Details

#### M1 - Script the upgrade procedure with a check after each step

Origin: 2.0.3 / M1
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The procedure `book/src/install/upgrade-maintenance.md` has six steps and seven verification checks, and an operator runs them by hand. The upgrade test of 2026-12-08 (`docs/reports/upgrade-2.0.2-result-20261208.md`) ran them from scratch files that stay in an ignored directory. This work makes one Bash script of them. The script runs one step, or all steps in order, and checks the result of each step before the next one starts.

##### Scope

- `scripts/upgrade-local.bash` with the subcommands `list`, `step <n>` and `all`. Each of the steps 1 to 6 of the procedure is one step of the script, and the seven verification checks are the step 7.
- A check at the end of every step; a failed check stops the run with a nonzero exit and names the check.
- A record of each run under `work/` of the checkout: the step results, the versions, and the backup file name.
- The installer questions: the operator answers both of them (D2, D6); the script checks the recorded terminal output after the run.
- The book: the procedure page names the script command of each step, and a page describes the script, its subcommands, its record and its exit codes. `scripts/README.md` names the script.

Out of scope: a change of the installers; an upgrade of a host with a MariaDB backend beyond the checks that the procedure already names; the restore of the application tree and of the stores; the upgrade of Java or Tomcat.

##### Completion Criteria

- `list` prints the steps; `step <n>` runs one step; `all` runs the steps in order and stops at the first failed check.
- The script never passes `--yes` to an installer and never sends an answer to its questions.
- The checks of the steps 1 to 7 are the checks of the procedure, and the book and the script agree on them.
- A run of `all` on a Rocky 8 guest from the tag `2.0.1` to the tag `2.0.2` passes every check, with both installer questions answered at the terminal of the installer, by the operator or, in the test, by a driver that types for the operator.
- The run of the steps one by one from a fresh start gives the same result.

##### Dependencies And Decisions

- D1, D2, D3 and D6.
- The result of the upgrade test of 2026-12-08, `docs/reports/upgrade-2.0.2-result-20261208.md`, is the reference run.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-08
Implementation Authorization: 2026-12-08
Superseded Plan Artifacts: none

1. Write `scripts/upgrade-local.bash`: one function per step and one check function per step, a `list`, `step` and `all` dispatcher, a run record under `work/`, and a stop on the first failed check.
2. Map the checks. Step 1: record file written, branch `maven`, clean tree. Step 2: `HEAD` equals the approved commit, `make -s print-SRC_TAG` equals the approved source commit. Step 3: no missing host tool. Step 4: `installation present` and the changed layers printed. Step 5: units inactive, no appliance JVM, backup file present, `PRAGMA integrity_check` `ok` for SQLite. Step 6: installer exit 0 and `Installation completed. All required installation checks passed.` Step 7: the seven checks of the Verification section.
3. Show the changed layers of step 4 before the installer starts, run the installer in a terminal that records its output, and after the run require that the layers of the recorded apply question equal the layers of step 4.
4. Update `book/src/install/upgrade-maintenance.md` with the script command of each step, add the page of the script to `book/src/SUMMARY.md`, and update `scripts/README.md` and `CHANGELOG.md`.
5. Run the tests below and record their results.

##### Test Plan

Size: one Rocky 8 guest from the provider (2 vCPU, 4 GiB, 30 GiB, as in the test of 2026-12-08), two upgrade runs of about 15 minutes each plus the install of the tag `2.0.1` before each run (about 6 minutes), and about 20 minutes of the failure cases. Reserve 2 hours. The owner accepted this size on 2026-12-08.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Static | `bash -n`, `shellcheck`, `list` and `--help` of the script | the checkout | no syntax or shellcheck finding; `list` prints the steps |
| T2 | Failure cases | Step 2 on a checkout with a local change; step 3 with one tool absent; step 5 run alone on a host without `lsof` | the Rocky 8 guest | each case stops with a nonzero exit and names its check; steps 2 and 3 leave the guest unchanged, and the state of the appliance after the stopped step 5 is recorded |
| T3 | Real path, all steps | `all` from the tag `2.0.1` to the tag `2.0.2`, both installer questions answered at the terminal by a driver that types for the operator | the Rocky 8 guest | every check passes; the result equals the reference run |
| T4 | Real path, step by step | `step 1` to `step 7` from a fresh install of the tag `2.0.1` | the Rocky 8 guest | every check passes; the result equals T3 |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-08T18:21Z | the checkout | Pass | `bash -n scripts/upgrade-local.bash` and `shellcheck -x` printed nothing; `list` printed the seven steps; `--help` printed the usage; `step 9` and `--bogus` exited 2. The layer parsing and the apply-question parsing, run on the inspection output and the installer log of the upgrade test of 2026-12-08, printed the layers `program, configuration` and the states of that test. |
| T2 | 2026-12-08T18:35Z | the Rocky 8 guest, installed from the tag `2.0.1` without `lsof` | Pass | Step 2 with a local change of `CHANGELOG.md` ended `FAIL  merge: cannot fast-forward` (exit 1), and `HEAD` and `SRC_TAG` stayed at the start values. Step 3 ended `FAIL  tool lsof: missing`. Step 5 without `--storage-covered` ended `FAIL  storage` before the stop and the appliance stayed active. Step 5 with the option stopped the appliance, printed the `NOTE`, and ended `FAIL  dbBackup: exit 2` with `Required executable missing: lsof` on the terminal; the units were inactive afterwards. The appliance was started again, `lsof` was installed, and steps 3 to 7 then passed (T4 chain below). The guest ran with the script copied into the checkout and excluded in `.git/info/exclude`, because the tags `2.0.1` and `2.0.2` do not hold it. |
| T3 | 2026-12-08T18:47Z | the Rocky 8 guest, installed from the tag `2.0.1` with `lsof` | Pass | `all` from the tag `2.0.1` to the tag `2.0.2` ran steps 1 to 7 from 18:46:16Z to 18:47:43Z and printed `All steps passed.` The apply question showed `program, configuration`, equal to the inspection. The installer questions were answered by an `expect` driver that stands for the operator; the script sent none. The installer PV test question was answered `N`. The result equals the reference run of the upgrade test of 2026-12-08 (`docs/reports/upgrade-2.0.2-result-20261208.md`): the baseline interval holds 31 samples of the changing PV and 1 of the fixed PV in both runs, and every check of the verification section passes in both. |
| T4 | 2026-12-08T18:55Z | the Rocky 8 guest, installed from the tag `2.0.1` with `lsof` | Pass | Steps 1 to 7, each as its own command, from a fresh install of the tag `2.0.1`: all seven ended `pass` from 18:53:47Z to 18:55:21Z (`results.tsv` holds seven `pass` lines), and the checks equal those of T3. The chain of T2 also ended with steps 3 to 7 `pass` after the failures. The `pgrep` pattern counted the four appliance JVMs before the stop (`Appliance JVMs before the stop: 4`) and none after it. |

##### Closure Evidence

- Landing, observed 2026-12-09T01:47Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commits `ac8fc2d5d2c552b482c1576b1ef5d70b37078e20` (script, book pages, `scripts/README.md`, `CHANGELOG.md`), `d249b2e39fa48ea4210da46e29c77eff087257db` (T1 to T4 results) and `5d9be3602195f3b4450d3b76533cab5fcafe9912` (the start from a checkout that lacks the script) are on `origin/maven`.
- T1 to T4 are Pass above. The runs used the SQLite backend on Rocky 8 from the tag `2.0.1` to the tag `2.0.2`, and a driver typed the installer answers. A run with answers typed by a person, and the MariaDB backends, have not run; neither is a completion criterion of this work.
- The page that describes the start from a checkout without the script (`5d9be36`) was checked by a second-person pass and not run on a guest.
- Observation outside the scope, reported on 2026-12-09 by the session that manages the production host: the command `for t in curl jq unzip sha512sum systemctl timeout flock sqlite3 lsof runuser; do command -v "$t" > /dev/null || echo "missing: $t"; done`, run on that host as the checkout owner, printed nothing, so the host has every tool of step 3 of the procedure `book/src/install/upgrade-maintenance.md`. The step 3 of the script also checks `script` and `pgrep`, which that command did not check. The host record is private and is kept by that session.

##### GitHub Projection

Title: Script the upgrade procedure with a check after each step
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M3 - Move the Tomcat of the environment from 9.0.122 to 9.0.124

Origin: 2.0.3 / M3
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The environment installs the Tomcat that `configure/CONFIG_TOMCAT` selects, 9.0.122 before this work. The application source repository moves its pinned Tomcat to 9.0.124 for its next release (2026-12-08 notice of its session), and the Tomcat that the environment installs is outside that move. 9.0.124 is the highest Tomcat 9.0 on the Apache archive and on Maven Central on 2026-12-07.

##### Scope

- `TOMCAT_MINOR_VER` in `configure/CONFIG_TOMCAT`, and the pages and documents that name the value or the full version of that file: `book/src/configure/variables.md` (generated from the configure files), `docs/technicaldocs/README.tomcat.md`, and `docs/README.install.md`.
- One entry under `### Changed` of `## [Unreleased]` in `CHANGELOG.md`.

Out of scope: Tomcat 10 or 11; the Tomcat of an installed appliance (an installer run with `--tomcat existing` keeps it); the application source repository.

##### Completion Criteria

- `make -s print-TOMCAT_VER` prints `9.0.124`, the generated pages are current, and no page of the scope names 9.0.122 as the installed version.
- `make tomcat.get` downloads the archive, and the SHA-512 of the archive equals the value in the `.sha512` file beside it on Maven Central. The comparison that the installer makes (`scripts/install-local-common.bash`) is not run by this work.

##### Dependencies And Decisions

- None. The owner named the work on 2026-12-08.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-08
Implementation Authorization: 2026-12-08
Superseded Plan Artifacts: none

1. Set `TOMCAT_MINOR_VER:=0.124` in `configure/CONFIG_TOMCAT`; regenerate the book pages with `book/scripts/generate-all.bash` (the file `book/src/configure/variables.md` is generated and is not edited by hand); change the version in `docs/technicaldocs/README.tomcat.md` and `docs/README.install.md`; add under `### Changed` of `## [Unreleased]` in `CHANGELOG.md` the entry "Apache Tomcat 9.0.124 for the four runtime instances (it was 9.0.122)."
2. Run T1 and T2.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Configuration | `make -s print-TOMCAT_VER`; `book/scripts/check-generated.bash`; `git grep -n 9.0.122` on the pages of the scope | The author's host | The first prints `9.0.124`, the check prints `current`, and the search finds no installed-version statement |
| T2 | Archive | `make tomcat.get` in the checkout (the archive is ignored by git), then `curl` of the `.sha512` file at the archive address and `sha512sum --check` of the archive against it | The author's host | The download succeeds and the checksum matches. The comparison of the installer is not run here; the next upgrade run is its first use with this Tomcat |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-09T01:58Z | the author's host, the working tree with the change | Pass | `make -s print-TOMCAT_VER` printed `9.0.124`; `book/scripts/generate-all.bash` rewrote only `book/src/configure/variables.md`; `book/scripts/check-generated.bash` printed `current` for all five pages; `git grep -n 9.0.122` on `configure`, `variables.md`, `README.tomcat.md` and `README.install.md` found nothing. |
| T2 | 2026-12-09T01:58Z | the author's host, the checkout | Pass | `make tomcat.get` saved `apache-tomcat-9.0.124.tar.gz` (13485996 bytes); the `.sha512` file at the archive address held `925e4fefe25b2ecccd032acd0b4cb1b506455037ed0f8b0e51824bed839c5e92bf5e58982b990d2fdcbc790bcda1a533db7faffb325f8a7baee939fc8ae871c1`, and `sha512sum --check` printed `OK`. The comparison of the installer was not run. |

##### Closure Evidence

- Landing, observed 2026-12-09T02:09Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commits `2136e27555dcc32705d2bff0596515c84d185edd` (configuration, generated page, documents, changelog) and `503ae41b4b5960a8d5faa429d6b127fd22478a5a` (plan acceptance, results) are on `origin/maven`.
- T1 and T2 are Pass above. The comparison of the installer (`scripts/install-local-common.bash`) has not run with this Tomcat; the next upgrade run is its first use, as the Test Plan states.

##### GitHub Projection

Title: Move the Tomcat of the environment from 9.0.122 to 9.0.124
Labels: enhancement
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M4 - Check the upgrade script and the Tomcat download with answers typed by the operator

Origin: 2.0.3 / M4
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The runs of the upgrade script so far used a driver that typed the installer answers, and the way to start the script from a checkout that lacks it was reviewed but not run. The comparison that the installer makes between the downloaded Tomcat archive and its SHA-512 file has not run with Tomcat 9.0.124. The upgrade procedure and the script pass `--tomcat existing`, so an upgrade never reaches that comparison; only a first installation, or `--tomcat replace`, downloads Tomcat. An upgrade from the tag `2.0.2` to the current environment commit changes no installer layer, so its steps 5 and 6 do not apply; T1 therefore starts from the tag `2.0.1`. This work runs both paths on a Rocky 8 guest.

##### Scope

- T1: an upgrade of an installed tag `2.0.1` to the current environment commit, started from a checkout that lacks the script as the page `book/src/install/upgrade-script.md` describes, with `all`; an `expect` driver types the two installer answers for the operator.
- T2: a first installation of the same environment commit on a clean guest, which runs the download of Tomcat 9.0.124 and the SHA-512 comparison of `scripts/install-local-common.bash`; the same driver types the answers.
- T3: the run of T1 again with both installer questions typed by the operator at the terminal. It needs the owner and its own start of the guest.

Out of scope: a change of the script, the installers or the book pages (a finding is reported and settled as separate work); the MariaDB backends; the replacement of Tomcat on an installed appliance.

##### Completion Criteria

- T1: every check of the steps 1 to 7 passes, and the layers of the apply question equal the layers of the inspection.
- T3: the same result as T1, with both installer questions answered by the operator at the terminal: the terminal record of step 6 shows the answer to the apply question, and the operator reports the answer to the PV question, which Enter leaves at its default `N`.
- T2: the installer ends with exit status 0 and its completion message, its output shows no Tomcat checksum failure, and the installed Tomcat prints version 9.0.124.

##### Dependencies And Decisions

- M1 and M3 are Complete. D6 names the operator as the one who types the answers.
- The guest comes from the provider: the retained Rocky 8 guest of the earlier test, started again for its requester, or a new guest.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-08
Implementation Authorization: 2026-12-08
Superseded Plan Artifacts: none

Size: one Rocky 8 guest (2 vCPU, 4 GiB, 30 GiB), the install of the tag `2.0.1` (about 6 minutes), T1 (about 15 minutes), T2 (about 10 minutes), and the clean-up of the guest between the runs. Reserve 2 hours. The owner accepted this size on 2026-12-08. T3 repeats the install and T1 (about 25 minutes) with the owner at the terminal, at a later start of the guest.

1. Ask the provider for the guest and have it clean. `<environment_commit>` is the full hash of the head of `origin/maven` when the runs start; record it. `<source_commit>` is `0f6d1ccaf756d2364142134bc539d0109a3cbfa1`, the commit of the tag `2026-11` that `SRC_TAG` selects.
2. T1: clone the repository, run `git checkout -B maven 2.0.1` in the clone so that the branch `maven` points at the tag, write `SRC_TAG:=e0a8e66ed09e840ab8ed67dae81b25474605db08` (the source commit that the tag `2.0.1` installs) to `RELEASE.local` in the directory above the clone, install it with `bash scripts/install-local-sqlite.bash` (when `/opt/tomcat9` exists and the checkout owner cannot execute it, the installer also asks `Tomcat choice [1/2; anything else cancels]:`; the driver answers `1`, use the existing Tomcat), and archive two PVs, one that changes and one that does not; name them `<changing_pv>` and `<second_pv>`. Record the Git state and the installed version by hand, check that the checkout is on the branch `maven` and clean, run `git fetch origin` and `git merge --ff-only <environment_commit>` in the checkout, then run `bash scripts/upgrade-local.bash --pv '<changing_pv>' --pv '<second_pv>' --changing-pv '<changing_pv>' --environment-commit '<environment_commit>' --source-commit '<source_commit>' --storage-covered all` while an `expect` driver types the answers for the operator.
3. T2: bring the guest to a clean state, without Tomcat at `/opt/tomcat9`, and run `bash scripts/install-local-sqlite.bash` of `<environment_commit>` for a first installation, without `--skip-packages`, `--tomcat` and `--yes`, while the driver types the answers. After it ends, run `sudo -n -u tomcat /opt/tomcat9/bin/version.sh` (the service user `tomcat` is the default; the checkout owner may not execute the Tomcat scripts).
4. Record the results of T1 and T2, report the guest finished to the provider.
5. T3: when the owner is at the terminal, start the guest again and bring it to a clean state as in item 3, except that `/opt/tomcat9` stays: move the appliance, `/arch` and the checkout of T2 aside, so that `git clone` finds no existing directory. Repeat item 2 with the owner typing both answers of `all`, record the result, and report the guest finished.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Real path, upgrade | The steps of the plan, item 2, with the driver typing | the Rocky 8 guest, installed from the tag `2.0.1` | every check passes; the apply question shows the layers of the inspection |
| T2 | Real path, first installation | The installer command of the plan, item 3, and the `version.sh` command that follows it | the Rocky 8 guest, clean | exit status 0, the completion message, no checksum failure, and the output of `version.sh` names 9.0.124 |
| T3 | Real path, upgrade typed by the operator | The steps of the plan, item 2, with the owner typing both answers | the Rocky 8 guest, installed again from the tag `2.0.1` | the result of T1; the terminal record of step 6 shows the answer to the apply question, and the owner reports the answer to the PV question |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-09T04:49Z | the Rocky 8 guest, installed from the tag `2.0.1` (checkout `e906960f25efdae80f8bd6272519cde23606f393`, installed source `e0a8e66e`) | Pass | The checkout held no script. Recorded by hand, then `git merge --ff-only c0992be98185af39ea4f1477c240a19f98c70491` (the head of `origin/maven`) gave the script. `all` ran steps 1 to 7 from 04:48:15Z to 04:49:41Z and printed `All steps passed.` Step 4 printed `changed layers: program, configuration`. Step 5: `dbBackup` exit 0 and `PRAGMA integrity_check` `ok`. Step 6: the driver typed `N` to the PV question and `y` to the apply question; the layers of the apply question equal the inspection; installer exit 0 and the completion message. Step 7: every check passed; the changing PV had 1 stored sample at its check, about 1 second after the restart, and the check requires more than 0. A first run from the tag `2.0.2` printed `All steps passed.` with steps 5 and 6 not applicable, because no installer layer differs between the tag `2.0.2` and the head. |
| T2 | 2026-12-09T04:54Z | the Rocky 8 guest, clean: no appliance, no `/opt/tomcat9`, the checkout at the head of `origin/maven` | Pass | `bash scripts/install-local-sqlite.bash` with the driver answering `N` to the PV question and `y` to the install question: exit 0 and `Installation completed. All required installation checks passed.` The output shows `make tomcat.get` saving `apache-tomcat-9.0.124.tar.gz` (13485996 bytes) and then `tomcat.install`; no Tomcat question was asked. The installer prints nothing when its SHA-512 comparison passes and stops with `Invalid Tomcat SHA-512 checksum` or a failed check when it does not; neither happened. `sudo -n -u tomcat /opt/tomcat9/bin/version.sh` printed `Server version: Apache Tomcat/9.0.124`. The archive on the guest has the SHA-512 that begins `925e4fef`, as on Maven Central. |
| T3 | 2026-12-09T19:25Z | the Rocky 8 guest, installed again from the tag `2.0.1` (checkout `e906960f25efdae80f8bd6272519cde23606f393`, installed source `e0a8e66e`), with `/opt/tomcat9` kept | Pass | The checkout held no script. Recorded by hand, then `git merge --ff-only b3437b34b6c658af35d5982eafd300edbe199c16` (the head of `origin/maven`) gave the script. The owner ran `all` at the terminal. Steps 1 to 7 ran from 19:23:22Z to 19:25:23Z and the last line was `All steps passed.` Step 4 printed `program` and `configuration` as changed, and `schema`, `systemd` and `storage` as unchanged. Step 5: `dbBackup` exit 0 and `PRAGMA integrity_check` `ok`. Step 6: the owner answered both questions at the terminal, by pressing Enter at the PV question, which takes its default `N`, and by typing `y` at the apply question (the owner's account); the terminal record `install.typescript` of step 6 holds the `y` after the apply question, and after the PV question the installer printed `Optional PV verification skipped`; the layers of the apply question equal the inspection; installer exit 0 and the completion message. Step 7: every check passed. |

##### Closure Evidence

- Landing, observed 2026-12-09T19:33Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commits `b3437b34b6c658af35d5982eafd300edbe199c16` (plan, results of T1 and T2) and `923f01e05e6453213d23cda03b7a8771d9181bd0` (result of T3) are on `origin/maven`. This work changed no file besides this register.
- T1, T2 and T3 are Pass above. The runs used the SQLite backend on Rocky 8; the MariaDB backends have not run, and they are outside the scope of this work.
- Observation outside the scope, not changed by this work: the check of step 7 of `scripts/upgrade-local.bash` that the changing PV stored new samples passed, at that time, when the retrieval returned one sample, and the retrieval also returns the last sample before the start of the requested range. In the runs of T1 and T3 the returned sample was stamped a few seconds before the `since` time of the check, so the check could not tell a new sample from an old one. The runs of this work did store new samples (T1: 1 sample at 04:49:32Z after the restart). This was open at this closure; M5 changed the check afterwards, so that it counts only samples stamped at or after the `since` time.

##### GitHub Projection

Title: Check the upgrade script and the Tomcat download with answers typed by the operator
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M5 - Make the new-sample check of the upgrade script count only samples after the apply

Origin: 2.0.3 / M5
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Step 7 of `scripts/upgrade-local.bash` checks that the changing PV stored new samples. It requests the data from the `since` time and passes when the retrieval returns at least one sample. The retrieval also returns the last sample before the start of the requested range, so the check passes when the appliance stored no new sample after the apply. In the runs of M4 (T1 and T3) the returned sample was stamped about 8 seconds before the `since` time. This work makes the check count only samples stamped at or after the `since` time.

##### Scope

- The new-sample check of step 7 in `scripts/upgrade-local.bash`: keep only the samples whose `secs` is at or after the `since` time before it counts them. The `since` time stays the end of the installer run, or 60 seconds before the check when no update was applied.
- The row of step 7 in `book/src/install/upgrade-script.md` states that the check needs a sample after the apply.

Out of scope: the other checks of step 7; the procedure page `book/src/install/upgrade-maintenance.md`; `CHANGELOG.md`, which names no check and describes a script that no release has shipped; a record of the stop time in the run directory.

##### Completion Criteria

- With the changing PV storing samples, `step 7` passes the new-sample check with the changed script.
- With the soft IOC stopped for more than 60 seconds, the old script passes the new-sample check on the sample before the range, and the changed script fails it with the message that names the check.
- `bash -n` and `shellcheck -x` print nothing for the changed script, and the page row names the sample after the apply.

##### Dependencies And Decisions

- M1 is Complete. M4 is Complete and holds the observation in its Closure Evidence.
- The owner chose this method on 2026-12-09: count only samples stamped at or after the `since` time.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-09
Implementation Authorization: 2026-12-09
Superseded Plan Artifacts: none

Size: static checks (about 1 minute) and one start of the Rocky 8 guest from the provider (2 vCPU, 4 GiB, 30 GiB), which keeps the state of the last run of M4: step 7 of the old script and of the changed script in two states of the appliance, about 30 minutes. Reserve 1 hour. The owner accepted this size on 2026-12-09.

1. In `scripts/upgrade-local.bash`, change the new-sample check so that the count takes only the elements of `.[0].data` whose `secs` is at or after the epoch of the `since` time (`jq` with `select(.secs >= <since epoch>)`), and keep the retry of 30 times at 3 seconds.
2. In `book/src/install/upgrade-script.md`, change the wording of the row of step 7 so that "new samples" names samples after the apply.
3. Run T1.
4. Ask the provider to start the guest. The appliance on the guest already archives the PVs `UPG:counter` (a `calc` record that adds 1 each second) and `UPG:fixed` (an `ao` record with the value 42), which the file `~/upg/soft.db` of the guest defines. Start the soft IOC as the earlier runs did: `export EPICS_CA_ADDR_LIST=127.0.0.1 EPICS_CA_AUTO_ADDR_LIST=NO EPICS_CAS_INTF_ADDR_LIST=127.0.0.1 EPICS_CAS_BEACON_ADDR_LIST=127.0.0.1 EPICS_CAS_AUTO_BEACON_ADDR_LIST=NO`, then `nohup /opt/epics/1.5.0/rocky-8.10/7.0.10/base/bin/linux-x86_64/softIoc -S -d ~/upg/soft.db > ~/upg/ioc.log 2>&1 < /dev/null &`. Keep the script of the checkout as `~/upg/upgrade-local.old` and the changed script as `~/upg/upgrade-local.new`; before each run copy the one to run onto `scripts/upgrade-local.bash` of the checkout, because the script takes the repository from its own path. Create a new run directory with `bash scripts/upgrade-local.bash --pv UPG:counter --pv UPG:fixed --changing-pv UPG:counter step 1`: it has no `apply_end_utc`, so step 7 takes `since` as 60 seconds before the check. Run T2. Then stop the soft IOC with `pkill -x softIoc`, wait 70 seconds so that the last stored sample is older than `since`, and run T3. The appliance, its engine and its retrieval keep running.
5. Record the results and report the guest finished.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Static | `bash -n` and `shellcheck -x` on `scripts/upgrade-local.bash` | the checkout | no output from either |
| T2 | Real path, samples arriving | `bash scripts/upgrade-local.bash step 7` of the old script and of the changed script in the new run directory of plan item 4, with the appliance and the soft IOC running | the Rocky 8 guest in the state of the last run of M4 | both print `PASS` for the new-sample check; the changed script prints a sample stamped at or after `since` |
| T3 | Real path, no new samples | the same two commands in the same new run directory, 70 seconds after the soft IOC was stopped as plan item 4 says | the same guest | the old script prints `PASS` for the new-sample check on a sample stamped before `since` (the file `since-start.json` of the run holds it); the changed script prints `FAIL  new samples` |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-09T20:17Z | the checkout with the changed script | Pass | `bash -n scripts/upgrade-local.bash` and `shellcheck -x scripts/upgrade-local.bash` printed nothing; `book/scripts/check-generated.bash` printed `current` for every page. |
| T2 | 2026-12-09T20:19Z | the Rocky 8 guest in the state of the last run of M4, the appliance and the soft IOC running; new run directory from `step 1` with an empty `apply_end_utc` | Pass | `step 7` of the old script printed `PASS  UPG:counter stored 61 samples since 2026-12-09T20:18:50.000Z`; its first returned sample was stamped 20:18:49Z, before `since`. `step 7` of the changed script printed `PASS  UPG:counter stored 60 samples since 2026-12-09T20:18:52.000Z`; its first returned sample was stamped 20:18:51Z, before `since`, and was not counted. Both runs exited 0. |
| T3 | 2026-12-09T20:21Z | the same guest and run directory, the soft IOC stopped at 20:19:58Z, 70 seconds before the runs | Pass | The old script printed `PASS  UPG:counter stored 1 samples since 2026-12-09T20:20:08.000Z`; the one sample returned was stamped 20:19:57Z, before `since`. The changed script printed `FAIL  new samples: no sample of UPG:counter since 2026-12-09T20:20:09.000Z` on the same sample and exited 1 with that one failed check. |

##### Closure Evidence

- Landing, observed 2026-12-09T22:10Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commits `9c696ce27e8f5d487bec9b4462086b8c2a0871ed` (the check of step 7 and the row of the page) and `2dfd113949b33ce9e88a40fa41eeb082fa8402fd` (the plan and the results of T1 to T3) are on `origin/maven`.
- T1, T2 and T3 are Pass above. The runs of T2 and T3 used the SQLite backend on Rocky 8; the old script passed the check on the sample before the range and the changed script failed it, as the Completion Criteria require.

##### GitHub Projection

Title: Make the new-sample check of the upgrade script count only samples after the apply
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M6 - Run the upgrade script with the MariaDB backends

Origin: 2.0.3 / M6
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Every run of `scripts/upgrade-local.bash` so far used the SQLite backend. With MariaDB the script takes other paths that have not run: steps 1 and 3 select the MariaDB installer and check `mysql`, `mysqldump` and `gzip`; step 5 takes a compressed SQL dump with `dbBackup` and checks it with `gzip -t`; step 6 passes `--existing-db`, and `--socket` for the socket transport, to the installer. This work runs both MariaDB transports on a Rocky 8 guest.

##### Scope

- T1: an upgrade of an installed tag `2.0.1` to the head of `origin/maven` with `--backend mariadb-uds --socket <socket>`, with `all`; an `expect` driver types the installer answers.
- T2: the same upgrade with `--backend mariadb-tcp`.

Out of scope: a change of the script, the installers or the book pages (a finding is reported and settled as separate work); a remote database; a run with the answers typed by the operator; the restore of a dump.

##### Completion Criteria

- T1 and T2: every check of the steps 1 to 7 passes; step 4 lists changed layers, so steps 5 and 6 run; step 5 passes its `gzip -t` check of the dump; the layers of the apply question equal the layers of the inspection.

##### Dependencies And Decisions

- M1 and M5 are Complete. T1 and T2 need the change of M7 on `origin/maven`, not M7 Complete: the first run of T1 stopped at step 5 (see Verification Results), and the next run of T1 is also T2 of M7. M6 is set Complete only after M7 is Complete.
- The owner named both transports on 2026-12-10.
- The guest comes from the provider: the retained Rocky 8 guest of the earlier runs, started again for its requester.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-10
Implementation Authorization: 2026-12-10
Superseded Plan Artifacts: none

Size: one Rocky 8 guest (2 vCPU, 4 GiB, 30 GiB) for a window of 8 hours; each run is a reset, the install of the tag `2.0.1`, the archive of two PVs and `all`, about 15 minutes when nothing unexpected happens. The MariaDB installers run here for the first time, so an unexpected question or failure of the install of the tag `2.0.1` is possible; in that case the run stops and is reported. The owner accepted this size on 2026-12-10.

1. Ask the provider to start the guest. `<environment_commit>` is the full hash of the head of `origin/maven` when the runs start; record it. `<source_commit>` is `0f6d1ccaf756d2364142134bc539d0109a3cbfa1`.
2. T1: bring the guest to a clean state, keeping `/opt/tomcat9`: move the appliance, `/arch` and the checkout aside. Clone the repository, run `git checkout -B maven 2.0.1`, write `SRC_TAG:=e0a8e66ed09e840ab8ed67dae81b25474605db08` to `RELEASE.local` in the directory above the clone, and write test values of `DB_ADMIN_PASS` and `DB_USER_PASS` and the line `DB_SOCKET=/var/lib/mysql/mysql.sock` to `CONFIG_SITE.local` in that same directory, so that `make db.conf` and `dbBackup` of step 5 use the socket as the procedure requires. Install with `bash scripts/install-local-mariadb-uds.bash`; the driver answers the installer questions, and `1` to the Tomcat choice. Archive the two PVs of the soft IOC. Record the Git state by hand, run `git fetch origin` and `git merge --ff-only <environment_commit>`, then run `bash scripts/upgrade-local.bash --backend mariadb-uds --socket /var/lib/mysql/mysql.sock --pv UPG:counter --pv UPG:fixed --changing-pv UPG:counter --environment-commit '<environment_commit>' --source-commit '<source_commit>' --storage-covered all`.
3. T2: stop the health units and the appliance first, because `make db.drop` refuses while they run; then drop the appliance database of T1 with `make db.drop` in the checkout; then bring the guest to a clean state as in item 2. Repeat item 2 with `bash scripts/install-local-mariadb-tcp.bash` and `--backend mariadb-tcp` without `--socket`, and with a `CONFIG_SITE.local` that holds the two passwords and no `DB_SOCKET` line.
4. Record the results and report the guest finished.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Real path, MariaDB over a Unix socket | The steps of the plan, item 2 | the Rocky 8 guest, installed from the tag `2.0.1` with the socket installer | every check passes; step 5 prints the `gzip -t` check of the dump as passed; the apply question shows the layers of the inspection |
| T2 | Real path, MariaDB over TCP | The steps of the plan, item 3 | the Rocky 8 guest, installed from the tag `2.0.1` with the TCP installer | the same as T1 |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-10T23:05Z | the Rocky 8 guest, installed from the tag `2.0.1` with the socket installer (`context.xml` holds `localSocket=/var/lib/mysql/mysql.sock`); the installation is the one of the first run, not a fresh one: step 5 of the first run and of M7 / T3 each stopped the appliance and it was started again, with no installed file changed; checkout merged to `5d4ddfbd3abf71be9649392e1ae79e5ea0d8f55f` | Pass | First run, 2026-12-10T21:19Z at `a26fda0d736734068c92b46b8b06cfa8e74ef1c5`, failed: The install of the tag `2.0.1` with `install-local-mariadb-uds.bash` ended with exit 0 and the completion message. `all` passed steps 1 to 4 (`changed layers: program, configuration`; the tools `mysql`, `mysqldump` and `gzip` present) and stopped at step 5 with `PASS  dbBackup exit 0` and `FAIL  backup file: no file ''`. The MariaDB `dbBackup` prints no file name, and the script takes the last line of its output as the file. The dump existed as `archappl_sql_backup/archappl_2612102119.sql.gz` in the checkout, owned by root, and passed `gzip -t`. The appliance stayed stopped and no installed file changed. Run again at the commit with the change of M7: `all` ran steps 1 to 7 from 23:04:09Z to 23:05:39Z and printed `All steps passed.` Step 4: `changed layers: program, configuration`. Step 5: `PASS  backup file` with `archappl_2612102304.sql.gz` in `recovery/` of the run directory, `PASS  gzip -t of the dump`, `PASS  recovery set copied and checksummed`. Step 6: the driver typed `N` and `y`; the layers of the apply question equal the inspection; installer exit 0. Step 7: every check passed. After the run `git status --short` of the checkout printed nothing. A run started 30 seconds after a restart of the appliance stopped at step 1 on HTTP 500 and 503 of the appliance that was not ready; it is not counted. |
| T2 | 2026-12-10T23:13Z | the Rocky 8 guest, installed from the tag `2.0.1` with the TCP installer after `make db.drop` (`context.xml` holds `jdbc:mariadb://127.0.0.1:3306/archappl`), checkout merged to `5d4ddfbd3abf71be9649392e1ae79e5ea0d8f55f` | Pass | The install with `install-local-mariadb-tcp.bash` ended with exit 0 and the completion message. `all` ran steps 1 to 7 from 23:12:23Z to 23:13:48Z and printed `All steps passed.` Step 4: `changed layers: program, configuration`. Step 5: `PASS  backup file` with `archappl_2612102312.sql.gz` in `recovery/`, `PASS  gzip -t of the dump`, `PASS  recovery set copied and checksummed`. Step 6: the layers of the apply question equal the inspection; installer exit 0. Step 7: every check passed. |

##### Closure Evidence

- Landing, observed 2026-12-11T00:44Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commits `5d4ddfbd3abf71be9649392e1ae79e5ea0d8f55f` (the plan and the first run) and `cd76b2c062b632ba532c53ab25b05971eab2eb16` (the results of T1 and T2) are on `origin/maven`. This work changed no file besides this register; the change of the script is M7.
- T1 and T2 are Pass above, on Rocky 8 with the MariaDB server that the installer installed from the distribution, `mariadb-server` 10.3.39 (package `3:10.3.39-2.module+el8.10.0+40062+b4bfe4b1`, read from the `dnf` lines of the install log of the first run), and a database of two PVs. A remote database, a run with the answers typed by the operator and the restore of a dump were outside the scope and have not run.

##### GitHub Projection

Title: Run the upgrade script with the MariaDB backends
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M7 - Make step 5 of the upgrade script find the MariaDB dump

Origin: 2.0.3 / M7
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Step 5 of `scripts/upgrade-local.bash` takes the last line that `dbBackup` prints as the backup file. The SQLite `dbBackup` prints that path; the MariaDB `dbBackup` (`backup_db` in `scripts/mariadb_setup.bash`) prints nothing and writes `<database>_<time>.sql.gz` into a directory, by default `<checkout>/<database>_sql_backup`, as root. With a MariaDB backend step 5 therefore fails with `backup file: no file` although the dump exists, and the default directory leaves a root-owned directory in the checkout. This work gives `dbBackup` a directory of the run and takes the dump from there.

##### Scope

- Step 5 of `scripts/upgrade-local.bash` for the MariaDB backends: call `dbBackup` with the directory `recovery` of the run directory, require exactly one `*.sql.gz` file there, use it as the backup file, and do not copy it onto itself. The SQLite path is unchanged.

Out of scope: `scripts/mariadb_setup.bash`; the default backup directory of a `dbBackup` that an operator runs by hand; the book pages, whose rows of step 5 and of the run directory already describe this behaviour.

##### Completion Criteria

- `bash -n` and `shellcheck -x` print nothing for the changed script.
- The defect is gone: on a guest with a MariaDB appliance, step 5 passes `backup file`, `gzip -t of the dump` and `recovery set copied and checksummed`, the dump lies in `recovery/` of the run directory, and the checkout holds no new `*_sql_backup` directory.
- The new check can fail: with a second `*.sql.gz` file in `recovery/`, step 5 fails with `backup file`.
- The SQLite path still holds: `all` with the SQLite backend passes every check with the same commit.
- Not proven by this work, and recorded as such: that the `gzip -t` check of a MariaDB dump fails on a damaged dump; the behaviour of step 5 with a dump of production size (the dump of the test holds two PVs).

##### Dependencies And Decisions

- M1 is Complete. The failed run of M6 / T1 is the evidence of the defect.
- The owner chose on 2026-12-10 to fix the script and to run M6 again.
- Observation outside the scope, not fixed by this work: in the run of T3 the health timer started the health service in the second in which step 5 stopped it; the stop ended that check with SIGTERM and left the unit in the state `failed`, and step 5 accepted only `inactive` from `systemctl is-active` at that time, so it reported the stopped unit as not inactive. The journal of the guest shows the sequence. The runs of T2 and T4 and of M6 / T2 did not hit it. M8 decided this and changed the check: a health unit in the state `failed` counts as stopped.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-10
Implementation Authorization: 2026-12-10
Superseded Plan Artifacts: none

Size: the static checks (about 1 minute); T2 is the run of M6 / T1 on the guest that is already started; T3 is one more `step 5` (about 5 minutes); T4 is one SQLite run with its reset and install (about 10 minutes). The owner accepted this size on 2026-12-10.

1. In step 5 of `scripts/upgrade-local.bash`, for a backend other than `sqlite`, pass `"$run_dir/recovery"` as the directory argument of `dbBackup`, list the `*.sql.gz` files of that directory with `sudo find`, fail with `backup file` unless there is exactly one, and take it as the backup file. Skip the copy of the backup file into `recovery/` when it already lies there.
2. Run T1.
3. Commit and push the change before any run on the guest: step 1 requires a clean checkout and step 2 requires `HEAD` to equal the approved commit, so a script copied over the tracked file would stop the run at step 1. The commit of the change is the `<environment_commit>` of T2 to T4, which binds each run to the bytes it used.
4. On the guest, start the appliance again and merge the checkout to `<environment_commit>` with `git merge --ff-only`. Keep the dump that the failed run left in `archappl_sql_backup` of the checkout as `~/upg/old-dump.sql.gz`, then remove that root-owned directory from the checkout.
5. T3, before T2, because step 5 acts only while step 4 lists changed layers, and after the upgrade of T2 it lists none: run `step 1` to `step 4`, copy `~/upg/old-dump.sql.gz` into `recovery/` of that run directory, and run `step 5`; expect the stop at `backup file` with two `*.sql.gz` files there. Start the appliance again afterwards.
6. T2: run `all` with the socket backend as M6 / T1 describes; it makes a new run directory. This one run is recorded twice: its step 5 as T2 here, and the whole run as M6 / T1. The order of the runs on the guest is T3, then this run, then M6 / T2 (TCP), then T4.
7. T4: reset the guest to the tag `2.0.1` with the SQLite installer as in the runs of M4, and move the file `CONFIG_SITE.local` of the MariaDB runs out of the directory above the clone first, so that the site inputs are those of M4; then merge to `<environment_commit>`, and run `all` with the SQLite backend.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Static | `bash -n` and `shellcheck -x` on `scripts/upgrade-local.bash` | the checkout | no output from either |
| T2 | Real path, the defect is gone | step 5 inside the run of M6 / T1 at the commit of the change | the Rocky 8 guest with the MariaDB appliance of M6 | step 5 prints `PASS` for `backup file`, `gzip -t of the dump` and `recovery set copied and checksummed`; the dump lies in `recovery/` of the run directory; `git status --short` of the checkout prints nothing |
| T3 | Real path, the new check can fail | `step 5` in a run directory whose `recovery/` already holds one `*.sql.gz` file | the same guest before T2, the tag `2.0.1` installed and the checkout merged | step 5 prints `FAIL  backup file` and the appliance stays stopped |
| T4 | Real path, the SQLite path still holds | `all` with the SQLite backend at the commit of the change | the Rocky 8 guest, installed from the tag `2.0.1` with the SQLite installer | every check passes; step 5 prints `PASS  PRAGMA integrity_check ok` |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-10T22:47Z | the checkout with the changed script | Pass | `bash -n scripts/upgrade-local.bash` and `shellcheck -x scripts/upgrade-local.bash` printed nothing; `book/scripts/check-generated.bash` printed `current` for every page. |
| T2 | 2026-12-10T23:05Z | the Rocky 8 guest with the MariaDB appliance of M6 (socket) in the state that M6 / T1 names, checkout at `5d4ddfbd3abf71be9649392e1ae79e5ea0d8f55f`; the script on the guest has the SHA-256 of that commit (it begins `682a8444bb2dc16c`) | Pass | Step 5 of the run recorded as M6 / T1 printed `PASS  backup file` with the dump `archappl_2612102304.sql.gz` in `recovery/` of the run directory, `PASS  gzip -t of the dump` and `PASS  recovery set copied and checksummed`. After the run `git status --short` printed nothing and the checkout held no `archappl_sql_backup` directory. |
| T3 | 2026-12-10T23:01Z | the same guest before T2, the tag `2.0.1` installed, checkout merged to the same commit, one `*.sql.gz` file placed in `recovery/` of the run directory after `step 4` | Pass | `step 5` printed `FAIL  backup file: expected one *.sql.gz file in <run directory>/recovery, found 2` and exited 1; `recovery/` held the placed file and the new dump `archappl_2612102301.sql.gz`. The same run also printed `FAIL  epicsarchiverap-maven-health.service: not inactive after the stop`, which is the observation under Dependencies And Decisions and not part of this check. |
| T4 | 2026-12-11T00:10Z | the Rocky 8 guest, installed from the tag `2.0.1` with the SQLite installer, without the site file of the MariaDB runs, checkout merged to the same commit | Pass | `all` with the SQLite backend ran steps 1 to 7 from 00:08:38Z to 00:10:05Z and printed `All steps passed.` Step 5: `PASS  backup file /arch/config/archappl.sqlite.backups/archappl.sqlite_20261211T000842Z.sqlite3`, `PASS  PRAGMA integrity_check ok`, `PASS  recovery set copied and checksummed`. A first attempt stopped before `all`: the install of the tag `2.0.1` failed its storage check at 86 percent use of the guest disk, which earlier resets had filled; it is not counted, and the run was repeated after the disk was freed. |

##### Closure Evidence

- Landing, observed 2026-12-11T00:44Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commits `467f13577a492297715d33a97957eb02109c02a8` (step 5 of the script), `5d4ddfbd3abf71be9649392e1ae79e5ea0d8f55f` (the plan and T1) and `cd76b2c062b632ba532c53ab25b05971eab2eb16` (the results of T2 to T4) are on `origin/maven`.
- T1 to T4 are Pass above. Not proven, as the Completion Criteria state: that the `gzip -t` check fails on a damaged MariaDB dump, and step 5 with a dump of production size. M11 later showed the first of the two: the check failed for a truncated dump (M11 / T3, 2026-12-11). M12 later showed the second: step 5 passed every check with a dump of 600,000 added rows, a table built from copies of one row (M12 / T2, 2026-12-11). A database copied from a site was not tried.
- The observation about the health unit under Dependencies And Decisions was open at this closure; M8 closed it afterwards.

##### GitHub Projection

Title: Make step 5 of the upgrade script find the MariaDB dump
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M8 - Make step 5 of the upgrade script accept a health unit that the stop left failed

Origin: 2.0.3 / M8
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Step 5 of `scripts/upgrade-local.bash` stops the health timer, the health service and the appliance, and then requires `systemctl is-active` to print `inactive` for each. The health service is a one-shot check that the timer starts. When the stop hits a running check, the check ends on SIGTERM and systemd leaves the unit in the state `failed`. The unit is stopped, but step 5 reports it as not inactive and stops with the appliance down. M7 observed this once (its Dependencies And Decisions). This work makes the check accept `failed` for the health units only.

##### Scope

- Step 5 of `scripts/upgrade-local.bash`: for the health timer and the health service, pass the unit check when `systemctl is-active` prints `inactive` or `failed`, and print the state in the line. For the appliance unit the check stays `inactive` only, because a failed appliance unit is not a normal stop. The state of the units is not changed (`reset-failed` is not used), so an earlier health failure stays visible.
- `book/src/install/upgrade-script.md`, row of step 5, and `book/src/install/upgrade-maintenance.md`, step 5: say that a health unit stopped during its check is `failed` and counts as stopped.

Out of scope: the health units themselves; the other checks of step 5; the unit check of the appliance.

##### Completion Criteria

- The defect is reproduced first: with the unchanged script and the health service in the state `failed`, step 5 prints `FAIL` for that unit.
- The defect is gone: with the changed script and the same state, step 5 prints `PASS` for that unit and passes, and steps 6 and 7 pass afterwards.
- The changed check can still fail: with a copy of the tree in which the stop of the health units is removed, step 5 prints `FAIL` for the health timer, which is still `active`.
- For each run with the state `failed`, the state is read with `systemctl is-active` before step 5 starts; a run without that reading is not judged.
- `bash -n` and `shellcheck -x` print nothing for the changed script.
- Not proven by this work, and recorded as such: the timer firing in the second of the stop (the state is produced by ending a started check, not by that timing); that the check of the appliance unit still fails for a `failed` appliance unit (this work does not change that line, and no run produces that state).

##### Dependencies And Decisions

- M1 and M7 are Complete. The observation in M7 is the evidence of the defect.
- The owner chose on 2026-12-10 to fix it. The method, accept `failed` for the health units only, is the one recommended to the owner; the owner accepted it with this plan on 2026-12-10.
- Probes of plan item 4, read on the guest at 2026-12-11T02:17Z before the runs: P1, with the health timer stopped, a started health service ended with `systemctl kill` read `failed` at the first attempt (`Result=signal`); P2, after `systemctl stop` of that unit the state was still `failed`. The disk of the guest was at 24 percent before the runs.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-10
Implementation Authorization: 2026-12-10
Superseded Plan Artifacts: none

Size: static checks (about 1 minute); one start of the Rocky 8 guest (2 vCPU, 4 GiB, 30 GiB) with one install of the tag `2.0.1` (SQLite), two probes and three runs of step 5 with the steps around them, about 45 minutes; reserve 1 hour 30 minutes. The owner accepted this size and the method on 2026-12-10.

1. Change the check in step 5 and the two page sentences. Run T1.
2. Commit and push the change before the guest runs; `<fixed_commit>` is that commit and `<unfixed_commit>` is `7af2bd415c93811d80a10d3e052e227dcddb8723`. The checkout of the guest is never edited: each run uses a commit, or a copy of the whole tree.
3. Ask the provider to start the guest. Read the free disk space first and stop if the use is above 70 percent. Install the tag `2.0.1` with the SQLite installer and archive the two PVs as in M4. Before every run of `step 1`, wait until the four `startupState` answers are `STARTUP_COMPLETE` and the retrieval returns a sample of the changing PV stamped between 40 and 10 seconds before the reading, which is the interval that step 1 reads; no fixed wait stands for readiness.
4. Probes that change no installed file, before the runs. P1, the way to produce the state: stop the health timer first, because a later check that succeeds sets the unit back to `inactive`; then start the health service without waiting and end it with `systemctl kill`, and read `systemctl is-active`. The check ends within seconds, so a `kill` can come too late and leave `inactive`; repeat up to 10 times until the reading is `failed`. Ten readings of `inactive` mean that this way does not produce the state: stop and report. P2: run `systemctl stop` on the unit that reads `failed` and read that the state is still `failed`; if it is not, stop and report. The runs below rest on both.
5. T2: merge to `<unfixed_commit>`, run `step 1` to `step 4`, produce the state `failed` as in P1, with the timer stopped, read it, and start `step 5` directly after the reading. Start the appliance and the health timer again.
6. T4, before T3 because step 5 acts only while step 4 lists changed layers: merge to `<fixed_commit>`, run `step 1` to `step 4`, copy the whole checkout to a scratch tree, remove in that copy the line that stops the health units, check that the copy differs from the checkout in that line only, and run `step 5` of the copy with `--run-dir` set to the run directory of the checkout. Start the appliance and the health timer again and remove the scratch tree.
7. T3: run `step 1` to `step 4` again at `<fixed_commit>`, produce the state `failed` as in P1, read it, start `step 5` directly after the reading, then `step 6` with the driver typing the answers and `step 7`.
8. Record the results with the readings of item 4 and of each run, and report the guest finished.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Static | `bash -n` and `shellcheck -x` on `scripts/upgrade-local.bash` | the checkout | no output from either |
| T2 | Real path, the defect on the unchanged script | plan item 5 | the Rocky 8 guest, the tag `2.0.1` installed, checkout at `<unfixed_commit>`, health service read as `failed` | step 5 prints `FAIL  epicsarchiverap-maven-health.service: not inactive after the stop` |
| T3 | Real path, the defect is gone | plan item 7 | the same guest, checkout at `<fixed_commit>`, health service read as `failed` | step 5 prints `PASS` for the health service with the state `failed` and passes; steps 6 and 7 pass |
| T4 | Real path, the changed check can fail | plan item 6 | the same guest, a copy of the tree at `<fixed_commit>` without the stop of the health units | step 5 of the copy prints `FAIL` for `epicsarchiverap-maven-health.timer`, whose state is `active`, and then `FAIL  dbBackup`, because the backup helper refuses while a health unit is active. The health service can print `FAIL` too when the running timer starts a check at that moment; no check outside these three fails |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-11T02:02Z | the checkout with the changed script | Pass | `bash -n scripts/upgrade-local.bash` and `shellcheck -x scripts/upgrade-local.bash` printed nothing; `book/scripts/check-generated.bash` printed `current` for every page. |
| T2 | 2026-12-11T02:18Z | the Rocky 8 guest, the tag `2.0.1` installed (SQLite), checkout at `7af2bd415c93811d80a10d3e052e227dcddb8723`; health timer stopped, health service read as `failed` at 02:18:16Z directly before step 5 | Pass | Steps 1 to 4 passed (`changed layers: program, configuration`). `step 5` printed `FAIL  epicsarchiverap-maven-health.service: not inactive after the stop`, passed its other checks and exited 1. |
| T3 | 2026-12-11T02:21Z | the same guest, checkout at `38c2a9a42870d7adbb4d7645accdb77b843ef250` (the script on the guest has the SHA-256 of that commit, beginning `c80522ab0e4e4c20`); health timer stopped, health service read as `failed` at 02:19:52Z directly before step 5 | Pass | `step 5` printed `PASS  epicsarchiverap-maven-health.service stopped (state failed)`, passed every check and exited 0. `step 6`, with the driver typing `N` and `y`, passed (installer exit 0, the layers of the apply question equal the inspection). `step 7` passed every check, with the health timer active and the health command exit 0. `results.tsv` holds seven `pass` lines from 02:19:50Z to 02:21:15Z. |
| T4 | 2026-12-11T02:19Z | the same guest, a copy of the tree at `38c2a9a42870d7adbb4d7645accdb77b843ef250` that differs from the checkout in one removed line (`diff` printed only the line that stops the health units); health timer read as `active` at 02:19:06Z | Pass | `step 5` of the copy printed `FAIL  epicsarchiverap-maven-health.timer: not inactive after the stop (state active)` and `FAIL  dbBackup: exit 2`, passed the checks of the health service, the appliance unit and the JVM count, and exited 1. |

##### Closure Evidence

- Landing, observed 2026-12-11T02:33Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commits `073e1c1d5ee69c3668ee8c2ae8fda4e894b6e491` (step 5 of the script and the two pages), `38c2a9a42870d7adbb4d7645accdb77b843ef250` (the plan and T1) and `4a124f101260e2e14d03d890b72a7f545da4e925` (the probes and the results of T2 to T4) are on `origin/maven`.
- T1 to T4 are Pass above. Not proven, as the Completion Criteria state: the timer firing in the second of the stop, and the check of the appliance unit for a `failed` appliance unit. M11 later showed the second of the two: the check failed for an appliance unit in the state `failed` (M11 / T2, 2026-12-11). M12 later showed the first: step 5 passed every check when the timer had started the health check that its stop ended (M12 / T1, 2026-12-11).

##### GitHub Projection

Title: Make step 5 of the upgrade script accept a health unit that the stop left failed
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M9 - Name a deleted Java executable in the health check

Origin: 2.0.3 / M9
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`health_process_identity` in `scripts/archappl.bash` reads the executable of each instance with `readlink -e /proc/<pid>/exe` and reports `unreadable-process-executable` when that fails. It fails in two cases: the reader may not read the process, which `book/src/operate/health.md` describes, and the executable file no longer exists. The second case happens when the package of the JDK is updated under running JVMs: the processes keep the deleted file, and the health check and the health unit fail until the appliance is restarted. A site reported this on 2026-12-10 for an appliance whose JVMs started before a JDK update; the result gave no hint of the restart. This work gives that case its own result.

##### Scope

- `scripts/archappl.bash`, `health_process_identity`: when `readlink -e` fails, read the link without `-e`; when the target ends in ` (deleted)`, report `deleted-process-executable` with the same class and exit status as today (`ERROR`, 2), because the check still cannot confirm that the process is this instance. Any other failure stays `unreadable-process-executable`. The deleted path cannot be compared with the configured Java: an updated package installs it under another versioned directory.
- `book/src/operate/health-results.md` and `book/src/operate/health.md`: the new result, its cause and the restart as the action.
- `CHANGELOG.md`, `## [Unreleased]`, `### Changed`: one entry, because `archappl.bash` is part of the release 2.0.2.
- `tests/health-local.pl`: two cases, named in the Test Plan, with the case list of its help text and the case count in `tests/README.md`.

Out of scope: a restart by the health check itself; the health units; the installer and the upgrade script; a result class other than `ERROR`.

##### Completion Criteria

- The defect is reproduced first: with the unchanged `archappl.bash`, the new case of a process with a deleted executable fails, because the output names `unreadable-process-executable`.
- The defect is gone: with the changed script that case passes: four lines with `deleted-process-executable`, exit status 2.
- The behaviour to keep holds: the case of a process that the test user may not read reports `unreadable-process-executable` with the changed script.
- That second case can fail: with a copy of the script in which the new result is printed for every failure, it fails.
- Every case of `tests/health-local.pl` that passed before the change passes after it, unchanged.
- `bash -n` and `shellcheck` print nothing new for `scripts/archappl.bash`.

##### Dependencies And Decisions

- None among the rows. The owner named the work on 2026-12-10.
- The owner chose the class of the new result on 2026-12-10: `ERROR` with exit status 2; the other choice was `FAIL` with exit status 1.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-10
Implementation Authorization: 2026-12-10
Superseded Plan Artifacts: none

Size: the author host only, no guest: two new cases, one run of them on the unchanged script, one run of the whole `tests/health-local.pl` on the changed script, one mutation row, about 15 minutes. The owner accepted this size on 2026-12-10.

1. Add the two cases to `tests/health-local.pl`. `deleted_process_executable`: copy the `sleep` binary into the workspace, start a process from the copy, remove the copy, read `/proc/<pid>/exe` and require that it ends in ` (deleted)` before the check runs, write the PID into the four PID files, run `health`, and require exit status 2 and four `deleted-process-executable` lines. `unreadable_process_executable`: skipped for root, and skipped with its `SKIP:` line when `readlink /proc/1/exe` succeeds for the test user, because the case needs a process that the user may not read (in a container the process 1 can belong to the user); otherwise write the PID 1 into the four PID files, run `health`, and require exit status 2 and four `unreadable-process-executable` lines.
2. T1: run the two new cases with the unchanged `scripts/archappl.bash`.
3. Change `health_process_identity`, the two pages and `CHANGELOG.md`. Run T2, T3 and T5.
4. T4: build one copy of the tree in which the test of ` (deleted)` is replaced by a condition that is always true, check that the copy differs in that line only, and run the case `unreadable_process_executable` against the copy.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Real path, the defect on the unchanged script | `perl tests/health-local.pl --case deleted_process_executable --case unreadable_process_executable` before the change of `archappl.bash` | the author host | `deleted_process_executable` fails on the missing `deleted-process-executable` lines, its output holds `unreadable-process-executable`; `unreadable_process_executable` passes |
| T2 | Real path, the defect is gone and the kept behaviour | the same command after the change | the author host | both cases pass |
| T3 | Regression | `perl tests/health-local.pl` with every case | the author host | every case that passed before the change passes; the count of cases is 28 |
| T4 | The kept-behaviour check can fail | the case `unreadable_process_executable` against the copy of plan item 4 | the author host, a copy of the tree | the case fails, because the output names `deleted-process-executable` |
| T5 | Static | `bash -n scripts/archappl.bash` and `shellcheck scripts/archappl.bash`, compared with the output before the change | the author host | no syntax error and no new shellcheck finding |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-11T02:56Z | the author host (Debian, uid 1000, process 1 of root), the two new cases with the unchanged `scripts/archappl.bash` | Pass | `deleted_process_executable` failed in two assertions, `four deleted-process-executable reports` and `no unreadable-process-executable report`, after its own readings passed (the child runs the copy, its executable reads as deleted, `health` exits 2). `unreadable_process_executable` passed. Exit status of the run 1. |
| T2 | 2026-12-11T02:57Z | the same host, the changed script | Pass | Both cases passed; exit status 0. After the runs of T2 to T4 the description text of `tests/health-local.pl` and of `tests/README.md` gained the sentence on the second skip condition; no code line of the test changed, and the two cases were run again on the final file and passed. |
| T3 | 2026-12-11T02:57Z | the same host; the baseline is the same test at `HEAD` in a scratch worktree | Pass | Baseline: 26 cases, all `ok`, one skipped (`AA_TEST_TOMCAT_HOME must name a real Tomcat installation`). Changed tree: 28 cases, all `ok`, the same one skipped; the two lists differ only by the two new cases. |
| T4 | 2026-12-11T02:57Z | the same host, a copy of the changed tree in which the line of the test of ` (deleted)` reads `if true; then` (`diff` printed that line only) | Pass | `unreadable_process_executable` failed in `four unreadable-process-executable reports` and `no deleted-process-executable report`; `deleted_process_executable` passed. A first attempt left the copy unchanged, because the substitution did not match; the two files had the same SHA-256, and that run is not counted. |
| T5 | 2026-12-11T02:57Z | the same host | Pass | `bash -n scripts/archappl.bash` printed nothing. `shellcheck scripts/archappl.bash` printed the same findings before and after the change, compared with the line numbers removed; the page check `book/scripts/check-generated.bash` printed `current` for every page. |

##### Closure Evidence

- Landing, observed 2026-12-11T03:08Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commits `970c4e4d9be4f176965e0179b24d2abb03e04635` (the script, the two test cases, the two pages and the changelog) and `e91fdca3942a79f749a31dd28293c2ecc084d4c5` (the plan and the results of T1 to T5) are on `origin/maven`.
- T1 to T5 are Pass above, on the author host. Not run: a JVM after a real update of the JDK package; the test uses a process started from a copy of `sleep` whose file is removed, and the one observation of the real case is the report of the site that the Summary mentions.
- The change is on `maven` and not in the tag `2.0.2`.

##### GitHub Projection

Title: Name a deleted Java executable in the health check
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M10 - State four host conditions in the upgrade procedure

Origin: 2.0.3 / M10
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

A site upgraded an appliance from the tag `2.0.1` to the tag `2.0.2` with `book/src/install/upgrade-maintenance.md` on 2026-12-10 and reported four conditions of the host that the page does not state. Each one stopped or delayed that upgrade. This work adds them to the page. It changes no script.

##### Scope

All four in `book/src/install/upgrade-maintenance.md`:

- Prerequisites, sudo: the operator must be allowed to run commands as the service account through `sudo`, because the installer calls `sudo -n -u <service account>` for the Tomcat check, the health check and the socket check (`scripts/install-local-common.bash`); a right to become root only is not enough.
- Prerequisites, a checkout that the operator does not own: the installer refuses to run as root, so a checkout that root owns and installed with `make` is not upgraded in place. The page gives the way: a clone that the operator owns; every site input of the inventory copied to the same place relative to the clone and readable by the operator, that is the files of the directory above the checkout (`../CONFIG_SITE.local`, `../CONFIG_EPICSENV.local`, `../RELEASE.local`) and the site inputs inside the checkout: the file `configure/RELEASE.local`, which Git ignores, and every local change of a tracked file such as a site template, which `git status` and `git diff` of the old checkout show; `configure/CONFIG_SITE.local` stays absent; `git checkout -B maven <environment_commit>`; then steps 1 to 4 in the clone, with no start of step 5 before the result of step 4 is read, and with the results that must stop the upgrade. The page states that one site used this way for the upgrade from `2.0.1` to `2.0.2` and that no test of this repository runs it.
- Prerequisites, space: the installer builds the application source inside the checkout and Maven fills `~/.m2` of the operator, so the file systems of both need room for a build. The page gives no size, because none was measured here.
- Step 4, a health failure before the upgrade: an appliance whose JVMs started before an update of the JDK package fails its health check for every user, root included, until it is restarted. The installed `archappl.bash` of the tag `2.0.2` or older prints `unreadable-process-executable` for this, a later one prints `deleted-process-executable`. The installer restarts the appliance, so this state ends with the upgrade; the page tells the operator to read the reason with the health command of the Verification section, run as root, because `--inspect` prints only the exit status of the health check, to record it before the upgrade, and not to read it as a result of the upgrade.

Out of scope: a change of the installer, such as an option for a root-owned checkout; the page of the upgrade script, whose steps call the same installer and read the same prerequisites; the roles of the site that installs with root.

##### Completion Criteria

- The four statements are on the page, each where the operator meets the condition, and each matches the code or the report it comes from.
- The statement about the root-owned checkout says what is verified and by whom.
- `book/scripts/check-generated.bash` prints `current` for every page, and the links of the changed text resolve.

##### Dependencies And Decisions

- None among the rows. M9 gives the result name that the fourth statement uses.
- The owner chose on 2026-12-10 to state all four conditions.
- Source of the conditions: the report of the site (the sudo right, the moved clone and `~/.m2`, the health failure and its end at the restart, the successful upgrade from a clone of the operator), and `scripts/install-local-common.bash` at the tag `2.0.2` (the refusal of root, the calls of `sudo -n -u`).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-10
Implementation Authorization: 2026-12-10
Superseded Plan Artifacts: none

Size: a change of one page, no run. The check is one second-person pass of the page and the static check of the generated pages. The owner accepted this size on 2026-12-10.

1. Add the two prerequisite items and extend the item of the ordinary account in `book/src/install/upgrade-maintenance.md`.
2. Add the sentence on the health failure to step 4 of that page, with a link to `book/src/operate/health-results.md`.
3. Run T1.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Static | `book/scripts/check-generated.bash`, and each relative link of the changed text checked against the file it names | the checkout | `current` for every page; every link names an existing file |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-11T03:37Z | the checkout with the changed page | Pass | `book/scripts/check-generated.bash` printed `current` for all five pages. The changed text holds one link, `../operate/health-results.md`, and that file exists. |

##### Closure Evidence

- Landing, observed 2026-12-11T03:50Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commits `4400a07e900ddc86182c16f0128ca804658723e8` (the page) and `ff8b049bac692f53d9ee62bd1e5b37ff2d62e0ae` (the plan and T1) are on `origin/maven`.
- T1 is Pass above. No run stands behind the four statements of the page: their sources are the code of the installer and the report of one site, as Dependencies And Decisions names them. The way for a checkout that root owns was used once, at that site, and is not run by a test of this repository; the page says so.

##### GitHub Projection

Title: State four host conditions in the upgrade procedure
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M11 - Show two unit and dump checks of step 5 failing

Origin: 2.0.3 / M11
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Two checks of step 5 of `scripts/upgrade-local.bash` have only been seen passing. M7 records as not proven that the `gzip -t` check fails on a damaged MariaDB dump, and M8 records as not proven that the unit check fails for an appliance unit in the state `failed`. A check that was never seen failing is not established. This work produces each condition on a guest and reads the result. It changes no file of the repository besides this register.

##### Scope

- The `gzip -t` check of a MariaDB dump: a copy of the tree with one added line that truncates the dump after `dbBackup` wrote it and before the check reads it. The check itself runs unchanged.
- The unit check of the appliance unit: the shipped script, with the appliance unit brought to the state `failed` at its stop by a systemd drop-in on the guest. Which drop-in does that is read by a probe first.
- Before both, one run of step 5 of the shipped script without any condition, which must pass, so that a later failure belongs to the condition.

Out of scope: a change of the script or of a page (a finding is reported and settled as separate work); the `PRAGMA integrity_check` of a SQLite backup, which is not named in this work; a dump of production size; the timer firing in the second of the stop.

##### Completion Criteria

- Control: step 5 of the shipped script passes every check on the MariaDB appliance.
- Dump: step 5 of the copy prints `FAIL  dump: gzip -t failed`, and the copy differs from the checkout in the one added line.
- Unit: the appliance unit reads `failed` after its stop, and step 5 of the shipped script prints `FAIL` for that unit with `(state failed)`; the health units pass.
- For the unit case the state is read again after the step, from the unit, so that the printed state is confirmed independently.
- The guest has no drop-in of the test left, and the appliance and its health timer are active at the end.

##### Dependencies And Decisions

- M7 and M8 are Complete; this work closes one not-proven statement of each.
- The owner chose these two of the four not-proven statements on 2026-12-10. The other two stay not proven: a dump of production size, and the timer firing in the second of the stop.
- Probe P1, read on the guest at 2026-12-11T04:18Z: with the drop-in `ExecStop=/bin/false`, `systemctl stop` of the appliance unit left it `failed` with `Result=exit-code`; the second candidate was not needed. A reading of the processes after the probe showed only the four JVMs of the new start, so the instances of the stopped unit were gone.
- Run notes: the MariaDB service of the guest was inactive and disabled after the start of the guest, so the drop of the old database needed a start of that service first; the disk of the guest was at 40 percent before the runs and at 59 percent after them; at the end the appliance and its health timer were active, the drop-in and its directory were gone, and the checkout was clean.
- Observation outside the scope, examined on 2026-12-11: the MariaDB service that the installer started was not enabled for the boot of the guest. The owner decided to leave it so, because the installer only starts MariaDB and the appliance unit requires it. A reading at 2026-12-11T18:42:45Z, within the first minute after a later guest start, showed the installed appliance unit with `Requires=mariadb.service`, MariaDB disabled and active, and the appliance enabled and active; a reading at 2026-12-11T08:44:36Z showed MariaDB and the appliance active and MariaDB disabled. The run notes above record MariaDB inactive after another guest start, and the appliance state at that start was not recorded. The decision is recorded in `docs/CLOSED_DOORS.md`, and the section Database service at boot of `docs/technicaldocs/README.systemd.md` states it for readers.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-10
Implementation Authorization: 2026-12-10
Superseded Plan Artifacts: none

Size: one start of the Rocky 8 guest (2 vCPU, 4 GiB, 30 GiB), one install of the tag `2.0.1` with the MariaDB socket installer, one probe and three runs of step 5, each after `step 1` to `step 4` in a new run directory, about 40 minutes; reserve 1 hour 30 minutes. The owner accepted this size on 2026-12-10.

1. Ask the provider to start the guest. Read the disk use and stop above 70 percent. Write `CONFIG_SITE.local` in the directory above the clone as plan item 2 of M6 says: test values of `DB_ADMIN_PASS` and `DB_USER_PASS`, which need not equal those of the earlier runs because the installer sets the passwords of existing accounts, and the line `DB_SOCKET=/var/lib/mysql/mysql.sock`. The MariaDB of the guest still holds the appliance database of the TCP run of M6: stop the health units and the appliance, drop the database through the root socket login of the guest with `sudo mysql -e "DROP DATABASE IF EXISTS <database>"`, where `<database>` is the value of `make -s print-DB_NAME`, and read with `sudo mysql -N -e "show databases"` that it is gone; if it stays, stop and report. Then reset, keeping `/opt/tomcat9` and the site file, install the tag `2.0.1` with `install-local-mariadb-uds.bash`, archive the two PVs, and merge the checkout to `<environment_commit>`, the head of `origin/maven` when the runs start. Before every `step 1`, wait for the four startup states and for a sample between 40 and 10 seconds old.
2. T1, control: `step 1` to `step 5` of the checkout. Start the appliance and the health timer again.
3. Probe P1, before T2: find the drop-in that leaves the appliance unit `failed` at its stop. First candidate: a file in `/etc/systemd/system/<appliance unit>.d/` with `ExecStop=/bin/false`, then `systemctl daemon-reload`, `systemctl stop` of the unit and `systemctl is-active`. If the reading is not `failed`, second candidate: `TimeoutStopSec=1s` in place of it. If neither gives `failed`, remove the drop-in, stop and report. After the probe remove the drop-in, reload, and start the appliance and the health timer again.
4. T2, unit: `step 1` to `step 4`; then put the drop-in of P1 in place and reload (after step 4, so that the inspection does not see it); run `step 5` of the checkout; read `systemctl is-active` and `systemctl show -p Result` of the appliance unit; remove the drop-in, reload, start the appliance and the health timer again.
5. T3, dump: `step 1` to `step 4`; copy the whole checkout to a scratch tree; add in the copy, directly after the line that tests that the backup file is not empty, the line `sudo truncate -s 100 "$backup_file"`; check with `diff` that this is the only difference; run `step 5` of the copy with `--run-dir` set to the run directory of the checkout. Start the appliance and the health timer again and move the scratch tree aside.
6. Record the results, report the guest finished.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Real path, control | plan item 2 | the Rocky 8 guest, MariaDB over the socket, the tag `2.0.1` installed, checkout at `<environment_commit>` | step 5 passes every check |
| T2 | Real path, the unit check can fail | plan item 4 | the same guest, with the drop-in of P1 | step 5 prints `FAIL` for the appliance unit with `(state failed)` and `PASS` for both health units; the unit reads `failed` after the step |
| T3 | Real path, the dump check can fail | plan item 5 | the same guest, a copy of the tree with the one added line | step 5 of the copy prints `PASS  backup file` and then `FAIL  dump: gzip -t failed` |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-11T04:18Z | the Rocky 8 guest, MariaDB over the socket (`context.xml` holds `localSocket=/var/lib/mysql/mysql.sock`), the tag `2.0.1` installed after the old test database was dropped, checkout at `4ac8283f5b577dd27e3dfe83470898db7c1dc216` (the script on the guest has the SHA-256 of that commit, beginning `c80522ab0e4e4c20`) | Pass | `step 1` to `step 4` passed (`changed layers: program, configuration`). `step 5` passed every check, with `PASS  gzip -t of the dump` and all three units `inactive`; exit status 0. |
| T2 | 2026-12-11T04:19Z | the same guest and commit, with the drop-in `ExecStop=/bin/false` of the appliance unit put in place after `step 4` | Pass | `step 5` printed `FAIL  epicsarchiverap-maven.service: not inactive after the stop (state failed)`, `PASS` for the health timer and the health service, and passed its other checks; exit status 1 with one failed check. After the step `systemctl is-active` of the unit printed `failed` and `systemctl show` printed `Result=exit-code`. |
| T3 | 2026-12-11T04:20Z | the same guest, a copy of the tree at the same commit with the one added line `sudo truncate -s 100 "$backup_file"` after line 450 (`diff` printed that line only) | Pass | `step 5` of the copy printed `PASS  backup file`, then `FAIL  dump: gzip -t failed`, and passed its other checks; exit status 1 with one failed check. The dump in `recovery/` had 100 bytes. |

##### Closure Evidence

- Landing, observed 2026-12-11T04:29Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commit `28bb98319067a22f24d2187a68e1c729db27b3e4` (the plan and T1 to T3) is on `origin/maven`. This work changed no other file of the repository.
- T1 to T3 are Pass above: the `gzip -t` check failed for a truncated MariaDB dump, and the unit check failed for an appliance unit in the state `failed`, each as the only failed check of its run.
- M12 later showed the two statements that this work left not proven: step 5 with a dump of 600,000 added rows (M12 / T2) and the timer starting the check that the stop ends (M12 / T1), both on 2026-12-11.

##### GitHub Projection

Title: Show two unit and dump checks of step 5 failing
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M12 - Show step 5 with a large dump and with the timer firing at the stop

Origin: 2.0.3 / M12
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Two statements about step 5 of `scripts/upgrade-local.bash` are still recorded as not proven after M11. M7 ran step 5 only with a MariaDB dump of two PVs, so nothing shows the step with a dump of production size. M8 produced a health service in the state `failed` by ending a started check by hand, so nothing shows the step when the health timer itself has started the check at the moment of the stop. This work produces each condition on a guest and reads the result. It changes no file of the repository besides this register.

##### Scope

- The timer case: the shipped script and the shipped units. Step 5 is started at a time read from the timer, so that its stop arrives while a check that the timer started is running. Whether it did is read from the journal after each attempt.
- The size case: the shipped script. The table `PVTypeInfo` of the appliance database receives 600,000 added rows, each a copy of the row of one archived PV under a generated name, and `step 1` to `step 5` run. The appliance does not read the added rows, because it reads that table when it starts and is not started again before the rows are removed.

Out of scope: a change of the script or of a page (a finding is reported and settled as separate work); `step 6` and `step 7` with the added rows, because a started appliance would try to connect 600,000 PVs that do not exist; a database copied from a site; a timer interval other than the shipped one.

##### Completion Criteria

- Timer: in at least one attempt the journal shows that the timer started the health service before the stop of step 5 reached it and that the check did not end by itself (the state and the `Result` value of the unit after the step are read and recorded, and no value of either is required, because the one recorded pair, `failed` and `signal` in M8, came from `systemctl kill` and not from a stop), and in that attempt step 5 prints `PASS` for the health service with the state it read and passes every check. An attempt in which the check was not running at the stop is not judged.
- Timer, when ten attempts give no such attempt: the statement stays not proven, and the record says how many attempts ran and how close the stop came.
- Size: before step 5 the table holds 600,000 added rows, read with a count; step 5 passes every check; the dump holds 600,000 rows with the generated names, counted in the dump itself; the time of step 5 and the size of the dump are read and recorded.
- Size: the result is recorded as one for a table of that size built from copies of one row, not as one for the database of a site.
- At the end the table holds no added row, the appliance and its health timer are active, and the checkout is clean.

##### Dependencies And Decisions

- M7, M8 and M11 are Complete; this work is about the two statements that M11 left not proven.
- The owner chose on 2026-12-10 to run both, named 600,000 PVs as the size, and chose for the timer case the start at a time read from the timer with the shipped interval, in place of a shortened interval.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-11
Implementation Authorization: 2026-12-11
Superseded Plan Artifacts: none

Size: one start of the Rocky 8 guest (2 vCPU, 4 GiB, 30 GiB) as M11 left it, with no new install; three probes; up to ten attempts of `step 1` to `step 5` for the timer case and one run of `step 1` to `step 5` for the size case. The time is an estimate, not a measurement: about 1 hour 15 minutes; reserve 2 hours 30 minutes. Accepted by the owner on 2026-12-11.

1. Ask the provider to start the guest. Read the disk use and stop above 70 percent. Start the MariaDB service, which is not enabled on the guest, and then start the appliance and the health timer again. Merge the checkout to `<environment_commit>`, the head of `origin/maven` when the runs start. Before every `step 1`, wait for the four startup states and for a sample between 40 and 10 seconds old.
2. Probe P1, changing nothing: over three firings of the health timer, read from the journal when the health service starts and when it ends, to get the length of one check and the interval between two starts.
3. Probe P2: run `step 1` to `step 5` once and read from the journal the time between the start of `step 5` and the stop of the health units. This run is also the control: step 5 must pass every check. Start the appliance and the health timer again.
4. T1, timer, up to ten attempts: `step 1` to `step 4`; read the next start of the health service from the timer (`systemctl show` of the timer, compared with the monotonic clock) and start `step 5` so that its stop, by the time of P2, arrives in the middle of the check length of P1. After the step read, in this order, the journal of the health service for that minute, `systemctl is-active` and `systemctl show -p Result` of the health service, and only then the output of step 5. Start the appliance and the health timer again. Stop at the first attempt that meets the Completion Criteria.
5. Probe P3, before T2: read the length of the `typeInfoJSON` of the row of the changing PV, and compute the space of 600,000 such rows and of their dump; stop and report if the disk would pass 85 percent. Read whether the sequence engine of MariaDB is available (`select count(*) from seq_1_to_10`).
6. T2, size: `step 1` to `step 4`. Insert 600,000 rows into `PVTypeInfo` with one statement: the name `SYN:` followed by a number from 1 to 600,000, and the `typeInfoJSON` of the changing PV with its name replaced by the generated one. Without the sequence engine, write the same rows to a file with a Perl one-liner and load that file. Read the count of rows whose name begins with `SYN:`. Run `step 5` with its start and end time read. Count in the dump the rows whose name begins with `SYN:` as the number of matches of `('SYN:<digits>','`, the start of a row with a generated key, in the uncompressed dump (`grep -o` and `wc -l`); a count of `SYN:` alone or of lines is wrong, because a row holds the generated name more than once (three times in T2) and `mysqldump` writes many rows on one line.
7. After T2, with the appliance still stopped: delete the rows whose name begins with `SYN:`, read that the table holds the two rows of the archived PVs, and start the appliance and the health timer again. If the count after the delete is not two, leave the appliance stopped and report.
8. Record the results, report the guest finished.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Real path, the timer starts the check at the stop | plan item 4 | the Rocky 8 guest, MariaDB over the socket, the tag `2.0.1` installed, checkout at `<environment_commit>`, shipped units | in one attempt of at most ten: the journal shows the start by the timer before the stop, the state and `Result` value of the unit are recorded, and step 5 passes every check with `PASS` for the health service and the state it read |
| T2 | Real path, a dump of 600,000 added rows | plan items 6 and 7 | the same guest, with the added rows in `PVTypeInfo` | step 5 passes every check; the dump holds 600,000 rows named `SYN:`; afterwards the table holds the two archived PVs and the appliance is active |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-11T08:55Z | the Rocky 8 guest, MariaDB over the socket, the tag `2.0.1` installed, checkout at `9fe54736473233a32b505b16d969cd2403f2170d`, shipped units; attempt 1 of at most ten | Pass | The journal shows the timer started the health service at 08:55:29.490650 (the start was predicted as the last observed start plus 31 s, 08:55:29.490406, 0.000244 s earlier). The stop of `step 5` stopped the timer at 08:55:29.560255; 0.0012 s later the journal reads `Main process exited, code=killed, status=15/TERM` and `Failed with result 'signal'` for the running check, 0.071 s after its start. After the step `systemctl is-active` printed `failed`, and `systemctl show` printed `Result=signal` and `ExecMainStatus=15`. Only then the output of `step 5` was read: `PASS  epicsarchiverap-maven-health.service stopped (state failed)`, `PASS` for the timer and the appliance unit, `Step 5: pass (0 failed checks)`, exit status 0. |
| T2 | 2026-12-11T09:01Z | the same guest and commit, with 600,000 added rows in `PVTypeInfo`; a table of that size built from copies of one row, not the database of a site | Pass | `step 1` to `step 4` passed, and the table held 2 rows. One `INSERT ... SELECT` from `seq_1_to_600000` (08:57:45.419Z to 08:58:02.449Z) added the rows; before `step 5` the count of all rows read 600,002 and of names beginning `SYN:` 600,000. Each added row is the `typeInfoJSON` of the changing PV with its name replaced (1,295 bytes for `SYN:1`, 1,305 for `SYN:600000`, 1,307 for the source row). `step 5` (09:01:29.528Z to 09:01:38.645Z, 9.115 s; the control run of P2 with 2 rows took 2.146 s) passed every check with `PASS  dbBackup exit 0` and `PASS  gzip -t of the dump`, `Step 5: pass (0 failed checks)`, exit status 0. The dump has 9,374,269 bytes, 914,702,968 bytes uncompressed, 876 lines that start with `` INSERT INTO `PVTypeInfo` ``, and 600000 matches of `('SYN:<digits>','` (a count of `SYN:` alone printed 1,800,000, three per row). Disk use read 64 percent before the insert, 68 after it and 69 after `step 5`. Afterwards, with the appliance stopped, the delete of the names beginning `SYN:` took 6.86 s, the table held the 2 rows `UPG:counter` and `UPG:fixed`, the appliance and the health timer were started again and active, the checkout was clean at the same commit, and the disk read 69 percent (21,404,274,688 of 31,042,023,424 bytes). |

Probes and deviations from the plan, read from the run logs:

- P1, over five firings (08:44Z to 08:46Z): one check lasted 0.021 to 0.150 s. The starts were 31.151, 30.375, 31.000 and 31.000 s apart. The timer started the check 0.35, 0.97 and 0.91 s after its nominal time (the end of the previous check plus 30 s) in the last three firings, so `systemctl show` of the timer gives the nominal time and not the start. The driver therefore predicted the start as the last observed start plus 31 s, after it had read that the last two spacings were 31.000 s within 0.05 s.
- P2, the control run with `--backend mariadb-uds`: `step 5` passed every check, and the timer was stopped 0.099 s after the start mark of the step. The first P2 run (08:47Z) lacked that option in the driver, ran with the default backend `sqlite`, and `step 5` ended `FAIL  dbBackup`; it is not counted, and the control was run again.
- P3: the `typeInfoJSON` of the changing PV has 1,307 bytes (784,200,000 bytes for 600,000 rows), the disk read 62 percent before, `log_bin` is `OFF`, and the sequence engine is available. The plan query `select count(*) from seq_1_to_10` fails with `No database selected`; with the database `archappl` selected it printed 10, and `seq_1_to_600000` printed 600000.
- Plan item 1 does not name the soft IOC. After the guest start it was not running, so the readiness wait would not have found a sample; it was started again with the command of the baseline script of the guest before the first wait. MariaDB, the appliance and the health timer were already active after the guest start.
- The first driver run of T1 stopped in the wait for the predicted start, before `step 5`, because the guest has no Perl module `Time::HiRes`; no stop happened and the attempt is not counted. The driver was rewritten with Bash integer arithmetic. No package was installed.
- The first T2 run (08:56Z): the insert failed with `ERROR 1136` (three values for two columns), no row was added, and the driver went on, so `step 5` passed on a table of 2 rows; it is not counted as T2. The statement was then rehearsed with 3 rows and a rollback, the driver stops before `step 5` when the insert fails or the count is not 600,000, and T2 was run again.

##### Closure Evidence

- Landing, observed 2026-12-11T09:32Z after `git fetch` (`git rev-parse origin/maven` equals `HEAD`): the commit `9fe54736473233a32b505b16d969cd2403f2170d` (the plan) and the commit `493a0864934f449d51ce90d84e396107edb88628` (T1 and T2 with their deviations) are on `origin/maven`. This work changed no other file of the repository.
- T1 and T2 are Pass above: step 5 passed every check when the timer had started the health check that its stop ended (attempt 1 of at most ten; state `failed`, `Result=signal`), and it passed every check with a MariaDB dump of 600,000 added rows (9.115 s; 600,000 rows counted in the dump). The second result is for a table built from copies of one row, not for the database of a site.
- Not covered, as Scope states: a database copied from a site, and a timer interval other than the shipped one.

##### GitHub Projection

Title: Show step 5 with a large dump and with the timer firing at the stop
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M2 - LTS retrieval pre-processing (`pp`)

Origin: 2.0.3 / M2
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The unresolved question is whether retrieval pre-processing on LTS benefits the Default and VerySlow policies enough to justify additional disk usage. `pp` keeps raw data and writes auxiliary pre-calculated files. It is mutually exclusive with `reducedata`, which the other policies use. The decision requires real retrieval patterns and measured disk growth.

##### Scope

- Whether the Default and VerySlow policies gain `pp` on LTS, and with which
  operator and interval.
- `site-template/policies.py.in` and the policy guide, if the answer is yes.

Out of scope: `reducedata` on the other policies; the retrieval API; the
storage filesystem implementation and production storage architecture.

##### Completion Criteria

- After T1 to T3 have run on the archive that the plan builds, a dated decision
  records the measured values and, for each policy, either names the operator
  and interval to add, when the owner accepts the measured values in place of
  the evidence that D4 names, or states that `pp` stays out until an operating
  installation supplies that evidence.

##### Dependencies And Decisions

- D4 requires an operating installation with measured disk growth and real retrieval patterns before deciding whether to use `pp`.
- D5 defers this work on 2026-11-09 because expected use of pp is unknown. The reviewed draft and its required inputs are retained. Further work requires a new dated resumption decision; no runtime test or policy change was executed.
- D7 lifts the deferral of D5 on 2026-12-11 and resumes this work for the Default and VerySlow policies, in the Milestone section. D4 still holds. The decided inputs of 2026-12-11 are in the Implementation Plan, which the owner accepted on 2026-12-11; nothing has run.
- D8 accepts on 2026-12-11 the absolute floor F, the tolerance G and the size of the test of the test contract. The owner accepted the plan with the contract and authorized its implementation on the same day.
- This work concerns policy selection in epicsarchiverap-env; the processing implementation belongs to epicsarchiverap-maven. No implementation plan has been accepted.
- D9 records on 2026-12-14 the fix design this repository agrees with and its consequence for this work. G1 blocks this work from 2026-12-14; resume as Not started.
- D10 records on 2026-12-14 the design the maven project landed and keeps the consequence of D9. G1 is Complete on 2026-12-14, and this work resumes as Not started.
- Closed on 2026-12-14 under D10 without the measured run: `pp` stays off the LTS of the Default and VerySlow policies, and `site-template/policies.py.in` is unchanged. The description of `pp` in the book follows the source release that `SRC_TAG` names, so its alignment is M13 in the Backlog.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-11
Implementation Authorization: 2026-12-11
Superseded Plan Artifacts: none

**Measured question.** Decide separately for Default and VerySlow whether the actual long-range processed queries justify LTS pre-calculation. Raw query speed is a control, not an expected benefit. The current policy template puts neither `pp` nor `reducedata` on these LTS URLs; other policies remain outside this work.

**Source premise.** Recheck the exact tested appliance revision before execution. At inspected source `e0a8e66ed09e840ab8ed67dae81b25474605db08`, `PlainPBStoragePlugin.getDataForPV()` selects the extension of the requested operator, falls back to processing raw files when no matching cached paths exist, and assumes available caches cover the requested partitions. `runPostProcessors()` generates missing/stale files from real raw partitions through ETL. HTTP success, a `pp` parameter or one generated file alone therefore cannot establish use or completeness. These are source observations, not executed performance results.

**Inputs required before plan acceptance and execution.**

- An approved representative query set for each policy: PV class and actual sample rate, operator with its exact interval, fixed closed UTC ranges, PVs per request, observed request frequency/concurrency and endpoint/format. Include normal requests that do not match the proposed `pp` operator. Keep exact operational identifiers in private evidence.
- A real archived baseline covering those ranges and all intersecting partitions, including gaps/boundaries present in actual data. Record source/configuration revisions, raw file membership/hashes, event counts, logical and allocated bytes, observation duration and measured raw growth per day. Short IOC installation evidence cannot substitute for representative long-range LTS data.
- Agreed numerical limits: acceptable retrieval latency and minimum useful improvement, maximum extra bytes/percentage and projected growth, permitted pp-generation time/resource cost, repeat count and the method for comparing statistical results. No policy recommendation is accepted from an invented percentage or a single fast response. The decided inputs below set no speed or disk limit and report absolute values instead.
- An isolated test installation and capacity window, with a concrete restoration method for identical data/configuration before each comparison. Record actual CPU/RAM, filesystem/storage, software, cache procedure and background load. The owner authorized guest use and execution with the Implementation Authorization of 2026-12-11. Production data/configuration remains unchanged.

**Decided inputs of 2026-12-11 (D7).** No operating installation exists, so the archive is built on an isolated guest through the real path: a soft IOC feeds the shipped appliance, and ETL moves the data between the stores. No part of this has run.

- Signals: 100 PVs at 1 Hz, 80 scalars and 20 waveforms (the waveform length is set when the run is prepared). A subset is archived with the VerySlow policy, and some signals have a known function (a counter, a sine) so that an expected mean can be derived from the function.
- Stores: STS `PARTITION_5MIN` and MTS `PARTITION_15MIN`, both with hold 2; the LTS granularity is chosen in the rehearsal between `PARTITION_HOUR` and `PARTITION_DAY`. The results hold for these test partitions and are not production values. The ETL delay is measured in the rehearsal.
- Queries: operator `mean_3600`; fixed closed UTC ranges of 1 hour and 8 hours, and 24 hours only when the signal of 8 hours is weak. Three conditions: no `pp`, `pp=mean_3600`, and a mean computed on the client from the raw samples. First-use and repeated queries are kept apart, and each condition runs five times in alternating order.
- Runs: one rehearsal of about 2 hours, then one measured run of about 9 hours of data, with no rerun.
- Limits: no speed or disk limit is set, because the requirement of the users is unknown. T2 and T3 report absolute values (seconds with median and p95, bytes, generation time) and a unit value per million samples; the assumption that time grows with the samples read is not verified. T1 is pass or fail: every archived raw sample equals a sample that the IOC wrote, the result with `pp` equals the result without `pp`, and the result equals a mean computed independently from the raw samples within a relative tolerance of 1e-9 and an absolute floor that the test contract states.
- The guest. It was requested from the provider of test guests on 2026-12-12T01:05Z with 4 vCPU, 8 GiB and 60 GiB; the provider fixes the guest at 2 vCPU, which is accepted. The guest was created later on 2026-12-12 and its validity was extended on 2026-12-12 to 2026-12-19T00:00Z, the longest the provider allows (7 days). This is a system observation that can change: recheck it with the last event of the guest record that the provider keeps beside the guest disk. D8 accepts the absolute floor F, the tolerance G and the size of the test of the contract below.

**Test contract (2026-12-11).** It is written before the driver, and nothing has run.

- Objective: on the built archive, show whether `pp=mean_3600` on the LTS of the Default and VerySlow policies serves the same data as the store without it and as an independent mean, then report absolute retrieval times and extra disk. Every archived raw sample must equal a sample that the IOC wrote.
- Target and inputs: the isolated guest with the shipped installer, policy rendering, appliance, ETL and retrieval API; the soft IOC of the decided inputs; closed UTC ranges of 1 hour and 8 hours whose edges are bin edges of 3600 seconds. The counter and sine signals are archived with the Default policy, and the soft IOC processes each sine record by a forward link from its counter record and sets the time of the sine record from the counter record, so that both samples of one step carry the same timestamp. The Default policy monitors at a 1 second period and the VerySlow policy scans every 900 seconds, so the archive can hold fewer samples than the IOC wrote, and that count is reported, not judged. No hand-built pp file and no call of an internal function.
- Independent source: a Channel Access monitor log of the same PVs, taken by a client that is not the archiver and started before the feed. Each archived sample is checked against it, and the expected mean is computed from the archived raw samples once they pass that check.
- Verdicts: each T1 check is Passed (all its evidence present and the comparison holds), Failed (a violation observed) or Incomplete (evidence missing or unusable); a confirmed Failed stays visible when other evidence is missing. T2 and T3 checks are Complete or Incomplete, since they report values and set no limit.
- Evidence: every output, exit status and timing is kept in ignored `work/` of this repository, with UTC times and the elapsed time kept separate; exact guest identifiers stay there and out of tracked records.
- Acceptance window: T1 is judged on the measured run. The rehearsal counts only for what it measured. Values hold for the test partitions and are not production values.
- Stop conditions: a gap in the monitor log of a PV makes the checks of that PV Incomplete and the run goes on; a restart of the appliance or guest during the feed is recorded and the affected ranges are named; guest disk use above 70 percent, the same limit as the other guest procedures of this register, or a range whose partitions are not all in the LTS at the cutoff, stops the run. The cutoff is set in the rehearsal from the measured ETL delay and written into the frozen inputs before the measured run.
- Facts to read in the rehearsal before the table is final (hypotheses until read): the ETL pass interval; when pp files appear for a partition that is already in the LTS (on the move, on a later pass, or after the `pp` parameter is added); the timestamp and value form of a bin, and the fill of an empty bin; whether `mean` accepts a waveform, and if not, the waveforms are checked on raw data only and that is recorded as the result for them; how reads of pp files are observed; the LTS granularity; and the method that restores the no-pp state before the baseline is measured.
- Facts read on 2026-12-12 on the guest (observations; the guest policy file carries the `DefaultPP` and `VerySlowPP` branches that add `&pp=mean_3600` to the LTS URL; a policy change reaches only PVs archived afterwards):
  - ETL passes: STS to MTS every 5 minutes, MTS to LTS at hh:10, hh:25, hh:40 and hh:55 UTC; the LTS file of hour H is complete at (H+1):40Z. This matches `book/src/understand/data-journey.md`.
  - pp files: one file `<pv>:<yyyy_MM_dd_HH>.mean_3600` per hour partition, written by the real ETL; the file of hour H appears at (H+1):55Z. For partitions already in the LTS when the `pp` URL was added, all files appeared at the first MTS to LTS pass after the PV was registered again. The file holds a header and one sample at the middle of the hour (hh:30:00.000), 40 bytes, or 67 bytes when the sample carries a connectionChange field.
  - Bin form: the timestamp is the middle of the bin; the response of a range holds one extra leading bin, that of the last event before the range; the first bin of a partial hour can carry `connectionChange`; values are doubles with residue (1799.4999999999998); an empty bin is omitted, not filled; a range with no data returns an empty `data`.
  - `mean_3600` accepts a waveform PV and returns one scalar per bin. Whether that scalar is the mean of all elements was not read.
  - Observation tools on the guest: `auditctl` and `lsof` exist; `strace`, `inotifywait`, `bpftrace` and `perf` do not. `lsof` misses short reads, so the observation of C4 uses an audit rule (`auditctl -w <pp directory> -p r -k <key>`). Shown on 2026-12-12: after a `mean_3600` retrieval the audit log held 11 successful `openat` records of the pp directory with `comm=http-nio-17668` (the retrieval process), and the retrieval itself returned no bins. The rule is runtime only and was deleted after the test. A read by a known command (`cat` as root) left no record in the same test, so the rule is proved for the retrieval process only, and the driver reads the records from `audit.log` by key, not with `ausearch`, which returned no match for the same records.
  - Restore of the no-pp state: a retrieval with `mean_3600` takes the pp files of the LTS when they exist, so the URL alone does not restore the baseline. Shown on 2026-12-12 on a PV that is not used for measurement: `putPVTypeInfo?override=true` with the type info read back by `getPVTypeInfo` and the `&pp=mean_3600` text removed, plus a move of the pp files of the PV to a directory on the same filesystem outside the LTS tree. With the URL changed and the files present the retrieval still returned no bins; with the files moved aside it returned bins computed from raw; putting the original type info back and moving the files back returned the first state (no bins). The restore needs both steps, and the type info with `pp` is kept as a file for the way back.
  - Finding (two defects of the appliance build under test, source-read and shown by executed retrievals, not confirmed by a run of a changed build). Defect 1: `mean_3600` over an LTS range whose partitions all hold pp files returns no bins, while a control PV without pp returns bins. In the source, `PlainPBStoragePlugin.getDataForPV` lists only the cached files when any exist and then leaves `askingForProcessedDataButAbsentInCache` false, so `postProcessor.wrap` is not called, and `DataRetrievalServlet.consolidateEventStream` sends only the consolidated stream that `wrap` builds; the log line `Skipping event stream without a desc for pv ...` marks it. Executed on 2026-12-13 on a PV that is not used for measurement, with files made by the real ETL, range 10:00:00.000Z to 11:59:59.999Z, files present and moved aside: `mean_3600`, `min_3600`, `max_3600`, `std_3600`, `count_3600`, `median_3600`, `mean_900` and `optimized_100` returned no bins with the files present and 2, 2, 2, 2, 2, 2, 8 and 97 bins without them; `firstSample_3600`, `deadBand` and `ignoreflyers_3600_3` returned the same count in both states. Defect 2: cache or raw is chosen once per request, so with the cached file of one of two partitions moved aside the operators that are not consolidated lose that partition silently (`firstSample` 2 to 1, `deadBand` 3437 to 1637, `ignoreflyers` 6873 to 3273); the newest LTS partition lacks its pp file until (H+1):55Z, so a range that reaches it is exposed (the loss in that natural state was not verified). Operators `lastSample`, `firstFill`, `lastFill`, `nth` and `ncount` wrote no pp file, so retrieval is not affected; `caplot_3600` is not a registered name; `flyers_3600_3` wrote no file and the reason was not read. Another observation, content not checked: the `firstSample_3600` pp files of five partitions are about 45 minutes older than their raw file, while the files of every other operator are as new as or newer than raw. The appliance build under test is source commit `0f6d1cca` (tag `2026-11`, built 2026-12-12). The maven session confirmed both defects on its master (`8422e38c`, tracked there as M34 and as maven GitHub issue #99), has scheduled no fix and will notify when it lands. With defect 1 the run of this plan fails C5 and C10 for every consolidated operator including `mean_3600`, and by step 6 of the sequence the benefit of `pp` is invalid; the measured run waits for the fix. The reproduction scripts and their outputs were not kept; the counts above are the record, and the run is repeated on the fixed build. The proofs of the two checkers (expected results, scripts, answers and outputs) are in `tests/pp/proof/pc/` and `tests/pp/proof/pf/`; the observation was reported, not started as work here.
  - Tools proved on existing data without a new long run (2026-12-13): `tests/pp/compare-processed.pl` (C5 to C8) and `tests/pp/check-pp-files.pl` (C3 and C9). Each was run on real controls and with three mutations, with expected results written before the run; every verdict matched, with the corrections recorded in the expected-result files. Branches that no mutation reaches are listed there as unproven.
- Size (D8): one rehearsal, one measured run, no rerun, and 15 checks.
- Absolute floor F (D8): F is 1e-9 times the peak-to-peak range of the declared function of the PV, and 0 for a PV with no declared function, where only the relative tolerance 1e-9 applies. A relative test alone fails on a sine whose exact mean is zero.
- Tolerance G (D8): G is 1e-12 times the peak-to-peak range of the declared function of the sine PV. The sine is computed in double precision from the counter, so the difference to a formula in double precision is far below it.

Check design table. The input column names the distance from the decision boundary; a boundary here is a bin edge, and the quantization is the nanosecond timestamp of a sample, which is assigned to a bin by its whole epoch second.

| Check | Claim and clause | Comparison and tolerance | Input and distance from the boundary | State read and the step that sets it | Expected value source |
| --- | --- | --- | --- | --- | --- |
| C1 | The tested objects are identified | Each value is read from the object; an unread value is marked unconfirmed and C1 is Incomplete | none | Read at run start, before the feed | The objects: source tag, environment commit, appliance build, rendered LTS URLs of both policies |
| C2 | Every archived raw sample equals a sample that the IOC wrote (operators.md: the raw file is kept) | Each archived sample has a monitor-log sample with the same timestamp, rounded to the nearest microsecond as `camonitor` rounds, and an exactly equal value; the archived and logged counts per PV and range are reported; a waveform needs a warm-up of about 1000 s of the IOC before the feed, and a PV without that warm-up is Incomplete | Range edges are bin edges; a sample on an edge belongs to the bin of its own whole second on both sides | Raw retrieval after the data is in the LTS; the wait step ends when the listing shows the partitions in the LTS | Monitor log |
| C3 | The ranges are served from the LTS and, with `pp`, every partition holds a current file of exactly `mean_3600` (operators.md: a store answers from files only when the range holds a file of that operator) | Pp condition: one file per partition of the range; baseline: none | Partition list derived from the range and the LTS granularity | Directory listing taken at query start, after the step that waits until the pp file of the last hour of the range exists, which is at (H+1):55Z for hour H, plus a margin written in the frozen inputs | The partition list derived from the range |
| C4 | The retrieval process reads the pp files in the pp condition and none in the baseline | Observed reads of the files over the query window | none | An audit rule on the `.mean_3600` files, added before the pp query by the driver and read after it; the rule is first shown on a file that is read by a known command | The observation itself |
| C5 | The result with `pp` equals the result without it | Same bin count, exact bin timestamps, values within relative 1e-9 plus F; the extra leading bin counts as a bin, and an omitted empty bin is omitted on both sides | One query per PV and range; every bin whole | Both queries run after C3, in the frozen order; C4 reads its observation of the pp query | The result of the store without `pp` |
| C6 | The result equals the mean of the archived raw samples of each bin (operators.md: bin = whole epoch seconds divided by the width) | Each returned bin value within relative 1e-9 plus F of the raw mean of that bin; judged only for PVs whose C2 passed; a bin the response omits is not judged, and the extra leading bin is judged against its own raw samples; a waveform is compared as a scalar only after the meaning of the scalar is read, else it is checked on raw data only | Whole-second bin edges against nanosecond sample times; samples assigned by whole second | Raw retrieval of C2 | Mean of the archived raw samples of the bin, computed by a script that does not call the operator |
| C7 | Counter signal: the bin mean is exact (signal accuracy) | Relative 1e-9; F is 0; a bin is judged only when its archived counter values step by exactly 1 and the other bins are counted | Counter steps by exactly 1 | Raw counter check, then the bin | (first + last) / 2 of the archived counter values of the bin, an arithmetic series |
| C8 | Sine signal: archived values equal the function (signal accuracy) | Each value within G of the formula; a sine sample without a paired counter sample is counted and not judged | Period is a whole number of seconds | Pair rule: the archived counter sample with exactly the timestamp of the sine sample | The formula of the soft IOC applied to the paired counter value |
| C9 | Generating pp files leaves the raw files unchanged | SHA-256 of every raw file before and after, equal | none | Hashes taken at the end of the feed and after the ETL pass of C3 | The hashes before |
| C10 | With one pp partition unavailable on a separate copy, the answer is complete and equal, or an explicit error, never partial data | Complete equal result, or an error status | One partition of the range | Copy made and the file removed by the driver before the query; restored after | Result of C5 |
| C11 | T2: absolute retrieval times and unit value (seconds per million samples read) | Report median, p95, errors, timeouts of 5 runs per condition, range, first-use and repeated | Three conditions; ranges of 1 and 8 hours | Read only after C5 and C6 pass | The measured values; no limit |
| C12 | T2: the schedule and cache procedure ran as frozen | Executed order and cache steps equal the frozen list | none | Frozen list written before the first timing | The frozen list |
| C13 | T3: bytes of raw and pp files, logical and allocated | Report both sizes before and after generation | All operators and partitions retained | Taken before and after the ETL pass of C3 | The measured values; no budget |
| C14 | T3: time, CPU and I/O of the pp generation | Report elapsed time of the ETL pass and process usage | none | Start and end from the appliance log and the process record | The measured values; no budget |
| C15 | T3: growth per day projected from the window | Report the rate with its extrapolation limits | Window of about 9 hours; proportional growth is assumed, not verified | Computed from C13 and the window | The measured values |

**Implementation sequence (authorized 2026-12-11).**

1. Take the decided inputs first; no threshold is proposed. Freeze the actual query list, operators, data hashes, comparison tolerances, repetition/order schedule and cache conditions in the private run inputs before timing. Pin the real environment/appliance commits and use the shipped installer, policy rendering, ETL and retrieval API; never substitute a hand-built pp file or call an internal function in place of the appliance path.
2. Establish a no-pp baseline and an isolated pp candidate with identical real raw partitions and metadata. Restore the same baseline before each condition; allow only the declared LTS pp parameter to differ. Generate the candidate files through real ETL, verify every required partition is current, and observe actual pp-file reads by the installed retrieval process. Keep raw data present and hash-identical in both conditions.
3. Compare the same processed query results before interpreting timings: timestamps, values/statistics, gaps, alarm/status fields where returned, and boundary behavior. Compare raw queries too to establish raw-data preservation. Keep the exact normalization/tolerance rule fixed in advance. Include a candidate with one real pp partition temporarily unavailable on a separate test copy; require either complete equivalent results or an explicit unusable result, never accept silent partial data as a speed gain. Preserve the fault and restoration evidence.
4. Measure end-to-end response time and returned size for the identical query schedule, alternating baseline/candidate order to limit drift. Report each raw observation plus median and p95, repeat count, variability and timeouts/errors. Report first-use and repeated-query results separately with the actual cache procedure; do not claim a cold cache without observing or controlling it. No concurrency, source, dataset or cache change may be hidden inside a comparison.
5. Measure logical and allocated raw/pp bytes before and after real pp generation, elapsed generation time, CPU/I/O and raw/pp daily growth over the declared observation window. Include all generated operators/partitions and retained files. Project cost for the declared retention/PV population using the measured ratios; state extrapolation limits. Short-term sample retention is not evidence for LTS growth.
6. Decide per policy from the measured absolute values, the workload that the decided inputs declare and the rule of the Completion Criteria: adopt a specified operator/interval, retain the current no-pp policy, or leave the decision unresolved with the missing observation named. A functional mismatch, incomplete pp coverage or unproven pp use invalidates a performance benefit. Only a separately accepted implementation decision changes `site-template/policies.py.in` and its guide; then verify real rendering and the installed policy against that decision.

The rehearsal-level executions and the proof of the two tools are recorded above; the measured run has not been executed and no Verification Result below is observed. The query set, the baseline archive and the isolated execution target are decided inputs of 2026-12-11, and the archive is built on the guest, so none of them is an observed fact yet; no threshold is set. Planning review on 2026-11-09 checked the actual policy template, pinned source premises, four consecutive pending test labels and separate execution authority, and found no remaining correction to that draft; the decided inputs of 2026-12-11 are not part of that review. The owner accepted the plan and authorized its implementation on 2026-12-11; that authorizes the guest request, the rehearsal and the measured run of the test contract, and no policy change or production change.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Data correctness and exposure | Real ETL creates pp files from the frozen raw archive; query the same ranges with and without pp, observe file reads, compare processed/raw results and the missing-pp-partition control | Approved isolated installed appliance; identical real archive baseline | Complete current coverage and actual pp use are proven; every archived raw sample equals a sample that the IOC wrote; equivalent results meet the fixed comparison rule and an independent mean from the raw samples; partial data is never accepted; raw files remain unchanged |
| T2 | Retrieval performance | Replay the frozen representative query schedule in alternating order with fixed cache/load conditions; retain every result, timing, size and failure | Same installation and dataset; separate first-use and repeated-query conditions | Absolute times (median, p95, errors, timeouts) of the three conditions are reported for each range and for first-use and repeated queries, with a unit value per million samples; no limit applies because the requirement of the users is unknown, and timings are read only after T1 passes |
| T3 | Storage and generation cost | Measure raw/pp logical and allocated bytes, actual pp-generation time/CPU/I/O and daily growth; project only to the declared retention/PV population | Same complete raw/pp partition set and agreed observation window | Extra disk and generation costs are reported as absolute values, and no budget applies; extrapolation limits are recorded |
| T4 | Policy decision and conditional delivery | Evaluate T1-T3 per policy; retain no-pp or specify operator/interval; render and inspect the installed policy only after separate change authorization | Canonical decision and, if approved, isolated policy deployment | A dated evidence-based decision closes each policy; no adoption is inferred from timing alone or unresolved inputs |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Guest requested 2026-12-12T01:05Z | Waived by D10 | none |
| T2 | Not run | Guest requested 2026-12-12T01:05Z | Waived by D10 | none |
| T3 | Not run | Guest requested 2026-12-12T01:05Z | Waived by D10 | none |
| T4 | Not run | Decision inputs not supplied | Waived by D10 | none |

##### Closure Evidence

- 2026-12-14: closed under D10 (Decision Date 2026-12-14) without the measured run. Waived checks: T1, T2, T3 and T4; with the fixed source no retrieval reads a `pp` file, so there is no benefit to measure. Decision for both policies: `pp` stays off the LTS of the Default and VerySlow policies.
- 2026-12-14: G1 Complete (`f45797ed` on master of the maven project, workflow run 49419384384 successful).
- 2026-12-14: this repository built `f45797ed` with its Make rules on the author's host, `make SRC_PATH=work/tmp/src-f45797ed SRC_TAG=f45797ed clone update build.mvn`: rc 0, `BUILD SUCCESS`, the four WARs named `aa-20261215-f45797ed-<component>.war`, and no `pp=` entry in the `policies.py` of the sites `als`, `default` and `tests` of that source. `SRC_TAG` stays `2026-11`.

##### GitHub Projection

Title: LTS retrieval pre-processing
Labels: enhancement
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### G1 - The maven project chooses the design of the fix of the pp cache retrieval defects and lands the fix

Origin: 2.0.3 / G1
GitHub Issue: none in this repository; the maven project tracks the defects as its GitHub issue #99
Status: Complete

##### Summary

The two `pp` cache retrieval defects that M2 found (Finding under the test contract of M2) are in the fork. The maven session is responsible: its owner chooses between computing consolidated operators from raw data and reading their cache files per partition, and the maven session writes the test and the fix. A separate maven item covers the ETL that leaves the last bin of each run out of the cache files. M2 waits for this gate.

##### Completion Criteria

- The maven session names the design its owner chose and, for that design, the fixed commit on its master with the test of the defects passing, and says whether the ETL item is in that commit.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-14 | Pending: design chosen, fix not landed | The maven session reported that its owner chose, as the final design, to compute operators with a consolidated event stream from the raw files and neither read nor write their cache files, with an ETL warning and a documentation note, and to read the cache files of `firstSample`, `deadBand` and `ignoreflyers` per partition with raw data where one is missing. Not in that fix: removal of consolidated cache files a store already holds, and the cause of the older `firstSample_3600` files. No fixed commit yet. |
| 2026-12-14 | Pending: design replaced | The maven session reported that its owner replaced that design: no operator reads or writes a cache file, the ETL logs one warning per store name and operator, cache files an earlier build wrote are not read and leave the store with their partition, and the Default policy of the fork loses its `pp` entries. |
| 2026-12-14 | Complete | The maven session named the fixed commit `f45797ed` "Compute every retrieval operator from the raw data, not from pp files" and the test `RetrievalCachedPostProcessorTest`, which passes at it and fails before it. Rechecked with `gh api repos/jeonghanlee/epicsarchiverap-maven/compare/f45797ed...master` (identical) and `gh run view 49419384384 -R jeonghanlee/epicsarchiverap-maven` (completed, success, head `f45797ed4baa`). The ETL item is moot, since no cache file is written or read. Open on their own in the maven project: issues #100 and #101. |

##### Closure Evidence

- 2026-12-14: fixed commit `f45797ed` on master of the maven project, its workflow run 49419384384 successful; design recorded in D10.

## Backlog

One row is unassigned. Backlog rows are excluded from the release tally.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Documentation | M13 | Align the book's description of `pp` with a source release that computes every operator from raw data | Milestone | Conditional | No | D10 | Condition: `SRC_TAG` moves to a source release that contains `f45797ed`. Then the book describes `pp` as that release behaves; [detail](#m13---align-the-books-description-of-pp-with-a-source-release-that-computes-every-operator-from-raw-data) |

### Backlog Details

#### M13 - Align the book's description of `pp` with a source release that computes every operator from raw data

Origin: 2.0.3 / M13
Identity History: none
GitHub Issue: none
Status: Conditional

##### Summary

`book/src/configure/policy-parameters.md` says that `pp` operators are computed and cached during ETL and that retrieval uses the cached copy on an exact match. That holds for the source release `2026-11` that `SRC_TAG` names. From `f45797ed` of the maven project on, retrieval computes every operator from the raw files, ETL writes no `pp` file and logs a warning, and cached files of an earlier build leave the store with their partition.

##### Scope

- The section on `pp` and the `pp` and `reducedata` sentences of `book/src/configure/policy-parameters.md`, and any other book page that states that `pp` files are read or written.

Out of scope: the choice and the change of `SRC_TAG`; `site-template/policies.py.in`, which has no `pp` entry.

##### Completion Criteria

- Condition (named 2026-12-14): `configure/RELEASE` sets `SRC_TAG` to a source release that contains `f45797ed`. When it is observed, this row moves to Not started.
- The book states what that release does with a `pp` parameter, read from its source and its book.

##### Dependencies And Decisions

- D10 records the design that `f45797ed` carries.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Read the handling of `pp` in the source release that `SRC_TAG` names and the matching page of its book.
2. Rewrite the `pp` text of the book to match.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Documentation | Compare each changed sentence with the source and the book of the release that `SRC_TAG` names | The checkout at the commit that changes `SRC_TAG` | Every changed sentence holds for that release |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | The checkout at the commit that changes `SRC_TAG` | Pending | none |

##### Closure Evidence

- none

##### GitHub Projection

Title: Align the book's description of pp with the source release
Labels: documentation
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

## History

| Reset Date | Prior State Commit |
| --- | --- |
| 2026-12-08 | c8258c5867d2dc4d50f6ea40259a0134f35c8764 |
