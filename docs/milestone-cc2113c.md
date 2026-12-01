# Work Register

Release line: master (unversioned development on the default branch maven)
Milestone index: cc2113c
Canonical path: `docs/milestone-cc2113c.md`
Canonical branch or ref: maven
Git upstream: origin/maven
Remote tracker: jeonghanlee/epicsarchiverap-env; no open release milestone (observed 2026-10-29 via `gh api repos/jeonghanlee/epicsarchiverap-env/milestones`)

Next session entry point: no work is assigned and no row is Ready. M1 in the Backlog of this file is Deferred (D2); it resumes only by a new dated decision, after an operating installation supplies measured disk growth and real retrieval patterns (D1). New work starts with a new row and detail in this file. The state before the reset of 2026-12-01 is the commit named under History.

## Milestone

No work is assigned. Assigned work: 0 rows. No row is Ready.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | Leave LTS pre-processing undecided until an operating installation supplies measured disk growth and real retrieval patterns. Production storage architecture is outside the test-environment scope. | 2026-09-21 |
| D2 | Defer the LTS pre-processing work and keep it in the Backlog because the expected use of LTS `pp` is unknown. Retain the reviewed measurement-plan draft and its required inputs. Further work requires a new dated resumption decision. No runtime measurement or policy change is authorized. | 2026-11-09 |

### Milestone Details

No assigned row exists, so this section has no detail.

## Backlog

M1 is unassigned and Deferred. Backlog rows are excluded from the release tally.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Storage | M1 | LTS retrieval pre-processing (`pp`) | Milestone | Deferred | No | D1, D2 | D2 defers this work on 2026-11-09 because actual pp usage is unknown. Reviewed draft retained; a new dated resumption decision is required; [detail](#m1---lts-retrieval-pre-processing-pp) |

### Backlog Details

#### M1 - LTS retrieval pre-processing (`pp`)

Origin: cc2113c / M1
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
| 2026-12-01 | cc2113cb6c35571161de37cda48d972b70299a31 |
