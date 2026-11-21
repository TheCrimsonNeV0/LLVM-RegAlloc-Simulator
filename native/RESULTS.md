# Native results and remaining coverage

**The first acceptance gate passed for the documented X86 subset.** The
native C++ policy matches the pinned Python reference, and both stock Greedy
and the experimental policy compile and run real C/C++ programs. All four
configurations also execute whole-range spills using an opt-in physical
scratch pool. This is not a claim of complete LLVM coverage.

## Correctness and fidelity evidence

| Gate | Observed result |
|---|---|
| Existing Python suite at required revision | 102 passed |
| Depth-one differential suite | 476 cases passed |
| Depth-two differential suite | 856 cases passed, including 100 generated programs |
| Independent global/local budget sweep | 2,056 full comparisons passed |
| Generated legal state probes | 400 cases passed |
| Frozen standalone and actual LLVM inputs | 32 fixtures passed |
| Numeric fidelity | 110 finite summation cases and 2 overflow cases passed |
| ASan / UBSan / LeakSanitizer | Four native CTest targets passed outside the restricted sandbox; new LLVM fixtures separately replayed |
| First LLVM gate | 106 commands passed |
| Expanded LLVM gate | 117 commands passed |

The differential checks cover legal actions, order, intermediate scores,
complete transactions, branch isolation, retained beam scores/serials/root
moves, selected roots, final locations, traces, statistics and complete work
ledgers. They include multi-victim eviction, recovery, committed spills,
terminal scores, repeated operands, caps/equality, lexical ties, symmetry,
scheduled quiescence and tight budgets. Saved default and diagnostic workload
families are included; the large oracle calibration files are excluded.

Two complete C/C++ compilation units, including `main`, pass with
`-chessra-require` and zero LLVM delegation in all four configurations.
The larger C/C++ pilots exercise their arithmetic kernels experimentally
while their calling `main` functions explicitly fall back; those mixed units
are not counted as entirely experimental programs. Timed kernels are separate
strictly experimental compilation units linked to a common native driver.

The first LLVM gate checks stock/disabled assembly and C/C++ object identity,
all four configurations, C/C++ execution, K=1 whole-range spills, MIR,
machine verification, zero-budget behavior, determinism, preflight fallback
identity, and three named upstream regression files using their RUN-line
target/options. The spill-comment test also passes FileCheck. This is a
focused regression subset, not the complete LLVM test suite.

The expanded gate runs three arithmetic kernels and a volatile-memory kernel
with spilled pointers and multiple simultaneous spill sources. In its K=1,
three-scratch conflict/sum case, the memory function commits four whole-range
spills, four stores and six reloads and produces the correct output. All four
configurations pass. With only one scratch, all four preflight-fallback
objects match stock Greedy byte for byte. No experimental target mutation
is retained on that failed plan.

A useful policy-coverage witness is the default 14-register linear function:
`all_decisions/sum` performs four searches for three values, selects an
eviction despite another physical register being free, and retries the
victim. It completes 207 speculative transactions without budget exhaustion.
Its actual LLVM-derived input and full trace match Python. Greedy's
conflict-only eviction hook cannot express this scheduling/search behavior.

## Native pilot measurements

The initial pilot retains 35 samples; the expanded pilot retains 105 samples:
three kernels × five policies × seven runs. Both have two warmups per case,
fixed CPU affinity, deterministic interleaving, native checksum validation,
raw samples, commands, counters, source snapshots/hashes and median/MAD
summaries. Warmups are also preserved in metadata. No policy tuning was done.
The timed kernels use the default common pool and no reserved scratch;
forced spills are correctness experiments, not a constrained Greedy timing
comparison.

Expanded medians ± median absolute deviation are below. Runtime is the
native driver loop of 100 million calls; process startup is excluded.

| Kernel | Policy | Compile ms | RA pass µs | Runtime ms | Object text bytes |
|---|---|---:|---:|---:|---:|
| linear | greedy | 9.330 ± 0.162 | 25.0 ± 0.0 | 43.483 ± 0.139 | 57 |
| linear | all_decisions/sum | 11.570 ± 0.186 | 913.0 ± 20.0 | 43.227 ± 0.134 | 57 |
| linear | all_decisions/max | 11.444 ± 0.152 | 912.0 ± 6.0 | 43.283 ± 0.073 | 57 |
| linear | conflict_triggered/sum | 11.004 ± 0.144 | 225.0 ± 5.0 | 43.590 ± 0.185 | 57 |
| linear | conflict_triggered/max | 10.837 ± 0.130 | 228.0 ± 7.0 | 43.356 ± 0.158 | 57 |
| chain | greedy | 9.198 ± 0.081 | 28.0 ± 0.0 | 43.174 ± 0.139 | 64 |
| chain | all_decisions/sum | 12.870 ± 0.120 | 2140.0 ± 9.0 | 43.446 ± 0.168 | 64 |
| chain | all_decisions/max | 12.702 ± 0.100 | 2115.0 ± 19.0 | 43.205 ± 0.168 | 64 |
| chain | conflict_triggered/sum | 10.742 ± 0.186 | 238.0 ± 9.0 | 43.326 ± 0.226 | 64 |
| chain | conflict_triggered/max | 10.773 ± 0.071 | 230.0 ± 6.0 | 43.539 ± 0.162 | 64 |
| repeated | greedy | 8.855 ± 0.133 | 23.0 ± 1.0 | 43.459 ± 0.198 | 57 |
| repeated | all_decisions/sum | 10.821 ± 0.310 | 457.0 ± 4.0 | 43.398 ± 0.276 | 57 |
| repeated | all_decisions/max | 10.948 ± 0.161 | 467.0 ± 14.0 | 43.280 ± 0.120 | 57 |
| repeated | conflict_triggered/sum | 10.980 ± 0.143 | 212.0 ± 20.0 | 43.325 ± 0.143 | 57 |
| repeated | conflict_triggered/max | 10.648 ± 0.218 | 218.0 ± 4.0 | 43.748 ± 0.170 | 57 |

These kernels show extra allocation/compilation cost and no demonstrated
runtime advantage. Object text sizes match across policies within each
kernel. `llvm-size` object text includes the kernel's read-only/unwind
sections; executable size and text also include the common driver. Complete
sizes, LLVM counters, core counters, fallback coverage and variability are
in the raw CSV and metadata. No LLVM delegation occurs in the timed
experimental kernel samples; each is guarded by `-chessra-require`.

These are **instrumented pilot observations**. Compiler wall time includes
startup, frontend, backend, trace/statistics output and reporting. RA time
covers the legacy pass plus mapping/preflight; it is not pure beam-search
CPU time. The common target pool is conservative compared with Greedy's
per-value legal pools. CPU 0 was pinned and the powersave governor was
observed, but clocks, power and thermal state were not forced. Temperatures
and governor settings are recorded per sample. The results do not establish
research speedups, broad workload behavior or controlled power/thermal
performance. AWU is retained solely for algorithm fidelity diagnostics.

## Source, build and preserved work

- Initial Linux checkout: clean `main` at
  `691384237562ac828857fbd3206a382fa864ae77` (58 initial tests passed).
- Required Python source, already available on both remote experiment branches:
  `516862d9f9610f2ea648452bdf049eb41c75ff68`.
- Implementation branch: `codex/native-policy-port`, rooted at that revision.
- Original Python algorithms, models, tests, README and saved results remain
  byte-identical to the pinned source. Their hashes are recorded.
- Official LLVM 21.1.0:
  `3623fe661ae35c6c80ac221f14d85be76aa870f1`, checksum-pinned official archive.
- Ubuntu 26.04.1, i5-13500HX (14 cores / 20 logical CPUs), about 15 GiB RAM,
  511 MiB swap and initially about 121 GiB free disk. GCC 15.2.0,
  CMake 4.2.3, Ninja 1.13.2 and CPython 3.14.4.
- X86-only LLVM/Clang, Release, assertions enabled. Started with two compile
  jobs and one link job; resumed with four after observing ~7.5 GiB headroom.
  Linking stayed at one job. Large trees remain under ignored `build/`.
- Unchanged upstream tools were saved before patching. The self-contained
  patch applies cleanly, and canonical native sources match the tested LLVM
  source copies. Exact commands, hashes and configuration are saved.

The initial sanitizer sandbox failure was process-inspection related; the
outside-sandbox run passed. The first upstream-regression invocation omitted
that test's required `-no-integrated-as`; the corrected full gate passed.
LLVM statistics append output, so measurement artifacts use unique paths
per run/sample. No failed or delegated run is represented as an experimental
success.

## Remaining limitations

The supported scope is single-block, single-definition machine code with a
common legal nonaliasing pool and unconstrained operands. General tied,
subregister, multi-block, calling, inline-assembly and split-product cases
remain explicit LLVM fallbacks. Scratch lowering needs enough legal temporary
locations and existing stack alignment, and uses conservative distinct stack
slots. Frequencies/costs in LLVM are currently unit assumptions; no MBFI or
normalized LLVM spill weights are substituted.

Before expanding to split products or non-common per-value pools, the
resulting scheduling/legality model must be specified. A genuine algorithm
extension requires approval; the current core contains no such extension.
Full LLVM coverage and formal controlled performance experiments remain
future work. See [COMPATIBILITY.md](COMPATIBILITY.md) and
[LLVM-INTEGRATION.md](LLVM-INTEGRATION.md) for exact boundaries.
