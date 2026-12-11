# Commands and checks of the upgrade script

The script `scripts/upgrade-local.bash` runs the steps of the [upgrade procedure](upgrade-maintenance.md) one at a time or all together. Each step ends with its checks, and a failed check stops the run. The procedure holds the reasons and the recovery steps; this page lists what the script runs and what it checks.

Run the script as the ordinary account that owns the checkout and can use `sudo`, from a terminal, in the checkout root. The script never passes `--yes` to an installer and never sends an answer to an installer question: the operator answers both questions of step 6.

## Commands

| Command | Action |
| :--- | :--- |
| `list` | Prints the seven steps. |
| `step <n>` | Runs step `n` (1 to 7). Step 1 creates the run directory; later steps use it. |
| `all` | Creates a run directory and runs steps 1 to 7 in order, stopping at the first step with a failed check. |

## Options

| Option | Used by | Meaning |
| :--- | :--- | :--- |
| `--backend <name>` | step 1 | `sqlite` (default), `mariadb-uds` or `mariadb-tcp`; selects the installer and its options as the procedure does. |
| `--socket <path>` | step 1 | Socket of the existing MariaDB; required by `mariadb-uds`. |
| `--environment-commit <hash>` | step 2 | Approved full commit hash of this repository. |
| `--source-commit <hash>` | step 2 | Approved full commit hash of the application source; written as `SRC_TAG` in `configure/RELEASE.local`. |
| `--pv <name>` | step 1 | A representative PV. Give at least two. |
| `--changing-pv <name>` | step 1 | One of the `--pv` names whose value changes. |
| `--storage-covered` | step 5 | Confirms that every STS, MTS and LTS filesystem has a snapshot or copy. |
| `--run-dir <path>` | every command | Run directory. The default is `work/upgrade/<UTC time>`; steps after step 1 use `work/upgrade/latest`. |

Step 1 stores the options in the run directory, so a later step needs no repeated option except `--storage-covered`.

## Steps and checks

| Step | Action | Checks |
| :--- | :--- | :--- |
| 1 | Records the installation and the baseline | Branch is `maven`; checkout is clean; installation is present; two or more PVs and a changing PV are named; installed state, `context.xml` and the `ARCHAPPL_` lines are recorded; the changing PV has samples in the baseline interval. |
| 2 | Merges the approved environment commit with `--ff-only` and sets `SRC_TAG` | `HEAD` equals the environment commit; `make -s print-SRC_TAG` prints the source commit. |
| 3 | Selects the installer and checks the host tools | The installer file exists; every host tool of the backend is installed (`curl`, `jq`, `unzip`, `sha512sum`, `systemctl`, `timeout`, `flock`, `script`, `pgrep`, and `sqlite3`, `lsof`, `runuser` for SQLite or `mysql`, `mysqldump`, `gzip` for MariaDB). |
| 4 | Runs the installer with `--plan` and `--inspect` | Both exit 0; `installation present`; no layer refuses; the changed layers are listed. Without changed layers, steps 5 and 6 do nothing. |
| 5 | Stops the health units and the appliance, runs `dbBackup`, and copies the recovery set | `--storage-covered` is given; the appliance unit is inactive, and each health unit is inactive or, when the stop ended a running check, failed; no appliance JVM remains; `dbBackup` exits 0; the backup file exists and passes `PRAGMA integrity_check` (SQLite) or `gzip -t` (MariaDB); the install tree and the backup are copied with a checksum. |
| 6 | Runs the installer in a recording terminal | Step 5 passed; the installer exits 0; the layers of the apply question equal the layers of step 4; the log holds `Installation completed. All required installation checks passed.` |
| 7 | Verifies the upgraded appliance | The seven checks of the verification section of the procedure: units, health and four startup states; version and identity; site values; PV count and states; a sample of the changing PV stamped after the apply, and the fixed interval; the installer PV test when it ran; the final inspection with every layer unchanged. |

A failed check of step 5 after the stop leaves the appliance and the health units stopped, and no installed file has changed; the [recovery section](upgrade-maintenance.md#recover-an-interrupted-or-failed-update) of the procedure says what to do first.

Step 6 needs a terminal on its input, because the installer asks its questions there. The script runs the installer under `script`, which records the output in `install.typescript` and `install.log` and passes the typed answers through.

## Run directory

| Path in the run directory | Content |
| :--- | :--- |
| `run.env` | The options and values that later steps read. |
| `results.tsv` | One line per step run: step, `pass` or `fail`, UTC time, failed-check count. |
| `pre/` | The record of step 1; `context.xml` has mode 600 because it can hold the database password. |
| `baseline/`, `after/` | The retrieved intervals and states before and after the upgrade. |
| `plan.txt`, `inspect.txt` | Output of `--plan` and `--inspect` from step 4. |
| `recovery/` | `dbBackup` output, the backup file, the install tree archive, the unit files and `recovery.sha256`. |
| `install.typescript`, `install.log` | The raw and the cleaned terminal record of step 6. |

## Exit status

| Status | Meaning |
| :--- | :--- |
| 0 | The command ran and every check passed. |
| 1 | A step ran and at least one check failed. |
| 2 | Wrong usage or a missing precondition, such as a missing run directory. |

## Target commit of step 2

Step 2 merges the environment commit with `--ff-only` and requires `HEAD` to equal it afterwards. The script is part of the repository, so the target commit must contain the script, and a checkout that holds the script cannot target an earlier commit such as the tag `2.0.2`, which does not hold it. For such an update, run the steps of the [upgrade procedure](upgrade-maintenance.md) by hand.

A checkout that does not hold the script yet needs the commit that holds it before step 1. First record the Git state and the installed version by hand, as step 1 of the procedure describes. Then check that the checkout is on the branch `maven` and has no uncommitted changes, run `git fetch origin` and `git merge --ff-only <environment_commit>` in the checkout, and run the script with `--environment-commit` set to that same commit. Step 1 then records the new `HEAD`, and step 2 finds the merge already done.

## Run the steps

Run all steps in one command. Replace each placeholder with the value of the installed host:

```bash
bash scripts/upgrade-local.bash --pv '<changing_pv>' --pv '<second_pv>' --changing-pv '<changing_pv>' --environment-commit '<environment_commit>' --source-commit '<source_commit>' --storage-covered all
```

Run the steps one at a time with the same options on the first step that uses them:

```bash
bash scripts/upgrade-local.bash --pv '<changing_pv>' --pv '<second_pv>' --changing-pv '<changing_pv>' step 1
bash scripts/upgrade-local.bash --environment-commit '<environment_commit>' --source-commit '<source_commit>' step 2
bash scripts/upgrade-local.bash step 3
bash scripts/upgrade-local.bash step 4
bash scripts/upgrade-local.bash --storage-covered step 5
bash scripts/upgrade-local.bash step 6
bash scripts/upgrade-local.bash step 7
```

Verify the run with the last line the script prints: `All steps passed.` for `all`, or `== Step 7: pass (0 failed checks)` for the last step.
