# Install an appliance with SQLite or MariaDB

This page installs a systemd-managed appliance on one host. An installer builds the web application archive (WAR) files from the source that `SRC_TAG` selects, prepares the configuration database, installs the appliance and starts it. The [glossary](../appendix/glossary.md) explains the terms of this page.

Choose the configuration database first. The steps are the same for the three choices; the table names the installer of each and where it finds the database. TCP is the Transmission Control Protocol.

| Configuration database | `<backend>` | Installer | Where the database is |
| :--- | :--- | :--- | :--- |
| SQLite | `sqlite` | `scripts/install-local-sqlite.bash` | The file `ARCHAPPL_SQLITE_FILE`, `/arch/config/archappl.sqlite` by default |
| MariaDB over a Unix socket | `mariadb-uds` | `scripts/install-local-mariadb-uds.bash` | The socket of `--socket <path>`, or `DB_SOCKET`, or the default of the operating system |
| MariaDB over TCP | `mariadb-tcp` | `scripts/install-local-mariadb-tcp.bash` | `DB_HOST_NAME` and `DB_HOST_PORT`, `127.0.0.1` and `3306` by default |

SQLite needs no database server. The default socket is `/run/mysqld/mysqld.sock` on Debian 13, Ubuntu 24.04 and Ubuntu 26.04, and `/var/lib/mysql/mysql.sock` on Rocky Linux 8 and Rocky Linux 10.2.

## Prerequisites

For every configuration database:

- A host that runs a supported operating system and systemd, with `make`, `git`, `realpath` and `bash`. The installer needs these four commands before any step, also with `--plan`. It installs the other packages that it needs unless you pass `--skip-packages`; [Prepare the host for the appliance](prepare-host.md) installs them as a separate step.
- An ordinary user that owns the checkout and can use `sudo`. The installer refuses to run as root and runs the privileged steps with `sudo` itself. An unattended run that applies changes needs `sudo` without a password prompt.
- `configure/CONFIG_SITE.local` absent, or holding only the generated `include` line of a shipped preset. When the file holds anything else, the installer stops with status 1, also with `--plan`. Keep site settings in `../CONFIG_SITE.local`. The prerequisites of [Reinstall or upgrade an appliance](reinstall.md#prerequisites) describe the check and the recovery.
- A source clone without changes to tracked files and without untracked files. The generated site folder and ignored build outputs are allowed; an ignored file under `src` or `.mvn` stops the installer.
- The changes on the host and the network access that [Changes that the installer makes on the host](host-changes.md) lists.
- Optional: an exported `EPICS_BASE` with `softIoc` and `caget`, for the soft input/output controller (IOC) test that the installer offers; [Prepare EPICS Base without compiling](prepare-epics-base.md) installs it. Without it, the answer `y` to the test question stops the installer before it changes anything.

With `--skip-packages`, the host must already have the JDK under `JAVA_HOME` and the other commands that the installer checks: `sudo`, `flock`, `curl`, `jq`, `unzip`, `sha512sum`, `systemctl` and `timeout`, plus `sqlite3`, `lsof` and `runuser` for SQLite or `mysql` for MariaDB. A host without Tomcat, or a run with `--tomcat replace`, also needs `wget`, which the installer does not check.

For MariaDB only:

- The passwords of the database accounts, set in `../CONFIG_SITE.local`: `DB_ADMIN_PASS` for the administrative account and `DB_USER_PASS` for the application account. The defaults in `configure/CONFIG_SITE` are the fixed values `admin` and `archappl`, the same for every installation. A host that keeps them has a server-wide administrative account with a public password, so set your own. [Changes that the installer makes on the host](host-changes.md#passwords-and-who-can-read-them) says where the installer writes the passwords and who can read them.
- Local root socket authentication for MariaDB, unless you use `--existing-db`.
- Over a Unix socket: a socket that the service account (`tomcat` by default) can read and write. The installer checks this with `sudo -n -u tomcat test -S` and `test -w`.
- Over TCP: `DB_HOST_NAME` set to `127.0.0.1`, its default. Write it without quotes when you set it in `../CONFIG_SITE.local`. The installer clears `DB_SOCKET`, and it requires the port of the local server to match `DB_HOST_PORT` before it prepares accounts.

## Steps

1. Print the full installation sequence. The option `--plan` installs and starts nothing, and `--skip-packages` uses the packages of the host.

   ```bash
   bash scripts/install-local-<backend>.bash --plan --skip-packages
   ```

   `<backend>` is the value of the table above: `sqlite`, `mariadb-uds` or `mariadb-tcp`. This static plan includes every stage; a normal run first inspects the installation and selects the work that it needs.

   With `sqlite` on Debian 13 the output is the following, with the path of the repository replaced by `<checkout>`:

   ```text
   Before installation, offer the optional soft IOC test and validate exported EPICS_BASE, softIoc and caget.
   Repository: <checkout>
   OS: debian13
   Source pin: 2026-11
   Install: /opt/epicsarchiverap-maven
   Backend: sqlite
   SQLite: /arch/config/archappl.sqlite
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite debian13.conf
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite init
   + git -C <checkout>/epicsarchiverap-maven-src fetch origin
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite srcupdate
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite db.conf
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite conf.archapplproperties
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite build.mvn
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite conf.install
   If installed, stop epicsarchiverap-maven.service and require it to be inactive before changing installed files.
   + sudo -- make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite sd_health_stop
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite sql.update
   + sudo -- make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite sql.table.fill
   + sudo -- make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite sql.show
   + sudo -- make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite conf.storage
   + sudo -- make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite install
   + write <checkout>/configure/CONFIG_INSTALL.local
   +   ARCHAPPL_SITEID:=als
   +   DB_BACKEND:=sqlite
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=sqlite sd_start
   Wait up to 180 seconds for process health, four startup states and http://localhost:17665/mgmt/bpl/getApplianceInfo
   Show the management UI, four component URLs, health result and appliance information.
   Run the soft IOC PV registration/storage/CSV test if selected before installation; unattended mode skips it.
   ```

   The repository path and the operating system in your output are those of your host, and the source pin is the value of `SRC_TAG`. On a host without Tomcat, the plan lists `tomcat.get`, the check of the archive against its Apache SHA-512 and `tomcat.install` after the `srcupdate` line. When the checkout owner cannot execute an existing Tomcat, the plan prints the two choices of step 4 there.

   The line `+ write` names the file `configure/CONFIG_INSTALL.local`, and the two lines below it are the selection that the installer writes into that file after one comment line. [Changes that the installer makes on the host](host-changes.md#changes-in-the-checkout) describes the file.

   A MariaDB plan has the same stages with `DB_BACKEND=mariadb` and a `DB_SOCKET` value on every make line. The selection below `+ write` has `DB_BACKEND:=mariadb` and a third line, `DB_SOCKET:=/run/mysqld/mysqld.sock` with `mariadb-uds` or an empty `DB_SOCKET:=` with `mariadb-tcp`. The header and the database step of the plan differ. With `mariadb-uds`, the header shows `Backend: mariadb`, `MariaDB socket: /run/mysqld/mysqld.sock` and `Prepare DB/accounts: 1` in place of the `Backend:` and `SQLite:` lines. These lines replace the three `sql.*` lines:

   ```text
   + sudo -- systemctl start mariadb.service
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=mariadb DB_SOCKET=/run/mysqld/mysqld.sock db.addAdmin
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=mariadb DB_SOCKET=/run/mysqld/mysqld.sock db.create
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=mariadb DB_SOCKET=/run/mysqld/mysqld.sock sql.fill
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=mariadb DB_SOCKET=/run/mysqld/mysqld.sock sql.show
   + sudo -- make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=mariadb DB_SOCKET=/run/mysqld/mysqld.sock src_preinst
   + sudo -n -u tomcat -- test -S /run/mysqld/mysqld.sock
   + sudo -n -u tomcat -- test -w /run/mysqld/mysqld.sock
   ```

   With `mariadb-tcp`, the make lines carry an empty `DB_SOCKET=`, and the header shows `MariaDB TCP: 127.0.0.1:3306` in place of the socket line. These lines replace the three `sql.*` lines:

   ```text
   + sudo -- systemctl start mariadb.service
   Require the local root socket server port to match TCP port 3306 before preparing accounts.
   + env DB_BACKEND=mariadb bash -p <checkout>/scripts/mariadb_setup.bash hostnameAdminAdd
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=mariadb DB_SOCKET= db.create
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=mariadb DB_SOCKET= sql.fill
   + make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=mariadb DB_SOCKET= sql.show
   + sudo -- make --no-print-directory -C <checkout> ARCHAPPL_SITEID=als DB_BACKEND=mariadb DB_SOCKET= src_preinst
   ```

2. Optional, for MariaDB: when the database and its accounts exist, add `--existing-db` to the command of step 1 and to the run of step 5.

   With the flag, the plan shows `Prepare DB/accounts: 0` and no account lines. The installer loads the schema and skips the preparation of the database and the accounts, so `DB_USER_PASS` must match the password of the existing application account.

   Without the flag, a run that works on the schema gives the existing administrative and application accounts the configured passwords. It also gives the administrative account `GRANT ALL ON *.* ... WITH GRANT OPTION`, which holds for the whole MariaDB server.

3. In `../CONFIG_SITE.local`, set the values of this host, as in [Override a setting for one host](../configure/override-setting.md). For MariaDB, set the two passwords. Set `DB_SOCKET` as well when the socket is not at the default path, or `DB_HOST_PORT` when the TCP port is not `3306`. For every configuration database you can also set the storage, Tomcat and service-account values. Run the command of step 1 again after the edit, so that the plan shows these values.

4. Optional: decide how the installer handles Tomcat, its questions and the packages.

   - When the plan prints the Tomcat choice, add `--tomcat existing` to use the existing Tomcat after a check of the access as the service user, or `--tomcat replace` to back it up and install the configured version. [Reinstall or upgrade an appliance](reinstall.md) describes the backup.
   - Add `-y` to skip the two questions of the installer. In the Tomcat case, a run with `-y` and without `--tomcat` stops with `Select --tomcat existing or --tomcat replace for unattended installation`.
   - Remove `--skip-packages` when the installer is to install the packages.

5. Install the appliance. Run the command of step 1 without `--plan`, with the options that you chose in steps 2 and 4.

   The installer first asks `Run the PV acquisition/storage/retrieval test? [y/N]`. The default is `N`; `-y` and non-interactive input skip this question.

   The installer then locks the checkout, selects the source, renders the configuration and prints the inspection. For a first installation, it asks `Install packages, build, prepare the database, replace the appliance and start it? [y/N]`. The option `-y` skips the confirmation; non-interactive input without `-y` stops with `Non-interactive stdin; use --yes` after the checkout update.

   For MariaDB, the installer starts `mariadb.service` and, without `--existing-db`, creates or updates the configured database and accounts. The administrative account `DB_ADMIN` receives `GRANT ALL ON *.* ... WITH GRANT OPTION`, at `localhost` over the socket and at `DB_HOST_NAME` over TCP. The application account is `DB_USER`.

6. Wait for the installer to finish. It waits up to 180 seconds for the process health, the four startup states and the `getApplianceInfo` call of `mgmt`. It then shows the management page address, the four component addresses, the health result and the appliance information.

   When you answered `y` to the first question, the installer runs the soft IOC test next and, when the test passes, asks `Select [1/2]:`. The answer `1`, an empty answer or the end of the input stops the soft IOC and leaves the test PV paused. The answer `2` resumes the test PV and keeps the soft IOC running.

   A failure before the installer locks the checkout, such as the check of `configure/CONFIG_SITE.local` or a run as root, prints only `ERROR: <message>` and leaves the checkout and the installation unchanged. After the lock, a failed step prints `Installation stopped during <stage> (exit <status>)`, or `Appliance files are installed. Verification failed (exit <status>)` when the start or the startup check fails. It keeps the data and the build files, does not roll back the run and does not restart the appliance. Correct the cause and run the installer again. [Reinstall or upgrade an appliance](reinstall.md) lists the state that each stage leaves, and [The readiness block of the installer](../operate/health-results.md#the-readiness-block-of-the-installer) explains the block that a failed startup check prints.

## Verification

A run that applies changes prints `Installation completed. All required installation checks passed.` and ends with the health result and the appliance information, as [Check the health of the appliance](../operate/health.md) describes. The appliance runs under systemd as `epicsarchiverap-maven.service`. For MariaDB, `sql.show` lists the tables of the configured database (`DB_NAME`) when the schema step runs.

The readiness block ends with `PV acquisition, storage and retrieval: NOT CHECKED` until the test of [Archive a test PV and check the stored samples](verify-pv.md) runs. When you did not choose the soft IOC test, one more line says so: `Optional PV verification was not selected before installation; PV acquisition, storage and retrieval remain NOT CHECKED.`

A second run with no difference prints `The installation is up to date: no layer differs from the checkout.` and performs no build, service stop, installation or startup verification.
