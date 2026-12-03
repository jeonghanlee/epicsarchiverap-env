# Book plan

This plan fixes the structure of the book in `book/src`. It is not rendered. Every page is written from the code, the configuration and commands run on a host; the earlier README files of `docs/` are not a source.

## Tool versions

The workflow `.github/workflows/book.yml` builds the book with mdBook 0.5.4 and checks the SHA-256 of the downloaded archive. Build locally with the same version so that a page renders as it is published. The job `generated` runs `make init` and `book/scripts/check-generated.bash`, so a generated page that differs from its generator is reported on every push and pull request that changes the code it reads. On a push to `maven`, the job `deploy` publishes the built book to GitHub Pages.

## Rules of the book

- One page has one type: concept, procedure, reference or tutorial. The title form follows the type: a noun phrase for concept and reference, an imperative for procedure and tutorial.
- A procedure page has an introduction, Prerequisites when there are any, numbered one-action steps and a Verification section.
- A command is published only after it ran as shown on a host. A page whose commands cannot run on the available host does not show them.
- Reference tables that restate code (variables, make targets, script options, judgement thresholds) are generated from the code by a script under `book/scripts/`, so the page and the code cannot differ.
- Headings use sentence case and 3 to 11 words. `SUMMARY.md` reaches every page.

## Structure

Verification classes: **H** the commands run on this host as shown; **S** they run against a scratch appliance installed on a disposable guest; **P** the real step needs root, systemd or a VM, so only a plan or a read-only output runs on this host; the page shows only what ran.

### Part 1: Understand the appliance

| Page | Type | Source in the code | Verification |
| :--- | :--- | :--- | :--- |
| Components of the appliance | concept | `site-template/appliances.xml.in`, `archappl.conf.in`, `mgmt.conf`, `engine.conf`, `etl.conf`, `retrieval.conf`, `configure/CONFIG_TOMCAT` | H: `make -s print-*`, the generated `appliances.xml` |
| Storage tiers and the movement of data | concept | `site-template/policies.py.in`, `configure/CONFIG_SITE` (`ARCHAPPL_*_GRANULARITY`, `ARCHAPPL_STS_HOLD`, `ARCHAPPL_MTS_HOLD`; `gather=1` is fixed in the template) | H: generated `policies.py` |
| The data journey of a file from STS to LTS | concept | `etl/common/ETLPassDriver`, `ETLPassTicker`, `PBThreeTierETLPVLookup`, `ETLJob` and `PlainPBStoragePlugin.getETLStreams` of the selected source; `site-template/policies.py.in` | H: runs of the real classes under a simulated clock, listed on the page |
| The path of `policies.py` from the template to a PV | concept | `DefaultConfigService`, `ArchivePVState`, `DataRetrievalServlet`, `PBThreeTierETLPVLookup` of the selected source; `site-template/archappl.conf.in`, `configure/RULES_INSTALL` | H: read of the code; no command is shown |
| Operators at retrieval and in a store | concept | `PlainPBStoragePlugin`, `ETLJob`, `DataRetrievalServlet`, `retrieval/postprocessors` of the selected source | H: read of the code; no command is shown |
| Build and install stages of the repository | concept | `Makefile`, `configure/RULES*`, `make -n install` | H: `make -n` output |
| Ways a site changes the appliance | concept | `configure/CONFIG_SITE`, `CONFIG_SITE.local`, `site-template/siteid`, `RULES_SRC` | H |

### Part 2: Install and verify an appliance

| Page | Type | Source in the code | Verification |
| :--- | :--- | :--- | :--- |
| Prepare the host for the appliance | procedure | `configure/os/*.pkgs`, `scripts/install_os_packages.bash` | P |
| Install an appliance with SQLite or MariaDB | procedure | `scripts/install-local-sqlite.bash`, `install-local-mariadb-uds.bash`, `install-local-mariadb-tcp.bash`, `install-local-common.bash`, `configure/CONFIG_SQL` | P: `--plan` of each installer |
| Archive a test PV and check the stored samples | procedure | `scripts/verify-local-pv.bash`, `verify-local-pv-curl.bash` | S |
| Reinstall or upgrade an appliance | procedure | `install-local-common.bash` (what an install replaces and keeps) | P |
| Upgrade an appliance during a maintenance window | procedure | `scripts/install-local-*.bash` (`--plan`, `--inspect`), `install-local-common.bash`, `configure/RULES_SYSTEMD` | P |
| Changes that the installer makes on the host | reference | `install-local-common.bash`, `configure/RULES_FUNC`, `site-template/systemd` | P |

### Part 3: Build from source

| Page | Type | Source in the code | Verification |
| :--- | :--- | :--- | :--- |
| Fetch and build the web applications | procedure | `make init`, `make build`, `configure/RULES_SRC` | H |
| Select the source commit to build | procedure | `configure/RELEASE` (`SRC_TAG`), `RULES_SRC` | H |

### Part 4: Configure the appliance

| Page | Type | Source in the code | Verification |
| :--- | :--- | :--- | :--- |
| Configuration variables and their defaults | reference | `configure/CONFIG*`; generated by `book/scripts` | H |
| Override a setting for one host | procedure | `configure/CONFIG_SITE.local` | H |
| Local runtime environment | reference | `scripts/archappl-config.bash`, `scripts/archappl.bash`, `site-template/archappl.conf.in`, `configure/RULES_INSTALL` | H |
| Site folder layout | reference | `site-template/siteid` | H |
| Storage policy parameters | reference | the class comment of `PlainPBStoragePlugin` in the selected source; generated | H |
| Files of an installation | reference | `make -n install`, `site-template/systemd` | H |

### Part 5: Operate the appliance

| Page | Type | Source in the code | Verification |
| :--- | :--- | :--- | :--- |
| Start and stop actions of the appliance | reference | `scripts/archappl.bash`, `make sd_*` | S |
| Check the health of the appliance | procedure | `scripts/archappl.bash health`, `make sd_health_*` | S |
| Health check results | reference | `scripts/archappl.bash` exit and `FAIL` names | S |
| Journal identifiers of the components | reference | `configure/CONFIG_SYSTEMD`, `RULES_SYSTEMD` | S |
| Change a log level at run time | procedure | `scripts/archappl.bash loglevel` | S |
| Storage use reporting | reference | `scripts/archappl.bash storage`, `check_storage_placement.bash` | S |
| Backup and restore actions of the configuration database | reference | `scripts/mariadb_setup.bash`, `database_common.bash`, `sqlite_database.bash` | S: no command is shown |

### Part 6: Use the management interface

| Page | Type | Source in the code | Verification |
| :--- | :--- | :--- | :--- |
| The pages of the management interface | concept | `mgmt/staticcontent/*.html` of the selected source | H: read of the code; no command is shown |
| Judgements of the System pages | reference | `js/system/judge.js` `THRESHOLDS`; generated | H |
| Find and pause a PV on the Browse PVs page | procedure | `js/browse.js`, `index.html` | S |

### Tests of the repository

The book has no part on the tests of the repository. Its reader installs and operates an appliance; the local suite and the VM verification serve a developer of the repository and are described in `tests/README.md` and `docs/README.vmtests.md`. The introduction of the book links to `tests/README.md`.

### Appendices

| Page | Type | Source in the code | Verification |
| :--- | :--- | :--- | :--- |
| Make targets of the repository | reference | `make help`; generated | H |
| Options of the repository scripts | reference | `--help` of each script; generated | H |
| Glossary of terms used in the book | reference | terms defined in the pages | H |

## Tutorial decision

The book has no tutorial. A tutorial would repeat "Install an appliance with SQLite or MariaDB" and "Archive a test PV and check the stored samples" step for step, and the installation changes the host and needs root privilege and systemd, so a tutorial would have to repeat that work on every host. The introduction of the book states this reason.

## Order of writing

1. Concept pages of Part 1 and the reference pages generated from code (Part 4, Part 6 judgements, appendices): they need only a read of the code and run on this host.
2. Procedures that run on a scratch appliance (Parts 5 and 6).
3. Build procedures (Part 3).
4. Install procedures (Part 2): only a plan runs on this host, and the install steps run on disposable guests.
5. Glossary and the introduction's final form.
6. GitHub Actions deployment, last.

## Decisions

- The interface is part of the source repository; the book describes it as the selected source carries it, and the judgements page is generated from that source's `judge.js` (`AA_SOURCE_CLONE` overrides the clone).

## Status

The introduction and the 34 pages of this plan are written from the code and from commands that ran on the author's host or on a disposable guest. The classes of the plan hold as follows.

| Class | Pages | What ran |
| :--- | :--- | :--- |
| H | Part 1, Part 3, Part 4, the first two pages of Part 6, the appendices | The commands ran as shown on the author's host |
| S | Operate pages, Browse PVs page procedure | The commands ran on a disposable Debian 13 guest with an appliance of the SQLite installer. The steps of the Browse PVs page that need a browser did not run. Its `getPVStatus` call ran for an archived PV and for a PV that is not archived; the `Paused` answer after the browser steps was not observed |
| P | Part 2, including "Archive a test PV and check the stored samples" of class S | `--plan` and read-only commands ran on the author's host. The install steps ran on disposable guests. On Debian 13, one guest for each installer (SQLite, MariaDB over a socket, MariaDB over TCP): the package script, a first installation, a run without a difference and the maintenance upgrade procedure to a newer source commit. On each of the two MariaDB guests the first run of the installer stopped with exit status 2 on a network failure, in the source clone and in the Maven download, and left no `configure/CONFIG_INSTALL.local`; the next run completed the installation. On Rocky Linux 8, one guest: the package script and, with the MariaDB socket installer, a first installation and a run without a difference. On the Debian 13 socket guest also one run with `--tomcat replace` and the soft IOC test. In the upgrade run of the SQLite guest the optional soft IOC test failed once while the installer reported `Installation completed.`; four later runs of the test on that guest passed, and the cause was not found. Not run: Rocky Linux 10.2 and Ubuntu, the recovery section of the upgrade page, a schema or storage change, and the PV checks of the upgrade procedure on the MariaDB guests |

The generated pages are regenerated with `bash book/scripts/generate-all.bash` and checked with `bash book/scripts/check-generated.bash`.

## Observations about the code

Found while writing, outside the book:

- `scripts/archappl.bash` listed `h` as "this screen" in its usage while the `h` case did nothing; the argument is removed from the usage and is now an unknown argument, and `help` prints the usage.
- The `<os>.conf` targets delete `configure/CONFIG_SITE.local` and rewrite it, and the installers run them first; site values belong in `../CONFIG_SITE.local`.
- After an installation with the SQLite installer, a `make` call without `DB_BACKEND` used the repository default `mariadb`, so `make sd_install` wrote a unit that requires `mariadb.service` and `make sd_start` failed. The installers keep their selection in `configure/CONFIG_INSTALL.local`, which such a call reads.
