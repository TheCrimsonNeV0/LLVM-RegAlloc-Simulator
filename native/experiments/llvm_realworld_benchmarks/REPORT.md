# Experiment 4 — Real applications and hot-function framework

## Scope and implementation

This continues Experiment 3 publication commit `9a9e0fd1be4237560175afe512db0a879f7e6eac`
on `codex/llvm-realworld-hot-functions`. LLVM hybrid source and scoring remain
unchanged from Experiment 2 (`c55ae94`). No allocator or Experiments 1–3 files were
modified. The root README only adds Experiment 4 navigation.

Stage A is implemented and executable-tested: versioned manifests, multi-file C,
existing-CMake C++, isolated stock/hybrid compiler selection, fixed arguments/text
stdin/environment, mandatory output/reference verification, clean sequential
builds, process-group timeouts, randomized rounds, code determinism and native
coverage gates. CMake launchers collect existing allocator telemetry, LLVM
statistics and comparable `ftime-trace` Greedy-pass timing. LLVM itself remains
responsible for legality, aliases, splitting, spilling and register rewriting.
No whole-function interception or cheaper search fallback was introduced.

Stage B is implemented for a deliberately limited public selection. The official
[test-suite](https://github.com/llvm/llvm-test-suite/tree/2834619c5f535a36498daffc470cf3f4ae12a4f9)
is pinned to `llvmorg-21.1.0`, commit
`2834619c5f535a36498daffc470cf3f4ae12a4f9`. Native CMake/lit RUN/VERIFY and tolerance
checks are reused, following the [LLVM guide](https://llvm.org/docs/TestSuiteGuide.html).
Eight public targets passed **stock-only verifier/output preflight**: mst,
uuencode, stepanov_v1p2, automotive-basicmath, siod, minisat, sgefa and AMGmk.
The first three form the completed comparative pilot. Remaining five are
registered and baseline-tested, **not chess-validated or performance-measured**.
Selection reasons were recorded before pilot timings in the manifest. These
include benchmarks/miniapps; they are not eight large production applications.

Stage C provides per-function native telemetry, ELF symbol/byte/instruction
comparisons, source-line and translation-unit/object associations, and optional
baseline-only perf profiling. Sampling was **unavailable** here: perf refused
all events at `perf_event_paranoid=4`. Hot functions are null, not estimated.
The successful sampling path and automated hot-function join remain unvalidated
on real profiles; parser fixtures are only unit tests. LLVM pressure,
interference-edge and original live-interval counts are unavailable. MRI virtual
register identifiers are not substituted for those metrics. Function-specific
execution time is not measured.

Stage D provides a disabled versioned external-input template and requirements,
not an executable SPEC/IR/MIR adapter. Source/CMake applications can be added
without changing the runner. No SPEC/RL4ReAl sources, inputs or invented substitutes
are downloaded. See [EXTERNAL.md](EXTERNAL.md).

## Environment and measurement protocol

Intel Core i5-13500HX, x86-64, Ubuntu 26.04.1, kernel 7.0.0-43; permitted affinity
0–19, selected CPU 0. Recorded governor was `powersave`; no frequency or security
settings were changed. Existing hash-verified LLVM 21.1.0 stock and hybrid
compilers were reused. Exact binary hashes, source revision, archive/patch
hashes, compiler commands, tool versions, CPU/frequency and OS metadata accompany
each run. A full LLVM rebuild and independent-machine validation were not done.
The pilot captured environment before measurement; the final smoke also captures
it afterward. No deliberate concurrent builds/tests ran during measurement.
Uncontrolled host activity and frequency changes remain possible.

All use Release-style `-O3 -target x86_64-unknown-linux-gnu -march=x86-64-v3`,
normal vectorization/inlining, identical target resources and upstream flags.
Suite inputs are `SMALL_PROBLEM_SIZE=ON`, run type `ref`. Scalar-only Experiment 3
restrictions were not carried over. Each configuration has its own CMake graph.
Only its selected target is built. Every sample starts from cleaned objects;
stock-built suite helper tools are outside the timed interval. Build wall time
includes compilation, linking and Python launcher/instrumentation overhead;
configuration and helper work are excluded. Peak RSS is GNU time's maximum
subprocess RSS, not a sampled sum of all processes. RA time sums matching
`RunPass` Greedy allocator events; native search time is nested within RA time.
They must not be added to each other. Instrumentation overhead was not separately
quantified. Raw LLVM TU statistics are retained for both compilers.

All cases complete machine/regalloc verification and executable output checks
before timing. The native speculative-snapshot verifier runs at preflight only;
timed builds omit verification but must reproduce verifier-build instruction
section bytes. Every timed execution is still output-verified. Hybrid coverage
requires actual eligible allocation decisions, no Greedy decisions/whole-function
fallback, disabled logical budgets and completed searches. No failed case gets a
valid performance observation.

Pilot: two clean build rounds, two warmups, six recorded runtime rounds per case,
randomized/interleaved using seed 421611; build process limit 60 s, program limit
60 s. Default limit remains configurable 180 s. Public runtime is upstream
timeit's **real wall time**, not lit's `exec_time` user-CPU metric, and excludes
lit/verification overhead. Timeit records four decimal places in seconds.
Standalone timing includes executable startup/output capture and is kept separate.
All reported comparisons use arithmetic means and same-session Greedy. Paired
rounds support deterministic percentile bootstrap intervals (10,000 draws).
These low-count, single-session comparisons have no multiple-testing correction.

## Correctness, validation and completed observations

- Final standalone smoke: 4/4 cases passed (C and C++, stock and Max d1/w2).
  One clean compilation, two recorded runtime samples, two warmups each.
- Public comparative pilot: 12/12 cases passed preflight, forced-completion and
  output checks; 24 accepted compilation observations, 72 recorded runtime
  observations, 24 warmups. No timeout, verifier failure or hybrid fallback.
- Separate eight-target stock survey: 8/8 verifier/output preflight passes;
  **no comparative timing samples**. Its `full_` directory name reflects the
  selected preset, not completion of the full 32-case performance study.
- Python regression tests: 102 passed. Existing Experiment 3 tooling/publication
  tests: 25 passed. New tool tests: 35 passed. Native CTest: 5/5 passed (including
  historical differential/candidate checks); hybrid CTest: 1/1 passed.
- ASan/UBSan hybrid test: 1/1 passed with `ASAN_OPTIONS=detect_leaks=0`.
  Initial LeakSanitizer execution failed because LSan does not work under this
  sandbox's ptrace environment. The failure is preserved; leak checking did not
  pass and was not claimed. No full sanitized LLVM compiler build was attempted.
- Independent Python integer references reproduce both example expected outputs.
  Example seed is 7331 with a fixed 16-seed cycle.

Validation transcripts are under `validation/`. Initial implementation failures
(Path serialization, stdin helper signature, Ninja helper alias and time-file
glob) are preserved in `validation/session-outcomes.json` and their run folders.
Those sessions have no accepted performance observations. No data was discarded
for an unfavorable result.

## Completed public pilot: all configurations

Positive runtime differences mean slower than Greedy. RA/search seconds are
instrumented means. Whole-executable instruction-section bytes differ from
Greedy for all nine public hybrid cases, so none is labeled identical code.
Different bytes can include register choices and relocation/layout effects;
function byte comparisons do not isolate causality.

All three chess policies produce byte-identical executable instruction sections
for stepanov. Uuencode Max d1/w2 and Sum d2/w3 also produce identical code. Timing
differences within these groups are variation, not search-quality improvements.
`analysis/code-equivalence-groups.json` records these groups automatically.

|Workload|Configuration|Status|Build mean (s)|RA mean (s)|Search mean (s)|Runtime mean (s)|Runtime SD (s)|Runtime vs Greedy (%)|Build vs Greedy (%)|Code equal|
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
|llvm_mst|greedy|complete|0.279923|0.0008175|0|0.0255667|0.00113608|0|0|True|
|llvm_mst|conflict_max_d1_w2|complete|0.306545|0.0114495|0.00516766|0.0258667|0.00157565|1.1734|9.51056|False|
|llvm_mst|conflict_max_d2_w3|complete|0.324584|0.0325985|0.0255203|0.0243833|0.00063692|-4.62842|15.9548|False|
|llvm_mst|conflict_sum_d2_w3|complete|0.323988|0.031706|0.0250882|0.02585|0.00142092|1.10821|15.7416|False|
|llvm_uuencode|greedy|complete|0.16049|0.0008655|0|0.00446667|0.000206559|0|0|True|
|llvm_uuencode|conflict_max_d1_w2|complete|0.345314|0.178676|0.167486|0.00448333|0.000160208|0.373134|115.163|False|
|llvm_uuencode|conflict_max_d2_w3|complete|0.749099|0.584797|0.572754|0.00438333|0.000147196|-1.86567|366.759|False|
|llvm_uuencode|conflict_sum_d2_w3|complete|0.60394|0.439624|0.428155|0.00431667|9.83192e-05|-3.35821|276.311|False|
|llvm_stepanov|greedy|complete|0.296619|0.0014955|0|2.72243|0.00236192|0|0|True|
|llvm_stepanov|conflict_max_d1_w2|complete|0.309276|0.011237|0.00153983|2.72063|0.00272959|-0.0661173|4.267|False|
|llvm_stepanov|conflict_max_d2_w3|complete|0.319209|0.0231075|0.0129732|2.72753|0.0109763|0.187332|7.61572|False|
|llvm_stepanov|conflict_sum_d2_w3|complete|0.318708|0.022232|0.0121424|2.7244|0.00293939|0.0722393|7.4469|False|

Complete n, mean, median, SD, IQR, min/max, 95%/99% paired intervals, peak RSS,
and compiler counters are in [summary.csv](runs/pilot_1795302207480760156/analysis/summary.csv)
and [summary.json](runs/pilot_1795302207480760156/analysis/summary.json), derived
from all individual JSONL observations. These files include no timeout-as-runtime
observations. The table above is generated from saved measurements.

![Exploratory runtime and compile tradeoff](runs/pilot_1795302207480760156/analysis/comparison.png)

![Search and build overhead](runs/pilot_1795302207480760156/analysis/search-overhead.png)

### Allocation and final code

The following counters are deterministic preflight totals across application
translation units. LLVM NumSpills/NumReloads are TU-wide allocator insertion
statistics, not dynamic memory traffic. Native splits/evictions count chess
lifecycle actions. Final instruction counts include startup/PLT/alignment decoded
in the complete executable; executable-code bytes sum ELF executable sections.
These differ from file size and function-specific code size, both saved as well.

|Workload|Policy|Chess functions / searching|Searches|Nodes|Logical work|Evictions|Native splits|LLVM spills / reloads|Code bytes|Instructions|
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|llvm_mst|greedy|0 / 0|NA|NA|NA|NA|NA|8 / 10|2416|665|
|llvm_mst|conflict_max_d1_w2|10 / 1|35|156|2262171|17|6|8 / 10|2416|661|
|llvm_mst|conflict_max_d2_w3|10 / 1|39|805|11738554|19|8|8 / 10|2416|661|
|llvm_mst|conflict_sum_d2_w3|10 / 1|34|789|11660211|17|6|8 / 10|2416|661|
|llvm_uuencode|greedy|0 / 0|NA|NA|NA|NA|NA|2 / 1|3463|813|
|llvm_uuencode|conflict_max_d1_w2|5 / 2|35|251|89318606|8|5|2 / 2|3447|803|
|llvm_uuencode|conflict_max_d2_w3|5 / 2|37|914|301619222|10|5|2 / 2|3447|803|
|llvm_uuencode|conflict_sum_d2_w3|5 / 2|35|788|232641822|8|5|2 / 2|3447|803|
|llvm_stepanov|greedy|0 / 0|NA|NA|NA|NA|NA|28 / 39|5577|1323|
|llvm_stepanov|conflict_max_d1_w2|15 / 14|70|114|729629|0|9|28 / 39|5577|1323|
|llvm_stepanov|conflict_max_d2_w3|15 / 14|70|1092|6895133|0|9|28 / 39|5577|1323|
|llvm_stepanov|conflict_sum_d2_w3|15 / 14|70|1074|6499715|0|9|28 / 39|5577|1323|

All pilot forced searches completed. Each policy compiled 30 chess functions
across the three applications (10 mst, 5 uuencode, 15 stepanov); 17 had searches.
Other functions used chess's required direct free-register assignment path,
not Greedy fallback. Helpers and linked runtime libraries do not count as chess
application allocation. Exact unique linked-symbol associations, absent/ambiguous
functions and per-function native spill/reload counters are retained in each
`functions.json`. `analysis/function-comparisons.csv` compares final symbols to
Greedy. LLVM TU rematerialization statistics are available but are not reliable
per-function attribution.

### Interpretation

The Experiment 3 exploratory winner (Max d1/w2) does not show a consistent
advantage here. In the longer C++ benchmark, mean runtime changes range from
−0.066% to +0.187%; all its 95% paired intervals include zero. Build overhead is
4.27–7.62%. No persuasive allocation-quality runtime improvement is established.

Mst Max d2/w3 has a 4.63% lower mean runtime, with a six-round bootstrap interval
favoring it, but invocations last only about 25 ms, uncertainty is broad, this is
one session with multiple comparisons, and the smaller Max and Sum settings
regress in their means. Uuencode runs about 4.5 ms: mean changes −3.36% to +0.37%
are not reliable wins. Its compilation costs 2.15–4.67 times Greedy, with search
dominating additional RA work. These small programs expose overhead more clearly
than representative long-running application benefits.

Descriptive geometric means of Greedy/chess mean runtime ratios over exactly the
three complete public workloads are **0.99510** (Max d1/w2), **1.02168** (Max d2/w3)
and **1.00750** (Sum d2/w3). There are no omitted pilot cases. These aggregates are
dominated by two short inputs and do **not** establish general speedups.
`geomeans.json` records the exact set and exclusions; standalone examples and
the five baseline-only workloads are excluded. Additional search did not reduce
LLVM spill counts in this pilot; changes in final instruction counts/register
choices do not establish the cause of small timing differences. Sum and Max can
make different decisions but do not yield a dependable runtime ordering here.

The final standalone C smoke has byte-identical Greedy/chess instruction sections
and an apparent 16.55% mean saving from only two samples, including a large
baseline outlier. This is timing variation, **not an allocator improvement**.
The earlier smoke also produced identical C code with a different timing sign.
The C++ smoke differs in code and incurs about 24% extra build time; its two runtime
samples are correctness diagnostics, not evidence of improvement.

Compilation cost is seconds paid once per build; runtime saving is seconds per
complete fixed-input program invocation. No per-kernel/function savings are
inferred. No break-even count passes the required >=12-pair, >=50 ms runtime,
different-code, 99%-interval screen. Reported break-even fields remain null.

## Comparison with RL4ReAl Evaluation Methodology

[RL4ReAl's paper](https://arxiv.org/html/2204.02013v3) evaluates LLVM 10-era
allocation with SPEC workloads and profiling-selected expensive functions.
Our methodological overlap is fixed reference inputs, a Greedy reference profile,
a declared hotness threshold (default 5%) and source/machine-function association.
Here the implemented attribution is self **sample-count share** across captured
user DSOs, not a claim of identical execution-percentage attribution or its exact
dataset. Threshold, event, ranking and coarse sample-count reliability are explicit.

Our LLVM 21.1.0, hardware, public miniapps/benchmarks, small inputs and search policy
differ. SPEC installations and the authors' original hot-function resources are
not available; availability of that exact dataset is not assumed. No real hot
functions were obtained because profiling was denied. Published RL4ReAl speedups
are therefore not numerically comparable and are not reproduced. A valid future
comparison needs licensed inputs, compatible compiler state, baseline profiles
and executable drivers; MIR alone is not runtime evidence.

## Reproduction, data and remaining work

See [README.md](README.md) for exact clean-clone/build/smoke/pilot/full commands.
Regenerate this pilot's tables/PNG/SVG figures without any compiler or suite:

```bash
python native/experiments/llvm_realworld_benchmarks/tools/check_data.py
python native/experiments/llvm_realworld_benchmarks/tools/run.py --analyze-only native/experiments/llvm_realworld_benchmarks/runs/pilot_1795302207480760156
```

Raw observations, matching rounds, all compiler jobs/statistics, source/input
hash inventories, environment/configuration, correctness, code listings and
script snapshots are included in Git (about 8 MB for this experiment before Git
compression). `DATA_SHA256.json` makes the raw dataset immutable/checkable while
analysis can be regenerated. Raw numeric observations are unchanged; checkout
and test-temporary paths in text listings/transcripts are redacted to portable
placeholders. External source trees, binaries, credentials and ignored caches
are not part of the dataset. The public upstream suite must be fetched for new
measurements. Upstream program licenses/attribution remain applicable; the pinned
source link identifies the source corresponding to recorded generated code.

Clean-checkout validation is recorded separately in `validation/clean-checkout.txt`.
Its scope is saved-data regeneration, tool tests and standalone verifier/output
preflight using the same hash-verified compiler binaries from outside the clone.
It does not establish a fresh LLVM build or second-machine performance reproduction.

Remaining work: full 8×4 study, larger/longer fixed representative inputs chosen
before new measurements, >=12 runtime rounds with repeated independent sessions,
more build samples, successful permitted perf profiling, validated exact hot
symbols and function drivers, benchmark-specific complex CMake cases, and real
licensed external adapters. LTO, other targets, arbitrary custom build systems,
binary-stream I/O and whole test-suite compatibility are unvalidated. No change
to the heuristic is justified by this pilot alone. The next publication-oriented
experiment should first validate the remaining five applications with chess,
then preregister sufficiently long inputs and repeat on a second machine/session.
