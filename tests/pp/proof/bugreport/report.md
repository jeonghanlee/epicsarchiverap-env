Hello maven session, please look at this when you have time. Thanks.

## Summary

When a PV's LTS partitions carry cached post-processor files (written by ETL because the store URL has `&pp=<operator>`), a retrieval with that operator returns no bins for the cached range if the operator builds a consolidated stream. The request returns an empty `data` array, and the retrieval log has the line `Skipping event stream without a desc for pv <pv> and post processor <operator>`.

A second defect sits in the same code. The choice between cached files and raw files is made once per request. If any partition in the range has a cached file, the partitions that have no cached file contribute nothing, even when their raw `.pb` file exists. An operator that is not consolidated (`firstSample`, `deadBand`, `ignoreflyers`) then returns a partial answer without any error.

Seen on the appliance build of source commit `0f6d1ccaf756d2364142134bc539d0109a3cbfa1` (tag `2026-11`); all four components report `Archiver Appliance Version 0f6d1cca, built 2026-12-12` through `getVersions` (read from the running objects). The operating system and Java versions (Rocky Linux 8.10, OpenJDK 21.0.13.1) are unconfirmed: they are not recorded in the evidence folder.

## Reproduction

The test PV is `AASOAK:PP:CNT01` (a counter, scalar double). Its LTS store URL carries `&pp=mean_3600&pp=min_3600&pp=max_3600&pp=std_3600&pp=count_3600&pp=median_3600&pp=firstSample_3600&pp=optimized_100&pp=deadBand&pp=ignoreflyers_3600_3&pp=mean_900` (other operators were listed too; the full list is not recorded in the evidence folder). ETL wrote one file per operator and partition next to the `.pb` file, for example `CNT01:2026_12_12_11.mean_3600`.

Control with no cached files: the PV `AASOAK:PP:SIN01` has only `.pb` files in LTS. The same request for `mean_3600` over the same range returns 2 bins.

The script `repro-operators.bash` asks each operator for the range `2026-12-12T10:00:00.000Z` to `2026-12-12T11:59:59.999Z` (partitions of hours 10 and 11) in four states: cached files present, both cached files of the operator moved out of the LTS tree, only the hour 11 cached file moved out, and files restored. The moved files are always put back. The columns are the number of returned data points. Both scripts run on the appliance host and need `curl`, `perl` and `sudo`; the paths and the URL are set at the top of each script. Each request is `GET /retrieval/data/getData.json?pv=<operator>(<pv>)&from=<time>&to=<time>` on the retrieval port.

```
operator               cached   all-aside      hour11-aside   restored
mean_3600              0        2              0              0
min_3600               0        2              0              0
max_3600               0        2              0              0
std_3600               0        2              0              0
count_3600             0        2              0              0
median_3600            0        2              0              0
mean_900               0        8              0              0
optimized_100          0        97             0              0
firstSample_3600       2        2              1              2
deadBand               3437     3437           1637           3437
ignoreflyers_3600_3    6873     6873           3273           6873
```

Read the table as follows.

- Column `cached` against `all-aside`: eight operators return no bins while their cached files exist and return bins when the files are absent. `firstSample`, `deadBand` and `ignoreflyers` return the same count in both states.
- Column `hour11-aside`: with the cached file of one of the two partitions missing, the three operators that are not consolidated lose the data of that partition (2 to 1, 3437 to 1637, 6873 to 3273), and the eight consolidated operators stay at 0.

A request that is mixed by nature shows the same effect without moving any file. `mixed-range.bash` at 2026-12-13T06:04Z, where the LTS partitions of hours 03 and 04 have `mean_3600` files and the partition of hour 05 has only its `.pb` file:

```
A LTS with pp (20:00-22:00 12th)   mean_3600        bins=0
B LTS pp + no-pp + MTS (03-06 13th) mean_3600        bins=1
C no pp files (05:20-05:50 13th)   mean_3600        bins=2
```

Range A has only cached partitions and returns nothing. Range B covers three hours and returns one bin where three hourly bins are expected, so at least two bins are missing; `evidence-mixed.txt` does not show which hours. Range C has no cached partition and returns bins.

## Analysis

Line numbers are for source commit `0f6d1cca` (tag `2026-11`).

1. `PlainPBStoragePlugin.getDataForPV` (`src/main/edu/stanford/slac/archiverappliance/PlainPB/PlainPBStoragePlugin.java`, lines 291 to 338) lists the files that have the operator's extension. Only when that list is empty (line 320) does it set `askingForProcessedDataButAbsentInCache = true` and list the raw `.pb` files. The comment at line 292 says: "We assume that if things are cached then all of the caches are available."
2. With cached files found, the flag stays `false`. `CallableEventStream.makeOneStreamCallable` and `makeOneEventCallable` (`src/main/org/epics/archiverappliance/retrieval/CallableEventStream.java`, lines 48 to 66) then return the stream without calling `postProcessor.wrap(...)`.
3. For an operator that implements `PostProcessorWithConsolidatedEventStream`, `DataRetrievalServlet.consolidateEventStream` (`src/main/org/epics/archiverappliance/retrieval/DataRetrievalServlet.java`, lines 218 to 235) does not send the stream it receives. The bins are sent only by the overload at lines 197 to 216, which reads `getConsolidatedEventStream()` of the operator. That stream is built inside `wrap(...)`, which was never called, so its description is null and the code logs `Skipping event stream without a desc for pv ...` (lines 207 to 209) and sends nothing.
4. `PvaGetPVData` repeats the same two branches (lines 377 to 397 and 884 to 908). This was read, not run.
5. For an operator that is not consolidated, the stream from the cached file is sent as it is (line 229, under the condition at line 228). That is why these operators are correct when every partition is cached, and why they lose data in the partial case of item 1: the raw files of the partitions without a cached file are never listed.

The oldest commit in this repository that contains the flag and its call sites is `a949151c` of 2015-05-06, "Consolidated previous changes during the import from mercurial. To see what happened before this, check out the mercurial repo." (`git log -S askingForProcessedDataButAbsentInCache`). The history before that import is in the mercurial repository and was not read, so the code may be older. I did not compare with any other fork.

The operators that are consolidated, by source: the `SummaryStatsPostProcessor` family (mean, min, max, count, std, median, variance, popvariance, rms, jitter, kurtosis, skewness, linear, loess, errorbar, stats), `optimized`, `optimizedLastSample`, `caplot`, `lastSample`, `firstFill`, `lastFill`, `nth`, `ncount`. Not consolidated: `firstSample`, `deadBand`, `flyers`, `ignoreflyers`, `twoweek`. Of the consolidated operators, `lastSample`, `firstFill`, `lastFill`, `nth` and `ncount` return an empty stream from `wrap(...)`, and ETL wrote no cached file for `lastSample_3600`, `firstFill_3600`, `lastFill_3600`, `nth_10` or `ncount` in the LTS folder of the two PVs (`evidence-extensions.txt`). Their retrieval is therefore not affected, and a `pp=` entry for them has no visible effect and no log message. `caplot` and `flyers` were not run: the name `caplot_3600` is not in the operator registry, and `flyers_3600_3` produced no file and no log message that I read.

## Evidence for the cause

The cause was found by reading the code and confirmed by a differential execution: the same request on the same data, with only the presence of the cached files changed (table above), and by the log line named in item 3, which appears when and only when a consolidated operator meets cached files. No code was changed, so the statement "this branch is the cause" rests on the code reading plus the differential, not on a run of a changed build. An earlier run with a read audit rule on the cached-file folder recorded `openat` of the cached files by the retrieval process in the cached state; that record is not part of this evidence folder.

## The change

No change was prepared. Directions that were not built or run:

- Decide per partition. For each partition use its cached file when it exists and the raw file, wrapped, when it does not. This removes the second defect and needs the wrapped and the cached streams to be merged by time.
- Send the cached streams of a consolidated operator to the consumer as they are, because their events are already bins. This removes the first defect and needs a check that the merge in `MergeDedupConsumer` keeps the bin order when cached and wrapped streams are mixed.
- Stop ETL from being asked for an operator that cannot write a cache, and log it.

## Related issues

Not searched in this draft; the maven session knows its own issues. The upstream project was not checked.

## Evidence list

- `repro-operators.bash` and `evidence-operators.txt`: the table (counts, build identity line, control, log line count).
- `mixed-range.bash` and `evidence-mixed.txt`: ranges A, B, C and the listing of the partitions of hours 03 to 05.
- `evidence-extensions.txt`: the number of files per extension in the LTS folder of the PV (40 `.pb` files for the two PVs together; `mean_3600` 19; no file for `lastSample_3600`, `firstFill_3600`, `lastFill_3600`, `nth_10`, `ncount`).
- `evidence-operators.txt`, line `skip-log-lines-total 71`: the count of `Skipping event stream without a desc` log lines. The log lines themselves are not in this folder.
- Source: the files and lines named in the Analysis, at commit `0f6d1cca`.
