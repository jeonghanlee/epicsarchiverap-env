# Backup and restore actions of the configuration database

The configuration database holds the registrations of the process variables (PVs), not their samples. The helper `scripts/mariadb_setup.bash` backs it up and restores it for both backends; `DB_BACKEND` selects SQLite or MariaDB. This page lists the actions, the files they write and the conditions under which they refuse to run. No Make target wraps these actions. The samples in the stores need their own backup.

## The three actions

| Action | Arguments | What it does |
| :--- | :--- | :--- |
| `dbBackup` | `[directory]` | Writes one backup file into the directory |
| `dbBackupList` | `[directory]` | Lists the backup directory |
| `dbRestore` | `<stamp> [directory]` | Loads the backup file that carries the stamp |

The stamp is the time part of a backup file name. Without a directory, each action uses the default directory of the backend.

## Conditions before an action runs

| Condition | Applies to | Message when it fails |
| :--- | :--- | :--- |
| The appliance service, the health service and the health timer are inactive, failed or not installed | `dbBackup`, `dbRestore` | `Stop the appliance and health units before maintenance: <unit> (<load_state>/<active_state>)` |
| No process holds the database file or its `-wal` and `-shm` files open | `dbBackup`, `dbRestore` with SQLite | `Open SQLite files or an incomplete open-file inspection` |
| `site-template/mariadb.conf` exists and matches the `DB_` settings in effect | every action with MariaDB | `Run make db.conf before this operation` or `Settings changed; run make db.conf` |
| Root starts the helper directly or with `bash -p` | every action | `Invoke this helper directly or with bash -p.` |

`make sd_stop` stops the appliance service and leaves the health timer running, so the first condition also needs `make sd_health_stop`. The helper stops no unit itself. `dbBackupList` runs while the appliance runs.

Each refusal of the table ends with exit status `2`. The first three messages follow the prefix `Database operation refused:`. With SQLite, a caller that is not root needs `sudo` without a password prompt, because the helper starts itself again through `sudo -n`.

## Files of a backup

| | SQLite | MariaDB |
| :--- | :--- | :--- |
| Default directory | `<ARCHAPPL_SQLITE_FILE>.backups` | `<DB_NAME>_sql_backup` in the checkout |
| File name | `<database_file_name>_<stamp>.sqlite3` | `<DB_NAME>_<stamp>.sql.gz` |
| Stamp | `YYYYmmddTHHMMSSZ`, in Coordinated Universal Time (UTC) | `yymmddHHMM`, in the local time of the host |
| Content | A copy made by the `.backup` command of `sqlite3`, checked with `PRAGMA quick_check` | A `mysqldump` of the database, compressed with `gzip` |
| Account | The service account `AA_USERID` | The application account `DB_USER` |
| Output | The path of the backup file | None |

Both backends write a private temporary file in the backup directory first and publish it under the final name only when it is complete. Neither replaces an existing path. The MariaDB stamp has a resolution of one minute, so a second backup in the same minute stops with `Backup already exists; refusing to overwrite`.

With SQLite, `dbBackupList` prints the names of the backup files in sorted order. With MariaDB it prints an `ls` listing of the directory.

## Rules of a restore

| | SQLite | MariaDB |
| :--- | :--- | :--- |
| State of the database before the restore | The database file and its `-wal` and `-shm` files must be absent | The database `DB_NAME` must exist |
| Check of the backup file | A regular file without side files that passes `PRAGMA quick_check` | `gzip -t` |
| How the data is loaded | A checked copy is published as the database file | The dump is loaded with the administrative account `DB_ADMIN` |
| Result when the state is wrong | `Restore requires an absent database and absent side files`, exit status `2` | Exit status `1`; a message names a missing directory or file, and a missing database gives no message |

To replace an existing SQLite database, back it up, remove it with `make db.drop` and then restore. The backup file stays unchanged. A MariaDB load that fails part way is not undone: the helper has no rollback. No action starts or restarts the appliance.

The procedure [Upgrade an appliance during a maintenance window](../install/upgrade-maintenance.md) takes a backup with `dbBackup` before it installs. The rules of this page come from `scripts/mariadb_setup.bash`, `scripts/database_common.bash` and `scripts/sqlite_database.bash`.
