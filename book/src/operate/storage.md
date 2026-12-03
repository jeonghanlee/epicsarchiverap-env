# Storage use reporting

The control script reports how much space the three stores use, and the health check compares each store with a threshold. This page lists both reports and explains the placement check that runs when the storage folders are prepared. The [glossary](../appendix/glossary.md) explains the terms of this page.

## What the control script reports

| Action | What it prints |
| :--- | :--- |
| `storage` | The size of each folder under `ARCHAPPL_STORAGE_TOP` and the total, with a time stamp, from `du --total --human-readable --time` run with `sudo` |
| `storage all` | The same, with every file listed as well as the folders |
| `health` | One `storage path=...` line for the archive root and for each of the short, medium and long term folders, with the file system usage against `ARCHAPPL_STORAGE_ALARM_PERCENT` (85 by default) |

The `storage` actions need `sudo` rights, because `du` runs as root. On a large archive the actions can run for a long time and load the disk, because `du` reads every entry of the stores; `storage all` also prints every file. [Health check results](health-results.md) lists the forms of the `storage path=...` lines and their status words.

## Output of the storage action

The action reads the `archappl.conf` next to the script, so it runs from the installed location and not from a checkout. The folder `<install_location>` is `AA_INSTALL_LOCATION` (`/opt/epicsarchiverap-maven` by default; `make -s print-AA_INSTALL_LOCATION` prints it), which holds `archappl.bash` and `archappl.conf`. The following command prints the report:

```bash
bash <install_location>/archappl.bash storage
```

The output starts with an empty line. The following lines are an excerpt of the rest, with `ARCHAPPL_STORAGE_TOP` shown as `<storage_top>` and the folders below the store roots left out:

```text
>>>> Storage Status at 2612020844

4.0K	2026-12-02 08:40	<storage_top>/lts/ArchiverStore
8.0K	2026-12-02 08:40	<storage_top>/lts
116K	2026-12-02 08:43	<storage_top>/config
4.0K	2026-12-02 08:40	<storage_top>/mts/ArchiverStore
8.0K	2026-12-02 08:40	<storage_top>/mts
16K	2026-12-02 08:44	<storage_top>/sts/ArchiverStore
20K	2026-12-02 08:44	<storage_top>/sts
156K	2026-12-02 08:44	<storage_top>
156K	2026-12-02 08:44	total
```

The header carries the time in the form `yymmddHHMM`. Each line has the size, the latest modification time in the folder, and the path. `du` prints a folder after its contents, so the last two lines are the storage top and the total.

## The placement check

When `make conf.storage` prepares the folders, `scripts/check_storage_placement.bash` reports a store that shares the root file system or lies under a user's home directory. The check only warns and always exits `0`; the placement and the size of the stores belong to the host.

The behavior comes from `scripts/archappl.bash` and `scripts/check_storage_placement.bash`.
