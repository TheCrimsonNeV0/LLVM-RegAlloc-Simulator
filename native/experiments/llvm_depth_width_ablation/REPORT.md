# Experiment 3: Depth–Width Ablation

Selected full session: `runs/full_1795272226374717872`. Runner revision: `37272cacfb4765ceb40ec7d1edd9ad0d36952002`. Allocator unchanged from Experiment 2 `c55ae94`; the inherited documentation commit `8b6223f` is also preserved. Branch: `codex/chess-depth-width-ablation`.

**75/75 cases completed.** Saved observations contain 375 successful compilation samples, 900 recorded runtime samples, and 150 warmups. Failed observations: 0. Raw accounting audit: `True`. All outcomes, including any missing/failed cases, appear in the numerical tables below.

## Implementation and reproducibility

The new manifest/runner varies existing search options: depths `[1, 2, 3]`, widths `[1, 2, 3, 5]`, quiescences `[2]`, policies `[{'trigger': 'conflict', 'risk': 'sum', 'mode': 'forced'}, {'trigger': 'conflict', 'risk': 'max', 'mode': 'forced'}]`, workloads `['pressure_6', 'pressure_14', 'pressure_28']`. There are 72 hybrid cells and 3 same-session stock Greedy baselines. No allocator scoring, legal resources, splitting/spilling behavior or progress safeguard was changed. No register-count restriction is applied.

Experiment 2 process-group timeouts, allocator options, telemetry parsing and the byte-identical kernel driver are reused read-only. The separate clean-build entry point downloads and checks LLVM 21.1.0, builds/copies stock tools, then applies the unchanged checked hybrid patch and verifies source hashes. This session reused hash-verified existing LLVM binaries; it did not repeat a full LLVM build. Clean-build source/patch validation evidence is saved separately; a second-machine clean-clone replication has not been performed.

Per-process timeout: 180 seconds. Measurements use 5 compilation rounds and 12 runtime rounds after 2 warmups. New full-run timings were collected for every successful case, including controls. Preflight evidence, when reused, required toolchain/source/target/driver/GCC/flag/executable checks; no pilot timing sample was reused.

## Correctness and provenance

Depth-2/width-3 controls: 6/6 reproduce Experiment 2 kernel text hashes; 6/6 reproduce the selected scalar allocation/search counters. This checks unchanged-source behavior across sessions, not equality of historical absolute timing. The timed object hash is checked against its verified preflight on every compilation. The audit checks deterministic allocation counters, requested dimensions, forced completion and zero Greedy rescue decisions.

Implementation-session validation logs are in [validation/](validation/): 102 existing Python tests, five native CTest groups (including original differential/candidate tests), one hybrid CTest group, and the new tooling tests. These standalone logs are separate from the selected session's own preflight evidence. Kernel preflight uses LLVM machine/allocation verifiers and speculative-state snapshot checks, independent GCC references, sixteen input seeds, and output/checksum validation. Minimal C and C++ compile/execute smoke checks run with both compilers. No full LLVM lit suite, new allocator sanitizer campaign, or arbitrary-program compatibility is claimed. The initial tooling-test floating-point assertion failure is retained; the corrected numeric-tolerance test passes without changing allocator semantics.

## Environment and measurement limits

Selected CPU 0 from permitted mask `[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19]`. Runtime includes amortized kernel call/loop cost with n=32; reference checking, process startup and checksum validation are outside its clock. Compiler wall time includes launch/front end/object emission and instrumentation, excluding linking. RA time uses the same LLVM pass boundary; search time covers the native Search::run timer and excludes surrounding snapshot/model construction. LLVM allocation/split/spill work and policy setup remain in RA time. Instrumentation overhead is included, not independently estimated or subtracted.

```text
Linux nevzat-predatorphn1671 7.0.0-43-generic #43-Ubuntu SMP PREEMPT_DYNAMIC Fri Oct 23 13:25:25 UTC 2026 x86_64 GNU/Linux
Architecture:                            x86_64
CPU(s):                                  20
Model name:                              13th Gen Intel(R) Core(TM) i5-13500HX
Thread(s) per core:                      2
NUMA node0 CPU(s):                       0-19
```

The recorded governor/frequency/turbo/temperature observations are in environment-before/after and per-round conditions JSON. Affinity and sequential measurement reduce interference; governor, turbo, SMT sibling activity, thermals and unrelated OS work are not fixed. The tested Python/plotting versions and toolchain/cache/source hashes are preserved. Independent reproduction should compare within-machine relative performance.

## Observed compilation/runtime ranges

Ranges retain every completed hybrid cell; they are descriptive, not selected optimum estimates. The complete per-cell mean/median/SD/IQR, confidence intervals and code statistics follow.

| Kernel | Greedy compile mean ms | Greedy runtime mean ns/call | Hybrid runtime Δ/G % range | Hybrid compile mean ms range | Hybrid code variants | Hybrid code=G cells | Saving-screen cells |
|---|---|---|---|---|---|---|---|
| pressure_14 | 22.232 | 145.712 | -12.602 to -0.890 | 145.833 to 1365.850 | 14 | 0 | 20 |
| pressure_28 | 30.119 | 308.072 | -4.262 to 2.776 | 2186.415 to 47684.590 | 18 | 0 | 0 |
| pressure_6 | 18.171 | 81.517 | -1.326 to 4.047 | 26.093 to 77.544 | 5 | 0 | 0 |

## Compilation–Execution Tradeoff

![Compilation cost versus runtime improvement](publication/figures/A_compilation_runtime_tradeoff.png)

Positive Y values mean reductions in execution time: `100 × (1 − chess mean / Greedy mean)`.
The log X axis is the whole-TU compilation cost factor over same-session Greedy.
Shapes identify depth, colors width, diamonds the original controls, and black
outlines empirical Pareto points including Greedy. Whiskers are descriptive paired
95% mean-improvement intervals. The six panels retain all 72 hybrid configurations,
including regressions; code-identical control comparisons are annotated.

The observed pressure_14 Max d1/w2 result is 127.350 ns/call versus
Greedy 145.712: 12.602% mean time reduction,
at 195.029 ms compilation versus 22.232 ms
(8.772×). Its d2/w3 control takes 134.742 ns/call and
491.884 ms compilation. Thus shallower search can be competitive;
larger depth/width does not monotonically improve runtime. Max's selected minimum
is stronger here than Sum's selected minimum, but neither policy uniformly dominates
the other across the matrix. The pressure_6 plots retain observed regressions and
many code-identical cells; those timing differences are not allocator effects.

At pressure_28, Sum d3/w5 costs 47.685 seconds to compile
(1583.2× Greedy) for a 2.820% mean execution-time reduction.
This very large additional search cost does not establish a benefit over its
d2/w3 control in this session; the existing paired control interval includes zero.
The moderate-pressure cells show larger observed gains; more search is not a
general route to better machine code. Sum/Max and depth/width can alter register
selection, splitting and spills, while instruction counts alone do not rank runtime.

Compilation is a one-time translation-unit cost in milliseconds/seconds. Runtime
here is nanoseconds per **amortized kernel call**, not per compiler invocation or
executable launch. Amortization therefore needs additional compilation seconds
divided by supported per-call saving seconds; the existing conservative break-even
screen and numerical tables remain unchanged. A large percent increase in compile
cost cannot be cancelled by subtracting a runtime percentage.

These are exploratory selections on one session with many comparisons, not
independently confirmed best settings. Mean-based intervals are not multiplicity
corrected; empirical Pareto membership is point-estimate dominance rather than
statistical dominance. New independent sessions are needed for confirmation.

[Vector PDF](publication/figures/A_compilation_runtime_tradeoff.pdf) ·
[Figure captions, B–D and methods](publication/README.md) ·
[Immutable paired observations](datasets/exp3-full-v1/README.md).

## Search, code quality and controls

More depth/width explores a different finite tree; forced completion disables logical-work limits, not finite depth/beam bounds. Budgeted mode is configurable through the manifest but is not measured in this predefined forced-only study. Stage/eviction progress safeguards remain unchanged.

| Kernel | Matched Sum/Max cells | Same code | Different code | Searches across cells | Completed | Budget fallbacks |
|---|---|---|---|---|---|---|
| pressure_14 | 12 | 0 | 12 | 1843 | 1843 | 0 |
| pressure_28 | 12 | 0 | 12 | 10794 | 10794 | 0 |
| pressure_6 | 12 | 8 | 4 | 196 | 196 | 0 |

Changing depth/width can change native splitting, eviction, spill sites and register selection, so neither larger search nor either risk policy is assumed to improve code. Static spill/reload annotations are compiler-labeled sites; they are not counts of all loads/stores or dynamic memory traffic. Kernel .text hashes compare relevant machine code, not whole linked files. Instruction counts include decoded static kernel text/padding. Object and linked sizes are in the saved summary.

## Exploratory inference and break-even

20 cells pass the predeclared practical saving screen against same-session Greedy: at least twelve paired rounds, nonidentical code, negative upper 99% paired-mean difference bound, at least eleven favoring rounds, and at least 5% mean saving. Descriptive 95% intervals in the tables are not multiplicity corrected. Screening 72 cells can select noise; one session is not confirmation and favorable medians alone are not evidence of significance.

The exploratory best observed pressure_14/Max cell is d1/w2: 127.350 ns/call versus Greedy 145.712 and its newly measured control 134.742. Mean differences are -12.602% versus Greedy (95% paired interval [-14.351, -11.132]%) and -5.486% versus control. Compilation takes 195.029 ms versus Greedy 22.232 ms (8.772 times), and control 491.884 ms. Selection used observed means across the matrix and needs a new confirmation session.

| Selected pressure_14 case | Whole-kernel insts | Text bytes | Whole spill/reload sites | Loop insts | Loop spill/reload sites |
|---|---|---|---|---|---|
| greedy | 253 | 1008 | 27/28 | 110 | 19/9 |
| conflict_max_forced d1/w2 | 240 | 951 | 22/23 | 101 | 16/4 |
| conflict_max_forced d2/w3 | 234 | 918 | 20/21 | 103 | 16/5 |
| conflict_max_forced d3/w5 | 232 | 906 | 20/20 | 101 | 16/4 |

Loop counts parse LLVM-annotated single-backedge assembly regions; the saved loop-sites.csv identifies labels. They are static sites, not hardware-event measurements. Whole-function instruction/annotation count alone does not rank runtime: the observed best Max cell is larger than the control. Register choices, dependency placement and where memory operations occur can matter; this experiment does not isolate their individual causal effects.

At pressure_28, Sum d3/w5 requires 47.685 seconds to compile (1583.180 times Greedy), including 47.440 seconds in search. Its 14585 nodes and 29557108042 logical work yield -2.820% mean runtime difference versus Greedy, but -1.158% versus its control; that control comparison's descriptive 95% mean-percent interval is [-2.747, 0.106]%. Greedy practical saving screen: False.

This control interval includes zero, so additional maximal search does not establish a runtime benefit over the default in this session.

| Configuration | Mean saving/G % | Additional compile mean s | Break-even kernel calls |
|---|---|---|---|
| pressure_14_conflict_sum_forced_d1_w1_q2 | 5.438 | 0.125 | 15711027 |
| pressure_14_conflict_sum_forced_d1_w2_q2 | 8.159 | 0.124 | 10435042 |
| pressure_14_conflict_sum_forced_d1_w3_q2 | 7.236 | 0.131 | 12453846 |
| pressure_14_conflict_sum_forced_d1_w5_q2 | 8.204 | 0.141 | 11773569 |
| pressure_14_conflict_sum_forced_d2_w1_q2 | 6.555 | 0.267 | 27921356 |
| pressure_14_conflict_sum_forced_d2_w3_q2 | 5.905 | 0.627 | 72820266 |
| pressure_14_conflict_sum_forced_d2_w5_q2 | 6.661 | 0.850 | 87533962 |
| pressure_14_conflict_sum_forced_d3_w1_q2 | 6.040 | 0.398 | 45267808 |
| pressure_14_conflict_sum_forced_d3_w2_q2 | 7.242 | 0.713 | 67572516 |
| pressure_14_conflict_sum_forced_d3_w3_q2 | 5.974 | 1.070 | 122893809 |
| pressure_14_conflict_sum_forced_d3_w5_q2 | 7.505 | 1.333 | 121917872 |
| pressure_14_conflict_max_forced_d1_w1_q2 | 6.939 | 0.124 | 12224971 |
| pressure_14_conflict_max_forced_d1_w2_q2 | 12.602 | 0.173 | 9410591 |
| pressure_14_conflict_max_forced_d1_w5_q2 | 8.186 | 0.196 | 16420582 |
| pressure_14_conflict_max_forced_d2_w1_q2 | 6.289 | 0.248 | 27099630 |
| pressure_14_conflict_max_forced_d2_w2_q2 | 6.366 | 0.376 | 40484277 |
| pressure_14_conflict_max_forced_d2_w3_q2 | 7.528 | 0.470 | 42812884 |
| pressure_14_conflict_max_forced_d3_w2_q2 | 9.609 | 0.936 | 66842578 |
| pressure_14_conflict_max_forced_d3_w3_q2 | 9.219 | 1.311 | 97583057 |
| pressure_14_conflict_max_forced_d3_w5_q2 | 11.633 | 1.344 | 79265808 |

These are conditional same-session amortization estimates requiring independent confirmation, not dependable speedup claims or executable-process invocation counts.

Configurations passing the same screen against their same-session, same-policy d2/w3 control: 1. Conditional per-kernel break-even counts are in summary.csv. Identical-code timing differences never qualify. Replicate full sessions before selecting search parameters.

## Reproduction and remaining scope

See [README.md](README.md) for dependencies, clean clone/build, all three presets, independent correctness tests, CPU selection and manifest extension. The current workload family comprises three deterministic scalar C pressure kernels; it is not representative of arbitrary applications or all LLVM targets/classes. C/C++ arbitrary-program arguments/stdin/reference-output/repetition fields are reserved and rejected today; the README describes the separate future execution contract.

```bash
python3 native/experiments/llvm_depth_width_ablation/tools/run.py --preset full
python3 native/experiments/llvm_depth_width_ablation/tools/run.py --analyze-only native/experiments/llvm_depth_width_ablation/runs/full_1795272226374717872
python3 native/experiments/llvm_depth_width_ablation/tools/check_results.py native/experiments/llvm_depth_width_ablation/runs/full_1795272226374717872
python3 native/experiments/llvm_depth_width_ablation/tools/report.py native/experiments/llvm_depth_width_ablation/runs/full_1795272226374717872
```

Raw observations are separate from regenerated analysis. Regeneration uses no benchmark/compiler invocation. Historical E1/E2 files, revisions and Python data are unchanged; exact Git preservation checks are recorded in validation. No results are tuned or discarded for being unfavorable.

## Complete numerical tables and figures


This saved run planned 75 cases; 75 completed and 0 were failed, incomplete, or missing. Results are exploratory within this machine/session. Pilot/smoke observations are diagnostics, not substitutes for the full five-compilation/twelve-runtime design.

## Design and scope

Unchanged Experiment 2 allocator (`c55ae94`); LLVM `3623fe661ae35c6c80ac221f14d85be76aa870f1`. Source and tool hashes, commands, seeds, selected CPU 0, permitted CPUs, timeout, dependency versions, clock/governor records and exact matrix are saved in configuration/environment JSON. Core evaluation and allocation semantics were not edited. The new run measures its own depth-2/width-3 controls.

## Observations

Timing units below are milliseconds for compilation and nanoseconds per amortized kernel call. SD is sample SD; IQR uses inclusive quartiles. NA means unavailable, not zero. All raw observations, including warmups and failed processes, are preserved separately. Timeout wall observations are not compile/runtime performance samples.

| Workload | Policy | d/w/q | Status | Compile mean ms | Median ms | SD ms | IQR ms | Runtime mean ns | Median ns | SD ns | IQR ns | Speedup/G | Δ runtime/control % |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| pressure_6 | greedy | baseline | complete | 18.171 | 17.647 | 1.035 | 0.668 | 81.517 | 81.435 | 0.801 | 0.939 | 1.0000 | NA |
| pressure_6 | conflict_sum_forced | 1/1/2 | complete | 26.674 | 26.729 | 0.787 | 0.735 | 81.731 | 81.011 | 2.236 | 2.356 | 0.9974 | 1.61 |
| pressure_6 | conflict_sum_forced | 1/2/2 | complete | 26.995 | 26.907 | 0.659 | 0.525 | 81.039 | 80.581 | 1.820 | 0.614 | 1.0059 | 0.75 |
| pressure_6 | conflict_sum_forced | 1/3/2 | complete | 27.931 | 27.847 | 0.559 | 0.717 | 81.799 | 80.699 | 2.317 | 1.588 | 0.9966 | 1.69 |
| pressure_6 | conflict_sum_forced | 1/5/2 | complete | 29.185 | 28.840 | 0.865 | 0.452 | 80.856 | 80.322 | 1.416 | 1.574 | 1.0082 | 0.52 |
| pressure_6 | conflict_sum_forced | 2/1/2 | complete | 28.436 | 28.373 | 0.451 | 0.631 | 80.931 | 80.876 | 0.809 | 1.124 | 1.0072 | 0.61 |
| pressure_6 | conflict_sum_forced | 2/2/2 | complete | 31.235 | 30.742 | 1.265 | 0.610 | 81.538 | 80.295 | 3.060 | 1.186 | 0.9997 | 1.37 |
| pressure_6 | conflict_sum_forced | 2/3/2 | complete | 34.063 | 33.827 | 1.394 | 0.708 | 80.436 | 80.204 | 1.014 | 0.573 | 1.0134 | 0.00 |
| pressure_6 | conflict_sum_forced | 2/5/2 | complete | 55.371 | 55.272 | 1.120 | 1.965 | 82.198 | 81.010 | 3.490 | 2.243 | 0.9917 | 2.19 |
| pressure_6 | conflict_sum_forced | 3/1/2 | complete | 31.444 | 31.431 | 0.672 | 0.964 | 81.270 | 80.615 | 1.950 | 1.512 | 1.0030 | 1.04 |
| pressure_6 | conflict_sum_forced | 3/2/2 | complete | 36.117 | 35.146 | 1.867 | 1.761 | 81.083 | 80.387 | 1.537 | 1.008 | 1.0054 | 0.80 |
| pressure_6 | conflict_sum_forced | 3/3/2 | complete | 41.030 | 41.122 | 0.551 | 0.108 | 81.764 | 80.493 | 3.855 | 0.971 | 0.9970 | 1.65 |
| pressure_6 | conflict_sum_forced | 3/5/2 | complete | 77.544 | 77.923 | 1.103 | 0.439 | 81.019 | 80.806 | 1.617 | 0.977 | 1.0062 | 0.72 |
| pressure_6 | conflict_max_forced | 1/1/2 | complete | 26.093 | 26.197 | 0.294 | 0.424 | 82.862 | 81.693 | 3.720 | 3.005 | 0.9838 | 2.75 |
| pressure_6 | conflict_max_forced | 1/2/2 | complete | 27.020 | 26.868 | 0.746 | 0.690 | 81.537 | 81.008 | 2.267 | 2.240 | 0.9998 | 1.11 |
| pressure_6 | conflict_max_forced | 1/3/2 | complete | 34.164 | 34.131 | 1.177 | 1.235 | 84.816 | 82.740 | 3.870 | 3.911 | 0.9611 | 5.18 |
| pressure_6 | conflict_max_forced | 1/5/2 | complete | 39.111 | 38.838 | 1.506 | 0.681 | 84.001 | 83.378 | 2.380 | 2.091 | 0.9704 | 4.16 |
| pressure_6 | conflict_max_forced | 2/1/2 | complete | 28.690 | 28.414 | 0.910 | 0.751 | 82.151 | 80.510 | 3.241 | 2.734 | 0.9923 | 1.87 |
| pressure_6 | conflict_max_forced | 2/2/2 | complete | 29.643 | 29.312 | 1.055 | 0.226 | 83.135 | 80.020 | 9.256 | 1.898 | 0.9805 | 3.09 |
| pressure_6 | conflict_max_forced | 2/3/2 | complete | 32.094 | 32.000 | 0.484 | 0.819 | 80.642 | 80.597 | 0.957 | 1.072 | 1.0109 | 0.00 |
| pressure_6 | conflict_max_forced | 2/5/2 | complete | 52.818 | 52.454 | 1.540 | 0.402 | 81.144 | 80.791 | 1.559 | 1.732 | 1.0046 | 0.62 |
| pressure_6 | conflict_max_forced | 3/1/2 | complete | 31.171 | 31.435 | 0.629 | 0.763 | 81.143 | 80.320 | 1.808 | 1.046 | 1.0046 | 0.62 |
| pressure_6 | conflict_max_forced | 3/2/2 | complete | 35.586 | 35.485 | 1.143 | 1.524 | 81.142 | 80.748 | 2.045 | 0.965 | 1.0046 | 0.62 |
| pressure_6 | conflict_max_forced | 3/3/2 | complete | 39.989 | 40.284 | 0.695 | 0.230 | 82.056 | 80.794 | 3.271 | 0.746 | 0.9934 | 1.75 |
| pressure_6 | conflict_max_forced | 3/5/2 | complete | 56.643 | 56.887 | 0.877 | 0.840 | 84.648 | 83.998 | 1.562 | 1.329 | 0.9630 | 4.97 |
| pressure_14 | greedy | baseline | complete | 22.232 | 22.184 | 0.479 | 0.591 | 145.712 | 144.740 | 3.876 | 2.457 | 1.0000 | NA |
| pressure_14 | conflict_sum_forced | 1/1/2 | complete | 146.732 | 146.714 | 0.676 | 0.576 | 137.788 | 136.600 | 4.130 | 3.996 | 1.0575 | 0.50 |
| pressure_14 | conflict_sum_forced | 1/2/2 | complete | 146.295 | 146.510 | 0.987 | 1.120 | 133.823 | 133.820 | 1.129 | 1.154 | 1.0888 | -2.40 |
| pressure_14 | conflict_sum_forced | 1/3/2 | complete | 153.538 | 154.040 | 1.363 | 1.125 | 135.169 | 134.232 | 3.062 | 1.840 | 1.0780 | -1.41 |
| pressure_14 | conflict_sum_forced | 1/5/2 | complete | 162.970 | 162.382 | 1.820 | 1.362 | 133.759 | 133.674 | 1.312 | 2.105 | 1.0894 | -2.44 |
| pressure_14 | conflict_sum_forced | 2/1/2 | complete | 288.932 | 288.937 | 2.688 | 3.205 | 136.161 | 135.362 | 3.839 | 1.180 | 1.0702 | -0.69 |
| pressure_14 | conflict_sum_forced | 2/2/2 | complete | 523.881 | 522.557 | 2.559 | 1.626 | 139.144 | 137.184 | 4.456 | 8.012 | 1.0472 | 1.48 |
| pressure_14 | conflict_sum_forced | 2/3/2 | complete | 648.770 | 650.061 | 5.039 | 8.353 | 137.108 | 136.701 | 2.950 | 1.721 | 1.0628 | 0.00 |
| pressure_14 | conflict_sum_forced | 2/5/2 | complete | 871.872 | 868.600 | 7.296 | 6.216 | 136.006 | 136.448 | 2.470 | 4.033 | 1.0714 | -0.80 |
| pressure_14 | conflict_sum_forced | 3/1/2 | complete | 420.650 | 420.825 | 1.106 | 1.211 | 136.911 | 136.019 | 3.681 | 3.062 | 1.0643 | -0.14 |
| pressure_14 | conflict_sum_forced | 3/2/2 | complete | 735.332 | 733.935 | 5.961 | 8.247 | 135.159 | 134.132 | 4.761 | 0.837 | 1.0781 | -1.42 |
| pressure_14 | conflict_sum_forced | 3/3/2 | complete | 1091.956 | 1073.570 | 31.223 | 55.900 | 137.008 | 135.908 | 5.293 | 2.317 | 1.0635 | -0.07 |
| pressure_14 | conflict_sum_forced | 3/5/2 | complete | 1355.493 | 1347.447 | 11.702 | 19.582 | 134.777 | 134.682 | 0.923 | 1.238 | 1.0811 | -1.70 |
| pressure_14 | conflict_max_forced | 1/1/2 | complete | 145.833 | 145.147 | 1.805 | 3.245 | 135.602 | 135.015 | 2.042 | 2.702 | 1.0746 | 0.64 |
| pressure_14 | conflict_max_forced | 1/2/2 | complete | 195.029 | 189.713 | 14.706 | 4.245 | 127.350 | 126.656 | 1.994 | 2.189 | 1.1442 | -5.49 |
| pressure_14 | conflict_max_forced | 1/3/2 | complete | 215.111 | 210.936 | 10.446 | 1.831 | 139.468 | 133.189 | 15.894 | 4.535 | 1.0448 | 3.51 |
| pressure_14 | conflict_max_forced | 1/5/2 | complete | 218.092 | 217.807 | 1.415 | 1.502 | 133.785 | 133.149 | 4.342 | 2.666 | 1.0892 | -0.71 |
| pressure_14 | conflict_max_forced | 2/1/2 | complete | 270.578 | 269.483 | 4.616 | 1.914 | 136.548 | 135.943 | 3.010 | 2.093 | 1.0671 | 1.34 |
| pressure_14 | conflict_max_forced | 2/2/2 | complete | 397.756 | 397.928 | 1.957 | 0.990 | 136.437 | 135.249 | 4.923 | 1.785 | 1.0680 | 1.26 |
| pressure_14 | conflict_max_forced | 2/3/2 | complete | 491.884 | 491.627 | 3.298 | 2.622 | 134.742 | 134.221 | 1.882 | 1.614 | 1.0814 | 0.00 |
| pressure_14 | conflict_max_forced | 2/5/2 | complete | 537.300 | 532.893 | 10.223 | 12.948 | 144.415 | 139.379 | 9.333 | 7.480 | 1.0090 | 7.18 |
| pressure_14 | conflict_max_forced | 3/1/2 | complete | 417.174 | 416.454 | 3.641 | 1.106 | 136.588 | 134.862 | 4.893 | 3.301 | 1.0668 | 1.37 |
| pressure_14 | conflict_max_forced | 3/2/2 | complete | 958.086 | 956.961 | 7.522 | 1.188 | 131.711 | 131.813 | 1.755 | 2.681 | 1.1063 | -2.25 |
| pressure_14 | conflict_max_forced | 3/3/2 | complete | 1333.140 | 1338.156 | 7.438 | 13.077 | 132.279 | 131.294 | 5.105 | 1.998 | 1.1016 | -1.83 |
| pressure_14 | conflict_max_forced | 3/5/2 | complete | 1365.850 | 1363.749 | 8.003 | 6.316 | 128.762 | 128.505 | 2.337 | 2.600 | 1.1316 | -4.44 |
| pressure_28 | greedy | baseline | complete | 30.119 | 29.739 | 0.935 | 0.213 | 308.072 | 305.115 | 8.095 | 3.092 | 1.0000 | NA |
| pressure_28 | conflict_sum_forced | 1/1/2 | complete | 2346.405 | 2339.435 | 23.800 | 10.427 | 299.060 | 297.681 | 4.640 | 4.051 | 1.0301 | -1.27 |
| pressure_28 | conflict_sum_forced | 1/2/2 | complete | 2867.918 | 2874.159 | 36.807 | 56.172 | 295.820 | 295.572 | 2.610 | 4.442 | 1.0414 | -2.33 |
| pressure_28 | conflict_sum_forced | 1/3/2 | complete | 3857.926 | 3859.955 | 5.785 | 8.997 | 300.113 | 298.850 | 5.476 | 8.701 | 1.0265 | -0.92 |
| pressure_28 | conflict_sum_forced | 1/5/2 | complete | 4398.587 | 4400.227 | 4.535 | 4.068 | 298.180 | 297.593 | 2.921 | 4.262 | 1.0332 | -1.56 |
| pressure_28 | conflict_sum_forced | 2/1/2 | complete | 5044.024 | 5022.423 | 64.579 | 58.856 | 308.045 | 299.508 | 15.180 | 18.668 | 1.0001 | 1.70 |
| pressure_28 | conflict_sum_forced | 2/2/2 | complete | 9343.465 | 9263.946 | 205.295 | 12.688 | 298.248 | 292.227 | 16.099 | 4.758 | 1.0329 | -1.53 |
| pressure_28 | conflict_sum_forced | 2/3/2 | complete | 10622.906 | 10606.464 | 52.239 | 90.012 | 302.892 | 301.677 | 7.519 | 7.961 | 1.0171 | 0.00 |
| pressure_28 | conflict_sum_forced | 2/5/2 | complete | 12837.868 | 12821.373 | 50.835 | 83.089 | 302.913 | 297.133 | 19.203 | 6.037 | 1.0170 | 0.01 |
| pressure_28 | conflict_sum_forced | 3/1/2 | complete | 7506.467 | 7475.419 | 67.246 | 30.639 | 304.772 | 299.279 | 16.491 | 6.634 | 1.0108 | 0.62 |
| pressure_28 | conflict_sum_forced | 3/2/2 | complete | 15155.348 | 15118.257 | 99.692 | 25.903 | 294.940 | 293.713 | 3.297 | 5.227 | 1.0445 | -2.63 |
| pressure_28 | conflict_sum_forced | 3/3/2 | complete | 18899.377 | 18846.967 | 83.028 | 141.472 | 302.483 | 297.780 | 12.813 | 4.908 | 1.0185 | -0.14 |
| pressure_28 | conflict_sum_forced | 3/5/2 | complete | 47684.590 | 47685.069 | 110.694 | 142.495 | 299.384 | 299.077 | 2.167 | 3.789 | 1.0290 | -1.16 |
| pressure_28 | conflict_max_forced | 1/1/2 | complete | 2186.415 | 2182.853 | 21.829 | 34.144 | 306.101 | 303.745 | 10.405 | 6.002 | 1.0064 | 0.12 |
| pressure_28 | conflict_max_forced | 1/2/2 | complete | 2665.215 | 2667.151 | 17.268 | 13.962 | 302.820 | 301.365 | 4.764 | 2.737 | 1.0173 | -0.95 |
| pressure_28 | conflict_max_forced | 1/3/2 | complete | 2723.270 | 2733.440 | 20.810 | 26.229 | 304.834 | 303.520 | 4.399 | 5.360 | 1.0106 | -0.29 |
| pressure_28 | conflict_max_forced | 1/5/2 | complete | 2889.418 | 2889.478 | 9.705 | 3.933 | 308.044 | 308.140 | 5.033 | 2.189 | 1.0001 | 0.76 |
| pressure_28 | conflict_max_forced | 2/1/2 | complete | 4032.517 | 4032.934 | 23.241 | 17.821 | 316.623 | 304.441 | 22.796 | 24.538 | 0.9730 | 3.57 |
| pressure_28 | conflict_max_forced | 2/2/2 | complete | 6487.584 | 6474.950 | 30.523 | 27.862 | 313.282 | 306.715 | 17.233 | 7.866 | 0.9834 | 2.47 |
| pressure_28 | conflict_max_forced | 2/3/2 | complete | 6684.197 | 6641.201 | 77.447 | 118.668 | 305.723 | 301.565 | 10.680 | 6.212 | 1.0077 | 0.00 |
| pressure_28 | conflict_max_forced | 2/5/2 | complete | 7609.877 | 7579.190 | 49.120 | 71.981 | 302.429 | 299.489 | 10.612 | 3.418 | 1.0187 | -1.08 |
| pressure_28 | conflict_max_forced | 3/1/2 | complete | 5999.996 | 6001.156 | 20.975 | 25.169 | 303.550 | 301.124 | 10.408 | 2.756 | 1.0149 | -0.71 |
| pressure_28 | conflict_max_forced | 3/2/2 | complete | 11256.507 | 11253.024 | 41.690 | 54.581 | 309.120 | 304.437 | 14.078 | 4.507 | 0.9966 | 1.11 |
| pressure_28 | conflict_max_forced | 3/3/2 | complete | 13029.685 | 13023.782 | 35.154 | 12.053 | 303.711 | 301.046 | 8.573 | 5.023 | 1.0144 | -0.66 |
| pressure_28 | conflict_max_forced | 3/5/2 | complete | 17586.912 | 17574.209 | 20.142 | 26.028 | 303.027 | 299.114 | 8.794 | 5.172 | 1.0166 | -0.88 |

## Paired mean comparisons and compilation/search behavior

Comparisons pair recorded runtime rounds. Fixed-seed 10,000-resample paired bootstrap gives descriptive 95% intervals for mean differences; these are not formal multiplicity-corrected significance tests. Differences between byte-identical kernels are timing-condition noise, not allocator improvements. The saved summary also includes paired percentage intervals, RA/search moments, memory, all counters and comparisons against the same-policy control.

| Workload | Policy | d/w | Δ mean/G % | 95% mean Δ/G ns | Δ mean/control % | 95% mean Δ/control ns | Code=G/control | RA mean ms | Search mean ms | Search completed/total | Nodes | Logical work | Spill/reload sites | Insts | Text bytes | Break-even calls/G |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| pressure_6 | conflict_sum_forced | 1/1 | 0.26 | [-0.995, 1.613] | 1.61 | [0.343, 2.524] | False/True | 6.558 | 2.776 | 7/7 | 49 | 922217 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 1/2 | -0.59 | [-1.390, 0.682] | 0.75 | [-0.440, 1.886] | False/True | 6.750 | 3.040 | 7/7 | 59 | 1013027 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 1/3 | 0.35 | [-1.058, 1.855] | 1.69 | [-0.096, 2.958] | False/True | 7.765 | 3.913 | 7/7 | 76 | 1298874 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 1/5 | -0.81 | [-1.655, 0.391] | 0.52 | [-0.642, 1.525] | False/True | 9.084 | 5.358 | 7/7 | 101 | 1838928 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 2/1 | -0.72 | [-1.153, 0.090] | 0.61 | [-0.216, 1.255] | False/True | 8.868 | 5.177 | 7/7 | 108 | 1817691 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 2/2 | 0.03 | [-1.429, 1.830] | 1.37 | [-0.370, 2.990] | False/True | 11.204 | 7.469 | 7/7 | 157 | 2642020 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 2/3 | -1.33 | [-1.640, -0.527] | 0.00 | [0.000, 0.000] | False/True | 13.721 | 9.892 | 7/7 | 213 | 3468333 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 2/5 | 0.84 | [-1.056, 3.047] | 2.19 | [0.249, 3.806] | False/False | 35.014 | 30.914 | 11/11 | 681 | 11026655 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 3/1 | -0.30 | [-1.197, 0.886] | 1.04 | [-0.205, 2.093] | False/True | 11.323 | 7.525 | 7/7 | 164 | 2653794 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 3/2 | -0.53 | [-1.358, 0.707] | 0.80 | [-0.307, 1.734] | False/True | 15.908 | 12.114 | 7/7 | 262 | 4378580 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 3/3 | 0.30 | [-1.297, 2.760] | 1.65 | [-0.404, 3.883] | False/True | 21.092 | 17.313 | 7/7 | 378 | 6212459 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 3/5 | -0.61 | [-1.402, 0.603] | 0.72 | [-0.209, 1.437] | False/False | 57.521 | 53.892 | 11/11 | 1373 | 19713218 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 1/1 | 1.65 | [-0.563, 3.584] | 2.75 | [0.387, 4.440] | False/True | 6.380 | 2.711 | 7/7 | 49 | 922217 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 1/2 | 0.02 | [-1.113, 1.548] | 1.11 | [-0.230, 2.465] | False/True | 6.931 | 3.107 | 7/7 | 61 | 1049566 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 1/3 | 4.05 | [1.297, 5.765] | 5.18 | [2.450, 6.443] | False/False | 13.837 | 9.681 | 14/14 | 175 | 3314612 | 4/3 | 118 | 420 | not established |
| pressure_6 | conflict_max_forced | 1/5 | 3.05 | [1.267, 3.937] | 4.16 | [2.181, 4.848] | False/False | 19.191 | 15.441 | 14/14 | 280 | 5291522 | 4/3 | 118 | 420 | not established |
| pressure_6 | conflict_max_forced | 2/1 | 0.78 | [-1.110, 2.537] | 1.87 | [0.030, 3.230] | False/True | 8.615 | 4.891 | 7/7 | 100 | 1684871 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 2/2 | 1.98 | [-1.796, 7.279] | 3.09 | [-0.934, 8.258] | False/True | 9.856 | 6.123 | 7/7 | 129 | 2143577 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 2/3 | -1.07 | [-1.537, -0.215] | 0.00 | [0.000, 0.000] | False/True | 12.048 | 8.221 | 7/7 | 180 | 2864867 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 2/5 | -0.46 | [-1.202, 0.452] | 0.62 | [-0.109, 1.206] | False/False | 32.485 | 28.573 | 11/11 | 606 | 10239028 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 3/1 | -0.46 | [-1.414, 0.816] | 0.62 | [-0.540, 1.652] | False/True | 11.226 | 7.504 | 7/7 | 179 | 2680808 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 3/2 | -0.46 | [-1.284, 0.967] | 0.62 | [-0.612, 1.933] | False/True | 15.277 | 11.505 | 7/7 | 282 | 4117873 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 3/3 | 0.66 | [-0.807, 2.431] | 1.75 | [0.087, 3.064] | False/True | 19.981 | 16.156 | 7/7 | 403 | 5744556 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 3/5 | 3.84 | [2.277, 4.203] | 4.97 | [2.846, 5.260] | False/False | 36.671 | 32.678 | 9/9 | 846 | 11819158 | 4/2 | 117 | 407 | not established |
| pressure_14 | conflict_sum_forced | 1/1 | -5.44 | [-11.209, -4.719] | 0.50 | [-2.197, 3.482] | False/False | 123.538 | 109.274 | 72/72 | 309 | 51662013 | 20/21 | 234 | 921 | 15711027 |
| pressure_14 | conflict_sum_forced | 1/2 | -8.16 | [-14.372, -10.219] | -2.40 | [-5.370, -1.765] | False/False | 123.292 | 109.000 | 74/74 | 348 | 52102022 | 21/22 | 239 | 940 | 10435042 |
| pressure_14 | conflict_sum_forced | 1/3 | -7.24 | [-12.991, -8.052] | -1.41 | [-3.761, -0.021] | False/False | 130.305 | 116.463 | 74/74 | 378 | 55686844 | 21/22 | 239 | 940 | 12453846 |
| pressure_14 | conflict_sum_forced | 1/5 | -8.20 | [-14.260, -10.041] | -2.44 | [-5.057, -1.955] | False/False | 139.235 | 124.724 | 74/74 | 410 | 59217381 | 21/22 | 239 | 940 | 11773569 |
| pressure_14 | conflict_sum_forced | 2/1 | -6.56 | [-12.359, -7.011] | -0.69 | [-3.444, 1.817] | False/False | 265.471 | 251.010 | 72/72 | 755 | 117886258 | 20/21 | 234 | 921 | 27921356 |
| pressure_14 | conflict_sum_forced | 2/2 | -4.51 | [-8.506, -4.289] | 1.48 | [0.210, 4.085] | False/True | 500.311 | 482.970 | 82/82 | 1279 | 227117458 | 22/23 | 245 | 953 | not established |
| pressure_14 | conflict_sum_forced | 2/3 | -5.90 | [-9.547, -7.690] | 0.00 | [0.000, 0.000] | False/True | 625.281 | 607.252 | 82/82 | 1608 | 283911928 | 22/23 | 245 | 953 | 72820266 |
| pressure_14 | conflict_sum_forced | 2/5 | -6.66 | [-12.014, -7.616] | -0.80 | [-2.970, 0.730] | False/False | 848.469 | 830.831 | 78/78 | 2099 | 392559289 | 24/22 | 245 | 959 | 87533962 |
| pressure_14 | conflict_sum_forced | 3/1 | -6.04 | [-12.067, -5.762] | -0.14 | [-2.933, 2.448] | False/False | 397.378 | 382.726 | 72/72 | 1257 | 180343641 | 20/21 | 234 | 921 | 45267808 |
| pressure_14 | conflict_sum_forced | 3/2 | -7.24 | [-14.298, -6.759] | -1.42 | [-5.283, 1.878] | False/False | 711.854 | 695.401 | 74/74 | 1997 | 332651345 | 23/23 | 241 | 953 | 67572516 |
| pressure_14 | conflict_sum_forced | 3/3 | -5.97 | [-10.075, -7.344] | -0.07 | [-1.788, 1.742] | False/False | 1068.630 | 1048.687 | 87/87 | 3155 | 486366757 | 22/25 | 243 | 960 | 122893809 |
| pressure_14 | conflict_sum_forced | 3/5 | -7.51 | [-13.477, -9.094] | -1.70 | [-4.419, -0.833] | False/False | 1332.113 | 1314.390 | 78/78 | 4060 | 635185693 | 22/24 | 242 | 956 | 121917872 |
| pressure_14 | conflict_max_forced | 1/1 | -6.94 | [-11.641, -8.667] | 0.64 | [-0.923, 2.615] | False/False | 122.458 | 108.704 | 69/69 | 296 | 51842482 | 20/21 | 234 | 918 | 12224971 |
| pressure_14 | conflict_max_forced | 1/2 | -12.60 | [-21.239, -16.055] | -5.49 | [-8.837, -6.182] | False/False | 171.252 | 155.188 | 76/76 | 371 | 70265864 | 22/23 | 240 | 951 | 9410591 |
| pressure_14 | conflict_max_forced | 1/3 | -4.29 | [-12.377, 1.896] | 3.51 | [-2.597, 15.204] | False/False | 191.708 | 176.106 | 70/70 | 462 | 81450268 | 21/21 | 235 | 916 | not established |
| pressure_14 | conflict_max_forced | 1/5 | -8.19 | [-15.280, -8.407] | -0.71 | [-2.482, 0.941] | False/False | 193.692 | 179.334 | 70/70 | 487 | 85200809 | 21/21 | 235 | 916 | 16420582 |
| pressure_14 | conflict_max_forced | 2/1 | -6.29 | [-10.682, -7.637] | 1.34 | [-0.223, 4.179] | False/False | 246.892 | 232.901 | 69/69 | 687 | 109792814 | 20/21 | 234 | 918 | 27099630 |
| pressure_14 | conflict_max_forced | 2/2 | -6.37 | [-12.950, -5.345] | 1.26 | [-0.690, 5.073] | False/True | 374.805 | 361.228 | 70/70 | 1074 | 171616942 | 20/21 | 234 | 918 | 40484277 |
| pressure_14 | conflict_max_forced | 2/3 | -7.53 | [-13.714, -8.858] | 0.00 | [0.000, 0.000] | False/True | 468.623 | 454.096 | 70/70 | 1326 | 215881227 | 20/21 | 234 | 918 | 42812884 |
| pressure_14 | conflict_max_forced | 2/5 | -0.89 | [-6.880, 4.691] | 7.18 | [5.364, 14.726] | False/False | 513.452 | 496.566 | 84/84 | 1615 | 239282614 | 22/23 | 242 | 966 | not established |
| pressure_14 | conflict_max_forced | 3/1 | -6.26 | [-13.058, -5.262] | 1.37 | [-0.828, 5.030] | False/False | 394.288 | 380.291 | 69/69 | 1236 | 181142934 | 20/21 | 234 | 918 | not established |
| pressure_14 | conflict_max_forced | 3/2 | -9.61 | [-16.746, -12.055] | -2.25 | [-4.062, -2.055] | False/False | 934.981 | 915.355 | 102/102 | 3121 | 429792072 | 23/26 | 246 | 964 | 66842578 |
| pressure_14 | conflict_max_forced | 3/3 | -9.22 | [-17.076, -9.466] | -1.83 | [-4.834, 1.004] | False/False | 1309.614 | 1288.970 | 101/101 | 4325 | 601791648 | 23/26 | 246 | 964 | 97583057 |
| pressure_14 | conflict_max_forced | 3/5 | -11.63 | [-19.510, -14.728] | -4.44 | [-7.048, -4.837] | False/False | 1342.908 | 1326.621 | 74/74 | 3971 | 641561384 | 20/20 | 232 | 906 | 79265808 |
| pressure_28 | conflict_sum_forced | 1/1 | -2.93 | [-15.271, -4.224] | -1.27 | [-9.984, 1.512] | False/False | 2316.159 | 2125.924 | 398/398 | 1421 | 1304172853 | 98/87 | 511 | 2315 | not established |
| pressure_28 | conflict_sum_forced | 1/2 | -3.98 | [-18.395, -7.885] | -2.33 | [-12.082, -2.720] | False/False | 2837.490 | 2643.115 | 402/402 | 1568 | 1614698941 | 99/90 | 511 | 2313 | not established |
| pressure_28 | conflict_sum_forced | 1/3 | -2.58 | [-14.942, -2.785] | -0.92 | [-8.101, 2.031] | False/False | 3828.744 | 3644.593 | 389/389 | 1736 | 2201502567 | 99/90 | 510 | 2303 | not established |
| pressure_28 | conflict_sum_forced | 1/5 | -3.21 | [-15.604, -5.762] | -1.56 | [-9.418, -0.685] | False/False | 4368.845 | 4187.107 | 386/386 | 1995 | 2512895119 | 99/90 | 510 | 2303 | not established |
| pressure_28 | conflict_sum_forced | 2/1 | -0.01 | [-6.936, 8.609] | 1.70 | [-1.117, 11.860] | False/False | 5014.767 | 4820.390 | 398/398 | 3210 | 2936449378 | 98/87 | 511 | 2315 | not established |
| pressure_28 | conflict_sum_forced | 2/2 | -3.19 | [-18.419, 1.323] | -1.53 | [-11.737, 6.287] | False/False | 9313.373 | 9097.802 | 417/417 | 5036 | 5617396189 | 97/87 | 512 | 2306 | not established |
| pressure_28 | conflict_sum_forced | 2/3 | -1.68 | [-10.803, 0.663] | 0.00 | [0.000, 0.000] | False/True | 10592.753 | 10388.290 | 407/407 | 5910 | 6451527486 | 100/89 | 516 | 2333 | not established |
| pressure_28 | conflict_sum_forced | 2/5 | -1.67 | [-15.350, 7.912] | 0.01 | [-10.066, 13.178] | False/False | 12807.948 | 12593.889 | 423/423 | 7551 | 7791835929 | 101/92 | 516 | 2347 | not established |
| pressure_28 | conflict_sum_forced | 3/1 | -1.07 | [-11.598, 7.997] | 0.62 | [-6.679, 13.829] | False/False | 7476.854 | 7280.416 | 398/398 | 4856 | 4440447870 | 98/87 | 511 | 2315 | not established |
| pressure_28 | conflict_sum_forced | 3/2 | -4.26 | [-19.072, -8.928] | -2.63 | [-12.201, -3.940] | False/False | 15124.713 | 14903.408 | 426/426 | 9062 | 9389079488 | 97/88 | 509 | 2304 | not established |
| pressure_28 | conflict_sum_forced | 3/3 | -1.81 | [-14.258, 3.714] | -0.14 | [-5.735, 7.284] | False/False | 18869.666 | 18652.257 | 422/422 | 11037 | 11621281168 | 101/94 | 517 | 2357 | not established |
| pressure_28 | conflict_sum_forced | 3/5 | -2.82 | [-14.308, -4.966] | -1.16 | [-8.456, 0.317] | False/False | 47654.704 | 47439.561 | 403/403 | 14585 | 29557108042 | 102/92 | 520 | 2367 | not established |
| pressure_28 | conflict_max_forced | 1/1 | -0.64 | [-4.949, 0.865] | 0.12 | [-3.545, 3.872] | False/False | 2155.547 | 1929.083 | 480/480 | 1541 | 1221525534 | 102/97 | 525 | 2368 | not established |
| pressure_28 | conflict_max_forced | 1/2 | -1.70 | [-11.229, -0.843] | -0.95 | [-9.664, 1.904] | False/False | 2635.671 | 2392.346 | 501/501 | 2283 | 1466707228 | 103/103 | 527 | 2399 | not established |
| pressure_28 | conflict_max_forced | 1/3 | -1.05 | [-7.280, 0.421] | -0.29 | [-6.767, 4.281] | False/False | 2693.327 | 2453.100 | 503/503 | 2602 | 1504871299 | 103/105 | 528 | 2406 | not established |
| pressure_28 | conflict_max_forced | 1/5 | -0.01 | [-5.578, 4.593] | 0.76 | [-3.929, 6.797] | False/False | 2859.929 | 2619.637 | 503/503 | 3031 | 1600118393 | 103/105 | 528 | 2406 | not established |
| pressure_28 | conflict_max_forced | 2/1 | 2.78 | [-1.225, 20.399] | 3.57 | [0.440, 23.992] | False/False | 4002.367 | 3774.667 | 480/480 | 3472 | 2385767637 | 102/97 | 525 | 2368 | not established |
| pressure_28 | conflict_max_forced | 2/2 | 1.69 | [-4.734, 16.394] | 2.47 | [-3.961, 20.015] | False/False | 6457.757 | 6213.532 | 500/500 | 5229 | 3888012400 | 101/98 | 525 | 2380 | not established |
| pressure_28 | conflict_max_forced | 2/3 | -0.76 | [-5.112, 0.880] | 0.00 | [0.000, 0.000] | False/True | 6654.274 | 6406.124 | 502/502 | 6123 | 3984406137 | 101/99 | 525 | 2378 | not established |
| pressure_28 | conflict_max_forced | 2/5 | -1.83 | [-7.393, -3.632] | -1.08 | [-5.666, -1.406] | False/True | 7578.200 | 7328.418 | 502/502 | 7677 | 4549197709 | 101/99 | 525 | 2378 | not established |
| pressure_28 | conflict_max_forced | 3/1 | -1.47 | [-12.290, 3.949] | -0.71 | [-11.342, 7.068] | False/False | 5969.429 | 5740.569 | 480/480 | 5422 | 3634544625 | 102/97 | 525 | 2368 | not established |
| pressure_28 | conflict_max_forced | 3/2 | 0.34 | [-4.032, 7.590] | 1.11 | [-2.946, 11.008] | False/False | 11226.936 | 10980.008 | 499/499 | 9180 | 6868851864 | 101/98 | 524 | 2377 | not established |
| pressure_28 | conflict_max_forced | 3/3 | -1.42 | [-10.833, 1.906] | -0.66 | [-9.556, 5.331] | False/False | 12999.848 | 12755.326 | 487/487 | 11221 | 7976242192 | 102/100 | 524 | 2385 | not established |
| pressure_28 | conflict_max_forced | 3/5 | -1.64 | [-8.289, -0.927] | -0.88 | [-5.755, 0.128] | False/False | 17557.119 | 17304.205 | 488/488 | 15633 | 10725931028 | 102/100 | 525 | 2388 | not established |

## Allocation, resources and code sizes

Unavailable stock assignment/eviction/split counters are NA; its search counters are zero because chess is disabled. Available LLVM statistics remain in raw JSON. Peak RSS is the mean of per-compilation process maxima.

| Workload | Policy | d/w | RA mean ms | RA overhead/G % | Search mean ms | Peak RSS mean MiB | Evictions/splits/spill actions | Instructions/text bytes | Object bytes | Executable bytes |
|---|---|---|---|---|---|---|---|---|---|---|
| pressure_6 | greedy | baseline | 0.177 | 0.00 | 0.000 | 105.341 | NA/NA/NA | 116/407 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 1/1 | 6.558 | 3600.68 | 2.776 | 97.349 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 1/2 | 6.750 | 3709.48 | 3.040 | 96.777 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 1/3 | 7.765 | 4282.28 | 3.913 | 97.284 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 1/5 | 9.084 | 5026.52 | 5.358 | 97.216 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 2/1 | 8.868 | 4904.63 | 5.177 | 97.317 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 2/2 | 11.204 | 6222.69 | 7.469 | 97.634 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 2/3 | 13.721 | 7643.12 | 9.892 | 96.962 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 2/5 | 35.014 | 19659.71 | 30.914 | 97.203 | 7/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 3/1 | 11.323 | 6290.18 | 7.525 | 95.948 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 3/2 | 15.908 | 8877.65 | 12.114 | 97.354 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 3/3 | 21.092 | 11802.71 | 17.313 | 96.424 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_sum_forced | 3/5 | 57.521 | 32360.95 | 53.892 | 97.401 | 7/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 1/1 | 6.380 | 3500.23 | 2.711 | 97.468 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 1/2 | 6.931 | 3811.40 | 3.107 | 97.531 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 1/3 | 13.837 | 7708.80 | 9.681 | 97.573 | 8/2/3 | 118/420 | 1584 | 16416 |
| pressure_6 | conflict_max_forced | 1/5 | 19.191 | 10730.25 | 15.441 | 97.539 | 8/2/3 | 118/420 | 1584 | 16416 |
| pressure_6 | conflict_max_forced | 2/1 | 8.615 | 4761.85 | 4.891 | 97.421 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 2/2 | 9.856 | 5461.85 | 6.123 | 96.625 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 2/3 | 12.048 | 6699.32 | 8.221 | 97.309 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 2/5 | 32.485 | 18232.28 | 28.573 | 96.943 | 8/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 3/1 | 11.226 | 6235.44 | 7.504 | 97.399 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 3/2 | 15.277 | 8521.56 | 11.505 | 96.762 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 3/3 | 19.981 | 11175.73 | 16.156 | 97.391 | 3/2/2 | 115/406 | 1568 | 16416 |
| pressure_6 | conflict_max_forced | 3/5 | 36.671 | 20594.58 | 32.678 | 97.341 | 6/1/2 | 117/407 | 1568 | 16416 |
| pressure_14 | greedy | baseline | 0.842 | 0.00 | 0.000 | 105.252 | NA/NA/NA | 253/1008 | 2176 | 16424 |
| pressure_14 | conflict_sum_forced | 1/1 | 123.538 | 14568.51 | 109.274 | 97.806 | 23/26/21 | 234/921 | 2088 | 16424 |
| pressure_14 | conflict_sum_forced | 1/2 | 123.292 | 14539.30 | 109.000 | 97.569 | 24/27/22 | 239/940 | 2112 | 16424 |
| pressure_14 | conflict_sum_forced | 1/3 | 130.305 | 15372.03 | 116.463 | 96.888 | 24/27/22 | 239/940 | 2112 | 16424 |
| pressure_14 | conflict_sum_forced | 1/5 | 139.235 | 16432.34 | 124.724 | 97.756 | 24/27/22 | 239/940 | 2112 | 16424 |
| pressure_14 | conflict_sum_forced | 2/1 | 265.471 | 31421.14 | 251.010 | 97.929 | 23/26/21 | 234/921 | 2088 | 16424 |
| pressure_14 | conflict_sum_forced | 2/2 | 500.311 | 59305.30 | 482.970 | 97.736 | 27/31/22 | 245/953 | 2120 | 16424 |
| pressure_14 | conflict_sum_forced | 2/3 | 625.281 | 74143.81 | 607.252 | 97.182 | 27/31/22 | 245/953 | 2120 | 16424 |
| pressure_14 | conflict_sum_forced | 2/5 | 848.469 | 100644.34 | 830.831 | 97.062 | 28/30/21 | 245/959 | 2128 | 16424 |
| pressure_14 | conflict_sum_forced | 3/1 | 397.378 | 47083.31 | 382.726 | 97.661 | 23/26/21 | 234/921 | 2088 | 16424 |
| pressure_14 | conflict_sum_forced | 3/2 | 711.854 | 84423.20 | 695.401 | 97.761 | 23/28/21 | 241/953 | 2120 | 16424 |
| pressure_14 | conflict_sum_forced | 3/3 | 1068.630 | 126785.56 | 1048.687 | 97.712 | 25/35/22 | 243/960 | 2128 | 16424 |
| pressure_14 | conflict_sum_forced | 3/5 | 1332.113 | 158070.60 | 1314.390 | 97.105 | 24/30/21 | 242/956 | 2128 | 16424 |
| pressure_14 | conflict_max_forced | 1/1 | 122.458 | 14440.30 | 108.704 | 97.566 | 22/25/21 | 234/918 | 2088 | 16424 |
| pressure_14 | conflict_max_forced | 1/2 | 171.252 | 20233.86 | 155.188 | 97.539 | 27/29/21 | 240/951 | 2120 | 16424 |
| pressure_14 | conflict_max_forced | 1/3 | 191.708 | 22662.74 | 176.106 | 97.623 | 28/23/21 | 235/916 | 2088 | 16424 |
| pressure_14 | conflict_max_forced | 1/5 | 193.692 | 22898.36 | 179.334 | 97.646 | 28/23/21 | 235/916 | 2088 | 16424 |
| pressure_14 | conflict_max_forced | 2/1 | 246.892 | 29215.08 | 232.901 | 97.726 | 22/25/21 | 234/918 | 2088 | 16424 |
| pressure_14 | conflict_max_forced | 2/2 | 374.805 | 44403.06 | 361.228 | 97.653 | 23/25/21 | 234/918 | 2088 | 16424 |
| pressure_14 | conflict_max_forced | 2/3 | 468.623 | 55542.67 | 454.096 | 97.011 | 23/25/21 | 234/918 | 2088 | 16424 |
| pressure_14 | conflict_max_forced | 2/5 | 513.452 | 60865.52 | 496.566 | 97.738 | 26/31/23 | 242/966 | 2136 | 16424 |
| pressure_14 | conflict_max_forced | 3/1 | 394.288 | 46716.41 | 380.291 | 97.241 | 22/25/21 | 234/918 | 2088 | 16424 |
| pressure_14 | conflict_max_forced | 3/2 | 934.981 | 110916.46 | 915.355 | 97.573 | 39/35/25 | 246/964 | 2136 | 16424 |
| pressure_14 | conflict_max_forced | 3/3 | 1309.614 | 155399.22 | 1288.970 | 97.864 | 38/35/25 | 246/964 | 2136 | 16424 |
| pressure_14 | conflict_max_forced | 3/5 | 1342.908 | 159352.39 | 1326.621 | 97.734 | 27/27/20 | 232/906 | 2080 | 16424 |
| pressure_28 | greedy | baseline | 2.377 | 0.00 | 0.000 | 105.458 | NA/NA/NA | 553/2450 | 3624 | 20520 |
| pressure_28 | conflict_sum_forced | 1/1 | 2316.159 | 97340.44 | 2125.924 | 98.439 | 114/131/107 | 511/2315 | 3488 | 20520 |
| pressure_28 | conflict_sum_forced | 1/2 | 2837.490 | 119272.75 | 2643.115 | 98.673 | 110/141/109 | 511/2313 | 3480 | 20520 |
| pressure_28 | conflict_sum_forced | 1/3 | 3828.744 | 160974.62 | 3644.593 | 98.608 | 96/136/111 | 510/2303 | 3472 | 20520 |
| pressure_28 | conflict_sum_forced | 1/5 | 4368.845 | 183696.61 | 4187.107 | 98.680 | 93/136/111 | 510/2303 | 3472 | 20520 |
| pressure_28 | conflict_sum_forced | 2/1 | 5014.767 | 210870.41 | 4820.390 | 98.652 | 114/131/107 | 511/2315 | 3488 | 20520 |
| pressure_28 | conflict_sum_forced | 2/2 | 9313.373 | 391712.08 | 9097.802 | 98.841 | 127/144/107 | 512/2306 | 3480 | 20520 |
| pressure_28 | conflict_sum_forced | 2/3 | 10592.753 | 445535.39 | 10388.290 | 98.720 | 123/131/108 | 516/2333 | 3504 | 20520 |
| pressure_28 | conflict_sum_forced | 2/5 | 12807.948 | 538728.25 | 12593.889 | 97.865 | 120/139/113 | 516/2347 | 3520 | 20520 |
| pressure_28 | conflict_sum_forced | 3/1 | 7476.854 | 314450.04 | 7280.416 | 98.752 | 114/131/107 | 511/2315 | 3488 | 20520 |
| pressure_28 | conflict_sum_forced | 3/2 | 15124.713 | 636194.18 | 14903.408 | 98.862 | 132/143/109 | 509/2304 | 3472 | 20520 |
| pressure_28 | conflict_sum_forced | 3/3 | 18869.666 | 793743.77 | 18652.257 | 98.729 | 123/140/112 | 517/2357 | 3528 | 20520 |
| pressure_28 | conflict_sum_forced | 3/5 | 47654.704 | 2004725.57 | 47439.561 | 98.955 | 116/139/110 | 520/2367 | 3536 | 20520 |
| pressure_28 | conflict_max_forced | 1/1 | 2155.547 | 90583.52 | 1929.083 | 98.909 | 127/183/119 | 525/2368 | 3536 | 20520 |
| pressure_28 | conflict_max_forced | 1/2 | 2635.671 | 110782.23 | 2392.346 | 98.827 | 122/201/121 | 527/2399 | 3568 | 20520 |
| pressure_28 | conflict_max_forced | 1/3 | 2693.327 | 113207.81 | 2453.100 | 98.867 | 121/202/122 | 528/2406 | 3576 | 20520 |
| pressure_28 | conflict_max_forced | 1/5 | 2859.929 | 120216.75 | 2619.637 | 98.965 | 121/202/122 | 528/2406 | 3576 | 20520 |
| pressure_28 | conflict_max_forced | 2/1 | 4002.367 | 168278.94 | 3774.667 | 98.815 | 127/183/119 | 525/2368 | 3536 | 20520 |
| pressure_28 | conflict_max_forced | 2/2 | 6457.757 | 271576.79 | 6213.532 | 98.694 | 136/197/116 | 525/2380 | 3552 | 20520 |
| pressure_28 | conflict_max_forced | 2/3 | 6654.274 | 279844.21 | 6406.124 | 98.998 | 124/204/120 | 525/2378 | 3552 | 20520 |
| pressure_28 | conflict_max_forced | 2/5 | 7578.200 | 318713.62 | 7328.418 | 99.255 | 124/204/120 | 525/2378 | 3552 | 20520 |
| pressure_28 | conflict_max_forced | 3/1 | 5969.429 | 251032.88 | 5740.569 | 98.659 | 127/183/119 | 525/2368 | 3536 | 20520 |
| pressure_28 | conflict_max_forced | 3/2 | 11226.936 | 472215.37 | 10980.008 | 98.683 | 135/197/116 | 524/2377 | 3544 | 20520 |
| pressure_28 | conflict_max_forced | 3/3 | 12999.848 | 546801.46 | 12755.326 | 98.953 | 119/200/117 | 524/2385 | 3552 | 20520 |
| pressure_28 | conflict_max_forced | 3/5 | 17557.119 | 738525.12 | 17304.205 | 98.658 | 117/200/118 | 525/2388 | 3560 | 20520 |

## Interpretation and limitations

20 configurations clear the predeclared conservative saving screen against Greedy. The screen requires at least twelve paired observations, nonidentical code, a negative upper 99% paired-mean difference bound, at least eleven favoring rounds, and at least 5% mean saving. Smaller changes are retained in tables and can have informative intervals; the practical cutoff does not assert they are zero. Break-even uses additional mean whole-TU compilation seconds divided by mean saving seconds per kernel call, not process executions. No break-even is projected for unsupported/noisy/code-identical comparisons.

Depth/width selection creates many comparisons and possible winner selection bias. This is one small scalar workload family on one host/session. Clock/governor and SMT/OS effects remain uncontrolled beyond affinity and sequential execution. More search can change splits, evictions and code adversely. Repeated independent full sessions are needed before dependable configuration recommendations. Register resources, LLVM version, inputs and common flags are held fixed; depth/beam limits alone change.

Control reproduction against Experiment 2 is descriptive across sessions: text hashes and scalar allocation behavior are checked, while timings use newly measured controls. Custom arbitrary C/C++ runtime inputs are not supported; only the kernel contract and minimal C/C++ smoke are implemented.

## Figures

![Depth/width heatmaps: pressure_14_conflict_max_forced_q2.png](runs/full_1795272226374717872/figures/pressure_14_conflict_max_forced_q2.png)

![Depth/width heatmaps: pressure_14_conflict_sum_forced_q2.png](runs/full_1795272226374717872/figures/pressure_14_conflict_sum_forced_q2.png)

![Depth/width heatmaps: pressure_28_conflict_max_forced_q2.png](runs/full_1795272226374717872/figures/pressure_28_conflict_max_forced_q2.png)

![Depth/width heatmaps: pressure_28_conflict_sum_forced_q2.png](runs/full_1795272226374717872/figures/pressure_28_conflict_sum_forced_q2.png)

![Depth/width heatmaps: pressure_6_conflict_max_forced_q2.png](runs/full_1795272226374717872/figures/pressure_6_conflict_max_forced_q2.png)

![Depth/width heatmaps: pressure_6_conflict_sum_forced_q2.png](runs/full_1795272226374717872/figures/pressure_6_conflict_sum_forced_q2.png)

![Compilation/runtime tradeoff](runs/full_1795272226374717872/figures/tradeoff.png)

## Regeneration

From the repository root, activate the plotting environment and run:

```sh
python3 native/experiments/llvm_depth_width_ablation/tools/run.py --analyze-only native/experiments/llvm_depth_width_ablation/runs/full_1795272226374717872
```
No compiler or benchmark executable is run by this command.
