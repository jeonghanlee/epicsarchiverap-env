# Operators at retrieval and in a store

An operator turns the samples of a process variable (PV) into fewer values, for example one mean for each hour. A client names an operator in a retrieval request, and a store URL names one in its `reducedata` or `pp` parameter. This page explains the three uses and how they differ.

## An operator in a retrieval request

A request names the operator around the PV name, or in the parameter `pp`. The stored data does not change.

| Form | Example |
| :--- | :--- |
| Function form in the PV name | `mean_3600(<pv_name>)` |
| Parameter `pp` | `pv=<pv_name>&pp=mean_3600` |

The number after the name is the width of a bin in seconds. Without a number the width is 900 seconds. The bin of a sample is the whole-number part of its epoch seconds divided by the width; samples with the same number fall into one bin. With `mean_3600`, the samples of seconds 0 to 3599 form one bin and those of 3600 to 7199 the next. `retrieval` answers a request with an unknown operator, or with an argument that it cannot read, with the Hypertext Transfer Protocol (HTTP) status 400.

The source registers these 28 operators:

| Group | Operators |
| :--- | :--- |
| One sample of a bin | `firstSample`, `lastSample`, `firstFill`, `lastFill`, `nth` |
| Statistics of a bin | `mean`, `min`, `max`, `count`, `ncount`, `std`, `variance`, `popvariance`, `rms`, `jitter`, `median`, `kurtosis`, `skewness`, `stats`, `errorbar` |
| Outliers and dead band | `ignoreflyers`, `flyers`, `deadBand` |
| A fixed number of points | `optimized`, `optimLastSample` |
| Others | `linear`, `loess`, `caplotbinning` |

The statistics operators except `ncount`, and `linear`, `loess`, `optimized` and `optimLastSample`, also exist with `Sample` appended, for example `meanSample`. That form does not fill an empty bin from the bin before it. The page [Retrieving data](https://jeonghanlee.github.io/epicsarchiverap-maven/retrieval.html#post-processing) of the source documentation describes the arguments and the result of each operator.

## An operator in a store URL

| | `reducedata` | `pp` |
| :--- | :--- | :--- |
| Purpose | Less data in the store | A faster answer to a request with that operator |
| What the store keeps | Only the reduced data; the raw samples are lost | The raw `.pb` file and one more file for each operator |
| Number of operators | One | One for each `pp` parameter |

A store carries either `reducedata` or `pp`. Initialization refuses a store URL that carries both. It also refuses `optimized` and `optimLastSample` in `reducedata`, because the range of a retrieval request defines them. The template of this repository sets `reducedata` on the long term store of the policies `VeryFast`, `Fast`, `Medium` and `Slow`, and sets no `pp`.

## The files of a `pp` operator

After the extract, transform, load (ETL) component has moved data into a store with `pp`, the store computes one file for each operator from each `.pb` file. The file has the name of the `.pb` file with the operator in place of `pb`:

| Parameter | File of the partition `<pv_key>:2025_10_25_06.pb` |
| :--- | :--- |
| `pp=mean_60` | `<pv_key>:2025_10_25_06.mean_60` |
| `pp=mean_900` | `<pv_key>:2025_10_25_06.mean` |
| `pp=ignoreflyers_30_3` | `<pv_key>:2025_10_25_06.ignoreflyers_30_3.0` |

When ETL moves a `.pb` file to the next store, the source store deletes the operator files of that partition with it. The next store computes its own files only when its URL carries `pp`.

A store answers a request from the operator files when the range of the request holds at least one file of exactly that operator. It then reads only those files. A request for `mean_30` does not use the files of `mean_60`: the store reads the `.pb` files and applies the operator.

The statements of this page come from `PlainPBStoragePlugin`, `ETLJob`, `DataRetrievalServlet` and the package `retrieval/postprocessors` of the selected source. [Storage policy parameters](../configure/policy-parameters.md) carries the description of `reducedata` and `pp` from the class comment.
