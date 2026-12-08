# Work Register

Release line: 2.0.2
Milestone index: 2.0.2
Canonical path: `docs/milestone-2.0.2.md`
Canonical branch or ref: maven
Git upstream: origin/maven
Remote tracker: jeonghanlee/epicsarchiverap-env; no GitHub milestone 2.0.2 and no open issue (observed 2026-12-03 via `gh api repos/jeonghanlee/epicsarchiverap-env/milestones?state=all` and `gh issue list --state open`)

Next session entry point: in `docs/milestone-2.0.2.md`, the plans of M1, M2 and M3 are accepted and their implementation is authorized (2026-12-03). M2, M6, M7 and M8 are Complete. The plan of M4 names M7 since D7 and is accepted and its implementation is authorized (2026-12-04). Every commit, push, tag and release object keeps its own authority. The tag `2026-11` exists in jeonghanlee/epicsarchiverap-maven (G1 Complete, observed 2026-12-06T22:40Z), so M1 is Complete: its checks T1 to T4 passed and its change is on `origin/maven` as `3b315d0` (observed 2026-12-07T08:10Z). M8, the 903-PV day run on the version commit of the source release `2026-11`, was taken on 2026-12-05 (D8) and is Complete: the window ran from the registration at 2026-12-05T10:40:00Z to the last cycle at 2026-12-06T10:40:35Z, every check passed (T1 to T4 Pass), the record `docs/reports/soak-903pv-20261205.md` with its results folder is on `origin/maven`, and the requesting session holds the response. M3 is Complete: its checks T1 and T2 passed and its change is on `origin/maven` as `c4556cf` (observed 2026-12-07T08:36Z). M4 is Complete: the version change `a477b3f`, the annotated tag `2.0.2` and the GitHub release 2.0.2 exist on `origin` (2026-12-07), and Release Verification 1 to 7 passed, so the release 2.0.2 is released. No work row of the release is open and no next release line exists (D10); the Backlog holds M5 (Deferred), M9 (Complete) and M10 (Not started); the next work starts when the owner names a line, and its canonical document is then created through `milestone-tracking`. The state before the reset of 2026-12-03 is the commit named under History.

## Milestone

Assigned work: 7 M rows and 2 G rows. Complete 9. No row is Ready.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Source | G1 | Source tag 2026-11 exists | External gate | Complete | No | | The tag `2026-11` is published in jeonghanlee/epicsarchiverap-maven; [detail](#g1---source-tag-2026-11-exists) |
| Source | M1 | Select the source tag 2026-11 | Milestone | Complete | No | G1, D4 | `SRC_TAG` is `2026-11`, the generated pages match the source at that tag, and the local suite passes; [detail](#m1---select-the-source-tag-2026-11) |
| Documents | M2 | Complete the changelog since 2.0.1 | Milestone | Complete | No | | `[Unreleased]` of `CHANGELOG.md` holds every change since `2.0.1` that a user of the repository sees; [detail](#m2---complete-the-changelog-since-201) |
| Documents | M3 | Update the statements that name the default source tag | Milestone | Complete | No | M1 | No hand-written statement names `2026-10` as the default of `SRC_TAG`; [detail](#m3---update-the-statements-that-name-the-default-source-tag) |
| Configuration | M6 | Set the pvAccess environment of the instances | Milestone | Complete | No | D6 | `archappl.conf` carries eight pvAccess variables with `EPICS_PVA_ENABLE_IPV6=NO` and an IPv4-only `EPICS_PVAS_INTF_ADDR_LIST`, and an installed appliance starts its pvAccess servers and archives a PV over pvAccess on IPv4 only; [detail](#m6---set-the-pvaccess-environment-of-the-instances) |
| Documents | M7 | Name pvAccess in the pages that describe the instance environment | Milestone | Complete | No | D7 | The three book pages that describe the environment of the instances name the pvAccess variables beside the Channel Access ones; [detail](#m7---name-pvaccess-in-the-pages-that-describe-the-instance-environment) |
| Acceptance | G2 | Guest for the 903-PV day run is delivered | External gate | Complete | No | | The requesting session forwards the identity of one fresh guest and its read-only status command, and the guest answers a key login; [detail](#g2---guest-for-the-903-pv-day-run-is-delivered) |
| Acceptance | M8 | Run the 903-PV day run on the version commit of source release 2026-11 | Milestone | Complete | No | G2, D8 | The record of the run with the result of every check is in `docs/reports` on `origin/maven`, and the requesting session holds the response; [detail](#m8---run-the-903-pv-day-run-on-the-version-commit-of-source-release-2026-11) |
| Release | M4 | Release 2.0.2 | Milestone | Complete | No | M1, M2, M3, M6, M7, D3 | The annotated tag `2.0.2` and the GitHub release exist and every Release Verification row is Pass; [detail](#m4---release-202) |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | Leave LTS pre-processing undecided until an operating installation supplies measured disk growth and real retrieval patterns. Production storage architecture is outside the test-environment scope. | 2026-09-21 |
| D2 | Defer the LTS pre-processing work and keep it in the Backlog because the expected use of LTS `pp` is unknown. Retain the reviewed measurement-plan draft and its required inputs. Further work requires a new dated resumption decision. No runtime measurement or policy change is authorized. | 2026-11-09 |
| D3 | The next release of this repository is 2.0.2. Its register replaces the register of the unversioned line by a reset. | 2026-12-03 |
| D4 | The release builds the source at the tag `2026-11` of jeonghanlee/epicsarchiverap-maven. The change of `SRC_TAG` waits for that tag as an external gate. | 2026-12-03 |
| D5 | The assigned work of the release is four rows: the source tag, the changelog, the statements that name the default source tag, and the release itself. | 2026-12-03 |
| D6 | The release also gives the instances eight pvAccess variables through `archappl.conf`: `EPICS_PVA_ADDR_LIST`, `EPICS_PVA_AUTO_ADDR_LIST`, `EPICS_PVA_NAME_SERVERS`, `EPICS_PVA_BROADCAST_PORT`, `EPICS_PVA_SERVER_PORT`, `EPICS_PVA_CONN_TMO`, `EPICS_PVA_ENABLE_IPV6` and `EPICS_PVAS_INTF_ADDR_LIST`. `EPICS_PVA_ENABLE_IPV6` is a Make variable with the default `NO`, and `EPICS_PVAS_INTF_ADDR_LIST` is a Make variable with the IPv4-only default `0.0.0.0 224.0.0.128,1@127.0.0.1`, because the source release `2026-11` does not start its pvAccess servers with `NO` and the default list of the library. The eighth variable was added on 2026-12-04 after M6 / T5 failed with seven. This adds a fifth work row to the four of D5. | 2026-12-04 |
| D7 | The release also names pvAccess in the three book pages that describe the environment of the instances with Channel Access only. This adds a sixth work row. | 2026-12-04 |
| D8 | This repository takes the 24-hour run of 903 PVs that the source repository asks for as the acceptance run of its release `2026-11` before the merge to `master`, and records it in `docs/reports`. The run comes before the source tag `2026-11`. This adds a seventh work row. | 2026-12-05 |
| D9 | The links of `docs/README.md` and `docs/README.interface.md` to the interface pages of the source name the tag `2026-11`, and M3 changes them with the statements of the default source tag. | 2026-12-07 |
| D10 | The release line 2.0.2 closes without a next release line. No canonical document is created until the owner names the next line. | 2026-12-07 |

### Milestone Details

#### G1 - Source tag 2026-11 exists

Origin: 2.0.2 / G1
GitHub Issue: none
Status: Complete

##### Summary

The release of the source repository jeonghanlee/epicsarchiverap-maven is in preparation on its branch `release-2026-11`. The maintainer of that repository publishes the tag `2026-11`. M1 changes `SRC_TAG` only after the tag exists (D4).

##### Completion Criteria

- `git ls-remote --tags https://github.com/jeonghanlee/epicsarchiverap-maven refs/tags/2026-11` prints one tag reference.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-03 | Pending | `git ls-remote` printed the tags `2026-10`, `Ahsoka` and `NewHope` and no tag `2026-11`; the branches `master` and `release-2026-11` were both at `6066b2807e49a5f362c4c9eed7303ee6d5fa3ce6` |
| 2026-12-06T22:40Z | Pass | `git ls-remote --tags https://github.com/jeonghanlee/epicsarchiverap-maven.git refs/tags/2026-11 refs/tags/2026-11^{}` printed the tag object `4c7d29c0cfa912986be8eb8f25c1c8bf475a84df` and the peeled commit `0f6d1ccaf756d2364142134bc539d0109a3cbfa1` |

##### Closure Evidence

- The tag `2026-11` is annotated with the message `Release 2026-11` and peels to the merge commit `0f6d1ccaf756d2364142134bc539d0109a3cbfa1` (observed 2026-12-06T22:40Z with the `git ls-remote` of the row above and the GitHub API read of the tag object). The version commit `86832e17e37ffdc857aa9e9228c1bb82dc5ed7a3` of M8 is 6 commits behind that merge commit, so the tag contains it.

#### M1 - Select the source tag 2026-11

Origin: 2.0.2 / M1
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`configure/RELEASE` sets `SRC_TAG:=2026-10`. The release builds the source at the tag `2026-11` (D4). Two book pages are generated from the source clone: the judgements of the System pages and the storage policy parameters. They are regenerated from the source at the new tag.

##### Scope

- `configure/RELEASE`: `SRC_TAG:=2026-11`.
- `book/src/interface/judgements.md` and `book/src/configure/policy-parameters.md`, regenerated with `bash book/scripts/generate-all.bash`; any other generated page that the run changes.
- The entry of `CHANGELOG.md` under `[Unreleased]` that names the new source tag and the changes of the source that a user of this repository sees.
- A change of this repository that the source at `2026-11` requires for the build, the installation or the local suite.

Out of scope: a change of the source repository; the hand-written statements that name the default tag (M3); the installation on guests (M4).

##### Completion Criteria

- `make -s print-SRC_TAG` prints `2026-11`.
- After `git -C <SRC_PATH> fetch --tags origin` and `make srcupdate`, the source clone is at the commit of the tag `2026-11`. `<SRC_PATH>` is the value that `make -s print-SRC_PATH` prints.
- `bash book/scripts/check-generated.bash` reports no difference and `mdbook build book` succeeds.
- `EXPECTED_BRANCH=maven tests/run-all-tests.bash --local` passes.

##### Dependencies And Decisions

- G1: Complete since 2026-12-06T22:40Z. M1 was Blocked from 2026-12-03 until then and resumes as Not started.
- D4 names the tag and the gate.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-03
Implementation Authorization: 2026-12-03
Superseded Plan Artifacts: none

1. Confirm G1 with `git ls-remote` and record the commit of the tag.
2. Read the commits of the source between the tags `2026-10` and `2026-11` and list those that change the build, the installed files, the configuration that this repository renders, or the files that the book generators read.
3. Set `SRC_TAG:=2026-11` in `configure/RELEASE`. In the existing source clone run `git -C <SRC_PATH> fetch --tags origin`, then `make srcupdate`. `make init` changes nothing when the clone folder exists.
4. Run `bash book/scripts/generate-all.bash` and read the difference of every generated page.
5. Apply a change of this repository that step 2 shows to be required, each with its own check.
6. Add the changelog entry of the source tag.
7. Run T1 to T4.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Source selection | `make -s print-SRC_TAG`; `git -C <SRC_PATH> fetch --tags origin`; `make srcupdate`; then `git -C <SRC_PATH> rev-parse HEAD` against the commit of the tag from `git ls-remote`. `<SRC_PATH>` is the value that `make -s print-SRC_PATH` prints | The author's host, a checkout of `maven` | The value is `2026-11` and the clone is at the commit of the tag |
| T2 | Generated pages | `bash book/scripts/generate-all.bash`, `bash book/scripts/check-generated.bash`, `mdbook build book` with mdBook 0.5.4 | The author's host | The check reports no difference after the regeneration and the build succeeds |
| T3 | Local suite | `EXPECTED_BRANCH=maven tests/run-all-tests.bash --local` | The author's host | Every local phase passes |
| T4 | Build | `make build` | The author's host, with the toolchain of `configure/CONFIG_SITE` | The four WAR files are built from the source at the tag |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-07T07:12Z | The author's host, `maven` checkout | Pass | `make -s print-SRC_TAG` printed `2026-11`; `git -C <SRC_PATH> fetch --tags origin` and `make srcupdate` ran, and `make srcupdate` printed `HEAD is now at 0f6d1cca Merge release-2026-11: Release 2026-11`; `git -C <SRC_PATH> rev-parse HEAD` printed `0f6d1ccaf756d2364142134bc539d0109a3cbfa1`, equal to the peeled commit that `git ls-remote --tags https://github.com/jeonghanlee/epicsarchiverap-maven.git 'refs/tags/2026-11^{}'` printed; `git -C <SRC_PATH> describe --tags` printed `2026-11` |
| T2 | 2026-12-06T23:02Z (build); 2026-12-07T07:09Z (check) | The author's host; mdBook 0.5.4 (`mdbook --version` printed `v0.5.4`) in the container image `jeonghanlee/mdbook@sha256:480b2425d49b1bac977ae1d1c5431594f1aa0ccfa5ac3d54e221ecd89ad96a82` | Pass | `bash book/scripts/generate-all.bash` changed `book/src/configure/variables.md` (the `SRC_TAG` row); `bash book/scripts/check-generated.bash` printed `current` for the five generated pages and exited 0; `mdbook build book` finished without an error |
| T3 | 2026-12-06T23:05Z | The author's host | Pass | The third run of `EXPECTED_BRANCH=maven tests/run-all-tests.bash --local` exited 0. The first run failed on `archive.html`, which references `comm/js/aa/chart/profile.js`, a file that `tests/ui-files.list` did not name. The second run failed on `archViewer.html`, whose `../js/menu.js` `tests/ui-static.bash` did not resolve. Both are repository-side test gaps and are fixed in the same change (`tests/ui-files.list`, `tests/ui-static.bash`) |
| T4 | 2026-12-07T06:56Z | The author's host, the toolchain of `configure/CONFIG_SITE`; `make build` run by the owner with the `sudo` password | Pass | `epicsarchiverap-maven-src/target` holds `aa-20261207-0f6d1cca-mgmt.war` (107770880 bytes), `-engine.war` (107375367), `-etl.war` (107375401) and `-retrieval.war` (107769255), written 2026-12-07T06:56:45Z to 06:56:48Z; the name carries the commit `0f6d1cca` of the tag. The first attempt stopped at `conf.storage` because `sudo` asked for a password |

##### Closure Evidence

- The commit `3b315d0f0ca6251fe2909c1780aa3c51c9bfc992` holds `configure/RELEASE`, the regenerated `book/src/configure/variables.md`, the entry of `CHANGELOG.md`, and the two test files `tests/ui-files.list` and `tests/ui-static.bash`. After `git push`, `git fetch` and `git rev-parse HEAD origin/maven` printed that commit for both (observed 2026-12-07T08:10Z, upstream `origin/maven`).
- T1 to T4 are Pass on the files of that commit. The two test files are changes of this repository that the source at `2026-11` requires for the local suite (Scope, last item).
- `book/src/interface/judgements.md` and `book/src/configure/policy-parameters.md` are unchanged by the regeneration; `book/scripts/check-generated.bash` reports them `current`.

##### GitHub Projection

Title: Select the source tag 2026-11
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M2 - Complete the changelog since 2.0.1

Origin: 2.0.2 / M2
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`maven` holds 126 commits after the tag `2.0.1` (observed 2026-12-03 at `23ba2b0`). `[Unreleased]` of `CHANGELOG.md` holds two entries: Apache Tomcat 9.0.122 and the default of `ARCHAPPL_SAMPLE_BUFFER_MARGIN_SECONDS`. Other changes that a user sees are absent, among them the file `configure/CONFIG_INSTALL.local` that the installers write, the measured heap sizes of the install guide, and the book.

##### Scope

- `CHANGELOG.md`, the section `[Unreleased]`: one entry for every change since `2.0.1` that changes what a user of the repository runs, configures, installs or reads.

Out of scope: the entry of the source tag (M1); the dated heading `2.0.2` (M4); a change of code or of another document; commits that change only tests, the work register or measurement records, unless they change a shipped file.

##### Completion Criteria

- Every commit of `2.0.1..HEAD` that changes a file under `configure/`, `scripts/`, `site-template/`, `Makefile`, `README.md`, `docs/README*.md` or `book/` is either covered by an entry or listed, with the reason why a user does not see it, in the Evidence of M2 / T1.
- Every value that an entry states agrees with the file that sets it.

##### Dependencies And Decisions

- none

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-03
Implementation Authorization: 2026-12-03
Superseded Plan Artifacts: none

1. List the commits of `2.0.1..HEAD` by the shipped paths that they change.
2. For each group of commits, read the difference of the shipped files against `2.0.1` and state the change from the final state, not from the single commits.
3. Write the entries under the headings of the changelog format (`Added`, `Changed`, `Fixed`, `Removed`).
4. Run T1 and T2.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Coverage | `git log --name-only 2.0.1..HEAD` restricted to the shipped paths; map every commit to an entry or to a recorded reason | The author's host | No commit of the shipped paths is unmapped |
| T2 | Truth of the entries | For every entry, read the named variable, file, option or page in the tree, and `git diff 2.0.1 HEAD` of that path | The author's host | Every stated value and name is the one in the tree, and the change exists in the difference |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-03T09:27Z | The author's host, `maven` at `d4c22f6` with the changelog entries uncommitted | Pass | `git log 2.0.1..d4c22f6` restricted to the paths of the Completion Criteria lists 34 commits. Covered by an entry: `45d2076`, `169bf50`, `c4b27bc`, `de8301c`, `ce6142f`, `84e9b44`, `588c7d3`, `0c9b041`, `6049646`, `c902c01`, `2dbcdea`, `c67ddf3`, `f96eed7`, `2baf640`, `d1ca12a`, `54ee5ab`, `5da67a8`, `4a7829e`, `03cd731`, `5feb60d`, `c6b79b3`, `ac05c9a`, `c428110`, `dd6be8e`, `69a0fe7`, `b63ecae`, `177d33f`, `dae10bd`, `2dfdca0`. Not seen by a user: `9576820` (the generated pages no longer hold the path of the checkout that generated them), `de8b53a`, `3c56087` and `d4c22f6` (the link of `README.md` and of `docs/README.vmtests.md` to the work register), `23ba2b0` (`book/PLAN.md`, which is not rendered) |
| T2 | 2026-12-03T16:11Z | The author's host, `maven` at `d4c22f6` with the changelog entries uncommitted | Pass | Each statement of the 23 entries was read against the tree: 32 searches and dry runs of the named rules, options, messages, files and values (among them `make -n db.create DB_BACKEND=sqlite`, the `--help` of the three installers and the non-comment difference of `configure/` and `site-template/` against `2.0.1`). The two entries of the database targets under SQLite were read against `git show 2.0.1:configure/RULES_SQL` and the dry runs `make -n db.secure DB_BACKEND=sqlite` (exit status 2) and `make -n db.conf DB_BACKEND=sqlite` (exit status 0); the entry of the Perl tests against the phase table of `tests/README.md`. The exit status 1 of the refusal of `configure/CONFIG_SITE.local` was read from `tests/README.md` and the book page; the test was not run for this check |
##### Closure Evidence

- Commit `cdf848d05e467880ecedcafbadcd28ae2f1f8590` carries the entries and the records of T1 and T2. Observed 2026-12-03T17:42Z after `git fetch`: `origin/maven` is at that commit, and `git diff` of `CHANGELOG.md` and `docs/milestone-2.0.2.md` between the commit and `origin/maven` is empty.
- Review acceptance: 2026-12-03, a second-person review of the entries and of this closure record left no open finding. No external condition remains.
- No linked issue.

##### GitHub Projection

Title: Complete the changelog since 2.0.1
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M3 - Update the statements that name the default source tag

Origin: 2.0.2 / M3
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Hand-written statements name `2026-10` as the default of `SRC_TAG`: `book/src/index.md`, `book/src/appendix/glossary.md` (two rows), `book/src/build/select-commit.md` (the output of `make -s print-SRC_TAG`) and `docs/README.install.md` (observed 2026-12-03 at `23ba2b0`). After M1 they name a tag that is not the default. A search of 2026-12-07 at `4370d5e` found six more places: `book/src/build/build-wars.md` (an output block), the last paragraph of `book/src/build/select-commit.md`, `book/src/install/reinstall.md`, `book/src/install/appliance.md` (the `Source pin` line of the output of `bash scripts/install-local-sqlite.bash --plan --skip-packages`) and the links of `docs/README.md` and `docs/README.interface.md` to the interface pages of the source at the tag `2026-10`.

##### Scope

- The statements above, and any other hand-written statement of `README.md`, `docs/README*.md` and `book/src` that names the default source tag.
- The output block of `book/src/build/select-commit.md`, taken from a run of the command after M1.
- The output blocks of `book/src/build/build-wars.md` and `book/src/install/appliance.md`, taken from a run after M1, and the links of `docs/README.md` and `docs/README.interface.md` to the interface pages of the source (D9).

Out of scope: the generated pages (M1); `CHANGELOG.md`, whose released sections keep the tag of their release; the release link and the clone command of `README.md` (M4); a statement that cites a source commit as the evidence of a recorded run.

##### Completion Criteria

- A search of `README.md`, `docs/README*.md` and `book/src` for `2026-10` finds no statement about the default of `SRC_TAG`.
- The command of `book/src/build/select-commit.md` prints the output that the page shows.
- `mdbook build book` succeeds and `bash book/scripts/check-generated.bash` reports no difference.

##### Dependencies And Decisions

- M1: the statements change after `SRC_TAG` changes, so that the shown output comes from a run.
- D9 adds the links to the interface pages of the source to the scope.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-03
Implementation Authorization: 2026-12-03
Superseded Plan Artifacts: none

1. Search the hand-written documents for `2026-10` and for statements about the default of `SRC_TAG`.
2. Change each statement to `2026-11`; run `make -s print-SRC_TAG` and copy its output into the page.
3. Run T1 and T2. A second-person pass of the changed passages precedes the commit.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Statements | `grep -rn '2026-10' README.md docs/README*.md book/src`, and a read of every match | The author's host | No match states the default of `SRC_TAG` |
| T2 | Book | `make -s print-SRC_TAG` against the output block of the page; `mdbook build book`; `bash book/scripts/check-generated.bash` | The author's host | The output equals the block, the build succeeds and the check reports no difference |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-07T08:37Z | The author's host, `maven` at `c4556cf` | Pass | `grep -rn '2026-10' README.md docs/README*.md book/src` printed two matches, `date: 2026-10-18` in `docs/README.policies.md` and in `docs/README.DataJourney.md`; both are front matter dates and none states the default of `SRC_TAG` |
| T2 | 2026-12-07T08:34Z (plan); 2026-12-07T08:37Z (other checks) | The author's host; mdBook 0.5.4 in the container image `jeonghanlee/mdbook@sha256:480b2425d49b1bac977ae1d1c5431594f1aa0ccfa5ac3d54e221ecd89ad96a82` | Pass | `make -s print-SRC_TAG` printed `2026-11`, the block of `select-commit.md` and of `build-wars.md`; `bash scripts/install-local-sqlite.bash --plan --skip-packages` exited 0 and printed `Source pin: 2026-11`, and its other lines equal the block of `appliance.md` once the checkout path is `<checkout>`, except four lines about an existing Tomcat that this host adds; `mdbook build book` wrote the book and printed no ERROR; `bash book/scripts/check-generated.bash` printed `current` for every page |

##### Closure Evidence

- The commit `c4556cf5494ba75500c9a2a3d1cfa16820b39896` holds the nine files `book/src/appendix/glossary.md`, `book/src/build/build-wars.md`, `book/src/build/select-commit.md`, `book/src/index.md`, `book/src/install/appliance.md`, `book/src/install/reinstall.md`, `docs/README.install.md`, `docs/README.interface.md` and `docs/README.md`. After `git push`, `git fetch` and `git rev-parse HEAD origin/maven` printed that commit for both (observed 2026-12-07T08:36Z, upstream `origin/maven`).
- The four lines about an existing Tomcat in the output of the installer plan depend on the host and are not in the block of `appliance.md`.

##### GitHub Projection

Title: Update the statements that name the default source tag
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M6 - Set the pvAccess environment of the instances

Origin: 2.0.2 / M6
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The rendered `archappl.conf` carries seven `EPICS_CA_*` variables and no `EPICS_PVA_*` variable (observed 2026-12-04 at `23c7ef1`: no file under `configure/`, `scripts/`, `site-template/` or `Makefile` holds the string `EPICS_PVA`). The pvAccess library of the appliance, `core-pva` 5.0.5, reads 19 settings in the initializer of `org.epics.pva.PVASettings`, each as a Java system property and then as an environment variable. With the default `EPICS_PVA_ENABLE_IPV6` of that library, the pvAccess client of the engine opens an IPv6 UDP search socket beside the IPv4 one. D6 gives the instances eight pvAccess variables and turns IPv6 off by default. The eighth, `EPICS_PVAS_INTF_ADDR_LIST`, names the addresses on which the pvAccess servers of `mgmt` and `retrieval` listen; its default in the library names IPv6 addresses, and with them and `EPICS_PVA_ENABLE_IPV6=NO` both servers fail to start.

##### Scope

- `configure/CONFIG_EPICSENV`: the variables `EPICS_PVA_ADDR_LIST`, `EPICS_PVA_AUTO_ADDR_LIST`, `EPICS_PVA_NAME_SERVERS`, `EPICS_PVA_BROADCAST_PORT`, `EPICS_PVA_SERVER_PORT`, `EPICS_PVA_CONN_TMO`, `EPICS_PVA_ENABLE_IPV6` and `EPICS_PVAS_INTF_ADDR_LIST`, each with a description. `EPICS_PVA_ENABLE_IPV6` defaults to `NO` and `EPICS_PVAS_INTF_ADDR_LIST` to `0.0.0.0 224.0.0.128,1@127.0.0.1`, the IPv4 part of the default of the library; the other six default to the value that the library uses when the variable is absent (empty, `YES`, empty, 5076, 5075, 30).
- `site-template/archappl.conf.in` and the rule `conf.archappl` of `configure/RULES_PROPERTIES`: the eight lines, rendered like the `EPICS_CA_*` lines.
- The generated page `book/src/configure/variables.md`, one entry under `[Unreleased]` of `CHANGELOG.md`, and one check of the rendering in phase 1 of the local suite with its line in `tests/README.md`.

Out of scope: the other 11 settings of the library (beacon, buffer size, array formatting, server broadcast port, TLS), which a site sets in `config.d`; a value for one instance only that a reinstall keeps; a change of the source repository.

##### Completion Criteria

- `make conf.archappl` with the shipped configuration writes the eight variables with their defaults to `archappl.conf`, and a value from `../CONFIG_EPICSENV.local` or the Make command line replaces a default.
- Each of the eight names is read by `org.epics.pva.PVASettings` of the `core-pva` jar in the built engine WAR.
- On an installed appliance with the shipped defaults the four JVMs hold the eight variables in their environment, the pvAccess sockets of the engine JVM are IPv4 only, the journal of the service holds no exception of a pvAccess servlet, the pvAccess services of `mgmt` and `retrieval` answer, and a PV served over pvAccess is archived and retrieved.

##### Dependencies And Decisions

- D6 names the eight variables, the two defaults that differ from the library and the release.
- The eight variables reach all four JVMs, because `archappl.conf` is common to the instances. With the defaults, the pvAccess servers of `mgmt` and `retrieval` listen on IPv4 only.
- The default `EPICS_PVAS_INTF_ADDR_LIST` of the library is `0.0.0.0 [::] 224.0.0.128,1@127.0.0.1 [ff02::42:1],1@::1`. With it and `EPICS_PVA_ENABLE_IPV6=NO`, both servlets throw `Must have IPv6 enabled for IPv6 address!` at start (observed 2026-12-04T08:47Z on the guest of T5 under the plan of seven variables). The source release `2026-11` does not change this; the owner of the source repository moved the fix to the release after it (2026-12-04). The issue of the source repository is jeonghanlee/epicsarchiverap-maven#91 (observed open 2026-12-04T18:16Z with `gh issue view`).
- Observed 2026-12-04T08:56Z on the guest of T5, with `EPICS_PVAS_INTF_ADDR_LIST="0.0.0.0 224.0.0.128,1@127.0.0.1"` in `config.d` beside the seven variables: no servlet exception in the journal after the restart, `pvinfo` reaches `pvaMgmtService` and `pvaDataRetrievalService`, and the PV is archived and retrieved. This trial chose the default of the eighth variable; it is not a result of T5.
- A site that sets `EPICS_PVA_ENABLE_IPV6=YES` and wants its pvAccess servers on IPv6 sets `EPICS_PVAS_INTF_ADDR_LIST` as well.
- The rows of Verification Results were observed under the current plan on 2026-12-04 from 16:11Z; they replace the rows of the plan of seven variables.
- This work does not depend on the source tag `2026-11`. M4 / Integrated Verification repeats T1 after M1, because another tag can carry another version of the library.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-04
Implementation Authorization: 2026-12-04
Superseded Plan Artifacts: the plan of seven variables, accepted and authorized on 2026-12-04 and never committed; its T5 failed (observed 2026-12-04T08:47Z on the guest of T5 under the plan of seven variables), and its seven variables are part of the change of the current plan; the T5 method of the plan of eight variables before the owner limited the search of `pvinfo` to the guest on 2026-12-04, whose run of 16:26Z failed because another appliance on the test network answered the same names

1. Add the eight variables and their descriptions to `configure/CONFIG_EPICSENV` after the `EPICS_CA_*` block; the description of `EPICS_PVA_ENABLE_IPV6` names the IPv4-only server list. T1 closes the names.
2. Add the eight lines to `site-template/archappl.conf.in` and the eight substitutions to the rule `conf.archappl`. T2 closes the rendering.
3. Add the check of the rendering to phase 1 and its line to `tests/README.md`. T2 and T4 close it.
4. Generate `book/src/configure/variables.md` again with `bash book/scripts/generate-all.bash`. T3 closes it.
5. Write the entry of `CHANGELOG.md` for the eight variables.
6. Run T5 on a Debian 13 guest that the shipped SQLite installer installed from the changed checkout, with an empty `config.d`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Names | `javap -p -c` of `org.epics.pva.PVASettings` from the `core-pva` jar under `WEB-INF/lib` of the built engine WAR; search the initializer for each of the eight names | The author's host with the source built at the selected `SRC_TAG` | The initializer loads each of the eight names as a string constant |
| T2 | Rendering | One check in phase 1: `make conf.archappl` with the shipped defaults, then with `EPICS_PVA_ENABLE_IPV6=YES` on the Make command line. One mutation: without the substitution of `@EPICS_PVA_ENABLE_IPV6@` in the rule, the check fails | The author's host, a scratch copy of the checkout | The rendered file holds the eight lines with the defaults, then `EPICS_PVA_ENABLE_IPV6=YES`; the mutated copy fails the check |
| T3 | Generated pages | `bash book/scripts/check-generated.bash`; `mdbook build book` | The author's host | No difference and a successful build |
| T4 | Local suite | `EXPECTED_BRANCH=maven tests/run-all-tests.bash --local` | The author's host | Every local phase passes |
| T5 | Installed appliance | One guest, the appliance installed by the shipped SQLite installer from the changed checkout, `config.d` empty, two starts. Start 1 with the defaults: read the eight variables from `/proc/<pid>/environ` of the four JVMs; list the UDP sockets of the engine, `mgmt` and `retrieval` JVMs with `ss -H -u -a -n -p`; search the journal of the service since the start for an exception of a pvAccess servlet; ask `pvaMgmtService` and `pvaDataRetrievalService` with `pvinfo` 10 times each, the search of `pvinfo` limited to the address of the guest (`EPICS_PVA_AUTO_ADDR_LIST=NO` and `EPICS_PVA_ADDR_LIST`), because another appliance on the test network serves the same names; archive a PV that an EPICS 7 soft IOC on the guest serves over pvAccess (name with the prefix `pva://`) and retrieve its samples. Start 2 with `EPICS_PVA_ENABLE_IPV6=YES` in `config.d`: list the UDP sockets of the engine JVM again | A Debian 13 guest with EPICS 7 for the soft IOC and `pvinfo` | Start 1: the eight variables in all four JVMs; the socket of the pvAccess search port 5076 in each of the three JVMs is bound to `0.0.0.0`; no servlet exception; each service answers 10 of 10; samples retrieved. Start 2: the socket of port 5076 in the engine JVM is bound to `*`, which shows that the socket check can fail |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-04T16:11Z | The author's host, `maven` at `23c7ef1` with the change uncommitted; the source built at the tag `2026-10` | Pass | `core-pva-5.0.5.jar` under `WEB-INF/lib` of the built engine WAR: the initializer of `org.epics.pva.PVASettings` loads each of the eight names once as a string constant |
| T2 | 2026-12-04T17:10Z | The author's host, `maven` at `23c7ef1` with the change uncommitted | Pass | The five lines of the check P1.29 in the log of the run of T4: the eight defaults, the override `EPICS_PVA_ENABLE_IPV6=YES`, and the rule without the substitution, which the check sees |
| T3 | 2026-12-04T17:07Z | The author's host, `maven` at `23c7ef1` with the change uncommitted | Pass | `bash book/scripts/check-generated.bash` and `mdbook build book` both ended with exit status 0 |
| T4 | 2026-12-04T17:10Z | The author's host, `maven` at `23c7ef1` with the change uncommitted | Pass | `EXPECTED_BRANCH=maven tests/run-all-tests.bash --local` ended with exit status 0: `Phase 1: Logic (passed=285 failed=0)` and `Phase 2: Build wrapper (passed=14 failed=0)` |
| T5 | 2026-12-04T16:50Z | A Debian 13.7 guest (2 vCPU, 4 GiB) that held an installation of the superseded plan, `maven` at `23c7ef1` with the change applied as a patch, the shipped SQLite installer run again with `--yes --tomcat existing`, the source at the tag `2026-10`, EPICS Base 7.0.10 for the soft IOC and `pvinfo` | Pass | Start 1 with the defaults and an empty `config.d` (16:47Z): the four JVMs hold the eight variables; the socket of port 5076 is bound to `0.0.0.0` in the engine, `mgmt` and `retrieval` JVMs; the journal since the start holds no servlet exception; `pvaMgmtService` and `pvaDataRetrievalService` each answered 10 of 10 with the search limited to the guest; `pva://M6:PVA:Counter` is `Being archived` with `usePVAccess` true and 61 samples of the last 60 seconds are retrieved. Start 2 with `EPICS_PVA_ENABLE_IPV6=YES` in `config.d` (16:49Z): the engine socket of port 5076 is bound to `*`, so the socket check can fail; both services answered 10 of 10 and the PV is archived. The earlier run of 16:26Z with an unlimited search failed, because another appliance on the test network answers the same two names: a packet capture showed one reply from the guest and two from that host for each search, and `pvinfo` timed out when a reply of that host came first |

##### Closure Evidence

- Commit `213a99ba1a26a452236c8748f7dc95a9439a782b` carries the eight variables, the check, the pages and the records of T1 to T5. Observed 2026-12-04T17:29Z after `git fetch`: `origin/maven` is at that commit, and `git diff` of the eight paths of the commit between the commit and `origin/maven` is empty.
- Review acceptance: 2026-12-04, two second-person passes of the change and one of this closure record. The owner accepted every finding above the floor of the first two, and each was applied before the commit; the text after the last application had no further pass. The pass of this closure record left no finding above the floor. No external condition remains.
- T1 and T5 ran before the findings of the review were applied. The files that the guest of T5 tested differ from the commit only in the description comment of `EPICS_PVAS_INTF_ADDR_LIST` in `configure/CONFIG_EPICSENV`; `configure/RULES_PROPERTIES`, `site-template/archappl.conf.in` and `tests/phase1-logic.bash` are identical.
- No linked issue.

##### GitHub Projection

Title: Set the pvAccess environment of the instances
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M7 - Name pvAccess in the pages that describe the instance environment

Origin: 2.0.2 / M7
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Since M6 the rendered `archappl.conf` carries eight pvAccess variables. Three hand-written book pages describe the environment of the instances with Channel Access only (observed 2026-12-04 at `d95a504`): `book/src/understand/components.md` lists what `archappl.conf` holds and ends with the `EPICS_CA_*` settings; `book/src/understand/site-changes.md` sends the Channel Access settings of a site to `../CONFIG_EPICSENV.local`; `book/src/configure/runtime-environment.md` shows `config.d` with a Channel Access example and does not say where a pvAccess setting goes.

##### Scope

- `book/src/understand/components.md`: the list of what `archappl.conf` holds names the pvAccess settings.
- `book/src/understand/site-changes.md`: the sentence about `../CONFIG_EPICSENV.local` names the pvAccess settings beside the Channel Access ones.
- `book/src/configure/runtime-environment.md`: one or two sentences that `config.d` replaces a pvAccess variable of `archappl.conf` and holds a setting of the pvAccess library that `archappl.conf` does not carry.

Out of scope: `docs/README.install.md`, whose acquisition procedure uses a Channel Access IOC; the reports under `docs/reports/` and the earlier registers, which are records; a new page; a new shown command or configuration sample that needs a run on a guest; the generated page `book/src/configure/variables.md` (M6).

##### Completion Criteria

- Each of the three pages names pvAccess in the passage that describes the environment of the instances, and each new statement matches the shipped files.
- `mdbook build book` succeeds and `bash book/scripts/check-generated.bash` reports no difference.

##### Dependencies And Decisions

- D7 names the three pages and the release.
- The statements rest on the shipped files and on the records of M6: `site-template/archappl.conf.in` holds the eight lines; `configure/CONFIG_EPICSENV` includes `CONFIG_EPICSENV.local`; M6 / T5 records that `EPICS_PVA_ENABLE_IPV6=YES` in `config.d` changed the pvAccess socket of the engine JVM against the `NO` of `archappl.conf`. The trial recorded under M6 shows that `EPICS_PVAS_INTF_ADDR_LIST`, which only `config.d` held at that time, let the pvAccess servers of `mgmt` and `retrieval` start.
- The pages get no entry of their own in `CHANGELOG.md`; they describe the change of the pvAccess entry.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-04
Implementation Authorization: 2026-12-04
Superseded Plan Artifacts: none

1. Change the three passages. T1 closes the statements.
2. Run T2. A second-person pass of the changed passages precedes the commit.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Statements | A read of each changed passage against `site-template/archappl.conf.in`, `configure/CONFIG_EPICSENV`, the loader `scripts/archappl-config.bash` and the Verification Results of M6; `grep -n -i -E 'pvaccess\|EPICS_PVA'` of the three pages | The author's host | Each of the three pages has a match in the changed passage, and each new statement is true of the named file or record |
| T2 | Book | `mdbook build book`; `bash book/scripts/check-generated.bash` | The author's host | The build succeeds and the check reports no difference |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-04T19:49Z | The author's host, `maven` at `d95a504` with the change uncommitted | Pass | Each of the three pages has one match in its changed passage. `site-template/archappl.conf.in` holds eight lines that begin with `EPICS_PVA_` or `EPICS_PVAS_`; `configure/CONFIG_EPICSENV` includes `../CONFIG_EPICSENV.local` after the eight defaults; M6 / T5 records that `EPICS_PVA_ENABLE_IPV6=YES` in `config.d` changed the pvAccess socket of the engine JVM, and the trial recorded under M6 that `EPICS_PVAS_INTF_ADDR_LIST`, held only by `config.d`, let the pvAccess servers of `mgmt` and `retrieval` start |
| T2 | 2026-12-04T19:49Z | The author's host, `maven` at `d95a504` with the change uncommitted | Pass | `mdbook build book` and `bash book/scripts/check-generated.bash` both ended with exit status 0 |

##### Closure Evidence

- Commit `9135bcbbdb9cc75382bf9e1c811532883898b396` carries the three changed passages and the records of T1 and T2. Observed 2026-12-04T20:03Z after `git fetch`: `origin/maven` is at that commit, and `git diff` of the four paths of the commit between the commit and `origin/maven` is empty.
- Review acceptance: 2026-12-04, two second-person passes of the change. The finding of the first was applied before the commit, and the second left no finding. No external condition remains.
- No linked issue.

##### GitHub Projection

Title: Name pvAccess in the pages that describe the instance environment
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### G2 - Guest for the 903-PV day run is delivered

Origin: 2.0.2 / G2
GitHub Issue: none
Status: Complete

##### Summary

The session of the source repository asked the session that owns the provisioner for one fresh guest for the run of M8: Debian 13, x86_64, 2 vCPU, 8 GiB of memory, 60 GiB of disk, no swap. That session is the requester of the guest and named the session of this repository as the only one that works on it. It forwards the identity of the guest and the read-only status command, and it sends the finished notice after this repository reports that its use of the guest is over. M8 starts on the guest only after the forward. This record does not hold the name or the address of the guest: the requesting session and the provisioning session hold them, and the read-only status command of the provisioner prints the address and the login.

##### Completion Criteria

- The requesting session has forwarded the identity of the guest and its read-only status command, and a key login to the guest succeeds.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-05 | Pending | The request for the run states that the provisioning session has not answered the guest request yet |
| 2026-12-05T10:24Z | Pass | The requesting session forwarded the identity and the status command. The status command reports the guest running with SSH ready, and a key login as the admin account of the provisioner succeeded: `uname -m` prints `x86_64`, Debian 13.7, 2 vCPU, 7928 MiB of memory, no swap, a root filesystem of 59 GiB with 56 GiB free, sudo without a password, the time zone `America/Los_Angeles`, and HTTP 200 from GitHub and Maven Central |

##### Closure Evidence

- The forward and the login of 2026-12-05T10:24Z above. At the login the home folder of the account held only shell and SSH files; the provisioning session reports that nothing is installed on the guest.

#### M8 - Run the 903-PV day run on the version commit of source release 2026-11

Origin: 2.0.2 / M8
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The source repository jeonghanlee/epicsarchiverap-maven prepares its release `2026-11` on the branch `release-2026-11`. Its version commit is `86832e17e37ffdc857aa9e9228c1bb82dc5ed7a3` (observed 2026-12-05T10:15Z with `git ls-remote`: the branch is at that commit and no tag `2026-11` exists). Its session asked on 2026-12-05 for the 24-hour run of 903 PVs on an appliance that the installer of this repository builds from that commit, as the acceptance run before the merge to `master`. The procedure, the tools and the PV files are in `tests/soak-903pv`; the record of the run of 2026-11-20, `docs/reports/soak-903pv-20261120.md`, is the model of the record. D8 takes the run.

##### Scope

- One run by the procedure of `tests/soak-903pv/README.md` on one fresh guest: the installer of the newest commit of `maven` at the start of the run, `scripts/install-local-sqlite.bash` with `SRC_TAG` set to the version commit in the copy on the guest; the registration of 903 PVs; the collector for 24 hours; the measurements after the window.
- The record `docs/reports/soak-903pv-<date of the registration>.md` and its results folder with a hash list, after the model of the run of 2026-11-20. The record names the installer commit, the source commit and the changed line of `configure/RELEASE`.
- Observed values without a pass rule: memory, disk and CPU use of the guest in every cycle, the Tomcat version that the installer installs, `uname -m` of the guest, and the SHA-256 of the four built WARs beside the values of the bundle `aa-20261205-86832e17.tar.gz` that the requesting session states.
- The response to the requesting session: the path and the commit of the record, the installer commit, the start and the end of the window in UTC, the result of each check, and the statement that the guest is no longer in use.

Out of scope: a change of `configure/RELEASE` or of any shipped file in this repository (M1 selects the tag); a change of the tools or fixtures of `tests/soak-903pv`, unless the run cannot proceed without it, which is reported before it is made; the verdict on the release, which belongs to the owner of the source repository; the finished notice of the guest, which the requesting session sends; a second run.

##### Completion Criteria

- The record and its results folder are on `origin/maven`, and the record states the method and the result of each check of the pass condition of `tests/soak-903pv/README.md` and each observed value of the Scope.
- `sha256sum -c` of the hash list of the results folder reports every file `OK`.
- The requesting session holds the response of the Scope.

##### Dependencies And Decisions

- G2: Complete since 2026-12-05T10:24Z. M8 was Blocked from its creation on 2026-12-05 until then, and it was In progress from step 1 of the plan until its closure.
- D8 takes the run.
- The run does not depend on M1 and changes no default: the pin to the version commit exists only in the copy on the guest. The source tag `2026-11` (G1) follows the merge that this run precedes.
- The source at the version commit carries no fix for jeonghanlee/epicsarchiverap-maven#91, so the pvAccess defaults of M6 apply on the guest.
- The requesting session states that the Maven workflow run 47492697550 on the version commit passed in its three jobs, and it states the size and the SHA-256 of the bundle and of its four WARs. These statements are not checked here; the record cites them as stated. The stated values: the bundle has 431950096 bytes and the SHA-256 `04537602af42f02849fb6d72ed744a93a42ab03fe4bfb2bb5a58170ac89a6223`; `mgmt.war` `e7171e8cd9b2d472a14a2e34b45621686ab503ec9af490f64f5983f72b12aac7`, `engine.war` `786a1deb035225cee26fda0619ab175976f186f0819fc020c9e2d964dc83267e`, `etl.war` `04969863d1a778ef4f1ff60e46e1f69bfee51a4f9d5fdad983dee19361e00bd0`, `retrieval.war` `4806d5c2f3b6b5161b1a51c9bdb08a8e24bf27b5125d058a1393a829d88ff338`.
- The installer has no path for a prebuilt bundle, so the bundle is only the other side of the hash comparison. The built WARs carry the site id of the installer. The four WARs of the bundle build were read from the build folder of the source repository on the same host (their SHA-256 values and the size and SHA-256 of the bundle file equal the stated values), and `tools/compare-wars.py` compared them with the built WARs on 2026-12-06: the four WARs differ only in three configuration entries each (`appliances.xml`, `archappl.properties`, `policies.py`) and, in `mgmt.war` and `retrieval.war`, in UI entries (9 and 3); no class file and no library differs. The result is in the results folder as `war-comparison.txt`.
- The times of the run, observed 2026-12-05: the soft IOC started and `caget` read all 903 names at 10:39:46Z; `T0`, the registration, is 10:40:00Z; all 903 PVs report `Being archived` at 10:41:54Z; the collector is the transient user unit `rv15-collector` with its timer set to 11:10:00Z (the first row of the collector log is 11:10:35Z) and `<until>` 2026-12-06T10:50:00Z; the window of the whole-day retrievals is `S` 2026-12-05T10:42:00Z to `E` 2026-12-06T10:41:00Z. The run folder on the guest is `~/rv15/run`, and the watchdog writes its log under `work/tmp/m8-run` of the checkout on the analysis host.
- The SHA-256 of the four built WARs, observed 2026-12-05T10:39Z on the guest: `mgmt` `4ce6d42e34658de15caa2492a467338bce5d1887c7503c2ff32bd40b14ee6fc6`, `engine` `f823274ca34f6438dc1a8188829e212fd0961e72f6a736d7b9f967c259f66a73`, `etl` `41b035cfd31a01767f08517fcfa50c9f95891b07f182e4e03a830858ccab6006`, `retrieval` `cade857e09c3cf952d0de489da7a0538b27e3969651f644d3d036682acb6338a`. Each differs from the stated value of the bundle.
- A check that fails is recorded as failed and reported to the owner and to the requesting session. The row then stays In progress; a rerun is a decision of the owners.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-05
Implementation Authorization: 2026-12-05
Superseded Plan Artifacts: none

The size of the run: one guest, one installation, one window of 24 hours with a collector cycle every 600 seconds from `T0` + 30 minutes to `T0` + 24 hours, one set of measurements after the window, and no planned rerun.

1. Confirm G2: a key login, `uname -m`, the vCPU count, the memory, the disk and the absence of swap on the guest.
2. Stage the files of step 2 of the procedure on the guest and install the appliance as step 3 says, from `git archive` of the newest commit of `maven`, with the pin to the version commit. T1 closes the installation.
3. Hash the four built WARs and record them beside the stated values of the bundle.
4. Start the IOC, read the 903 names, register them and note `T0`; wait until all 903 report `Being archived`.
5. Check one collector cycle without evidence, schedule the collector and start the watchdog on the analysis host. T2 closes the window.
6. After the window run the measurements of step 8 of the procedure. T3 closes them.
7. Copy the run folder to the analysis host, write the record and the hash list. T4 closes the record. A second-person pass of the record precedes the commit.
8. After the commit and the push, each under its own authority, send the response to the requesting session.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Installation | `bash scripts/install-local-sqlite.bash --plan`, then `-y`, in the copy of the installer commit with `SRC_TAG` set to the version commit; `git -C` of the source clone on the guest `rev-parse HEAD`; the units and the JVMs after the installation | The guest of G2 | The installer reports `Installation completed.`, the source clone is at `86832e17e37ffdc857aa9e9228c1bb82dc5ed7a3`, and the service is active with four JVMs |
| T2 | Window | `tools/register.py`, `tools/poll_status.py 600`, then `tools/collect.py` as a transient user unit whose first cycle starts at `T0` + 30 minutes and whose last cycle starts at `T0` + 24 hours, with `<until>` set to `T0` + 24 hours + 10 minutes as step 6 of the procedure says; `tools/summarize.py 903 0` on the collector log | The guest of G2 with the soft IOC of `fixtures/ioc` | 903 PVs report `Being archived`; no error cycle; in every cycle C1 (units and four JVMs), C2 (903 archived), C3 (903 connected), C4 (six sample PVs at 99 percent or more), C5 (no dropped events) and C6 (no stale changing PV) pass |
| T3 | After the window | `tools/final-measure.py <S> <E>` as root; `getInstanceMetrics`; `journalctl` of the health service for `T0` to `T0` + 24 hours with the time zone named | The guest of G2 | The whole-day retrieval of 16 PVs is complete (HTTP 200, at least 99 percent); the last closed hour of all 903 PVs is at least 99 percent, the 10 `deadband` PVs reported without a period rule; the folders show the earlier data in the MTS and only the latest hours in the STS; the health service has no `FAIL`, `ERROR`, `SKIP`, `STARTING` or `Failed` line |
| T4 | Record | A read of the record against the collector log, the statistics, the output of `final-measure.py` and the Scope; `sha256sum -c` of the hash list | The author's host | Every stated value is the one in the kept results, every check and observed value of the Scope is present, and every file of the list is `OK` |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-05T10:39Z | The guest of G2, the installer from `git archive` of `4ae3e04bd3108807ac4658c017581613dc7e52d9` with the line `SRC_TAG:=2026-10` of `configure/RELEASE` kept as a comment and `SRC_TAG:=86832e17e37ffdc857aa9e9228c1bb82dc5ed7a3` added | Pass | `--plan` ended with exit status 0 and printed the source pin. The installer ran from 2026-12-05T10:33:20Z to 10:39:10Z with exit status 0 and printed `Installation completed. All required installation checks passed.`; the source clone is at `86832e17e37ffdc857aa9e9228c1bb82dc5ed7a3`; `epicsarchiverap-maven.service` is active with four `java` processes of the account `tomcat`; `getApplianceInfo` reports `Archiver Appliance Version 86832e17, built 2026-12-05`; the installer fetched Apache Tomcat 9.0.122 |
| T2 | 2026-12-06T17:21Z | The guest of G2 with the soft IOC of `fixtures/ioc` | Pass | `register.py` sent one `archivePV` request for 903 PVs at `T0` 2026-12-05T10:40:00Z and `poll_status.py` showed 903 `Being archived` at 10:41:54Z. The collector ran 142 cycles from 2026-12-05T11:10:35Z to 2026-12-06T10:40:35Z; `summarize.py 903 0` reports `cycles_with_error=0`, no gap over 900 s (longest 600 s) and 0 violations of C1 to C6 in 142 cycles evaluated. The watchdog made 144 checks and raised no `ALERT`. Kept in `docs/reports/soak-903pv-20261205-evidence` (`soak-log.csv`, `summarize.out`) |
| T3 | 2026-12-06T17:21Z | The guest of G2, measured 6 h 40 min after the window ended, not about 20 minutes after it | Pass | `final-measure.py 2026-12-05T10:42:00Z 2026-12-06T10:41:00Z` as root ended with exit status 0: 16 of 16 whole-day retrievals HTTP 200 and complete at ratio 1.0000 to 1.0001; 0 of 903 PVs below 99 percent in the last closed hour (the 10 `deadband` PVs returned 59 to 74 events); each sample PV shows 3 hourly files in the STS and 2 daily files in the MTS. The journal of the health service for 2026-12-05T10:40:00Z to 2026-12-06T10:40:00Z (read as root) holds 2,793 `Finished` lines and 0 lines with `FAIL`, `ERROR`, `SKIP`, `STARTING` or `Failed`. Kept in the results folder (`final-measure.out`, `instance-metrics.json`) |
| T4 | 2026-12-06T18:48Z | The author's host | Pass | The values of `docs/reports/soak-903pv-20261205.md` were read against `soak-log.csv`, `summarize.out`, `final-measure.out`, `instance-metrics.json` and `war-comparison.txt`: the cycle count, the times, the ratios, the retrieval and store figures, the ETL counters and the WAR entry counts are the kept values; the Tomcat version, `uname -m`, the memory, disk and CPU values and the SHA-256 of the four built WARs beside the stated bundle values are present. `sha256sum -c SHA256SUMS` in the results folder reports 5 of 5 files `OK`. A second-person pass of the record ran on 2026-12-06 and its findings were applied |

##### Closure Evidence

- The record `docs/reports/soak-903pv-20261205.md` and its results folder are on `origin/maven` since the commit `087903a`; the commit `fa70b10` stores the collector logs, the PV table and the feeder log of the earlier reports with their original line ends, so that `sha256sum -c SHA256SUMS` in each of `docs/reports/soak-903pv-20261120-evidence`, `docs/reports/soak-903pv-20261205-evidence`, `docs/reports/heap-array-cases-20261126` and `tests/soak-903pv` reports every file `OK` in a fresh extract of `HEAD` (observed 2026-12-06 after the push: 5, 5, 55 and 19 files).
- The response of the Scope went to the requesting session on 2026-12-06T19:02Z with the outcome `completed`: the path of the record, the installer commit, the window, the result of each check and the statement that this session no longer uses the guest. The verdict on the release stays with the owner of the source repository. The guest stays with its provisioning session.

##### GitHub Projection

Title: Run the 903-PV day run on the version commit of source release 2026-11
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M4 - Release 2.0.2

Origin: 2.0.2 / M4
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The release 2.0.2 of this repository is the state of `maven` after M1 to M3, with the dated changelog heading and the release statements of `README.md`. The release objects are the annotated tag `2.0.2` and the GitHub release `2.0.2`.

##### Scope

- `CHANGELOG.md`: the dated heading `2.0.2` over the entries of `[Unreleased]`.
- `README.md`: the release link and the clone command at the tag.
- The verification of the candidate on guests, the tag, the GitHub release and the closure of this register.

Out of scope: a release of the source repository; a GitHub milestone, because no work row has a linked issue; the decision on a next line, which is taken at the close of the cycle.

##### Completion Criteria

- Every row of Release Verification Results is Pass.
- The tag `2.0.2` on `origin` peels to the release commit of `maven`, and the GitHub release `2.0.2` references that tag.

##### Dependencies And Decisions

- M1, M2, M3, M6 and M7 are Complete before the version changes.
- D10 records that the line closes without a next release line.
- D3 names the release number.
- Release Verification 2 and Release Verification 3 run on the candidate before the version changes. The release commit differs from that candidate in `CHANGELOG.md` and `README.md` and in no path outside `docs/`, which Release Verification 4 shows; Release Verification 6 installs from the tag.
- The release is made on `maven` without a release branch. The six-case matrix of Release Verification 3 and the two cases of Release Verification 6 follow the accepted checks of release 2.0.1. Both are parts of this plan and are accepted with it.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-04
Implementation Authorization: 2026-12-04
Superseded Plan Artifacts: the plan accepted on 2026-12-04, in the commit `d95a504ff94ddeca8379dcdaf90d61f8ef882be7`, which did not name M7; the plan accepted on 2026-12-03, in the commit `23c7ef1986e8c1fabc03d57cbc4debace1797fb1`, which did not name M6; the plan accepted on 2026-12-04 and never committed, which named seven names of M6 / T1

1. Run Release Verification 1 on the committed state after M1, M2, M3, M6 and M7.
2. Run Release Verification 2 and Release Verification 3 on that candidate.
3. Change the fields of Version Changes and commit them: Release Execution 1.
4. Run Release Verification 4.
5. Run Release Execution 2, Release Execution 3, Release Execution 4 and Release Execution 5, each under its own authority.
6. Run Release Verification 5, Release Verification 6 and Release Verification 7.
7. Record the closure: Release Execution 6.

##### Integrated Verification

| Source Check | Re-run Trigger | Shared Surface | Release Verification Label | Expected Result | Result Evidence |
| --- | --- | --- | --- | --- | --- |
| M1 / T2 | A commit after M1 that changes `configure/`, `scripts/`, `Makefile` or `book/` | The generated pages and the book build | Release Verification 2 | The check reports no difference and the build succeeds on the candidate | RV2: `check-generated.bash` printed `current` for the five pages and `mdbook build book` printed no ERROR on `bda4207`, 2026-12-07T08:43Z |
| M1 / T3 | A commit after M1 that changes `configure/`, `scripts/`, `site-template/`, `Makefile` or `tests/` | The local suite | Release Verification 2 | Every local phase passes on the candidate | RV2: the local suite exited 0 on `bda4207`, 2026-12-07T08:46Z, every group with 0 failed |
| M2 / T1 | A commit after the closure of M2 that changes a path of its Completion Criteria | The coverage of the changelog | Release Verification 2 | No commit of those paths in `2.0.1..<candidate>` is unmapped | RV2: four commits after `cdf848d` change shipped paths and each maps to a `CHANGELOG.md` entry, 2026-12-07T08:43Z |
| M3 / T2 | A commit after M3 that changes `configure/RELEASE` or `book/` | The shown output of `SRC_TAG` and the book build | Release Verification 2 | The output equals the block of the page on the candidate | RV2: `make -s print-SRC_TAG` printed `2026-11`, equal to the block of `select-commit.md` on `bda4207` |
| M6 / T1 | M1 changes `SRC_TAG`, and the built engine WAR can carry another version of `core-pva` | The names that `org.epics.pva.PVASettings` reads | Release Verification 2 | Each of the eight names is loaded by the initializer of the class in the WAR built at the candidate | RV2: the eight names are loaded once each by `PVASettings` in `core-pva-5.0.5.jar` of the engine WAR built from the source at `2026-11`, 2026-12-07T08:43Z |

##### Production Environment Tests

| Release Verification Label | Timing | System | Version | Architecture | Deployment Path | Method | Expected Result | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Release Verification 3 | pre-change | Debian; Rocky Linux | 13; 8.10 | x86_64 | A fresh guest for each case, the candidate commit of `maven`, the shipped installer of the case | The six selected cases of `docs/README.vmtests.md` through the shipped VM driver: `debian13` and `rocky8` with `sqlite`, `mariadb-uds` and `mariadb-tcp`; each case runs the steps T1 to T5 of that document | Every case ends with the verdict Passed | Six cases Passed; see Release Verification Results |
| Release Verification 6 | post-release | Debian; Rocky Linux | 13; 8.10 | x86_64 | A fresh guest that clones the repository at the tag `2.0.2` and follows the install page of the book | One SQLite case for each operating system: the commands of "Install an appliance with SQLite or MariaDB" as the page shows them, then the health check and the soft IOC test of the installer on a guest that holds EPICS Base | The installer reports `Installation completed.`, the verdict line of the health check starts with `health PRESENT` and the PV test passes; the evidence records the tag commit and the source commit | Two cases Passed; see Release Verification Results |

##### Version Changes

| Field | File | Before | Planned After | Pre-check | Pre-check Label | Post-check | Post-check Label |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Changelog release heading | `CHANGELOG.md` | `[Unreleased]` over `[2.0.1] - 2026-10-28` | One dated heading `[2.0.2]` in place of `[Unreleased]`, over the entries, as the release 2.0.1 did | Read the committed headings | Release Verification 1 | Read the headings: one `2.0.2` heading with the release date, `2.0.1` unchanged | Release Verification 4 |
| Release link | `README.md` | `[2.0.1](https://github.com/jeonghanlee/epicsarchiverap-env/releases/tag/2.0.1)` | The same link with `2.0.2` | `grep -n '2\.0\.1' README.md` | Release Verification 1 | `grep -n '2\.0\.[12]' README.md`: only `2.0.2` | Release Verification 4 |
| Clone command | `README.md` | `git clone --branch 2.0.1` | `git clone --branch 2.0.2` | `grep -n 'clone --branch' README.md` | Release Verification 1 | The same search prints `2.0.2` | Release Verification 4 |

`SRC_TAG` changes in M1 and is not a field of this table; Release Verification 1 and Release Verification 4 read its value as part of the consistency of the candidate. The source POM belongs to the source repository. `APPNAME` and the installation path do not carry the release number.

##### Release Execution

| Step | Action | Authorization | Expected Result | Evidence |
| --- | --- | --- | --- | --- |
| 1 | Commit the version changes on `maven` | Commit/add scope | One commit holds `CHANGELOG.md` and `README.md` only | The commit `a477b3f89a1a3a154257bbdb5da3ffebdb9027d0`, 2026-12-07T16:34Z; `git show --stat` listed `CHANGELOG.md` (1 line) and `README.md` (2 lines) |
| 2 | Push `maven` to `origin` | Push scope | `origin/maven` equals the local release commit | After `git push` and `git fetch`, `git rev-parse HEAD origin/maven` printed `a477b3f89a1a3a154257bbdb5da3ffebdb9027d0` for both, and `git branch -r --contains` listed `origin/maven` at the fetch before the tag, 2026-12-07T16:39Z |
| 3 | Create the annotated tag `2.0.2` on the release commit | Tag create scope | A local annotated tag object that peels to the release commit | The tag object `25326840795c13cc7161c5fb81a342ac454db15a`, message `epicsarchiverap-env 2.0.2`, 2026-12-07T16:39Z; `git cat-file -t` printed `tag` and `git rev-parse 'refs/tags/2.0.2^{commit}'` printed `a477b3f89a1a3a154257bbdb5da3ffebdb9027d0` |
| 4 | Push `refs/tags/2.0.2` to `origin` | Tag push scope | The remote tag object equals the local one | `git ls-remote --tags origin refs/tags/2.0.2 'refs/tags/2.0.2^{}'` printed the object `25326840795c13cc7161c5fb81a342ac454db15a` and the peeled commit `a477b3f89a1a3a154257bbdb5da3ffebdb9027d0`, after the tag push that followed 2026-12-07T16:39Z |
| 5 | Create the GitHub release `2.0.2` whose notes are the `2.0.2` section of `CHANGELOG.md` | Release scope, after the exact command is previewed | A published release, no draft and no prerelease, that references the tag | `gh release create 2.0.2 --title 2.0.2 --notes-file work/release-notes-2.0.2.md --verify-tag` printed https://github.com/jeonghanlee/epicsarchiverap-env/releases/tag/2.0.2; `gh release view` printed `isDraft` false, `isPrerelease` false, `tagName` `2.0.2`, published 2026-12-07T16:41:24Z |
| 6 | Record the closure and the next entry point in this register, commit and push | Commit/add scope and Push scope | The register reads released, with the evidence of every row | The closure commit that holds this register on `maven`; `git log -1 --format=%H -- docs/milestone-2.0.2.md` prints its hash, and after the push `git fetch` and `git rev-parse HEAD origin/maven` print it for both |

##### Release Verification Plan

| Label | Layer | Timing | Method | Environment | Expected Result | Evidence Target |
| --- | --- | --- | --- | --- | --- | --- |
| Release Verification 1 | Version consistency | pre-change | The pre-checks of Version Changes; `make -s print-SRC_TAG`; `git status` of the candidate | The author's host, `maven` after M1 to M3 | The fields hold the Before values, `SRC_TAG` is `2026-11`, the tree is clean and equals `origin/maven` | The command output with the candidate commit |
| Release Verification 2 | Integrated re-runs | pre-change | `bash book/scripts/check-generated.bash`; `mdbook build book`; `EXPECTED_BRANCH=maven tests/run-all-tests.bash --local`; `make -s print-SRC_TAG` against the block of `book/src/build/select-commit.md`; the mapping of M2 / T1 for the commits after the closure of M2; the names of M6 / T1 in the engine WAR built at the candidate | The author's host, the candidate commit | No difference, a successful build, every local phase passes, the output equals the block, no commit of the paths of M2 is unmapped, and the class loads each of the eight names | The run logs with the candidate commit |
| Release Verification 3 | Installation and operation | pre-change | The six selected cases of `docs/README.vmtests.md` through the shipped VM driver | Six fresh guests, Debian 13 and Rocky Linux 8.10 | Every case ends with the verdict Passed | The evidence directory of each case |
| Release Verification 4 | Version consistency | post-change | The post-checks of Version Changes; `git diff --stat <candidate> <release commit>` | The author's host, the release commit | The fields hold the Planned After values, and the release commit differs from the candidate of Release Verification 2 and Release Verification 3 in `CHANGELOG.md` and `README.md` and in no path outside `docs/` | The command output with the release commit |
| Release Verification 5 | Release objects | post-release | `git ls-remote --tags origin refs/tags/2.0.2` with the peeled commit; `gh release view 2.0.2`; `gh run list --workflow book.yml --branch maven --limit 1` and the jobs of that run | `origin` and GitHub | The tag peels to the release commit and the release is published and latest. The latest run of the workflow `Appliance book` on `maven` succeeded in its three jobs; the release commit changes no path that starts the workflow, so that run belongs to an earlier commit of the candidate | The object identifiers and the run number |
| Release Verification 6 | Installation from the release | post-release | One SQLite case for each operating system that follows the install page at the tag `2.0.2` | Two fresh guests, Debian 13 and Rocky Linux 8.10, with EPICS Base | `Installation completed.`, a verdict line that starts with `health PRESENT` and a passed PV test | The installer output, the health output and the commits of the checkout and the source |
| Release Verification 7 | Tracker and next line | post-release | `gh api repos/jeonghanlee/epicsarchiverap-env/milestones?state=open`; `gh issue list --state open`; a read of the entry point of this register | GitHub and the register | No open milestone or issue belongs to 2.0.2, and the entry point states the released state and the owner's decision on a next line | The command output and the commit of Release Execution 6 |

##### Release Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| Release Verification 1 | 2026-12-07T08:43Z | The author's host, `maven` at `bda4207` (candidate) | Pass | `git status` clean and `git rev-parse HEAD origin/maven` printed `bda420706798ae21309312e659ff4e414e31aa26` for both; `make -s print-SRC_TAG` printed `2026-11`; `CHANGELOG.md` heads `[Unreleased]` over `[2.0.1] - 2026-10-28`; `README.md` line 7 links the release 2.0.1 and line 14 clones `--branch 2.0.1` |
| Release Verification 2 | 2026-12-07T08:43Z to 08:46Z | The author's host, `maven` at `bda4207`; mdBook 0.5.4 in the container image `jeonghanlee/mdbook@sha256:480b2425d49b1bac977ae1d1c5431594f1aa0ccfa5ac3d54e221ecd89ad96a82` | Pass | `check-generated.bash` printed `current` for the five pages; `mdbook build book` printed no ERROR; `EXPECTED_BRANCH=maven tests/run-all-tests.bash --local` exited 0 in 149 seconds (Phase 1 285 checks, Health 40, No Ant 22, Interface files 414, Phase 2 14, every group with 0 failed); `make -s print-SRC_TAG` printed `2026-11`, equal to the block of `select-commit.md`; the four commits after the closure of M2 that change the paths of its criteria (`213a99b`, `9135bcb`, `3b315d0`, `c4556cf`) map to the pvAccess entry and the `SRC_TAG` entry of `CHANGELOG.md`; each of the eight names is loaded once by `org.epics.pva.PVASettings` in `core-pva-5.0.5.jar` of the engine WAR built from the source at `2026-11` (the build tree held the files of `3b315d0`; the commits since change only documents and this register) |
| Release Verification 3 | 2026-12-07T09:15Z to 10:06Z | Six fresh guests, three Debian 13 and three Rocky Linux 8.10, 2 vCPU, 4 GiB memory, 30 GiB disk; the checkout of `maven` at `bda4207` and the source `2026-11` at `0f6d1ccaf756d2364142134bc539d0109a3cbfa1`; EPICS Base 7.0.10 from the tag `1.5.0` (`fc2e04ef1681bb282b65700e73e2e6446a2eef93`) of EPICS-env-distribution | Pass | `bash tests/run-all-tests.bash --case` ended with native status 0, `[VERDICT] Passed`, an empty standard error and an empty `cleanup_error` in `result.json` for all six cases: Debian 13 with sqlite, mariadb-uds and mariadb-tcp, and Rocky Linux 8.10 with the same three. The installer cases took 7 to 9 minutes each. The Rocky guests received `perl-interpreter`, `perl-JSON-PP`, `perl-Pod-Usage` and `perl-Time-HiRes` before the case, as `tests/README.md` requires. The evidence of each case is retained on the author's host under `work/rv3/<os>-<backend>/`, a path that git ignores, so the repository holds only the hashes; its archive hash matched the guest's: Debian sqlite `f160ac7d`, Debian mariadb-uds `38a1fe29`, Debian mariadb-tcp `11a885b8`, Rocky sqlite `610fbc93`, Rocky mariadb-uds `f854afd8`, Rocky mariadb-tcp `5da32f22` (leading 8 characters of the SHA-256) |
| Release Verification 4 | 2026-12-07T16:43Z | The author's host, the release commit `a477b3f` | Pass | `CHANGELOG.md` line 8 reads `## [2.0.2] - 2026-12-07`, line 43 `## [2.0.1] - 2026-10-28` and line 108 `## [2.0.0] - 2026-09-28`; `grep -n -o -E '2\.0\.[12]' README.md` printed only `2.0.2` (three times on line 7, once on line 14) and line 14 reads `git clone --branch 2.0.2`; `git diff --stat bda4207 a477b3f` listed `CHANGELOG.md`, `README.md` and `docs/milestone-2.0.2.md`, and `git diff --name-only` found no path outside those and `docs/` |
| Release Verification 5 | 2026-12-07T16:43Z | `origin` and GitHub | Pass | `git ls-remote --tags origin refs/tags/2.0.2 'refs/tags/2.0.2^{}'` printed the tag object `25326840795c13cc7161c5fb81a342ac454db15a` and the peeled commit `a477b3f89a1a3a154257bbdb5da3ffebdb9027d0`; `gh release view 2.0.2` printed `isDraft` false and `isPrerelease` false, and `gh release list` marked 2.0.2 `Latest`; the latest run of `Appliance book` on `maven` is number 31 (`c4556cf`, 2026-12-07T08:36Z) and its jobs `generated`, `build` and `deploy` all ended `success`; `git diff --name-only c4556cf a477b3f` lists only `CHANGELOG.md`, `README.md` and `docs/milestone-2.0.2.md`, none of which starts the workflow |
| Release Verification 6 | 2026-12-07T17:42Z to 17:50Z | Two fresh guests, Debian 13 and Rocky Linux 8.10, 2 vCPU, 4 GiB memory, 30 GiB disk; the checkout of the tag `2.0.2` (`a477b3f89a1a3a154257bbdb5da3ffebdb9027d0`) and the source `2026-11` (`0f6d1ccaf756d2364142134bc539d0109a3cbfa1`); EPICS Base 7.0.10 from the tag `1.5.0` of EPICS-env-distribution | Pass | On each guest: `git clone --branch 2.0.2` checked out the tag, which peels to the commit `a477b3f` (Release Verification 5); `bash scripts/install-local-sqlite.bash --plan --skip-packages` printed the plan of the page, with the Tomcat lines that the page names for a host without Tomcat; `bash scripts/install-local-sqlite.bash` without `--skip-packages` ended with `INSTALL_STATUS=0` after 7 minutes 44 seconds on Debian 13 and 6 minutes 59 seconds on Rocky Linux 8.10, and printed `Installation completed. All required installation checks passed.`, `health PRESENT all-four-processes-verified; application-readiness-not-checked` and `PV acquisition, storage and retrieval: PASS` (Debian 13: 4 stored samples, Rocky Linux 8.10: 3), with the answers `y` to the soft IOC test question, `y` to the installation question and `1` to `Select [1/2]:`; the installer printed `Appliance service: PASS (epicsarchiverap-maven.service)` and the appliance reported the version `0f6d1cca`. EPICS Base was prepared by the commands of the page `book/src/install/prepare-epics-base.md` (`abce3b2` on `maven`, not part of the tag `2.0.2`, whose pages hold no such procedure), and those commands ran on both guests with exit status 0. The evidence stays on the author's host under `work/rv6/out/`: install log of Debian 13 `97716faf`, of Rocky Linux 8.10 `a6028382`, PV evidence folder of Debian 13 `c2c7070d`, of Rocky Linux 8.10 `46d2a2a3` (leading 8 characters of the SHA-256; the repository holds only the hashes) |
| Release Verification 7 | 2026-12-07T19:18Z for the tracker; the entry point was read after its edit the same day | GitHub and the register | Pass | `gh api 'repos/jeonghanlee/epicsarchiverap-env/milestones?state=open' --jq length` printed `0`; `gh issue list --state open --json number,title` printed `[]`; the entry point of this register states that the release 2.0.2 is released and that no next release line exists (D10); the register is in the closure commit of Release Execution 6 |

##### Closure Evidence

- The release commit is `a477b3f89a1a3a154257bbdb5da3ffebdb9027d0`; the annotated tag `2.0.2` (object `25326840795c13cc7161c5fb81a342ac454db15a`) peels to it, and the GitHub release 2.0.2 references that tag (observed 2026-12-07, Release Execution 1 to 5 and Release Verification 5).
- Release Verification 1 to 7 are Pass with the evidence in Release Verification Results. The tracker holds no open milestone and no open issue (observed 2026-12-07T19:18Z, Release Verification 7).
- The release has no next release line (D10), so no further canonical document exists yet.

##### GitHub Projection

Title: Release 2.0.2
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

## Backlog

M5, M9 and M10 are unassigned; M5 is Deferred, M9 is Complete and M10 is Not started. Backlog rows are excluded from the release tally.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Storage | M5 | LTS retrieval pre-processing (`pp`) | Milestone | Deferred | No | D1, D2 | D2 defers this work on 2026-11-09 because actual pp usage is unknown. Reviewed draft retained; a new dated resumption decision is required; [detail](#m5---lts-retrieval-pre-processing-pp) |
| Documents | M9 | Link the EPICS Base preparation page from the install guide | Milestone | Complete | No | | `docs/README.install.md` names `book/src/install/prepare-epics-base.md` where it requires an exported `EPICS_BASE`, and the link resolves; [detail](#m9---link-the-epics-base-preparation-page-from-the-install-guide) |
| Runtime | M10 | Move the Tomcat of the environment from 9.0.122 to 9.0.124 | Milestone | Not started | Yes | | `configure/CONFIG_TOMCAT` sets `TOMCAT_MINOR_VER:=0.124` and every page that names the version of that file agrees; [detail](#m10---move-the-tomcat-of-the-environment-from-90122-to-90124) |

### Backlog Details

#### M5 - LTS retrieval pre-processing (`pp`)

Origin: 2.0.2 / M5
Identity History: none
GitHub Issue: none
Status: Deferred

##### Summary

The unresolved question is whether retrieval pre-processing on LTS benefits the Default and VerySlow policies enough to justify additional disk usage. `pp` keeps raw data and writes auxiliary pre-calculated files. It is mutually exclusive with `reducedata`, which the other policies use. The decision requires real retrieval patterns and measured disk growth.

##### Scope

- Whether the Default and VerySlow policies gain `pp` on LTS, and with which
  operator and interval.
- `site-template/policies.py.in` and the policy guide, if the answer is yes.

Out of scope: `reducedata` on the other policies; the retrieval API; the
storage filesystem implementation and production storage architecture.

##### Completion Criteria

- After the appliance has run with real queries and a known disk growth rate,
  a dated decision either adds `pp` to the named policies or records that the
  retrieval gain does not justify the additional storage.

##### Dependencies And Decisions

- D1 requires an operating installation with measured disk growth and real retrieval patterns before deciding whether to use `pp`.
- D2 defers this work on 2026-11-09 because expected use of pp is unknown. The reviewed draft and its required inputs are retained. Further work requires a new dated resumption decision; no runtime test or policy change was executed.
- This work concerns policy selection in epicsarchiverap-env; the processing implementation belongs to epicsarchiverap-maven. No implementation plan has been accepted.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

**Measured question.** Decide separately for Default and VerySlow whether the actual long-range processed queries justify LTS pre-calculation. Raw query speed is a control, not an expected benefit. The current policy template puts neither `pp` nor `reducedata` on these LTS URLs; other policies remain outside this work.

**Source premise.** Recheck the exact tested appliance revision before execution. At inspected source `e0a8e66ed09e840ab8ed67dae81b25474605db08`, `PlainPBStoragePlugin.getDataForPV()` selects the extension of the requested operator, falls back to processing raw files when no matching cached paths exist, and assumes available caches cover the requested partitions. `runPostProcessors()` generates missing/stale files from real raw partitions through ETL. HTTP success, a `pp` parameter or one generated file alone therefore cannot establish use or completeness. These are source observations, not executed performance results.

**Inputs required before plan acceptance and execution.**

- An approved representative query set for each policy: PV class and actual sample rate, operator with its exact interval, fixed closed UTC ranges, PVs per request, observed request frequency/concurrency and endpoint/format. Include normal requests that do not match the proposed `pp` operator. Keep exact operational identifiers in private evidence.
- A real archived baseline covering those ranges and all intersecting partitions, including gaps/boundaries present in actual data. Record source/configuration revisions, raw file membership/hashes, event counts, logical and allocated bytes, observation duration and measured raw growth per day. Short IOC installation evidence cannot substitute for representative long-range LTS data.
- Agreed numerical limits: acceptable retrieval latency and minimum useful improvement, maximum extra bytes/percentage and projected growth, permitted pp-generation time/resource cost, repeat count and the method for comparing statistical results. No policy recommendation is accepted from an invented percentage or a single fast response.
- An isolated test installation and capacity window, with a concrete restoration method for identical data/configuration before each comparison. Record actual CPU/RAM, filesystem/storage, software, cache procedure and background load. Guest use/lifecycle and execution require separate authorization after this draft is accepted. Production data/configuration remains unchanged.

**Implementation sequence after separate authorization.**

1. Collect the representative inputs and proposed thresholds first. Freeze the actual query list, operators, data hashes, comparison tolerances, repetition/order schedule and cache conditions in the private run inputs before timing. Pin the real environment/appliance commits and use the shipped installer, policy rendering, ETL and retrieval API; never substitute a hand-built pp file or call an internal function in place of the appliance path.
2. Establish a no-pp baseline and an isolated pp candidate with identical real raw partitions and metadata. Restore the same baseline before each condition; allow only the declared LTS pp parameter to differ. Generate the candidate files through real ETL, verify every required partition is current, and observe actual pp-file reads by the installed retrieval process. Keep raw data present and hash-identical in both conditions.
3. Compare the same processed query results before interpreting timings: timestamps, values/statistics, gaps, alarm/status fields where returned, and boundary behavior. Compare raw queries too to establish raw-data preservation. Keep the exact normalization/tolerance rule fixed in advance. Include a candidate with one real pp partition temporarily unavailable on a separate test copy; require either complete equivalent results or an explicit unusable result, never accept silent partial data as a speed gain. Preserve the fault and restoration evidence.
4. Measure end-to-end response time and returned size for the identical query schedule, alternating baseline/candidate order to limit drift. Report each raw observation plus median and p95, repeat count, variability and timeouts/errors. Report first-use and repeated-query results separately with the actual cache procedure; do not claim a cold cache without observing or controlling it. No concurrency, source, dataset or cache change may be hidden inside a comparison.
5. Measure logical and allocated raw/pp bytes before and after real pp generation, elapsed generation time, CPU/I/O and raw/pp daily growth over the declared observation window. Include all generated operators/partitions and retained files. Project cost for the declared retention/PV population using the measured ratios; state extrapolation limits. Short-term sample retention is not evidence for LTS growth.
6. Decide per policy using the agreed latency/resource/storage limits and actual workload mix: adopt a specified operator/interval, retain the current no-pp policy, or leave the decision unresolved with the missing observation named. A functional mismatch, incomplete pp coverage or unproven pp use invalidates a performance benefit. Only a separately accepted implementation decision changes `site-template/policies.py.in` and its guide; then verify real rendering and the installed policy against that decision.

No runtime verification has been executed for this work. The query set, baseline archive, thresholds and isolated execution target are required inputs, not assumed facts. Planning review on 2026-11-09 checked the actual policy template, pinned source premises, four consecutive pending test labels and separate execution authority, and found no remaining correction to this draft; representative operational inputs remain unresolved. Plan Acceptance and Implementation Authorization remain none.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Data correctness and exposure | Real ETL creates pp files from the frozen raw archive; query the same ranges with and without pp, observe file reads, compare processed/raw results and the missing-pp-partition control | Approved isolated installed appliance; identical real archive baseline | Complete current coverage and actual pp use are proven; equivalent results meet the fixed comparison rule; partial data is never accepted; raw files remain unchanged |
| T2 | Retrieval performance | Replay the frozen representative query schedule in alternating order with fixed cache/load conditions; retain every result, timing, size and failure | Same installation and dataset; separate first-use and repeated-query conditions | Median/p95 and variability are supported by real observations; each policy is assessed against the pre-agreed latency/improvement limits only after T1 passes |
| T3 | Storage and generation cost | Measure raw/pp logical and allocated bytes, actual pp-generation time/CPU/I/O and daily growth; project only to the declared retention/PV population | Same complete raw/pp partition set and agreed observation window | Extra disk and generation costs are explicit and meet, or fail, the agreed budgets; extrapolation limits are recorded |
| T4 | Policy decision and conditional delivery | Evaluate T1-T3 per policy; retain no-pp or specify operator/interval; render and inspect the installed policy only after separate change authorization | Canonical decision and, if approved, isolated policy deployment | A dated evidence-based decision closes each policy; no adoption is inferred from timing alone or unresolved inputs |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Target not selected | Pending | none |
| T2 | Not run | Target not selected | Pending | none |
| T3 | Not run | Target not selected | Pending | none |
| T4 | Not run | Decision inputs not supplied | Pending | none |

##### Closure Evidence

- none

##### GitHub Projection

Title: LTS retrieval pre-processing
Labels: enhancement
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M9 - Link the EPICS Base preparation page from the install guide

Origin: 2.0.2 / M9
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The install guide `docs/README.install.md` states that the optional soft IOC test needs an exported `EPICS_BASE` with `softIoc` and `caget`, and names no procedure that prepares them. The book page `book/src/install/prepare-epics-base.md` holds that procedure and is linked from three other pages.

##### Scope

- One link to `book/src/install/prepare-epics-base.md` in the paragraph of `docs/README.install.md` that requires `EPICS_BASE`.

Out of scope: the content of the book page; the other documents of `docs/`.

##### Completion Criteria

- The paragraph links the page with a relative path that resolves from `docs/`, and `git diff --check` reports nothing.

##### Dependencies And Decisions

- None. The page exists on `origin/maven` since the commit `abce3b2`.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-08
Implementation Authorization: 2026-12-08
Superseded Plan Artifacts: none

1. Add the sentence with the link to the paragraph that starts with "Interactive installation offers an optional test", in the style of the link of `docs/README.install.md` to `reinstall.md`.
2. Run T1.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Link | `test -f` on the path of the link, resolved from `docs/`; `git diff --check` | The author's host, the changed file | The target exists and the check prints nothing |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-08T02:41Z | The author's host, `docs/README.install.md` with the added sentence | Pass | `test -f docs/../book/src/install/prepare-epics-base.md` found the target; `git diff --check` printed nothing; `grep -c prepare-epics-base docs/README.install.md` printed `1` |

##### Closure Evidence

- The commit `a81cd68708a43cef11ac174b8e0190b5e30d3686` holds the added sentence of `docs/README.install.md` and the record of the plan acceptance and of T1 in this file. After `git push`, `git fetch` and `git rev-parse HEAD origin/maven` printed that commit for both (observed 2026-12-08T02:51Z, upstream `origin/maven`).
- T1 is Pass on the sentence of that commit; the sentence was checked before the commit and the commit changed no other line of `docs/README.install.md`.

##### GitHub Projection

Title: Link the EPICS Base preparation page from the install guide
Labels: documentation
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M10 - Move the Tomcat of the environment from 9.0.122 to 9.0.124

Origin: 2.0.2 / M10
Identity History: none
GitHub Issue: none
Status: Not started

##### Summary

The environment installs the Tomcat that `configure/CONFIG_TOMCAT` selects, now 9.0.122. The application source repository moves its pinned Tomcat to 9.0.124 for its next release (2026-12-08 notice of its session), and the Tomcat that the environment installs is outside that move. 9.0.124 is the highest Tomcat 9.0 on the Apache archive and on Maven Central on 2026-12-07.

##### Scope

- `TOMCAT_MINOR_VER` in `configure/CONFIG_TOMCAT`, and the pages and documents that name the value or the full version of that file: `book/src/configure/variables.md`, `docs/technicaldocs/README.tomcat.md`, and `docs/README.install.md`.
- One entry in `CHANGELOG.md`.

Out of scope: Tomcat 10 or 11; the Tomcat of an installed appliance (an installer run with `--tomcat existing` keeps it); the application source repository.

##### Completion Criteria

- `make -s print-TOMCAT_VER` prints `9.0.124`, the generated pages are current, and no page of the scope names 9.0.122 as the installed version.
- The archive that `tomcat.get` selects downloads and passes its `.sha512` check.

##### Dependencies And Decisions

- None. The owner named the work on 2026-12-08.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Change the value and the named pages; add the changelog entry.
2. Run T1 and T2.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Configuration | `make -s print-TOMCAT_VER`; `book/scripts/check-generated.bash`; `git grep -n 9.0.122` on the pages of the scope | The author's host | The first prints `9.0.124`, the check prints `current`, and the search finds no installed-version statement |
| T2 | Archive | `make tomcat.get` into a scratch directory and the `.sha512` check of the downloaded archive | The author's host | The download succeeds and the checksum matches |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Plan not accepted | Pending | none |
| T2 | Not run | Plan not accepted | Pending | none |

##### Closure Evidence

- none

##### GitHub Projection

Title: Move the Tomcat of the environment from 9.0.122 to 9.0.124
Labels: enhancement
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

## History

| Reset Date | Prior State Commit |
| --- | --- |
| 2026-12-03 | 23ba2b056e8686166408976512f58ad5ebd19606 |
