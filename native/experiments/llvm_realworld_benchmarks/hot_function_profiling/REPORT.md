# Experiment 4 Extension — Hot Functions and Multi-Block Evaluation

## Implementation and immutable baseline

Branch `codex/llvm-hot-function-profiling` extends Experiment 4 parent
`4ee55325c6554c8784d59c9d954225b0e888cb5a`. LLVM 21.1.0, the allocator, scoring,
search parameters, legality/progress guards and Experiments 1–3 are unchanged.
Previous Experiment 4 source/results are preserved. Only this extension was
added. Exact compiler/tool hashes, commands, source/input hashes and script
snapshots accompany the cohorts. Existing verified compiler binaries were reused;
no LLVM rebuild or second-machine performance reproduction was performed.

Stock Greedy is the independent unmodified baseline. Chess settings are forced
Conflict/Max d1/w2/q2, Conflict/Max d2/w3/q2, Conflict/Sum d2/w3/q2. Normal LLVM
register resources, native splitting/spilling and `-O3 -march=x86-64-v3` with
normal vectorization remain equal. No heuristic was tuned on these results.
The official test-suite is pinned to
`2834619c5f535a36498daffc470cf3f4ae12a4f9` (`llvmorg-21.1.0`).

## Stage A: actual access and unwinding validation

Host: Intel Core i5-13500HX, x86-64, Ubuntu 26.04.1, kernel 7.0.0-43-generic,
perf 7.0.14, CPU affinity 0 (chosen from permitted CPUs 0–19), recorded governor
`powersave`. Frequency/governor and environment are saved before each block;
no clock/governor changes were made. Other OS activity remains uncontrolled.

At original `perf_event_paranoid=4`, both sandbox and unprivileged host sampling
failed. The host had Seccomp=0 and no effective capabilities; a direct user-space
perf_event_open returned EACCES. The user temporarily changed the sysctl to **2**.
A direct user counter then opened, but default call-chain recording still
requested disallowed kernel chains. Explicit `--user-callchains` solved this;
no setting below 2, persistent sysctl write, sudo command or capability change
was performed by the agent. See the
[kernel access-control documentation](https://www.kernel.org/doc/html/latest/admin-guide/perf-security.html).

The accepted known-executable probe collected **656 hardware-cycle samples**,
100% with the expected `profile_inner → profile_outer → main` stack, >=99%
application symbol resolution and zero reported lost samples. Static symbols,
commands, capabilities, seccomp, kernel unwinder options and perf build features
are saved. The fixture uses frame-preserving flags only for this diagnostic;
application flags were not changed. The accepted gate is
`runs/preflight_host_1795320030316162546`.

All application profiles use exactly **cpu_core/cycles/u**, 499 Hz, strict
frequency, DWARF 8192-byte stack capture and user-only call chains. Software and
generic hybrid-PMU probes are diagnostics, never substituted application events.

## Correctness, rejected evidence and engineering corrections

Each accepted executable passes upstream CMake/lit reference/tolerance checks,
LLVM machine/regalloc verification, native speculative-snapshot checks and
repeatable exact stdout/exit validation. Timed builds omit verifier overhead but
must reproduce verified instruction-section bytes. Native guards require real
allocation decisions, completed forced searches, no logical budget/fallback and
no Greedy/whole-function substitution. Helpers and system libraries are excluded
from chess allocation coverage.

Two harness issues were corrected without modifying allocator or program code:

1. Siod emits CRLF. Text-mode reference capture normalized its bytes while the
   batch compared raw stdout. Raw-byte reference capture now preserves CRLF;
   upstream verification and exact comparisons both pass. Earlier mismatches are
   framework errors, not LLVM correctness failures.
2. Ninja creates separate compiler-job process groups. The inherited timeout
   helper's killpg left four experiment-owned compiler sessions running after
   deadlines. Those exact owned sessions were terminated; cleanup evidence is
   in `diagnostics/`. The extension now kills all owned members of its fresh child
   session, with a regression test for a Ninja-style separate job group. The
   affected additional cohort `evaluation_additional_1795321417331386220` is
   preserved and explicitly **excluded**, including its failed extended profile.
   No normal runtime samples were collected there. The initial cohort completed
   beforehand with zero timeouts and remains accepted. The additional cohort was
   rerun in isolation with corrected cleanup. Timeout logs list killed members.

Accepted cohorts contain **25/32 executable verifier/output passes**. **23 configurations** completed the planned paired measurements; **7 cases** have a final external timeout status. See the complete table for profiles-only baselines and incomplete cases. A timeout is not a logical-work budget fallback and does not prove eventual compilation is impossible.

## Prespecified inputs and stronger timing protocol

All eight registered public workloads were retained. Original small/ref inputs,
arguments and observable outputs are unchanged. No workload was selected for
favorable performance. Short programs use fixed repetitions chosen before new
comparisons from the preserved stock-only survey: ceil(1 second / stock duration).
Each timing batch is **one observation**, not independent child samples.

Normal performance uses three sequential blocks, two warmup batches and ten
recorded batches per block/configuration (30 observations). Order is randomized
and interleaved using seed 421611. A batch sums launch-to-exit monotonic wall
measurements, including loader/startup and stdout capture, excluding parent hash
verification between invocations. Reported seconds per original program divide
by the same fixed repetitions for each policy. Inputs/outputs remain verified
throughout. Profiled executions never enter normal runtime statistics.

The original three workloads and Basicmath use 10 independent clean compilation
observations (4+3+3). Expensive additional solver/miniapp workloads use an explicitly
labeled compilation pilot: three clean builds (1+1+1), retaining 30 runtime
observations. Compilation precision is correspondingly limited. Metadata locks
this resource choice before timing. All compilation observations clean objects;
Ninja parallelism is 1, helpers/configuration outside the timer, application
compilation/linking and launcher instrumentation inside. RA/search timers are
nested and must not be added. Instrumentation overhead was not isolated. RSS is
GNU time's maximum subprocess RSS, not simultaneous summed memory.

Basicmath's initial stock profile had only 45 application samples. Before its
clean comparisons, profiling repetitions were fixed at ten normal batches for
**every** policy, yielding sufficient samples. Normal timing batches were not
changed. Profile-overhead calculations account for this multiplier.

Means, medians, SD, IQR/min/max and raw observations are retained. The 95%/99%
intervals resample paired blocks first, then paired rounds within sampled blocks
(10,000 deterministic hierarchical-bootstrap draws). These are three blocks on
one host/session, not independent days/machines. Intervals are exploratory and
unadjusted for multiple comparisons. Compilation-pilot intervals have only three
observations. Break-even is screened only with >=10 compilation observations,
30 paired runtime batches, a favorable 99% runtime interval, all three block
means favoring chess, and different instruction-section bytes. It is not inferred
from a favorable median or from profiling sample changes.

Empty-process startup diagnostics are separate and are not subtracted from real
program measurements: stock C mean **1.701 ms**, C++/iostream mean **1.943 ms**,
30 observations each. Exact distributions and source are in
`runs/startup_1795321374116051754`. This is context, not an exact decomposition of
each application's loader cost. Startup is material for short encoding invocations.

## Baseline-selected hot machine functions

Hotness is >=5% **self leaf sample-count share within the selected application
executable**, including unresolved application samples in that denominator.
Shared libraries and the Python batch driver are excluded there but retained in
complete rankings and all-user share. `process-attribution.json` separately
classifies these known non-renaming application processes using their executable
comm, distinguishing application-library samples from driver/other samples.
Neither denominator is exact whole-program wall-time percentage. No inclusive
caller counts are used as additional self samples, and no inline source expansion
is requested. Full below-threshold/unknown rankings remain saved.

Greedy profiles were collected first and frozen before chess. The same selected
functions are evaluated in every policy; chess profiles cannot choose their own
favorable hot set. The table lists every qualifying application symbol. Full
mangled/demangled names, source/object associations, sample counts, all-user shares,
search/split/eviction work, spill annotations and code sizes are in
`analysis/functions.csv` and `analysis/hot-functions.csv`.

|Workload|Mangled machine symbol|Self samples|Application share (%)|All-user share (%)|
|---|---|---:|---:|---:|
|llvm_mst|`HashLookup`|266|59.775|57.576|
|llvm_mst|`HashInsert`|90|20.225|19.481|
|llvm_mst|`MakeGraph`|50|11.236|10.823|
|llvm_mst|`hashfunc`|35|7.865|7.576|
|llvm_uuencode|`main`|211|98.140|43.958|
|llvm_stepanov|`_Z4testI14Double_pointer6DoubleEvT_S2_T0_`|104|7.715|7.636|
|llvm_stepanov|`_Z4testI14double_pointerdEvT_S1_T0_`|104|7.715|7.636|
|llvm_stepanov|`_Z4testI16reverse_iteratorI14Double_pointer6DoubleES2_EvT_S4_T0_`|104|7.715|7.636|
|llvm_stepanov|`_Z4testI16reverse_iteratorIP6DoubleS1_ES1_EvT_S4_T0_`|104|7.715|7.636|
|llvm_stepanov|`_Z4testI16reverse_iteratorIS0_I14Double_pointer6DoubleES2_ES2_EvT_S5_T0_`|104|7.715|7.636|
|llvm_stepanov|`_Z4testI16reverse_iteratorIS0_IP6DoubleS1_ES1_ES1_EvT_S5_T0_`|104|7.715|7.636|
|llvm_stepanov|`_Z4testI16reverse_iteratorIS0_IPddEdEdEvT_S4_T0_`|104|7.715|7.636|
|llvm_stepanov|`_Z4testIP6DoubleS0_EvT_S2_T0_`|104|7.715|7.636|
|llvm_stepanov|`_Z5test0PdS_`|104|7.715|7.636|
|llvm_stepanov|`_Z4testI16reverse_iteratorI14double_pointerdEdEvT_S3_T0_`|103|7.641|7.562|
|llvm_stepanov|`_Z4testI16reverse_iteratorIPddEdEvT_S3_T0_`|103|7.641|7.562|
|llvm_stepanov|`_Z4testI16reverse_iteratorIS0_I14double_pointerdEdEdEvT_S4_T0_`|103|7.641|7.562|
|llvm_stepanov|`_Z4testIPddEvT_S1_T0_`|103|7.641|7.562|
|llvm_basicmath|`usqrt`|231|46.667|3.386|
|llvm_basicmath|`main`|145|29.293|2.125|
|llvm_basicmath|`SolveCubic`|109|22.020|1.598|
|llvm_siod|`leval`|265|46.167|44.992|
|llvm_siod|`envlookup`|123|21.429|20.883|
|llvm_siod|`difference`|57|9.930|9.677|
|llvm_siod|`plus`|35|6.098|5.942|
|llvm_minisat|`_ZN6Solver9propagateEv`|505|80.671|78.660|
|llvm_minisat|`_ZN6Solver7analyzeEP6ClauseR3vecI3LitERi`|52|8.307|8.100|
|llvm_sgefa|`sgefa`|411|81.548|78.435|
|llvm_sgefa|`matgen`|57|11.310|10.878|
|llvm_amgmk|`hypre_BoomerAMGSeqRelax`|952|68.687|65.837|
|llvm_amgmk|`hypre_CSRMatrixMatvec`|390|28.139|26.971|

Exact unique linked symbol, ELF address/offset, compiler translation-unit/object
and LLVM function association are required. Aliases, absent/ambiguous symbols and
sample addresses outside symbol extents are explicitly reported. Demangled names
are display data, not join keys. Inlined source contributions cannot be separated
from their containing machine function. LLVM TU spill/reload/rematerialization
statistics remain TU-wide in raw compiler jobs; they are not assigned to individual
functions. Native final spill markers retain their actual function attribution.
Pressure, interference edges and exact original live-interval metrics remain
unavailable; no MRI-identifier proxy is invented. Function-specific runtime is
**not measured** and cannot be inferred from sample count/share changes.

## Complete performance and completion table

Negative runtime changes mean faster, positive mean slower. Rows without complete
paired samples remain explicit and do not enter speedup aggregates. All numerical
summary fields, including full distributions, RA/search seconds, RSS, code size,
code equality, confidence intervals and actual sample counts, are in
[summary.csv](analysis/summary.csv) and [summary.json](analysis/summary.json).

|Workload|Policy|Status|Runtime n|Mean (s)|SD (s)|Runtime change (%)|95% interval (%)|Compile n|Build mean (s)|Compile change (%)|
|---|---|---|---:|---:|---:|---:|---|---:|---:|---:|
|llvm_mst|greedy|complete|30|0.0262239|0.00135248|0|[0.000, 0.000]|10|0.2618|0|
|llvm_mst|conflict_max_d1_w2|complete|30|0.0261198|0.00118224|-0.396634|[-2.951, 2.863]|10|0.278246|6.28194|
|llvm_mst|conflict_max_d2_w3|complete|30|0.0258814|0.00105287|-1.30598|[-3.161, 0.142]|10|0.298724|14.1038|
|llvm_mst|conflict_sum_d2_w3|complete|30|0.026151|0.0013566|-0.277772|[-2.825, 1.937]|10|0.298855|14.1541|
|llvm_uuencode|greedy|complete|30|0.00579172|7.64949e-05|0|[0.000, 0.000]|10|0.1538|0|
|llvm_uuencode|conflict_max_d1_w2|complete|30|0.0058266|9.31733e-05|0.602248|[-0.253, 1.482]|10|0.334214|117.304|
|llvm_uuencode|conflict_max_d2_w3|complete|30|0.00580367|5.23616e-05|0.206393|[-0.495, 0.753]|10|0.742695|382.896|
|llvm_uuencode|conflict_sum_d2_w3|complete|30|0.0058276|0.000101266|0.61946|[0.289, 1.059]|10|0.597323|288.376|
|llvm_stepanov|greedy|complete|30|2.73842|0.0254018|0|[0.000, 0.000]|10|0.289614|0|
|llvm_stepanov|conflict_max_d1_w2|complete|30|2.74396|0.025282|0.202275|[-0.302, 0.787]|10|0.30105|3.94886|
|llvm_stepanov|conflict_max_d2_w3|complete|30|2.73513|0.024636|-0.120235|[-0.544, 0.200]|10|0.31166|7.61244|
|llvm_stepanov|conflict_sum_d2_w3|complete|30|2.74082|0.0301686|0.0874505|[-0.318, 0.524]|10|0.312667|7.95989|
|llvm_basicmath|greedy|complete|30|0.107638|0.00170331|0|[0.000, 0.000]|10|0.284482|0|
|llvm_basicmath|conflict_max_d1_w2|complete|30|0.107631|0.00108467|-0.00563799|[-0.747, 0.704]|10|0.304119|6.90263|
|llvm_basicmath|conflict_max_d2_w3|complete|30|0.107384|0.00107608|-0.235604|[-0.871, 0.340]|10|0.332384|16.8383|
|llvm_basicmath|conflict_sum_d2_w3|complete|30|0.107691|0.00130718|0.0499234|[-0.708, 0.849]|10|0.329999|16|
|llvm_siod|greedy|no_valid_experimental_configuration|0|NA|NA|NA|NA|0|NA|NA|
|llvm_siod|conflict_max_d1_w2|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_siod|conflict_max_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_siod|conflict_sum_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_minisat|greedy|complete|30|0.629976|0.00696969|0|[0.000, 0.000]|3|0.84909|0|
|llvm_minisat|conflict_max_d1_w2|complete|30|0.625366|0.00771866|-0.731749|[-1.595, 0.153]|3|3.03376|257.295|
|llvm_minisat|conflict_max_d2_w3|complete|30|0.635633|0.00534231|0.897891|[0.395, 1.413]|3|13.5622|1497.27|
|llvm_minisat|conflict_sum_d2_w3|complete|30|0.649425|0.0113385|3.08725|[2.314, 4.182]|3|9.14373|976.885|
|llvm_sgefa|greedy|no_valid_experimental_configuration|0|NA|NA|NA|NA|0|NA|NA|
|llvm_sgefa|conflict_max_d1_w2|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_sgefa|conflict_max_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_sgefa|conflict_sum_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_amgmk|greedy|complete|30|2.85234|0.125572|0|[0.000, 0.000]|3|0.864978|0|
|llvm_amgmk|conflict_max_d1_w2|complete|30|2.94491|0.019012|3.24557|[0.896, 4.513]|3|14.6495|1593.63|
|llvm_amgmk|conflict_max_d2_w3|complete|30|2.95524|0.0442014|3.60756|[1.213, 5.025]|3|56.8397|6471.23|
|llvm_amgmk|conflict_sum_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|

## Function search effort and code changes

Search timers are means over accepted clean compilation samples, not total per-function compiler time. Below-threshold means not observed above the fixed cutoff, not proof a function is cold or unexecuted. Unattributed work is kept separate.

|Workload|Policy|Hot search (s)|Below-threshold search (s)|Unattributed (s)|Hot fraction of search|
|---|---|---:|---:|---:|---:|
|llvm_mst|conflict_max_d1_w2|0.00521721|0|0|1|
|llvm_mst|conflict_max_d2_w3|0.0254853|0|0|1|
|llvm_mst|conflict_sum_d2_w3|0.0251475|0|0|1|
|llvm_uuencode|conflict_max_d1_w2|0.0379782|0.129612|0|0.226614|
|llvm_uuencode|conflict_max_d2_w3|0.109257|0.465974|5.55112e-17|0.189936|
|llvm_uuencode|conflict_sum_d2_w3|0.109731|0.320866|0|0.254835|
|llvm_stepanov|conflict_max_d1_w2|0.000245447|0.00128224|0|0.160666|
|llvm_stepanov|conflict_max_d2_w3|0.00150548|0.011348|0|0.117126|
|llvm_stepanov|conflict_sum_d2_w3|0.00151457|0.0105714|0|0.125316|
|llvm_basicmath|conflict_max_d1_w2|0.00624787|0|0|1|
|llvm_basicmath|conflict_max_d2_w3|0.031445|0|0|1|
|llvm_basicmath|conflict_sum_d2_w3|0.0308159|0|0|1|
|llvm_siod|conflict_max_d1_w2|NA|NA|NA|NA|
|llvm_siod|conflict_max_d2_w3|NA|NA|NA|NA|
|llvm_siod|conflict_sum_d2_w3|NA|NA|NA|NA|
|llvm_minisat|conflict_max_d1_w2|1.95633|0.125813|0|0.939575|
|llvm_minisat|conflict_max_d2_w3|12.1098|0.488824|0|0.9612|
|llvm_minisat|conflict_sum_d2_w3|7.76376|0.43522|0|0.946918|
|llvm_sgefa|conflict_max_d1_w2|NA|NA|NA|NA|
|llvm_sgefa|conflict_max_d2_w3|NA|NA|NA|NA|
|llvm_sgefa|conflict_sum_d2_w3|NA|NA|NA|NA|
|llvm_amgmk|conflict_max_d1_w2|0.555157|12.71|1.77636e-15|0.0418508|
|llvm_amgmk|conflict_max_d2_w3|2.54406|52.8285|0|0.0459445|
|llvm_amgmk|conflict_sum_d2_w3|NA|NA|NA|NA|

### Code equivalence and statistical interpretation

- `llvm_basicmath`: identical executable instruction-section bytes for `conflict_max_d1_w2`, `conflict_max_d2_w3`, `conflict_sum_d2_w3`.
- `llvm_stepanov`: identical executable instruction-section bytes for `conflict_max_d1_w2`, `conflict_max_d2_w3`, `conflict_sum_d2_w3`.
- `llvm_uuencode`: identical executable instruction-section bytes for `conflict_max_d1_w2`, `conflict_sum_d2_w3`.

Among 17 complete chess comparisons, 0 have 95% intervals entirely below zero, 5 entirely above zero, and 12 include zero. This is an exploratory classification, not multiplicity-adjusted confirmation or a general speedup claim.

### Additional real applications: measured outcomes

- `llvm_basicmath` / `conflict_max_d1_w2`: runtime **-0.006%**, hierarchical 95% CI [-0.747, +0.704]%; clean compilation **1.069×** Greedy (10 build observations).
- `llvm_basicmath` / `conflict_max_d2_w3`: runtime **-0.236%**, hierarchical 95% CI [-0.871, +0.340]%; clean compilation **1.168×** Greedy (10 build observations).
- `llvm_basicmath` / `conflict_sum_d2_w3`: runtime **+0.050%**, hierarchical 95% CI [-0.708, +0.849]%; clean compilation **1.160×** Greedy (10 build observations).
- `llvm_minisat` / `conflict_max_d1_w2`: runtime **-0.732%**, hierarchical 95% CI [-1.595, +0.153]%; clean compilation **3.573×** Greedy (3 build observations).
- `llvm_minisat` / `conflict_max_d2_w3`: runtime **+0.898%**, hierarchical 95% CI [+0.395, +1.413]%; clean compilation **15.973×** Greedy (3 build observations).
- `llvm_minisat` / `conflict_sum_d2_w3`: runtime **+3.087%**, hierarchical 95% CI [+2.314, +4.182]%; clean compilation **10.769×** Greedy (3 build observations).
- `llvm_amgmk` / `conflict_max_d1_w2`: runtime **+3.246%**, hierarchical 95% CI [+0.896, +4.513]%; clean compilation **16.936×** Greedy (3 build observations).
- `llvm_amgmk` / `conflict_max_d2_w3`: runtime **+3.608%**, hierarchical 95% CI [+1.213, +5.025]%; clean compilation **65.712×** Greedy (3 build observations).

The larger MiniSAT searches regress in this cohort; AMGmk is slower with both supported Max configurations while paying substantial compile cost. The low-overhead Max candidate does not establish a stable MiniSAT improvement. Basicmath differences remain near zero. No measured 95% interval establishes a runtime improvement in these cohorts. These are observed within-session results, not universal performance laws.

### Largest below-threshold search costs

|Workload|Policy|Machine function|Baseline app share (%)|Mean search (s)|Search timer observations|
|---|---|---|---:|---:|---:|
|llvm_amgmk|conflict_max_d2_w3|`hypre_CSRMatrixUnion`|0|43.7522|3|
|llvm_amgmk|conflict_max_d1_w2|`hypre_CSRMatrixUnion`|0|10.5039|3|
|llvm_amgmk|conflict_max_d2_w3|`GenerateSeqLaplacian`|0.0721501|7.51249|3|
|llvm_amgmk|conflict_max_d1_w2|`GenerateSeqLaplacian`|0.0721501|1.95052|3|
|llvm_amgmk|conflict_max_d2_w3|`hypre_CSRMatrixMatvecT`|0|0.978065|3|
|llvm_amgmk|conflict_max_d2_w3|`hypre_CSRMatrixMatvec_FF`|0|0.551317|3|
|llvm_uuencode|conflict_max_d2_w3|`encode_line`|0|0.465974|10|
|llvm_uuencode|conflict_sum_d2_w3|`encode_line`|0|0.320866|10|

AMGmk spends roughly 95% of search time below the baseline hotness threshold, prominently in CSRMatrixUnion (zero observed baseline self samples) and initialization. This is evidence of poor alignment between compile effort and sampled relevance, not proof those functions are never executed. Conversely, most MiniSAT search cost is in baseline-hot functions yet deeper policies regress: selective hotness alone would not guarantee better code. Basicmath has a small application-executable fraction of all samples, so its app-relative hot labels must not be read as whole-program dominance. Full library/driver rankings are retained.

All 13 baseline-hot Stepanov test routines have byte-identical code to Greedy
under all three chess policies, despite search (typically 3 searches and 5 versus
43 nodes per routine). Its below-threshold formatting/summarization function consumes much
search work. HashLookup/HashInsert/hashfunc in MST use direct assignments without
search; MakeGraph is hot and searched, with changed code. In Uuencode, main is hot
and searched, while most search time is spent below the threshold in encode_line.
The initial timing study established no stable improvement, and its larger-search
compilation overhead is substantial. These measured patterns support investigating
selective hot-function search **as a hypothesis**, not an implemented optimization
or proof it would preserve quality. Hot routines can already receive unchanged
code; expensive search inside them is not automatically useful either.

Raw byte differences can reflect addresses, layout or relocation; mnemonic equality
is only a weaker static structure check, not semantic equivalence. Timing differences
between byte-identical instruction sections are not attributed to allocator code
quality. Code-equal hot functions can still inhabit different layouts; no function
speedup is inferred. Whole-program outcomes and per-function structure are distinct.
All improvements, regressions and uncertain cases remain in the tables.

`geomeans.json` reports descriptive Greedy/chess runtime-ratio geometric means on
exactly the common complete workload intersection for all policies, with every
excluded planned workload listed. Partially supported applications remain visible
individually; failed/incomplete cases are not silently aggregated. Break-even
fields remain null unless the declared stronger screen passes, and pilot compilation
estimates are not used to claim precise amortization.

## Publication figures

PNG, vector SVG and PDF versions are generated from saved observations. Individual
A/B workload panels are provided for readable report placement; composites are
supplementary. Full symbols and figure IDs can be resolved from saved rankings.

- [A: baseline distribution](analysis/figures/A_baseline_hot_functions.pdf)
- [B: hot-function allocation](analysis/figures/B_hot_allocation.pdf)
- [C: runtime vs Greedy](analysis/figures/C_runtime.pdf)
- [D: compilation ratios](analysis/figures/D_compilation.pdf)
- [E: relevance vs search work](analysis/figures/E_hotness_search_work.pdf)
- [F: selected cases](analysis/figures/F_selected_cases.pdf)

![Whole-program runtime](analysis/figures/C_runtime.png)
![Compilation overhead](analysis/figures/D_compilation.png)

Figure F's selection rule is fixed: lowest observed runtime change, closest to
zero, highest observed runtime change, retaining duplicate roles if applicable.
It shows both positive/neutral/negative *observations*, not cherry-picked confirmed
winners/losers. Numeric confidence intervals accompany Figure C and full tables.
Gray cells explain missing timing or timeouts. Partial/unreliable profiling is
not plotted as a hot-function result.

## Comparison with RL4ReAl Evaluation Methodology

[RL4ReAl](https://arxiv.org/html/2204.02013v3) uses LLVM 10.0.1 and SPEC CPU2006/2017,
and studies perf-identified hot functions with a 5% execution criterion. We share
the baseline-profile-first principle and declared cutoff, but use LLVM 21.1.0,
public small-input applications, a different machine, bounded chess lookahead,
and explicitly defined self-sample denominators. We neither possess its original
licensed dataset nor reproduce its published performance numbers. Its interference
and register-pressure characterization is unavailable here; our native search
telemetry is different evidence. Source/MIR/assembly alone does not establish
function execution performance. No SPEC/RL4ReAl sources or fake replacements were
obtained, and the parent's external adapters remain disabled templates.

## Reproducibility, validation and limitations

See [README.md](README.md) for exact clean-clone, security gate, collection,
measurement and analysis commands. Analysis requires only tracked data plus the
Python plotting dependencies, not a compiler, perf permission or external suite.
The accepted initial/additional cohorts and explicitly excluded diagnostic cohort
are all retained. `DATA_SHA256.json` covers raw inputs/observations/exports and
provenance; analysis is regenerated separately. Per-profile hashes identify raw
perf.data retained under ignored build directories and deterministic decoded gzip
exports committed to Git. The exports retain every decoded sample/call chain,
IP/offset, PID/TID, time, event, period and DSO, plus full rankings/lost-sample data.
They reproduce published analysis, but cannot re-unwind missing original stack
bytes: full raw perf-data reproducibility is **not** claimed.

Validation passed: 21 focused profiling/parser/analysis/session-cleanup tests,
35 parent tooling tests, 25 historical tooling/publication tests, 102 Python
regressions, 5 native CTest targets, 1 hybrid policy target, and 1 hybrid ASan/UBSan
target with leak detection disabled. Transcripts are under `validation/`.
A clean Git clone regenerated all 25 PNG/SVG/PDF figure sets, tables and this
report with no tracked-file changes, verified 773 input hashes/recomputed sample
rankings, and passed all 21 focused tests using only saved data and external
Python packages; no ignored compiler, suite or executable was available. Leak checking remains disabled under the sandbox's ptrace restriction;
a full sanitized LLVM build was not performed. The clean-checkout audit tests
saved-data regeneration without ignored local files; exact scope is recorded
there. A fresh LLVM build and second-machine performance reproduction are untested.

Limitations: eight small public workloads are not representative of all production
applications; forced searches can exceed the chosen 60-second external limit;
compilation pilots have only three samples; three blocks are one host session;
frequency/background OS noise and startup effects remain; multiple comparisons
are exploratory; sample counts are not function runtimes; code layout complicates
causal attribution; pressure/interference metrics and exact per-function RA time
are missing. No allocator source or heuristic was changed to obtain favorable
coverage or results. The next experiment should preregister longer representative
inputs and independent sessions, extend successful expensive cases to >=10 build
samples, and test a separately implemented selective-search policy against this
frozen baseline rather than assuming hotness alone predicts benefit.
