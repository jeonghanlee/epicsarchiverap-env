# Work Register

Release line: 2.0.2
Milestone index: 2.0.2
Canonical path: `docs/milestone-2.0.2.md`
Canonical branch or ref: maven
Git upstream: origin/maven
Remote tracker: jeonghanlee/epicsarchiverap-env; no GitHub milestone 2.0.2 and no open issue (observed 2026-12-03 via `gh api repos/jeonghanlee/epicsarchiverap-env/milestones?state=all` and `gh issue list --state open`)

Next session entry point: in `docs/milestone-2.0.2.md`, the plans of M1 to M4 are accepted and their implementation is authorized (2026-12-03). M2 is Complete. No row is Ready. Every commit, push, tag and release object keeps its own authority. M1 is Blocked until the tag `2026-11` exists in jeonghanlee/epicsarchiverap-maven (G1). The state before the reset of 2026-12-03 is the commit named under History.

## Milestone

Assigned work: 4 M rows and 1 G row. Complete 1, In progress 0, Not started 2, Blocked 1, Open gate 1. No row is Ready.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Source | G1 | Source tag 2026-11 exists | External gate | Open | No | | The tag `2026-11` is published in jeonghanlee/epicsarchiverap-maven; [detail](#g1---source-tag-2026-11-exists) |
| Source | M1 | Select the source tag 2026-11 | Milestone | Blocked | No | G1, D4 | `SRC_TAG` is `2026-11`, the generated pages match the source at that tag, and the local suite passes; [detail](#m1---select-the-source-tag-2026-11) |
| Documents | M2 | Complete the changelog since 2.0.1 | Milestone | Complete | No | | `[Unreleased]` of `CHANGELOG.md` holds every change since `2.0.1` that a user of the repository sees; [detail](#m2---complete-the-changelog-since-201) |
| Documents | M3 | Update the statements that name the default source tag | Milestone | Not started | No | M1 | No hand-written statement names `2026-10` as the default of `SRC_TAG`; [detail](#m3---update-the-statements-that-name-the-default-source-tag) |
| Release | M4 | Release 2.0.2 | Milestone | Not started | No | M1, M2, M3, D3 | The annotated tag `2.0.2` and the GitHub release exist and every Release Verification row is Pass; [detail](#m4---release-202) |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | Leave LTS pre-processing undecided until an operating installation supplies measured disk growth and real retrieval patterns. Production storage architecture is outside the test-environment scope. | 2026-09-21 |
| D2 | Defer the LTS pre-processing work and keep it in the Backlog because the expected use of LTS `pp` is unknown. Retain the reviewed measurement-plan draft and its required inputs. Further work requires a new dated resumption decision. No runtime measurement or policy change is authorized. | 2026-11-09 |
| D3 | The next release of this repository is 2.0.2. Its register replaces the register of the unversioned line by a reset. | 2026-12-03 |
| D4 | The release builds the source at the tag `2026-11` of jeonghanlee/epicsarchiverap-maven. The change of `SRC_TAG` waits for that tag as an external gate. | 2026-12-03 |
| D5 | The assigned work of the release is four rows: the source tag, the changelog, the statements that name the default source tag, and the release itself. | 2026-12-03 |

### Milestone Details

#### G1 - Source tag 2026-11 exists

Origin: 2.0.2 / G1
GitHub Issue: none
Status: Open

##### Summary

The release of the source repository jeonghanlee/epicsarchiverap-maven is in preparation on its branch `release-2026-11`. The maintainer of that repository publishes the tag `2026-11`. M1 changes `SRC_TAG` only after the tag exists (D4).

##### Completion Criteria

- `git ls-remote --tags https://github.com/jeonghanlee/epicsarchiverap-maven refs/tags/2026-11` prints one tag reference.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-03 | Pending | `git ls-remote` printed the tags `2026-10`, `Ahsoka` and `NewHope` and no tag `2026-11`; the branches `master` and `release-2026-11` were both at `6066b2807e49a5f362c4c9eed7303ee6d5fa3ce6` |

##### Closure Evidence

- none

#### M1 - Select the source tag 2026-11

Origin: 2.0.2 / M1
Identity History: none
GitHub Issue: none
Status: Blocked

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

- G1: the tag does not exist yet. Blocked since 2026-12-03; resume as Not started.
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
| T1 | Not run | The author's host | Pending | none |
| T2 | Not run | The author's host | Pending | none |
| T3 | Not run | The author's host | Pending | none |
| T4 | Not run | The author's host | Pending | none |

##### Closure Evidence

- none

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
Status: Not started

##### Summary

Hand-written statements name `2026-10` as the default of `SRC_TAG`: `book/src/index.md`, `book/src/appendix/glossary.md` (two rows), `book/src/build/select-commit.md` (the output of `make -s print-SRC_TAG`) and `docs/README.install.md` (observed 2026-12-03 at `23ba2b0`). After M1 they name a tag that is not the default.

##### Scope

- The statements above, and any other hand-written statement of `README.md`, `docs/README*.md` and `book/src` that names the default source tag.
- The output block of `book/src/build/select-commit.md`, taken from a run of the command after M1.

Out of scope: the generated pages (M1); `CHANGELOG.md`, whose released sections keep the tag of their release; the release link and the clone command of `README.md` (M4); a statement that cites a source commit as the evidence of a recorded run.

##### Completion Criteria

- A search of `README.md`, `docs/README*.md` and `book/src` for `2026-10` finds no statement about the default of `SRC_TAG`.
- The command of `book/src/build/select-commit.md` prints the output that the page shows.
- `mdbook build book` succeeds and `bash book/scripts/check-generated.bash` reports no difference.

##### Dependencies And Decisions

- M1: the statements change after `SRC_TAG` changes, so that the shown output comes from a run.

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
| T1 | Not run | The author's host | Pending | none |
| T2 | Not run | The author's host | Pending | none |

##### Closure Evidence

- none

##### GitHub Projection

Title: Update the statements that name the default source tag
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
Status: Not started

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

- M1, M2 and M3 are Complete before the version changes.
- D3 names the release number.
- Release Verification 2 and Release Verification 3 run on the candidate before the version changes. The release commit differs from that candidate only in `CHANGELOG.md` and `README.md`, which Release Verification 4 shows; Release Verification 6 installs from the tag.
- The release is made on `maven` without a release branch. The six-case matrix of Release Verification 3 and the two cases of Release Verification 6 follow the accepted checks of release 2.0.1. Both are parts of this plan and are accepted with it.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-03
Implementation Authorization: 2026-12-03
Superseded Plan Artifacts: none

1. Run Release Verification 1 on the committed state after M1 to M3.
2. Run Release Verification 2 and Release Verification 3 on that candidate.
3. Change the fields of Version Changes and commit them: Release Execution 1.
4. Run Release Verification 4.
5. Run Release Execution 2, Release Execution 3, Release Execution 4 and Release Execution 5, each under its own authority.
6. Run Release Verification 5, Release Verification 6 and Release Verification 7.
7. Record the closure: Release Execution 6.

##### Integrated Verification

| Source Check | Re-run Trigger | Shared Surface | Release Verification Label | Expected Result | Result Evidence |
| --- | --- | --- | --- | --- | --- |
| M1 / T2 | A commit after M1 that changes `configure/`, `scripts/`, `Makefile` or `book/` | The generated pages and the book build | Release Verification 2 | The check reports no difference and the build succeeds on the candidate | pending |
| M1 / T3 | A commit after M1 that changes `configure/`, `scripts/`, `site-template/`, `Makefile` or `tests/` | The local suite | Release Verification 2 | Every local phase passes on the candidate | pending |
| M2 / T1 | A commit after the closure of M2 that changes a path of its Completion Criteria | The coverage of the changelog | Release Verification 2 | No commit of those paths in `2.0.1..<candidate>` is unmapped | pending |
| M3 / T2 | A commit after M3 that changes `configure/RELEASE` or `book/` | The shown output of `SRC_TAG` and the book build | Release Verification 2 | The output equals the block of the page on the candidate | pending |

##### Production Environment Tests

| Release Verification Label | Timing | System | Version | Architecture | Deployment Path | Method | Expected Result | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Release Verification 3 | pre-change | Debian; Rocky Linux | 13; 8.10 | x86_64 | A fresh guest for each case, the candidate commit of `maven`, the shipped installer of the case | The six selected cases of `docs/README.vmtests.md` through the shipped VM driver: `debian13` and `rocky8` with `sqlite`, `mariadb-uds` and `mariadb-tcp`; each case runs the steps T1 to T5 of that document | Every case ends with the verdict Passed | pending |
| Release Verification 6 | post-release | Debian; Rocky Linux | 13; 8.10 | x86_64 | A fresh guest that clones the repository at the tag `2.0.2` and follows the install page of the book | One SQLite case for each operating system: the commands of "Install an appliance with SQLite or MariaDB" as the page shows them, then the health check and the soft IOC test of the installer on a guest that holds EPICS Base | The installer reports `Installation completed.`, the verdict line of the health check starts with `health PRESENT` and the PV test passes; the evidence records the tag commit and the source commit | pending |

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
| 1 | Commit the version changes on `maven` | Commit/add scope | One commit holds `CHANGELOG.md` and `README.md` only | pending |
| 2 | Push `maven` to `origin` | Push scope | `origin/maven` equals the local release commit | pending |
| 3 | Create the annotated tag `2.0.2` on the release commit | Tag create scope | A local annotated tag object that peels to the release commit | pending |
| 4 | Push `refs/tags/2.0.2` to `origin` | Tag push scope | The remote tag object equals the local one | pending |
| 5 | Create the GitHub release `2.0.2` whose notes are the `2.0.2` section of `CHANGELOG.md` | Release scope, after the exact command is previewed | A published release, no draft and no prerelease, that references the tag | pending |
| 6 | Record the closure and the next entry point in this register, commit and push | Commit/add scope and Push scope | The register reads released, with the evidence of every row | pending |

##### Release Verification Plan

| Label | Layer | Timing | Method | Environment | Expected Result | Evidence Target |
| --- | --- | --- | --- | --- | --- | --- |
| Release Verification 1 | Version consistency | pre-change | The pre-checks of Version Changes; `make -s print-SRC_TAG`; `git status` of the candidate | The author's host, `maven` after M1 to M3 | The fields hold the Before values, `SRC_TAG` is `2026-11`, the tree is clean and equals `origin/maven` | The command output with the candidate commit |
| Release Verification 2 | Integrated re-runs | pre-change | `bash book/scripts/check-generated.bash`; `mdbook build book`; `EXPECTED_BRANCH=maven tests/run-all-tests.bash --local`; `make -s print-SRC_TAG` against the block of `book/src/build/select-commit.md`; the mapping of M2 / T1 for the commits after the closure of M2 | The author's host, the candidate commit | No difference, a successful build, every local phase passes, the output equals the block, and no commit of the paths of M2 is unmapped | The run logs with the candidate commit |
| Release Verification 3 | Installation and operation | pre-change | The six selected cases of `docs/README.vmtests.md` through the shipped VM driver | Six fresh guests, Debian 13 and Rocky Linux 8.10 | Every case ends with the verdict Passed | The evidence directory of each case |
| Release Verification 4 | Version consistency | post-change | The post-checks of Version Changes; `git diff --stat <candidate> <release commit>` | The author's host, the release commit | The fields hold the Planned After values, and the release commit differs from the candidate of Release Verification 2 and Release Verification 3 only in the two files | The command output with the release commit |
| Release Verification 5 | Release objects | post-release | `git ls-remote --tags origin refs/tags/2.0.2` with the peeled commit; `gh release view 2.0.2`; `gh run list --workflow book.yml --branch maven --limit 1` and the jobs of that run | `origin` and GitHub | The tag peels to the release commit and the release is published and latest. The latest run of the workflow `Appliance book` on `maven` succeeded in its three jobs; the release commit changes no path that starts the workflow, so that run belongs to an earlier commit of the candidate | The object identifiers and the run number |
| Release Verification 6 | Installation from the release | post-release | One SQLite case for each operating system that follows the install page at the tag `2.0.2` | Two fresh guests, Debian 13 and Rocky Linux 8.10, with EPICS Base | `Installation completed.`, a verdict line that starts with `health PRESENT` and a passed PV test | The installer output, the health output and the commits of the checkout and the source |
| Release Verification 7 | Tracker and next line | post-release | `gh api repos/jeonghanlee/epicsarchiverap-env/milestones?state=open`; `gh issue list --state open`; a read of the entry point of this register | GitHub and the register | No open milestone or issue belongs to 2.0.2, and the entry point states the released state and the owner's decision on a next line | The command output and the commit of Release Execution 6 |

##### Release Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| Release Verification 1 | Not run | The author's host | Pending | none |
| Release Verification 2 | Not run | The author's host | Pending | none |
| Release Verification 3 | Not run | Six fresh guests | Pending | none |
| Release Verification 4 | Not run | The author's host | Pending | none |
| Release Verification 5 | Not run | `origin` and GitHub | Pending | none |
| Release Verification 6 | Not run | Two fresh guests | Pending | none |
| Release Verification 7 | Not run | GitHub and the register | Pending | none |

##### Closure Evidence

- none

##### GitHub Projection

Title: Release 2.0.2
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

## Backlog

M5 is unassigned and Deferred. Backlog rows are excluded from the release tally.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Storage | M5 | LTS retrieval pre-processing (`pp`) | Milestone | Deferred | No | D1, D2 | D2 defers this work on 2026-11-09 because actual pp usage is unknown. Reviewed draft retained; a new dated resumption decision is required; [detail](#m5---lts-retrieval-pre-processing-pp) |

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

## History

| Reset Date | Prior State Commit |
| --- | --- |
| 2026-12-03 | 23ba2b056e8686166408976512f58ad5ebd19606 |
