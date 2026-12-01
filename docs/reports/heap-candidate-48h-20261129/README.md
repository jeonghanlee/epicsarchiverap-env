# Results of the 48-hour heap observation at the candidate heaps

The repeat of the 48-hour observation of the per-component Java heap of the four appliance JVMs under the 100 scalar PV load, with the candidate heaps of decision D83 of `docs/milestone-9576820.md` at commit `cc2113c`. It ran `tests/heap/run-baseline.pl` (the tools of `tests/heap` as of commit `22321b7`) on one fresh guest with the settings of `docs/reports/heap-baseline-settings-draft-20261123.md` and the baseline results in `docs/reports/heap-baseline-48h-20261125/README.md` as the reference. All times are UTC. The raw files (GC logs, sampler CSV, CA output, query responses, the copied blocks) are in a private evidence folder and are not part of this folder.

## The run

| Item | Value |
| :--- | :--- |
| Guest | Rocky Linux 8.10, 2 vCPU, 8 GiB memory, no swap, nothing installed before the appliance |
| Heaps | engine and retrieval 1 GiB (`-Xms1024M -Xmx1024M`), mgmt and etl 256 MiB, G1; the engine and retrieval values come from a line appended to the component `conf` file, and the log shows `Heap Min/Max Capacity` 1024M for both |
| GC log | `filecount=0`: no rotation, one file per JVM (`gc-<pid>.log`) |
| JVM start | all four at 2026-11-27T16:44:26Z (`jvm-start-utc.txt`); mgmt 61048, engine 61058, etl 61067, retrieval 61077 |
| Collectors | sampler and CA observer from 2026-11-27T16:48:54Z, 174,600 s |
| `R` (all 100 PVs report `Being archived`) | 2026-11-27T16:50:36Z, which is 370 seconds of JVM uptime |
| No-query interval | `R` + 6 h to `R` + 42 h (JVM uptime 21,970 to 151,570 s) |
| Query phase | four clients from 2026-11-29T10:50:36Z to 16:50:35Z; the query interval is `R` + 43 h to `R` + 48 h (155,170 to 173,170 s) |
| Cutoff | 2026-11-29T16:50:36Z (`R` + 48 h) |
| Evidence blocks | 9 (`blocks-summary.txt`), all with `"ok": true`; blocks 1 to 7 took under a minute, block 8 16 minutes and block 9 19 minutes; all copies ended with exit status 0 |
| Watchdog | 873 checks from 2026-11-27T16:49Z to 2026-11-29T17:31Z, no `ALERT`, `WATCH-END` at 17:35:54Z (`watch.log`) |

Every event of the schedule ran at its planned time (13 events, each 0 s late; `stages.csv`).

## Results of the GC analysis

Settings of the analysis: Young collections required for all four JVMs, at least 5 events per bin, heap-change tolerance 2 MiB and growth-rate tolerance 0.5 MiB per hour, continuing growth only when both are exceeded. The analysis ran on two separate copies of the logs (SHA-256 identical to the manifest of block 9, and each a prefix of the log on the guest) for each interval, and the two outputs of every interval are identical (`analysis-*.json` is the output of one copy).

Bins of equal duration: event count, median heap after collection in MiB. Only the classes with a computed or inconclusive trend are listed; Remark and Cleanup pauses are not listed because the analysis computes no trend for them.

### No-query interval, R + 6 h to R + 42 h (36 hours)
| JVM | Class | Events | Bin 1 / bin 2 / bin 3 / bin 4 | Trend |
| :--- | :--- | :--- | :--- | :--- |
| mgmt | Young | 274 | 68, 63 / 69, 63 / 69, 63 / 68, 63 | computed: change 0 MiB, slope 0 MiB/h, no growth |
| engine | Young | 309 | 77, 37 / 78, 37 / 77, 38 / 77, 38 | computed: change 1 MiB, slope 0.044444 MiB/h, no growth |
| etl | Young | 219 | 56, 71 / 54, 71 / 54, 71 / 55, 72 | computed: change 1 MiB, slope 0.033333 MiB/h, no growth |
| retrieval | Young | 41 | 10, 31 / 11, 32 / 10, 32 / 10, 32 | computed: change 1 MiB, slope 0.033333 MiB/h, no growth |

### Query interval, R + 43 h to R + 48 h (5 hours)
| JVM | Class | Events | Bin 1 / bin 2 / bin 3 / bin 4 | Trend |
| :--- | :--- | :--- | :--- | :--- |
| mgmt | Young | 39 | 10, 63 / 9, 63 / 10, 64 / 10, 64 | computed: change 1 MiB, slope 0.32 MiB/h, no growth |
| engine | Young | 44 | 11, 39 / 11, 39 / 11, 39 / 11, 39 | computed: change 0 MiB, slope 0 MiB/h, no growth |
| etl | Mixed | 5 | 1, 32 / 1, 29 / 2, 27.5 / 1, 26 | inconclusive: Bin 1 has 1 events, the minimum is 5 |
| etl | Young | 23 | 16, 35 / 3, 29 / 2, 27 / 2, 27 | inconclusive: Bin 2 has 3 events, the minimum is 5 |
| retrieval | Mixed | 32 | 14, 30 / 11, 29 / 1, 29 / 6, 28.5 | inconclusive: Bin 3 has 1 events, the minimum is 5 |
| retrieval | Young | 3272 | 745, 30 / 809, 29 / 870, 30 / 848, 30 | computed: change 0 MiB, slope 0.08 MiB/h, no growth |

### Whole run, R to R + 48 h (for context, not a comparison of the settings)
| JVM | Class | Events | Bin 1 / bin 2 / bin 3 / bin 4 | Trend |
| :--- | :--- | :--- | :--- | :--- |
| mgmt | Mixed | 15 | 15, 63 / 0, None / 0, None / 0, None | inconclusive: Bin 2 has 0 events, the minimum is 5 |
| mgmt | Young | 353 | 76, 63 / 92, 63 / 92, 63 / 93, 63 | computed: change 0 MiB, slope 0 MiB/h, no growth |
| engine | Mixed | 1 | 1, 36 / 0, None / 0, None / 0, None | inconclusive: Bin 1 has 1 events, the minimum is 5 |
| engine | Young | 414 | 103, 37 / 104, 37 / 103, 38 / 104, 38 | computed: change 1 MiB, slope 0.033333 MiB/h, no growth |
| etl | Mixed | 8 | 1, 32 / 0, None / 0, None / 7, 29 | inconclusive: Bin 1 has 1 events, the minimum is 5 |
| etl | Young | 263 | 58, 71 / 72, 71 / 72, 71 / 61, 72 | computed: change 1 MiB, slope 0.025 MiB/h, no growth |
| retrieval | Mixed | 34 | 1, 31 / 0, None / 0, None / 33, 29 | inconclusive: Bin 1 has 1 events, the minimum is 5 |
| retrieval | Young | 3908 | 13, 31 / 14, 32 / 14, 32 / 3867, 30 | computed: change -1 MiB, slope -0.025 MiB/h, no growth |

No Full collection occurred in any JVM in any interval. The etl JVM had 4 Young collections with an evacuation failure in the whole run, at JVM uptime 8,436 s, 20,590 s, 146,646 s and 150,126 s (2 of them in the no-query interval); the other JVMs had none. In those four events the heap before the collection was 249 to 255 MiB of the 256 MiB, and the heap after was 44, 71, 74 and 118 MiB. The 99th percentile of the Young pauses (whole run) was 10.0 ms (etl), 11.7 ms (retrieval), 19.2 ms (engine) and 19.9 ms (mgmt); the longest Young pause was 83.0 ms (engine).

## Result by the accepted rules

- **No-query interval:** the four required Young comparisons are computed and none shows continuing growth.
- **Query interval:** the Young comparisons of mgmt, engine and retrieval are computed and show no continuing growth. The Young comparison of the etl JVM is **inconclusive**: its bins 2 to 4 hold 3, 2 and 2 events and the minimum is 5. Events of another interval are not borrowed. As in the baseline, this comparison is not decided by this observation.
- **Mixed collections** are reported and not required: retrieval 32 events in the query interval, etl 5, mgmt and engine none; all of their comparisons are inconclusive by the same minimum of events.

## Verdict

The verdict of 2026-11-30 for the sizing repeat (T4) is **Passed, with limits**:

- **Engine 1 GiB, retrieval 1 GiB and mgmt 256 MiB:** the criteria of T4 are met. The required Young comparisons are computed in both intervals and show no continuing growth, and no JVM, client or host had an out-of-memory kill or an unexpected restart.
- **etl 256 MiB:** the comparison of the query interval is inconclusive (insufficient evidence), as in the baseline, so a recommendation for the etl JVM in the query phase is withheld. The comparison of the no-query interval is computed and shows no growth.
- **The etl observations below** (the median after collection and the evacuation failures) are recorded as an observation and not investigated; no cause is claimed.

## Against the baseline

Observed values of the two runs, not a comparison under the accepted rules (the guest memory, the heaps of engine and retrieval and the GC log option differ by decision D83):

| JVM | Heap | Median after Young collections, baseline (MiB) | Median after Young collections, this run (MiB) |
| :--- | :--- | :--- | :--- |
| mgmt | 256 MiB in both runs | 64 | 63 |
| engine | 256 MiB, then 1 GiB | 40 to 42 (no-query bins) | 37 to 38 |
| etl | 256 MiB in both runs | 34 | 71 to 72 |
| retrieval | 256 MiB, then 1 GiB | 33 (no query), 29 to 33 (four clients) | 31 to 32 (no query), 29 to 30 (four clients) |

The etl JVM has the same heap and the same workload in both runs, yet its median after collection is about twice as high and four collections ended with an evacuation failure, which the baseline did not have (it had no evacuation failure in any JVM). The reason was not examined in this observation.

## Other facts of the run

| Item | Value |
| :--- | :--- |
| Samples | 34,920 samples, 1,606,320 rows, spacing 4.987 to 5.013 s, one `start_ticks` per process (no restart of any monitored process) (`sample-summary.txt`) |
| Resident set (MiB, minimum to maximum) | mgmt 416 to 513, engine 588 to 923, etl 387 to 460, retrieval 632 to 911 |
| Host `MemAvailable` | 4,014 to 4,999 MiB (sampler), at least 4,175 MiB at the watchdog checks |
| Guest root filesystem | at most 72 percent (stop rule 80 percent) |
| Queries | 42,261 requests, all HTTP 200, no error; 172.27 GiB of responses, the largest 31.2 MiB; elapsed 3 / 18 / 307 / 1,120 ms (minimum, median, 99th percentile, maximum) (`query-summary.txt`) |
| CA observer output | 7,510,735,585 bytes (about 7.0 GiB) |

## Deviations from the baseline run

1. **Guest memory** is 8 GiB (baseline 4 GiB) and the heaps of engine and retrieval are 1 GiB; both are decided in D83.
2. **The heaps were applied after the installation**: the appliance was installed with 256 MiB for every JVM, then the two component `conf` files were changed and the whole service restarted before the PVs were registered. The first start left four GC logs of 256 MiB JVMs (`gc-59793`, `gc-59798`, `gc-59805`, `gc-59820`) in the evidence folder; they are not analysed. The analysis uses the logs of the JVMs started at 16:44:26Z.
3. **No GC log rotation** (`filecount=0`), so the log of the retrieval JVM is one file of 5,710,928 bytes in the last block copy and no pieces had to be joined.

## What this observation shows and what it does not

Shown by this run (observed values):

1. At the candidate heaps (engine and retrieval 1 GiB, mgmt and etl 256 MiB) the appliance ran 48 hours under the 100 scalar PV load and six hours of four query clients with no out-of-memory kill, no restart, no Full collection and no continuing growth in the computed required comparisons.
2. The occupancy after Young collections stayed low at 1 GiB: engine 37 to 39 MiB and retrieval about 30 MiB. The collections are rarer than at 256 MiB: in the no-query interval the engine had 309 Young events (baseline 1,263) and the retrieval JVM 41 (baseline 167).
3. The resident set at 1 GiB reached 923 MiB (engine) and 911 MiB (retrieval), and the host `MemAvailable` stayed at 4,014 MiB or more on the 8 GiB guest.
4. The retrieval service answered all 42,261 requests of the query phase with HTTP 200, the largest response being 31.2 MiB.
5. The etl JVM, with the same heap and the same workload as in the baseline, gave a median after collection of 71 to 72 MiB (baseline 34) and four evacuation failures (baseline none). The two runs of the etl configuration differ, while the two runs of the mgmt configuration (also 256 MiB in both runs) agree at 64 and 63 MiB.
6. The method works end to end: schedule on time, nine blocks verified, no GC log rotation with `filecount=0`, and two copies of the logs give identical analysis outputs.

Not known after this run:

1. **How much heap engine and retrieval need.** Only the candidate was run; there is no smaller-heap run for them (the array cases ran at 256, 384 and 512 MiB only). The run shows that 1 GiB does not grow under this load, not that it is needed or the lowest sufficient size.
2. **Whether 256 MiB is safe for the etl JVM under load.** Its query-interval comparison is inconclusive in both runs, and in this run four collections started at 249 to 255 MiB of 256 MiB and ended with an evacuation failure. Its humongous allocations were not examined in this run.
3. **Why the etl JVM differs between the two runs**, and how large the run-to-run variation is. The guest memory (8 GiB against 4 GiB), the log option and the unchanged heap cannot be separated by two runs. The mgmt JVM, also unchanged at 256 MiB, agrees between the two runs (64 and 63 MiB); the engine and the retrieval JVM have one run per heap size.
4. **Other loads:** the 500 and 903 PV stages, higher rates, other client counts and windows, and the large-array cases at the candidate heaps. The array cases were not repeated.
5. **Growth slower than the tolerance** (0.5 MiB per hour), which 48 hours cannot exclude.

## Limits of the observation

1. **One run.** One guest and one 48-hour run for this candidate; the run-to-run variation is unknown. The values are observations, not ranges.
2. **The etl comparison of the query interval is inconclusive**, because its JVM collects too rarely for 5 events in each of the four bins of five hours.
3. **The changes against the baseline are several at once** (guest memory, two heaps, log option); the etl difference above cannot be assigned to one of them from this run, and the etl JVM did not change in heap.
4. **One workload and one environment**, as in the baseline: the 100 scalar PV stage, four query clients with scalar requests, Rocky Linux 8.10 and a soft IOC on the same guest. The array cases are separate and were not repeated.
5. **Post-collection heap is an observed occupancy**, not the complete live set, and 48 hours cannot exclude a growth below the tolerance.

## Files

| File | Content |
| :--- | :--- |
| `analysis-noquery.json`, `analysis-query.json`, `analysis-whole.json` | output of `analyze-gc.pl` for the three intervals |
| `sample-summary.txt`, `query-summary.txt` | summaries of the sampler file and the query clients |
| `stages.csv`, `watch.log`, `blocks-summary.txt`, `jvm-start-utc.txt`, `frozen.sha256` | stage record, watchdog log, status of the nine blocks, JVM start times, hashes of the records at the start of the analysis (`plan.json` and the manifest of block 9 are in the private evidence folder, so their hashes cannot be checked from this folder; the evidence path in the registration row of `stages.csv` is replaced by `<evidence-dir>`, so the hash of this `stages.csv` differs from its line in `frozen.sha256`) |
| `SHA256SUMS` | SHA-256 of every file of this folder except this README |
