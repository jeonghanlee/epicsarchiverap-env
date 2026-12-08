# Installer test of the tag 2.0.2 on five operating systems

Report date: 2026-12-08

## Scope

This report records one test of the installers that the tag `2.0.2` of this repository ships. The test runs each of the three shipped installers (`scripts/install-local-sqlite.bash`, `scripts/install-local-mariadb-uds.bash` and `scripts/install-local-mariadb-tcp.bash`) once on each of five operating systems, 15 cases in all, and each case runs on its own guest, on which no appliance was installed before the case. The method is the guest-side case driver described in `docs/README.vmtests.md`.

A case installs the appliance from the source release `2026-11` and observes the installed system. The verdict `[VERDICT] Passed` of a case means that the driver completed its prerequisite checks, the installation, the service and health checks, the database checks, the storage checks and the data path check without a failed check and with an empty error stream.

**Out of scope:** the performance of the appliance, a restart under load, upgrade from an earlier installation, and any operating system that is not listed in the Subject section.

## Subject

| Item | Value |
| :--- | :--- |
| Environment repository | the tag `2.0.2`, which peels to the commit `a477b3f89a1a3a154257bbdb5da3ffebdb9027d0` of the branch `maven` |
| Source | the tag `2026-11` of `epicsarchiverap-maven`, the commit `0f6d1ccaf756d2364142134bc539d0109a3cbfa1` |
| EPICS Base | the tag `1.5.0` of `EPICS-env-distribution`, directory `<os>/7.0.10`, taken with a sparse clone into `/opt/epics` as `book/src/install/prepare-epics-base.md` describes; no compilation |
| Guests | one guest per case, 2 vCPU, 4 GiB of memory and 30 GiB of disk; no appliance was installed on a guest before its case; five guests (Rocky Linux 10.2 mariadb-uds and mariadb-tcp, Ubuntu 24.04 all three) had run the setup of an attempt that stopped before any installer ran, as the section Runs that did not count describes |
| Operating systems | Debian GNU/Linux 13 (trixie), Rocky Linux 8.10, Rocky Linux 10.2, Ubuntu 24.04.4 LTS, Ubuntu 26.04 LTS |
| Case input | per case a JSON file with the expected revisions, the installation paths, the service names and the endpoints; the DB cases write a private `CONFIG_SITE.local` with random passwords that is not retained |

## Method

1. A guest receives the prerequisites: EPICS Base through the sparse clone, and, on Rocky Linux, the Perl packages `perl-interpreter`, `perl-JSON-PP`, `perl-Pod-Usage` and `perl-Time-HiRes`.
2. The checkout is the tag `2.0.2` detached at `a477b3f`. Its tracked files are clean before the case starts, except that a patched case applies its patch (see below) to the clean checkout first.
3. `tests/run-all-tests.bash --case --config <json> --work <dir>` runs the case in the guest. The exit status and the evidence directory are retained.
4. The evidence is packed on the guest, copied to the test host and compared by SHA-256. The source checkout and `CONFIG_SITE.local` are left out of the archive.

The three operating systems Rocky Linux 10.2, Ubuntu 24.04 and Ubuntu 26.04 ran with a temporary patch of the test tool `tests/vm/install.pl`, given to the driver through the `environment_patch` input as the exact tracked diff. Two versions of the patch ran. Version A has two parts: the `%SYSTEMS` table gets the three operating systems, and the message of the check on the supported values lists them. Version B is version A plus a third part: the SQLite query of the database check writes the table name `'table'` in single quotes. Version A ran the cases of Rocky Linux 10.2 mariadb-uds and mariadb-tcp and of Ubuntu 24.04; version B ran the case of Rocky Linux 10.2 sqlite and the cases of Ubuntu 26.04. The column Test tool of the table names the version. The installers and every other tracked file are the tag `2.0.2` unchanged. The change of `tests/vm/install.pl` that this patch carries is the one the repository contains after this report.

## Results

All 15 cases ended with exit status 0 and `[VERDICT] Passed`; the error stream of the driver is empty in each. Times are UTC. The archive column is the SHA-256 of the retained evidence archive of the case.

| OS | Backend | Started | Run ended | Test tool | Archive SHA-256 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Debian 13 | sqlite | 2026-12-07T20:11:01Z | 2026-12-07T20:20:52Z | tag | `57df645501ec719f093912d60652e502ddd25e8a0d5c4496267399e73802bc8f` |
| Debian 13 | mariadb-uds | 2026-12-07T20:20:53Z | 2026-12-07T20:28:52Z | tag | `a55afe8b4c3f9b0da274f5468b5de756fda3d1fd536b8086e147c647117de9b9` |
| Debian 13 | mariadb-tcp | 2026-12-07T20:28:54Z | 2026-12-07T20:37:12Z | tag | `235ae7b1cdec54145ed0128eb46f2e1dec5294bdc635cd217554c2a23e220fee` |
| Rocky 8.10 | sqlite | 2026-12-07T20:37:14Z | 2026-12-07T20:47:56Z | tag | `5cc28a186cbae354571d4b3c0d5cc2119fb92b2833e270afb4701860b3e2a2b4` |
| Rocky 8.10 | mariadb-uds | 2026-12-07T20:47:58Z | 2026-12-07T20:56:25Z | tag | `9877e65170b0f496e8c7d2ecdaed7ebaecd4868cce226e7fbc7576ab42193f1f` |
| Rocky 8.10 | mariadb-tcp | 2026-12-07T20:56:27Z | 2026-12-07T21:05:59Z | tag | `82c7cbf68c1095618120f5505fddbf64c5b8af1dfd9f02b098cbef712091bddb` |
| Rocky 10.2 | sqlite | 2026-12-08T01:20:44Z | 2026-12-08T01:29:43Z | patched B | `4e85792b08abb4838c0779879b3d38181117c4ce36a05035b7204d79ab818991` |
| Rocky 10.2 | mariadb-uds | 2026-12-07T23:01:17Z | 2026-12-07T23:11:44Z | patched A | `0d19117136e8fc9f7f7943b80e1ef6992ffb923c73fa0484aea00db7b49ae32b` |
| Rocky 10.2 | mariadb-tcp | 2026-12-07T23:11:46Z | 2026-12-07T23:20:45Z | patched A | `ab7db517d32a618aa5e59d2426d9c6b27e382149259aa94c16fddf7869c791ba` |
| Ubuntu 24.04 | sqlite | 2026-12-07T23:20:47Z | 2026-12-07T23:29:32Z | patched A | `7fc74cedfe9e2d639ce88cab0d9845f9cc1fdd45ce50a212ac6dff1bb8d80c6b` |
| Ubuntu 24.04 | mariadb-uds | 2026-12-07T23:29:34Z | 2026-12-07T23:38:24Z | patched A | `9afdbcafe91cbfe354c038b019d5f97ba13d7368de7fda0c280bc21b79b9fe11` |
| Ubuntu 24.04 | mariadb-tcp | 2026-12-07T23:38:26Z | 2026-12-07T23:50:29Z | patched A | `1216988c34053de05a94d444368a4f18983f12be37e5e47973044b4fe9060b65` |
| Ubuntu 26.04 | sqlite | 2026-12-08T01:29:44Z | 2026-12-08T01:40:16Z | patched B | `129aa03e88f6755803093235f6add51d43f539f760f61fb5d8ab0ff52a5698a0` |
| Ubuntu 26.04 | mariadb-uds | 2026-12-08T01:40:18Z | 2026-12-08T01:48:53Z | patched B | `84260406e24a40e457eb6fe4c1a7ba919fb9c92de53991bf8215ce242c658049` |
| Ubuntu 26.04 | mariadb-tcp | 2026-12-08T01:48:54Z | 2026-12-08T01:58:15Z | patched B | `802fa0024153bcb764050b82ee4d956d760a148168cef6b4092d470b0ef2a021` |

## Runs that did not count

Two kinds of run ended before a verdict of the installer and are not in the table.

- **Unsupported operating system value.** The first attempt on Rocky Linux 10.2 and Ubuntu 24.04 stopped within about one minute per case with `install.pl: supported OS values: debian13, rocky8`, because the table `%SYSTEMS` of the tagged `tests/vm/install.pl` lists two operating systems. No installer ran in these attempts. The setup of each attempt had already received EPICS Base into `/opt/epics` on its guest; the repetition moved that directory aside and received it again.
- **SQLite query.** The first Rocky Linux 10.2 sqlite case with patch version A ended `[VERDICT] Incomplete` at the step `t2/database`, exit status 2, archive SHA-256 `34ea79416fb50c18eb858955124931ba02921e4843c0f9b2087c21fae3642cc1`. The installation had completed. The query of the check writes `type="table"` with double quotes, and the `sqlite3` of Rocky Linux 10.2 rejects a double-quoted string as a column name (`no such column: "table"`). The case was repeated with the single-quoted query on a new fresh guest and passed; the row in the table is that repetition.

## Limits

- Each case ran once. The report makes no statement about repeatability.
- Only the shipped installers were exercised; the 15 cases are the selected coverage, not a claim about every supported platform.
- The evidence archives are retained on the test host outside the repository; the SHA-256 column identifies them.
