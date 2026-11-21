# LLVM hybrid chess search: native splitting, budgeted and forced completion

All 112/112 hybrid workload/configuration cases completed with chess-controlled allocation and no whole-function Greedy delegation. All three pressure workloads that delegated in Experiment 1 now allocate through native splitting/spilling. 2 configurations clear the conservative same-session runtime-saving screen against current stock Greedy. Forced mode completes its finite search without logical-budget fallback; it is not exhaustive register allocation. The numerical tables below retain every outcome.

## A. Implementation and architecture

`native/hybrid/ChessHybrid.inc` integrates at RAGreedy::selectOrSplit, after normal LLVM spill-weight/hint initialization. RegAllocBase remains the driver and owns assignment, queueing and matrix invalidation. Chess chooses the physical register, eligible eviction set, native split attempt or InlineSpiller action. SplitAnalysis/SplitEditor choose exact split boundaries/regions; LiveRangeEdit, InlineSpiller, rematerialization, stack-slot handling, LiveDebugVariables and VirtRegRewriter perform legalization and rewriting. Split products and evictees return via NewVRegs and receive fresh priorities, candidates and interference in the next snapshot. No permanent scratch reservation, fixed K, common pool or independent whole-function lowering is used.

Hybrid mode bypasses both old whole-function hooks and does not call ordinary selectOrSplitImpl/tryAssign/tryEvict/last-chance recoloring. End-of-pass ordinary hint recoloring is disabled in this mode. LLVM supplies mechanisms and estimates rather than ordinary allocation selections. The split implementation internally chooses regions/physical possibilities for the selected split action; that boundary decision remains LLVM-driven. Unsupported legality/progress produces explicit failure, not a silent Greedy rescue.

The snapshot includes the root, all queued values and assigned intervals. AllocationOrder supplies per-value candidates/hints; LiveRegMatrix rejects reserved/fixed/regmask interference. Full-interval overlap and register aliases are refined by actual per-unit lane subranges when necessary. Speculation changes only private vectors. Final root placements are checked with LiveRegMatrix before commitment. Verifier tests also fingerprint MRI/VRM/range sizes/instruction counts across search. Native stage/cascade progress rules and a two-eviction cap per interval prevent cycling; split failure advances to RS_Spill and requeues the original range for another chess choice. These correctness safeguards remain in Forced mode.

LLVM priorities replace the Python span > 2K scheduling threshold, so split products use the actual class/hint/stage-aware queue. Candidate-prefix limits are absent. Conflict mode immediately assigns a legal free register, preferring legal hints, target/first-use CSR/copy costs and stable target order. All mode searches every allocation decision, including free positions, with voluntary eviction, split and spill actions intact.

Shared search parameters are depth 2, beam width 3 and scheduled quiescence depth 2. The score is accumulated estimated action cost plus Sum or Max of pending minimum assignment/displacement/split/spill risks. Spill estimates use weighted machine reads/defs and LLVM rematerializability; split estimates use LLVM’s block-isolation calcSpillCost; assignment estimates use target costs, first-use CSR cost and copy-hint costs. Hypothetical split/spill removes a range and charges its estimate; exact products are introduced only after commitment. This approximate modeling is a major limitation, not an exact simulation of native splitting. [ARCHITECTURE.md](ARCHITECTURE.md) specifies formulas, action eligibility, snapshot semantics and caveats.

Budgeted mode retains global 100,000 and per-decision 10,000 logical-work limits, with the adapted copy/probe/evaluation/sort ledger documented in the architecture notes. Exhaustion discards speculation and chooses a deterministic density-aware physical/split/spill fallback; it does not invoke Greedy’s selector. Forced mode disables both comparisons explicitly while retaining work counters. Evaluation, costs, depth/beam/quiescence and deterministic ties are identical between modes. All expanded legal actions are evaluated before beam pruning. An external process-group wall limit of 180 s applies to both modes; a limit hit would be incomplete, never fabricated as a completed sample.

## B. Correctness and validation

| Gate | Result |
|---|---|
| Existing Python tests | 102 passed; historical sources/results untouched |
| Existing native CTest | 5 passed, including frozen/differential/numeric/candidate cases |
| Existing native ASan/UBSan | 5 passed; leak detection disabled |
| New hybrid policy tests | 1 CTest target passed in Release and ASan/UBSan |
| Executable configuration matrix | 126/126 passed; all 14 workloads × nine configurations |
| LLVM verification | Machine verifier + register-allocation verifier, after committed hybrid actions and final rewriting |
| Split/product allocation | All three pressure workloads in all eight variants split and process new intervals |
| Speculation isolation | Fingerprints unchanged across every searched verifier decision |
| Trigger tests | Every conflict free decision is direct; every All decision invokes search |
| Mode parity | Same object bytes and decision trace with unexhausted budget for all four variants |
| Tiny-budget tests | Budgeted fallback occurs; corresponding Forced finite searches complete without fallback |
| Determinism | Repeated whole objects and scalar telemetry identical for all 112 hybrid cases |
| Additional integration | 138 commands passed: C/C++, upstream compiler regressions, FileCheck and MIR |
| Historical adapter gate | 106 commands passed with producer metadata suppressed on both tools |
| Historical preservation | All tracked files predating this experiment unchanged outside the new directories |

The original unchanged historical object-identity check initially failed solely because Clang embeds the enclosing simulator repository Git hash in `.comment`: stock records 516862d…, current records 91cb6ca…. Removing only `.comment` produces identical objects. The initial failure and both checks are preserved. A separate metadata-neutral check compares every remaining byte, and the historical gate is rerun with `-fno-ident` on both tools. No verifier or executable correctness assertion is relaxed. Source/LLVM revision metadata are recorded independently of this incidental producer label. No allocator correctness failure or process-limit failure occurred in the final matrix.

Validation logs, resource traces and commands are under `validation/1795257298945285930` and `validation/extra_1795257359063520046`. Upstream coverage is three X86 compiler regressions plus generated MIR programs, not the complete LLVM test suite. Existing whole-range adapter fixtures remain unchanged and are exercised separately from hybrid semantics.

## C. Nine-configuration results against current stock Greedy

G = stock LLVM Greedy. AS/AM = All/Sum or Max; CS/CM = Conflict/Sum or Max. B = Budgeted; F = Forced. Every completed hybrid row has zero ordinary-Greedy decisions and zero whole-function fallback. Internal budget fallback is reported separately. Both compiler implementations use the same target resources and LLVM native splitting/spilling infrastructure.

Five sequential randomized/interleaved compilation rounds and 12 runtime rounds follow two warmup rounds. Affinity is CPU 0. Workload sources, seeds, n values and calibrated repetition counts are exactly those from Experiment 1’s final 14-workload run. GCC independently builds reference kernels and the common driver; every timed invocation checks 16 seed outputs before timing and validates its final batch checksum. A runtime observation measures repeated kernel calls inside one process, excluding startup/setup. Reported per-invocation numbers divide batch elapsed time by repetitions; they include amortized loop/call overhead and are not independent single-call timings.

Compiler wall time includes process/GNU-time wrapper, front end, optimization, code generation, instrumentation and object emission; linking is excluded. RA is the identical ftime-trace Greedy Register Allocator RunPass boundary for stock and modified tools. Search timer covers selection including budget fallback; snapshot time covers preferences/model extraction; split/spill timers cover committed native actions. RA also includes initialization, queueing, post-optimization and telemetry, so phase timers do not exhaust RA time. All main compile samples enable the same LLVM trace/statistics flags; detailed chess traces are collected separately.

Compilation and code (median milliseconds, median peak RSS in MiB; instruction counts exclude relocation records):

| Workload | Policy | Compile ms | RA ms | Search ms | Snapshot ms | Native split ms | Native spill ms | RSS MiB | Kernel text B | Object B | Exe B | Insts | Spill/reload annotations | Code=G |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| linear | G | 12.635 | 0.032 | 0.000 | 0.000 | 0.000 | 0.000 | 98.6 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| linear | AS/B | 16.790 | 2.759 | 0.138 | 0.066 | 0.000 | 0.000 | 93.8 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| linear | AS/F | 17.155 | 2.729 | 0.134 | 0.064 | 0.000 | 0.000 | 93.5 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| linear | AM/B | 17.624 | 2.745 | 0.138 | 0.069 | 0.000 | 0.000 | 93.9 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| linear | AM/F | 17.582 | 2.794 | 0.140 | 0.068 | 0.000 | 0.000 | 94.0 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| linear | CS/B | 16.599 | 2.145 | 0.000 | 0.016 | 0.000 | 0.000 | 93.6 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| linear | CS/F | 16.646 | 2.136 | 0.000 | 0.014 | 0.000 | 0.000 | 93.4 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| linear | CM/B | 16.304 | 2.164 | 0.000 | 0.016 | 0.000 | 0.000 | 93.6 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| linear | CM/F | 15.994 | 2.147 | 0.000 | 0.015 | 0.000 | 0.000 | 93.2 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| chain | G | 13.064 | 0.034 | 0.000 | 0.000 | 0.000 | 0.000 | 98.7 | 26 | 1136 | 16416 | 8 | 0/0 | yes |
| chain | AS/B | 17.307 | 3.071 | 0.279 | 0.093 | 0.000 | 0.000 | 94.9 | 26 | 1136 | 16416 | 8 | 0/0 | yes |
| chain | AS/F | 18.138 | 2.996 | 0.241 | 0.093 | 0.000 | 0.000 | 93.9 | 26 | 1136 | 16416 | 8 | 0/0 | yes |
| chain | AM/B | 17.260 | 3.023 | 0.287 | 0.093 | 0.000 | 0.000 | 94.9 | 26 | 1136 | 16416 | 8 | 0/0 | yes |
| chain | AM/F | 17.611 | 3.012 | 0.229 | 0.089 | 0.000 | 0.000 | 94.0 | 26 | 1136 | 16416 | 8 | 0/0 | yes |
| chain | CS/B | 16.876 | 2.130 | 0.000 | 0.015 | 0.000 | 0.000 | 93.7 | 26 | 1136 | 16416 | 8 | 0/0 | yes |
| chain | CS/F | 16.513 | 2.116 | 0.000 | 0.015 | 0.000 | 0.000 | 93.7 | 26 | 1136 | 16416 | 8 | 0/0 | yes |
| chain | CM/B | 17.546 | 2.213 | 0.000 | 0.026 | 0.000 | 0.000 | 93.7 | 26 | 1136 | 16416 | 8 | 0/0 | yes |
| chain | CM/F | 16.415 | 2.147 | 0.000 | 0.016 | 0.000 | 0.000 | 93.6 | 26 | 1136 | 16416 | 8 | 0/0 | yes |
| repeated | G | 12.746 | 0.031 | 0.000 | 0.000 | 0.000 | 0.000 | 99.0 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| repeated | AS/B | 16.551 | 2.707 | 0.125 | 0.063 | 0.000 | 0.000 | 94.0 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| repeated | AS/F | 17.051 | 2.741 | 0.124 | 0.063 | 0.000 | 0.000 | 94.2 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| repeated | AM/B | 16.940 | 2.716 | 0.122 | 0.064 | 0.000 | 0.000 | 94.3 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| repeated | AM/F | 16.940 | 2.692 | 0.129 | 0.064 | 0.000 | 0.000 | 94.1 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| repeated | CS/B | 15.827 | 2.116 | 0.000 | 0.015 | 0.000 | 0.000 | 93.7 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| repeated | CS/F | 16.289 | 2.119 | 0.000 | 0.015 | 0.000 | 0.000 | 93.6 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| repeated | CM/B | 16.355 | 2.120 | 0.000 | 0.014 | 0.000 | 0.000 | 93.6 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| repeated | CM/F | 16.486 | 2.106 | 0.000 | 0.015 | 0.000 | 0.000 | 93.9 | 15 | 1128 | 16416 | 5 | 0/0 | yes |
| memory | G | 12.752 | 0.032 | 0.000 | 0.000 | 0.000 | 0.000 | 99.0 | 29 | 1144 | 16416 | 9 | 0/0 | yes |
| memory | AS/B | 17.546 | 3.059 | 0.304 | 0.099 | 0.000 | 0.000 | 95.4 | 29 | 1144 | 16416 | 9 | 0/0 | yes |
| memory | AS/F | 17.676 | 2.957 | 0.279 | 0.097 | 0.000 | 0.000 | 94.7 | 29 | 1144 | 16416 | 9 | 0/0 | yes |
| memory | AM/B | 18.110 | 3.215 | 0.327 | 0.098 | 0.000 | 0.000 | 95.6 | 29 | 1144 | 16416 | 9 | 0/0 | yes |
| memory | AM/F | 17.480 | 3.061 | 0.282 | 0.095 | 0.000 | 0.000 | 94.7 | 29 | 1144 | 16416 | 9 | 0/0 | yes |
| memory | CS/B | 17.152 | 2.124 | 0.000 | 0.017 | 0.000 | 0.000 | 94.2 | 29 | 1144 | 16416 | 9 | 0/0 | yes |
| memory | CS/F | 16.781 | 2.145 | 0.000 | 0.019 | 0.000 | 0.000 | 94.2 | 29 | 1144 | 16416 | 9 | 0/0 | yes |
| memory | CM/B | 16.538 | 2.175 | 0.000 | 0.017 | 0.000 | 0.000 | 94.2 | 29 | 1144 | 16416 | 9 | 0/0 | yes |
| memory | CM/F | 16.393 | 2.160 | 0.000 | 0.016 | 0.000 | 0.000 | 94.1 | 29 | 1144 | 16416 | 9 | 0/0 | yes |
| pressure_6 | G | 17.706 | 0.171 | 0.000 | 0.000 | 0.000 | 0.000 | 100.4 | 407 | 1568 | 16416 | 116 | 4/2 | yes |
| pressure_6 | AS/B | 25.550 | 6.036 | 0.422 | 2.284 | 0.050 | 0.047 | 98.2 | 433 | 1592 | 16416 | 121 | 5/4 | no |
| pressure_6 | AS/F | 189.752 | 168.863 | 159.717 | 5.114 | 0.111 | 0.036 | 97.3 | 412 | 1576 | 16416 | 115 | 2/2 | no |
| pressure_6 | AM/B | 25.855 | 6.030 | 0.410 | 2.270 | 0.048 | 0.045 | 97.6 | 433 | 1592 | 16416 | 121 | 5/4 | no |
| pressure_6 | AM/F | 182.847 | 162.832 | 153.999 | 5.172 | 0.105 | 0.040 | 96.9 | 405 | 1568 | 16416 | 115 | 2/2 | no |
| pressure_6 | CS/B | 24.600 | 4.533 | 0.406 | 0.765 | 0.051 | 0.051 | 98.5 | 433 | 1592 | 16416 | 121 | 5/4 | no |
| pressure_6 | CS/F | 33.231 | 13.480 | 9.725 | 0.519 | 0.042 | 0.035 | 97.5 | 406 | 1568 | 16416 | 115 | 3/2 | no |
| pressure_6 | CM/B | 23.744 | 4.499 | 0.394 | 0.755 | 0.048 | 0.048 | 98.0 | 433 | 1592 | 16416 | 121 | 5/4 | no |
| pressure_6 | CM/F | 30.987 | 11.285 | 8.046 | 0.518 | 0.047 | 0.037 | 97.4 | 406 | 1568 | 16416 | 115 | 3/2 | no |
| pressure_14 | G | 21.962 | 0.854 | 0.000 | 0.000 | 0.000 | 0.000 | 101.3 | 1008 | 2176 | 16424 | 253 | 27/28 | yes |
| pressure_14 | AS/B | 50.940 | 27.372 | 1.099 | 22.226 | 0.261 | 0.128 | 98.5 | 970 | 2144 | 16424 | 244 | 24/24 | no |
| pressure_14 | AS/F | 1753.095 | 1729.270 | 1681.074 | 41.643 | 0.695 | 0.191 | 97.8 | 939 | 2112 | 16424 | 239 | 24/22 | no |
| pressure_14 | AM/B | 50.599 | 27.481 | 1.093 | 22.124 | 0.258 | 0.118 | 98.1 | 970 | 2144 | 16424 | 244 | 24/24 | no |
| pressure_14 | AM/F | 1354.186 | 1331.351 | 1283.022 | 42.042 | 0.659 | 0.320 | 97.7 | 1011 | 2184 | 16424 | 252 | 24/29 | no |
| pressure_14 | CS/B | 38.093 | 14.941 | 0.810 | 10.081 | 0.251 | 0.117 | 97.9 | 970 | 2144 | 16424 | 244 | 24/24 | no |
| pressure_14 | CS/F | 639.107 | 616.152 | 598.594 | 13.163 | 0.467 | 0.195 | 97.7 | 953 | 2120 | 16424 | 245 | 22/23 | no |
| pressure_14 | CM/B | 37.838 | 14.611 | 0.813 | 10.026 | 0.251 | 0.119 | 98.4 | 970 | 2144 | 16424 | 244 | 24/24 | no |
| pressure_14 | CM/F | 491.079 | 468.417 | 454.214 | 10.108 | 0.341 | 0.193 | 97.5 | 918 | 2088 | 16424 | 234 | 20/21 | no |
| pressure_28 | G | 29.820 | 2.404 | 0.000 | 0.000 | 0.000 | 0.000 | 102.0 | 2450 | 3624 | 20520 | 553 | 106/99 | yes |
| pressure_28 | AS/B | 355.368 | 325.864 | 6.691 | 306.790 | 1.539 | 0.716 | 99.3 | 2459 | 3632 | 20520 | 543 | 104/101 | no |
| pressure_28 | AS/F | 13680.863 | 13651.336 | 13392.475 | 241.006 | 2.571 | 1.492 | 98.7 | 2279 | 3448 | 20520 | 506 | 95/81 | no |
| pressure_28 | AM/B | 358.846 | 329.676 | 6.723 | 310.098 | 1.603 | 0.812 | 98.9 | 2459 | 3632 | 20520 | 543 | 104/101 | no |
| pressure_28 | AM/F | 14982.208 | 14943.433 | 14500.961 | 417.292 | 4.149 | 1.800 | 99.0 | 2413 | 3584 | 20520 | 533 | 100/93 | no |
| pressure_28 | CS/B | 235.570 | 205.840 | 5.065 | 190.744 | 1.485 | 0.738 | 98.9 | 2459 | 3632 | 20520 | 543 | 104/101 | no |
| pressure_28 | CS/F | 10575.693 | 10546.671 | 10345.761 | 187.193 | 3.293 | 1.805 | 98.9 | 2333 | 3504 | 20520 | 516 | 100/89 | no |
| pressure_28 | CM/B | 235.600 | 206.581 | 5.126 | 191.796 | 1.532 | 0.699 | 99.0 | 2459 | 3632 | 20520 | 543 | 104/101 | no |
| pressure_28 | CM/F | 6660.940 | 6630.431 | 6383.471 | 228.444 | 3.910 | 1.747 | 99.0 | 2378 | 3552 | 20520 | 525 | 101/99 | no |
| staggered | G | 15.957 | 0.055 | 0.000 | 0.000 | 0.000 | 0.000 | 99.8 | 201 | 1312 | 16416 | 56 | 0/0 | yes |
| staggered | AS/B | 21.744 | 3.741 | 0.371 | 0.654 | 0.000 | 0.000 | 97.2 | 201 | 1312 | 16416 | 56 | 0/0 | yes |
| staggered | AS/F | 42.532 | 23.756 | 19.489 | 1.406 | 0.000 | 0.000 | 96.7 | 206 | 1328 | 16416 | 60 | 0/0 | no |
| staggered | AM/B | 21.991 | 3.686 | 0.378 | 0.663 | 0.000 | 0.000 | 97.0 | 201 | 1312 | 16416 | 56 | 0/0 | yes |
| staggered | AM/F | 42.391 | 23.995 | 19.696 | 1.429 | 0.000 | 0.000 | 96.8 | 206 | 1328 | 16416 | 60 | 0/0 | no |
| staggered | CS/B | 20.997 | 2.222 | 0.000 | 0.032 | 0.000 | 0.000 | 96.3 | 201 | 1312 | 16416 | 56 | 0/0 | yes |
| staggered | CS/F | 20.232 | 2.223 | 0.000 | 0.032 | 0.000 | 0.000 | 96.6 | 201 | 1312 | 16416 | 56 | 0/0 | yes |
| staggered | CM/B | 20.281 | 2.209 | 0.000 | 0.032 | 0.000 | 0.000 | 96.3 | 201 | 1312 | 16416 | 56 | 0/0 | yes |
| staggered | CM/F | 20.761 | 2.229 | 0.000 | 0.032 | 0.000 | 0.000 | 96.1 | 201 | 1312 | 16416 | 56 | 0/0 | yes |
| nested | G | 16.415 | 0.055 | 0.000 | 0.000 | 0.000 | 0.000 | 101.3 | 182 | 1320 | 16416 | 58 | 0/0 | yes |
| nested | AS/B | 22.071 | 3.694 | 0.366 | 0.635 | 0.000 | 0.000 | 97.4 | 182 | 1320 | 16416 | 58 | 0/0 | yes |
| nested | AS/F | 98.972 | 79.671 | 73.398 | 2.713 | 0.090 | 0.000 | 97.0 | 189 | 1336 | 16416 | 62 | 0/0 | no |
| nested | AM/B | 22.484 | 3.706 | 0.403 | 0.653 | 0.000 | 0.000 | 97.6 | 182 | 1320 | 16416 | 58 | 0/0 | yes |
| nested | AM/F | 101.208 | 82.593 | 76.339 | 2.706 | 0.092 | 0.000 | 97.0 | 206 | 1360 | 16416 | 66 | 0/0 | no |
| nested | CS/B | 20.903 | 2.273 | 0.000 | 0.030 | 0.000 | 0.000 | 96.6 | 182 | 1320 | 16416 | 58 | 0/0 | yes |
| nested | CS/F | 20.698 | 2.216 | 0.000 | 0.032 | 0.000 | 0.000 | 96.5 | 182 | 1320 | 16416 | 58 | 0/0 | yes |
| nested | CM/B | 20.421 | 2.195 | 0.000 | 0.029 | 0.000 | 0.000 | 96.7 | 182 | 1320 | 16416 | 58 | 0/0 | yes |
| nested | CM/F | 20.846 | 2.261 | 0.000 | 0.030 | 0.000 | 0.000 | 96.7 | 182 | 1320 | 16416 | 58 | 0/0 | yes |
| branches | G | 17.157 | 0.054 | 0.000 | 0.000 | 0.000 | 0.000 | 100.0 | 227 | 1352 | 16416 | 74 | 0/0 | yes |
| branches | AS/B | 22.053 | 3.595 | 0.399 | 0.532 | 0.000 | 0.000 | 97.3 | 227 | 1352 | 16416 | 74 | 0/0 | yes |
| branches | AS/F | 38.672 | 19.542 | 15.749 | 0.852 | 0.000 | 0.000 | 97.1 | 234 | 1360 | 16416 | 72 | 0/0 | no |
| branches | AM/B | 22.697 | 3.653 | 0.414 | 0.535 | 0.000 | 0.000 | 97.5 | 227 | 1352 | 16416 | 74 | 0/0 | yes |
| branches | AM/F | 41.212 | 22.296 | 18.651 | 0.962 | 0.000 | 0.000 | 96.9 | 232 | 1352 | 16416 | 74 | 0/0 | no |
| branches | CS/B | 20.980 | 2.296 | 0.000 | 0.031 | 0.000 | 0.000 | 96.6 | 227 | 1352 | 16416 | 74 | 0/0 | yes |
| branches | CS/F | 21.071 | 2.232 | 0.000 | 0.031 | 0.000 | 0.000 | 96.5 | 227 | 1352 | 16416 | 74 | 0/0 | yes |
| branches | CM/B | 21.402 | 2.256 | 0.000 | 0.033 | 0.000 | 0.000 | 96.5 | 227 | 1352 | 16416 | 74 | 0/0 | yes |
| branches | CM/F | 20.896 | 2.218 | 0.000 | 0.031 | 0.000 | 0.000 | 96.4 | 227 | 1352 | 16416 | 74 | 0/0 | yes |
| mixed_classes | G | 16.747 | 0.061 | 0.000 | 0.000 | 0.000 | 0.000 | 101.3 | 284 | 1800 | 16424 | 69 | 0/0 | yes |
| mixed_classes | AS/B | 23.198 | 4.712 | 0.359 | 1.588 | 0.000 | 0.000 | 97.8 | 284 | 1800 | 16424 | 69 | 0/0 | yes |
| mixed_classes | AS/F | 62.692 | 43.929 | 38.596 | 2.329 | 0.000 | 0.000 | 97.1 | 278 | 1792 | 16424 | 69 | 0/0 | no |
| mixed_classes | AM/B | 22.956 | 4.608 | 0.349 | 1.509 | 0.000 | 0.000 | 97.9 | 284 | 1800 | 16424 | 69 | 0/0 | yes |
| mixed_classes | AM/F | 63.209 | 44.281 | 38.878 | 2.307 | 0.000 | 0.000 | 97.0 | 278 | 1792 | 16424 | 69 | 0/0 | no |
| mixed_classes | CS/B | 21.168 | 2.221 | 0.000 | 0.043 | 0.000 | 0.000 | 96.6 | 284 | 1800 | 16424 | 69 | 0/0 | yes |
| mixed_classes | CS/F | 20.291 | 2.237 | 0.000 | 0.042 | 0.000 | 0.000 | 96.7 | 284 | 1800 | 16424 | 69 | 0/0 | yes |
| mixed_classes | CM/B | 20.370 | 2.230 | 0.000 | 0.040 | 0.000 | 0.000 | 96.3 | 284 | 1800 | 16424 | 69 | 0/0 | yes |
| mixed_classes | CM/F | 20.787 | 2.214 | 0.000 | 0.041 | 0.000 | 0.000 | 96.9 | 284 | 1800 | 16424 | 69 | 0/0 | yes |
| calls | G | 14.628 | 0.049 | 0.000 | 0.000 | 0.000 | 0.000 | 100.6 | 105 | 1376 | 16416 | 35 | 0/0 | yes |
| calls | AS/B | 19.778 | 3.296 | 0.466 | 0.138 | 0.000 | 0.000 | 97.6 | 105 | 1376 | 16416 | 35 | 0/0 | yes |
| calls | AS/F | 19.882 | 3.363 | 0.550 | 0.141 | 0.000 | 0.000 | 96.9 | 105 | 1376 | 16416 | 35 | 0/0 | yes |
| calls | AM/B | 20.615 | 3.450 | 0.484 | 0.145 | 0.000 | 0.000 | 97.3 | 105 | 1376 | 16416 | 35 | 0/0 | yes |
| calls | AM/F | 20.305 | 3.290 | 0.563 | 0.139 | 0.000 | 0.000 | 96.8 | 105 | 1376 | 16416 | 35 | 0/0 | yes |
| calls | CS/B | 18.628 | 2.147 | 0.000 | 0.019 | 0.000 | 0.000 | 96.3 | 105 | 1376 | 16416 | 35 | 0/0 | yes |
| calls | CS/F | 19.143 | 2.168 | 0.000 | 0.019 | 0.000 | 0.000 | 96.3 | 105 | 1376 | 16416 | 35 | 0/0 | yes |
| calls | CM/B | 19.120 | 2.120 | 0.000 | 0.019 | 0.000 | 0.000 | 96.4 | 105 | 1376 | 16416 | 35 | 0/0 | yes |
| calls | CM/F | 18.890 | 2.170 | 0.000 | 0.018 | 0.000 | 0.000 | 96.3 | 105 | 1376 | 16416 | 35 | 0/0 | yes |
| call_live_8 | G | 14.808 | 0.145 | 0.000 | 0.000 | 0.000 | 0.000 | 99.4 | 228 | 1520 | 16424 | 65 | 2/2 | yes |
| call_live_8 | AS/B | 20.753 | 4.610 | 0.384 | 0.987 | 0.028 | 0.034 | 96.0 | 228 | 1520 | 16424 | 65 | 2/2 | no |
| call_live_8 | AS/F | 49.495 | 32.894 | 27.312 | 2.054 | 0.041 | 0.038 | 95.2 | 235 | 1528 | 16424 | 66 | 2/2 | no |
| call_live_8 | AM/B | 21.829 | 4.630 | 0.374 | 0.994 | 0.025 | 0.035 | 95.5 | 228 | 1520 | 16424 | 65 | 2/2 | no |
| call_live_8 | AM/F | 47.396 | 31.123 | 25.817 | 1.773 | 0.034 | 0.040 | 95.5 | 228 | 1520 | 16424 | 65 | 2/2 | no |
| call_live_8 | CS/B | 20.009 | 3.091 | 0.334 | 0.325 | 0.031 | 0.037 | 95.9 | 228 | 1520 | 16424 | 65 | 2/2 | no |
| call_live_8 | CS/F | 24.021 | 7.600 | 3.888 | 0.401 | 0.030 | 0.033 | 95.1 | 228 | 1520 | 16424 | 65 | 2/2 | no |
| call_live_8 | CM/B | 19.879 | 3.758 | 0.334 | 0.320 | 0.030 | 0.034 | 95.7 | 228 | 1520 | 16424 | 65 | 2/2 | no |
| call_live_8 | CM/F | 24.098 | 7.520 | 3.868 | 0.396 | 0.025 | 0.036 | 95.1 | 228 | 1520 | 16424 | 65 | 2/2 | no |
| call_live_12 | G | 15.527 | 0.205 | 0.000 | 0.000 | 0.000 | 0.000 | 98.9 | 360 | 1656 | 16424 | 97 | 6/6 | yes |
| call_live_12 | AS/B | 23.205 | 6.540 | 0.416 | 2.751 | 0.054 | 0.048 | 96.0 | 360 | 1656 | 16424 | 97 | 6/6 | no |
| call_live_12 | AS/F | 119.449 | 102.257 | 93.569 | 4.875 | 0.075 | 0.073 | 94.9 | 353 | 1648 | 16424 | 96 | 6/6 | no |
| call_live_12 | AM/B | 23.432 | 6.496 | 0.414 | 2.694 | 0.051 | 0.047 | 96.2 | 360 | 1656 | 16424 | 97 | 6/6 | no |
| call_live_12 | AM/F | 105.692 | 88.760 | 80.051 | 4.848 | 0.073 | 0.067 | 95.4 | 362 | 1664 | 16424 | 99 | 6/6 | no |
| call_live_12 | CS/B | 21.982 | 4.806 | 0.375 | 1.119 | 0.054 | 0.048 | 95.8 | 360 | 1656 | 16424 | 97 | 6/6 | no |
| call_live_12 | CS/F | 41.646 | 24.463 | 19.461 | 1.519 | 0.059 | 0.053 | 95.4 | 367 | 1664 | 16424 | 98 | 6/6 | no |
| call_live_12 | CM/B | 22.279 | 4.792 | 0.372 | 1.094 | 0.054 | 0.050 | 95.6 | 360 | 1656 | 16424 | 97 | 6/6 | no |
| call_live_12 | CM/F | 42.442 | 25.265 | 20.427 | 1.505 | 0.059 | 0.053 | 95.0 | 367 | 1664 | 16424 | 98 | 6/6 | no |

Compiler variability and percentage differences (ms; percentages use median phase time against current Greedy):

| Workload | Policy | Compile mean ms | Compile SD ms | Compile IQR ms | Compile Δ % | RA mean ms | RA SD ms | RA IQR ms | RA Δ % |
|---|---|---|---|---|---|---|---|---|---|
| linear | G | 12.685 | 0.427 | 0.651 | 0.00 | 0.032 | 0.001 | 0.001 | 0.00 |
| linear | AS/B | 17.121 | 0.593 | 1.008 | 32.88 | 2.760 | 0.053 | 0.058 | 8521.88 |
| linear | AS/F | 17.402 | 0.542 | 0.450 | 35.77 | 2.755 | 0.079 | 0.011 | 8428.12 |
| linear | AM/B | 17.860 | 1.181 | 0.639 | 39.48 | 2.936 | 0.417 | 0.135 | 8478.12 |
| linear | AM/F | 18.663 | 3.664 | 1.095 | 39.15 | 3.017 | 0.613 | 0.091 | 8631.25 |
| linear | CS/B | 16.371 | 0.709 | 1.324 | 31.37 | 2.141 | 0.035 | 0.035 | 6603.12 |
| linear | CS/F | 16.850 | 0.471 | 0.406 | 31.75 | 2.150 | 0.068 | 0.085 | 6575.00 |
| linear | CM/B | 17.560 | 2.859 | 1.712 | 29.04 | 2.231 | 0.207 | 0.058 | 6662.50 |
| linear | CM/F | 16.114 | 0.816 | 1.026 | 26.58 | 1.885 | 0.646 | 0.117 | 6609.38 |
| chain | G | 12.957 | 0.431 | 0.406 | 0.00 | 0.033 | 0.002 | 0.002 | 0.00 |
| chain | AS/B | 17.462 | 0.464 | 0.605 | 32.48 | 3.090 | 0.038 | 0.036 | 8932.35 |
| chain | AS/F | 18.869 | 1.906 | 0.821 | 38.85 | 3.053 | 0.161 | 0.028 | 8711.76 |
| chain | AM/B | 17.815 | 2.775 | 0.617 | 32.13 | 2.699 | 0.888 | 0.086 | 8791.18 |
| chain | AM/F | 17.564 | 0.587 | 0.778 | 34.81 | 2.871 | 0.275 | 0.112 | 8758.82 |
| chain | CS/B | 16.880 | 0.219 | 0.231 | 29.19 | 1.819 | 0.796 | 0.079 | 6164.71 |
| chain | CS/F | 16.192 | 0.782 | 0.467 | 26.41 | 1.619 | 0.727 | 1.304 | 6123.53 |
| chain | CM/B | 20.397 | 4.576 | 4.470 | 34.31 | 2.455 | 1.027 | 0.123 | 6408.82 |
| chain | CM/F | 16.564 | 0.609 | 0.871 | 25.66 | 2.143 | 0.078 | 0.145 | 6214.71 |
| repeated | G | 12.779 | 0.197 | 0.259 | 0.00 | 0.030 | 0.002 | 0.002 | 0.00 |
| repeated | AS/B | 16.364 | 1.033 | 0.461 | 29.86 | 2.324 | 0.901 | 0.035 | 8632.26 |
| repeated | AS/F | 17.250 | 0.461 | 0.690 | 33.78 | 2.781 | 0.144 | 0.109 | 8741.94 |
| repeated | AM/B | 16.521 | 0.676 | 1.229 | 32.90 | 2.493 | 0.561 | 0.088 | 8661.29 |
| repeated | AM/F | 16.801 | 0.552 | 0.310 | 32.91 | 2.727 | 0.060 | 0.103 | 8583.87 |
| repeated | CS/B | 16.408 | 1.089 | 0.610 | 24.17 | 2.127 | 0.038 | 0.007 | 6725.81 |
| repeated | CS/F | 16.151 | 0.479 | 0.554 | 27.80 | 1.866 | 0.642 | 0.056 | 6735.48 |
| repeated | CM/B | 16.379 | 1.310 | 0.568 | 28.32 | 1.788 | 0.821 | 0.055 | 6738.71 |
| repeated | CM/F | 16.484 | 0.619 | 0.711 | 29.34 | 2.144 | 0.066 | 0.077 | 6693.55 |
| memory | G | 12.836 | 0.575 | 0.449 | 0.00 | 0.032 | 0.001 | 0.002 | 0.00 |
| memory | AS/B | 17.428 | 0.558 | 0.270 | 37.60 | 2.920 | 0.379 | 0.054 | 9459.38 |
| memory | AS/F | 19.109 | 3.456 | 0.646 | 38.62 | 3.176 | 0.580 | 0.090 | 9140.62 |
| memory | AM/B | 19.512 | 3.511 | 0.812 | 42.02 | 3.709 | 1.084 | 0.285 | 9946.88 |
| memory | AM/F | 17.676 | 0.721 | 0.695 | 37.08 | 3.057 | 0.029 | 0.027 | 9465.62 |
| memory | CS/B | 17.040 | 0.627 | 0.742 | 34.51 | 2.147 | 0.054 | 0.044 | 6537.50 |
| memory | CS/F | 16.742 | 0.466 | 0.852 | 31.60 | 2.150 | 0.029 | 0.033 | 6603.12 |
| memory | CM/B | 16.667 | 0.502 | 0.312 | 29.69 | 2.165 | 0.065 | 0.074 | 6696.88 |
| memory | CM/F | 16.457 | 0.425 | 0.466 | 28.55 | 2.155 | 0.038 | 0.037 | 6650.00 |
| pressure_6 | G | 17.874 | 0.656 | 0.203 | 0.00 | 0.173 | 0.014 | 0.006 | 0.00 |
| pressure_6 | AS/B | 25.674 | 0.604 | 0.310 | 44.30 | 6.056 | 0.104 | 0.114 | 3429.82 |
| pressure_6 | AS/F | 190.234 | 2.146 | 2.848 | 971.70 | 169.977 | 2.173 | 3.233 | 98650.29 |
| pressure_6 | AM/B | 25.782 | 0.596 | 1.006 | 46.03 | 6.039 | 0.029 | 0.014 | 3426.32 |
| pressure_6 | AM/F | 182.142 | 1.684 | 2.763 | 932.70 | 162.512 | 1.436 | 2.506 | 95123.39 |
| pressure_6 | CS/B | 24.648 | 0.784 | 0.775 | 38.94 | 4.593 | 0.147 | 0.030 | 2550.88 |
| pressure_6 | CS/F | 33.496 | 0.988 | 1.324 | 87.69 | 13.549 | 0.152 | 0.292 | 7783.04 |
| pressure_6 | CM/B | 23.937 | 0.584 | 0.448 | 34.10 | 4.469 | 0.076 | 0.090 | 2530.99 |
| pressure_6 | CM/F | 30.767 | 1.170 | 0.528 | 75.01 | 11.136 | 0.906 | 0.719 | 6499.42 |
| pressure_14 | G | 22.456 | 1.200 | 0.384 | 0.00 | 0.871 | 0.029 | 0.053 | 0.00 |
| pressure_14 | AS/B | 50.532 | 0.843 | 0.318 | 131.94 | 27.310 | 0.734 | 0.452 | 3105.15 |
| pressure_14 | AS/F | 1752.959 | 4.932 | 2.310 | 7882.37 | 1728.880 | 5.088 | 7.228 | 202390.63 |
| pressure_14 | AM/B | 50.583 | 0.687 | 0.738 | 130.39 | 27.533 | 0.129 | 0.073 | 3117.92 |
| pressure_14 | AM/F | 1378.018 | 40.897 | 58.113 | 6066.02 | 1354.785 | 40.729 | 57.615 | 155795.90 |
| pressure_14 | CS/B | 38.131 | 0.856 | 0.621 | 73.45 | 14.921 | 0.273 | 0.116 | 1649.53 |
| pressure_14 | CS/F | 641.666 | 4.407 | 5.075 | 2810.04 | 618.252 | 4.257 | 5.647 | 72048.95 |
| pressure_14 | CM/B | 41.596 | 7.979 | 5.330 | 72.29 | 16.438 | 5.902 | 1.145 | 1610.89 |
| pressure_14 | CM/F | 507.181 | 24.380 | 39.644 | 2136.03 | 480.817 | 19.895 | 26.860 | 54749.77 |
| pressure_28 | G | 29.803 | 0.246 | 0.054 | 0.00 | 2.411 | 0.066 | 0.064 | 0.00 |
| pressure_28 | AS/B | 354.967 | 1.414 | 1.135 | 1091.69 | 325.634 | 1.504 | 0.854 | 13455.07 |
| pressure_28 | AS/F | 13701.571 | 68.776 | 132.855 | 45777.40 | 13670.868 | 69.556 | 131.329 | 567759.23 |
| pressure_28 | AM/B | 359.324 | 3.315 | 4.962 | 1103.36 | 330.208 | 3.068 | 5.574 | 13613.64 |
| pressure_28 | AM/F | 15030.799 | 202.812 | 107.621 | 50141.33 | 14999.430 | 203.324 | 108.248 | 621507.03 |
| pressure_28 | CS/B | 236.894 | 4.076 | 2.906 | 689.96 | 207.073 | 3.098 | 2.309 | 8462.40 |
| pressure_28 | CS/F | 10626.836 | 106.488 | 92.157 | 35364.52 | 10596.968 | 106.401 | 92.725 | 438613.44 |
| pressure_28 | CM/B | 236.027 | 1.801 | 1.721 | 690.06 | 206.777 | 1.527 | 2.100 | 8493.22 |
| pressure_28 | CM/F | 6646.922 | 33.344 | 57.188 | 22236.79 | 6616.607 | 32.293 | 57.564 | 275708.28 |
| staggered | G | 16.235 | 0.682 | 1.013 | 0.00 | 0.055 | 0.002 | 0.003 | 0.00 |
| staggered | AS/B | 21.893 | 0.392 | 0.371 | 36.27 | 3.728 | 0.024 | 0.039 | 6701.82 |
| staggered | AS/F | 42.389 | 0.440 | 0.610 | 166.54 | 23.758 | 0.264 | 0.231 | 43092.73 |
| staggered | AM/B | 21.855 | 0.898 | 0.707 | 37.81 | 3.237 | 1.035 | 0.049 | 6601.82 |
| staggered | AM/F | 43.453 | 2.248 | 1.075 | 165.66 | 24.218 | 0.573 | 0.203 | 43527.27 |
| staggered | CS/B | 20.875 | 0.393 | 0.625 | 31.59 | 2.218 | 0.052 | 0.030 | 3940.00 |
| staggered | CS/F | 20.078 | 0.645 | 0.653 | 26.79 | 2.215 | 0.060 | 0.046 | 3941.82 |
| staggered | CM/B | 20.251 | 0.159 | 0.078 | 27.10 | 2.208 | 0.027 | 0.025 | 3916.36 |
| staggered | CM/F | 20.854 | 0.790 | 1.346 | 30.11 | 2.253 | 0.071 | 0.092 | 3952.73 |
| nested | G | 16.648 | 0.504 | 0.453 | 0.00 | 0.057 | 0.005 | 0.005 | 0.00 |
| nested | AS/B | 22.230 | 0.734 | 0.706 | 34.46 | 3.682 | 0.079 | 0.106 | 6616.36 |
| nested | AS/F | 99.038 | 0.815 | 0.384 | 502.95 | 79.983 | 0.640 | 0.510 | 144756.36 |
| nested | AM/B | 24.108 | 4.031 | 1.182 | 36.97 | 4.243 | 1.157 | 0.111 | 6638.18 |
| nested | AM/F | 102.451 | 1.932 | 3.504 | 516.57 | 83.096 | 1.257 | 2.165 | 150069.09 |
| nested | CS/B | 21.035 | 0.587 | 0.208 | 27.34 | 2.243 | 0.067 | 0.097 | 4032.73 |
| nested | CS/F | 21.213 | 0.770 | 1.162 | 26.09 | 2.219 | 0.082 | 0.044 | 3929.09 |
| nested | CM/B | 20.039 | 0.886 | 0.270 | 24.41 | 1.813 | 0.881 | 0.034 | 3890.91 |
| nested | CM/F | 20.931 | 0.571 | 0.612 | 27.00 | 2.259 | 0.057 | 0.088 | 4010.91 |
| branches | G | 17.079 | 0.384 | 0.222 | 0.00 | 0.056 | 0.003 | 0.004 | 0.00 |
| branches | AS/B | 22.023 | 0.793 | 0.586 | 28.54 | 3.166 | 0.979 | 0.056 | 6557.41 |
| branches | AS/F | 39.660 | 2.293 | 0.177 | 125.40 | 19.353 | 0.836 | 0.295 | 36088.89 |
| branches | AM/B | 22.533 | 0.403 | 0.053 | 32.30 | 3.666 | 0.047 | 0.047 | 6664.81 |
| branches | AM/F | 41.506 | 2.130 | 0.703 | 140.21 | 21.989 | 1.188 | 0.479 | 41188.89 |
| branches | CS/B | 21.305 | 0.740 | 1.258 | 22.28 | 2.268 | 0.102 | 0.096 | 4151.85 |
| branches | CS/F | 21.169 | 0.371 | 0.337 | 22.81 | 2.216 | 0.040 | 0.006 | 4033.33 |
| branches | CM/B | 21.423 | 1.497 | 1.183 | 24.74 | 1.944 | 0.860 | 0.211 | 4077.78 |
| branches | CM/F | 21.197 | 0.476 | 0.765 | 21.80 | 2.234 | 0.082 | 0.086 | 4007.41 |
| mixed_classes | G | 16.729 | 0.550 | 0.559 | 0.00 | 0.061 | 0.001 | 0.000 | 0.00 |
| mixed_classes | AS/B | 23.430 | 0.878 | 1.138 | 38.52 | 4.758 | 0.203 | 0.322 | 7624.59 |
| mixed_classes | AS/F | 63.064 | 1.205 | 1.005 | 274.35 | 44.257 | 0.659 | 0.237 | 71914.75 |
| mixed_classes | AM/B | 22.438 | 1.303 | 0.394 | 37.08 | 4.169 | 1.111 | 0.044 | 7454.10 |
| mixed_classes | AM/F | 72.644 | 22.003 | 0.937 | 277.44 | 52.565 | 18.823 | 0.233 | 72491.80 |
| mixed_classes | CS/B | 21.097 | 0.459 | 0.786 | 26.40 | 2.271 | 0.094 | 0.113 | 3540.98 |
| mixed_classes | CS/F | 22.675 | 5.520 | 0.493 | 21.16 | 2.282 | 0.105 | 0.096 | 3567.21 |
| mixed_classes | CM/B | 22.897 | 5.724 | 0.645 | 21.64 | 2.545 | 0.713 | 0.065 | 3555.74 |
| mixed_classes | CM/F | 20.765 | 0.872 | 0.945 | 24.13 | 2.283 | 0.107 | 0.179 | 3529.51 |
| calls | G | 14.649 | 0.337 | 0.350 | 0.00 | 0.051 | 0.004 | 0.002 | 0.00 |
| calls | AS/B | 19.638 | 1.008 | 0.537 | 35.20 | 2.856 | 1.092 | 0.116 | 6626.53 |
| calls | AS/F | 22.130 | 5.123 | 0.424 | 35.91 | 3.744 | 0.913 | 0.047 | 6763.27 |
| calls | AM/B | 20.781 | 0.836 | 0.337 | 40.93 | 3.519 | 0.126 | 0.147 | 6940.82 |
| calls | AM/F | 21.286 | 3.075 | 0.664 | 38.81 | 3.039 | 0.792 | 0.178 | 6614.29 |
| calls | CS/B | 18.675 | 0.334 | 0.351 | 27.34 | 2.137 | 0.111 | 0.054 | 4281.63 |
| calls | CS/F | 18.991 | 0.557 | 0.544 | 30.86 | 2.217 | 0.124 | 0.043 | 4324.49 |
| calls | CM/B | 19.980 | 2.175 | 0.182 | 30.70 | 2.056 | 0.295 | 0.015 | 4226.53 |
| calls | CM/F | 20.352 | 3.438 | 0.173 | 29.13 | 2.468 | 0.710 | 0.037 | 4328.57 |
| call_live_8 | G | 14.929 | 0.598 | 0.619 | 0.00 | 0.144 | 0.004 | 0.003 | 0.00 |
| call_live_8 | AS/B | 20.886 | 0.275 | 0.436 | 40.15 | 4.643 | 0.110 | 0.077 | 3079.31 |
| call_live_8 | AS/F | 49.721 | 0.472 | 0.429 | 234.25 | 33.067 | 0.303 | 0.292 | 22585.52 |
| call_live_8 | AM/B | 22.395 | 2.005 | 0.485 | 47.42 | 4.677 | 0.142 | 0.014 | 3093.10 |
| call_live_8 | AM/F | 47.717 | 1.158 | 0.580 | 220.08 | 31.262 | 0.393 | 0.437 | 21364.14 |
| call_live_8 | CS/B | 19.623 | 1.418 | 0.449 | 35.13 | 2.984 | 1.189 | 0.865 | 2031.72 |
| call_live_8 | CS/F | 25.960 | 4.852 | 0.494 | 62.22 | 8.551 | 2.152 | 0.085 | 5141.38 |
| call_live_8 | CM/B | 19.667 | 1.119 | 0.205 | 34.25 | 3.427 | 0.930 | 0.140 | 2491.72 |
| call_live_8 | CM/F | 26.751 | 6.203 | 0.456 | 62.74 | 7.610 | 0.856 | 0.514 | 5086.21 |
| call_live_12 | G | 15.442 | 0.250 | 0.464 | 0.00 | 0.204 | 0.008 | 0.011 | 0.00 |
| call_live_12 | AS/B | 23.485 | 0.749 | 0.823 | 49.44 | 6.524 | 0.056 | 0.041 | 3090.24 |
| call_live_12 | AS/F | 120.849 | 2.983 | 2.251 | 669.28 | 103.057 | 1.309 | 2.091 | 49781.46 |
| call_live_12 | AM/B | 23.659 | 0.984 | 1.192 | 50.91 | 6.547 | 0.145 | 0.125 | 3068.78 |
| call_live_12 | AM/F | 105.877 | 0.626 | 0.634 | 580.68 | 88.795 | 0.496 | 0.178 | 43197.56 |
| call_live_12 | CS/B | 23.513 | 3.159 | 0.800 | 41.57 | 4.814 | 0.080 | 0.049 | 2244.39 |
| call_live_12 | CS/F | 41.586 | 0.469 | 0.502 | 168.21 | 24.481 | 0.099 | 0.158 | 11833.17 |
| call_live_12 | CM/B | 22.093 | 0.737 | 1.192 | 43.48 | 4.772 | 0.071 | 0.093 | 2237.56 |
| call_live_12 | CM/F | 43.729 | 3.098 | 2.148 | 173.34 | 25.467 | 0.760 | 1.003 | 12224.39 |

Runtime (nanoseconds per amortized kernel call). Δ = median row minus median current Greedy; speedup = Greedy/row. SD uses the sample standard deviation; IQR uses inclusive quartiles. Small/unfavorable signs are retained.

| Workload | Policy | Median ns | Mean ns | Min ns | Max ns | SD ns | IQR ns | Δ ns | Δ % | Speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| linear | G | 0.571 | 0.571 | 0.565 | 0.584 | 0.006 | 0.006 | 0.000 | 0.00 | 1.0000 |
| linear | AS/B | 0.575 | 0.577 | 0.569 | 0.598 | 0.009 | 0.008 | 0.004 | 0.76 | 0.9925 |
| linear | AS/F | 0.577 | 0.582 | 0.563 | 0.644 | 0.021 | 0.007 | 0.006 | 1.04 | 0.9897 |
| linear | AM/B | 0.576 | 0.582 | 0.568 | 0.643 | 0.021 | 0.013 | 0.005 | 0.92 | 0.9908 |
| linear | AM/F | 0.575 | 0.577 | 0.570 | 0.591 | 0.006 | 0.007 | 0.004 | 0.71 | 0.9929 |
| linear | CS/B | 0.576 | 0.578 | 0.562 | 0.602 | 0.012 | 0.013 | 0.005 | 0.88 | 0.9913 |
| linear | CS/F | 0.574 | 0.579 | 0.569 | 0.611 | 0.013 | 0.008 | 0.003 | 0.48 | 0.9952 |
| linear | CM/B | 0.583 | 0.598 | 0.567 | 0.657 | 0.034 | 0.041 | 0.012 | 2.16 | 0.9788 |
| linear | CM/F | 0.570 | 0.570 | 0.563 | 0.576 | 0.004 | 0.006 | -0.001 | -0.18 | 1.0019 |
| chain | G | 0.656 | 0.657 | 0.648 | 0.679 | 0.010 | 0.014 | 0.000 | 0.00 | 1.0000 |
| chain | AS/B | 0.654 | 0.665 | 0.644 | 0.734 | 0.028 | 0.015 | -0.002 | -0.26 | 1.0026 |
| chain | AS/F | 0.652 | 0.652 | 0.647 | 0.660 | 0.004 | 0.008 | -0.004 | -0.56 | 1.0056 |
| chain | AM/B | 0.652 | 0.655 | 0.645 | 0.676 | 0.010 | 0.009 | -0.004 | -0.64 | 1.0065 |
| chain | AM/F | 0.651 | 0.656 | 0.645 | 0.727 | 0.022 | 0.004 | -0.005 | -0.82 | 1.0083 |
| chain | CS/B | 0.653 | 0.659 | 0.648 | 0.718 | 0.020 | 0.004 | -0.003 | -0.50 | 1.0051 |
| chain | CS/F | 0.654 | 0.661 | 0.649 | 0.714 | 0.017 | 0.009 | -0.002 | -0.28 | 1.0028 |
| chain | CM/B | 0.651 | 0.656 | 0.644 | 0.720 | 0.021 | 0.010 | -0.005 | -0.82 | 1.0083 |
| chain | CM/F | 0.652 | 0.654 | 0.645 | 0.667 | 0.006 | 0.009 | -0.004 | -0.64 | 1.0064 |
| repeated | G | 0.572 | 0.574 | 0.563 | 0.601 | 0.010 | 0.009 | 0.000 | 0.00 | 1.0000 |
| repeated | AS/B | 0.572 | 0.580 | 0.564 | 0.647 | 0.022 | 0.012 | -0.000 | -0.01 | 1.0001 |
| repeated | AS/F | 0.572 | 0.574 | 0.565 | 0.597 | 0.009 | 0.008 | 0.000 | 0.01 | 0.9999 |
| repeated | AM/B | 0.573 | 0.576 | 0.569 | 0.612 | 0.012 | 0.007 | 0.001 | 0.21 | 0.9979 |
| repeated | AM/F | 0.576 | 0.596 | 0.571 | 0.822 | 0.071 | 0.004 | 0.004 | 0.78 | 0.9923 |
| repeated | CS/B | 0.577 | 0.581 | 0.563 | 0.635 | 0.018 | 0.010 | 0.005 | 0.90 | 0.9911 |
| repeated | CS/F | 0.574 | 0.576 | 0.567 | 0.599 | 0.009 | 0.007 | 0.002 | 0.42 | 0.9958 |
| repeated | CM/B | 0.572 | 0.578 | 0.566 | 0.637 | 0.019 | 0.004 | 0.001 | 0.09 | 0.9991 |
| repeated | CM/F | 0.581 | 0.584 | 0.565 | 0.632 | 0.017 | 0.011 | 0.009 | 1.52 | 0.9851 |
| memory | G | 0.730 | 0.735 | 0.719 | 0.791 | 0.020 | 0.018 | 0.000 | 0.00 | 1.0000 |
| memory | AS/B | 0.729 | 0.743 | 0.717 | 0.895 | 0.048 | 0.011 | -0.000 | -0.06 | 1.0006 |
| memory | AS/F | 0.733 | 0.733 | 0.719 | 0.755 | 0.010 | 0.011 | 0.004 | 0.50 | 0.9950 |
| memory | AM/B | 0.727 | 0.740 | 0.718 | 0.854 | 0.037 | 0.012 | -0.003 | -0.41 | 1.0041 |
| memory | AM/F | 0.727 | 0.733 | 0.717 | 0.805 | 0.024 | 0.008 | -0.002 | -0.33 | 1.0033 |
| memory | CS/B | 0.726 | 0.732 | 0.719 | 0.798 | 0.021 | 0.006 | -0.003 | -0.43 | 1.0043 |
| memory | CS/F | 0.725 | 0.730 | 0.721 | 0.760 | 0.011 | 0.008 | -0.005 | -0.68 | 1.0069 |
| memory | CM/B | 0.722 | 0.724 | 0.717 | 0.747 | 0.009 | 0.005 | -0.008 | -1.08 | 1.0109 |
| memory | CM/F | 0.724 | 0.731 | 0.718 | 0.787 | 0.019 | 0.009 | -0.005 | -0.72 | 1.0072 |
| pressure_6 | G | 82.293 | 82.549 | 80.644 | 87.148 | 1.977 | 1.335 | 0.000 | 0.00 | 1.0000 |
| pressure_6 | AS/B | 87.030 | 88.082 | 85.405 | 99.900 | 3.896 | 1.645 | 4.738 | 5.76 | 0.9456 |
| pressure_6 | AS/F | 80.078 | 80.307 | 79.484 | 81.712 | 0.766 | 1.124 | -2.214 | -2.69 | 1.0277 |
| pressure_6 | AM/B | 87.281 | 87.533 | 85.350 | 89.091 | 1.096 | 1.198 | 4.988 | 6.06 | 0.9429 |
| pressure_6 | AM/F | 80.276 | 80.440 | 79.117 | 81.740 | 0.763 | 1.091 | -2.016 | -2.45 | 1.0251 |
| pressure_6 | CS/B | 87.257 | 90.837 | 85.419 | 129.865 | 12.396 | 3.010 | 4.965 | 6.03 | 0.9431 |
| pressure_6 | CS/F | 80.156 | 80.497 | 79.604 | 82.307 | 0.790 | 0.683 | -2.137 | -2.60 | 1.0267 |
| pressure_6 | CM/B | 87.092 | 88.129 | 85.903 | 97.168 | 3.071 | 1.598 | 4.799 | 5.83 | 0.9449 |
| pressure_6 | CM/F | 80.472 | 81.107 | 79.218 | 88.382 | 2.450 | 1.172 | -1.820 | -2.21 | 1.0226 |
| pressure_14 | G | 143.188 | 145.631 | 142.504 | 159.450 | 5.594 | 2.064 | 0.000 | 0.00 | 1.0000 |
| pressure_14 | AS/B | 138.953 | 139.681 | 136.244 | 152.085 | 4.182 | 2.009 | -4.235 | -2.96 | 1.0305 |
| pressure_14 | AS/F | 132.267 | 141.196 | 130.446 | 238.711 | 30.738 | 2.145 | -10.920 | -7.63 | 1.0826 |
| pressure_14 | AM/B | 137.642 | 137.795 | 135.380 | 140.339 | 1.449 | 1.545 | -5.546 | -3.87 | 1.0403 |
| pressure_14 | AM/F | 142.271 | 147.598 | 140.643 | 201.553 | 17.091 | 3.589 | -0.916 | -0.64 | 1.0064 |
| pressure_14 | CS/B | 137.391 | 139.015 | 136.495 | 153.266 | 4.604 | 1.377 | -5.797 | -4.05 | 1.0422 |
| pressure_14 | CS/F | 135.224 | 135.764 | 133.100 | 142.701 | 2.612 | 2.184 | -7.964 | -5.56 | 1.0589 |
| pressure_14 | CM/B | 138.611 | 139.273 | 136.248 | 144.773 | 2.727 | 2.028 | -4.576 | -3.20 | 1.0330 |
| pressure_14 | CM/F | 133.689 | 134.932 | 132.931 | 146.769 | 3.875 | 1.383 | -9.499 | -6.63 | 1.0711 |
| pressure_28 | G | 304.948 | 304.909 | 301.397 | 309.225 | 2.718 | 4.011 | 0.000 | 0.00 | 1.0000 |
| pressure_28 | AS/B | 299.787 | 300.402 | 296.158 | 308.273 | 3.298 | 2.725 | -5.161 | -1.69 | 1.0172 |
| pressure_28 | AS/F | 289.831 | 291.702 | 286.589 | 303.411 | 4.909 | 5.310 | -15.117 | -4.96 | 1.0522 |
| pressure_28 | AM/B | 301.011 | 302.599 | 297.156 | 318.354 | 5.451 | 1.738 | -3.937 | -1.29 | 1.0131 |
| pressure_28 | AM/F | 307.847 | 311.251 | 306.534 | 336.300 | 8.304 | 4.641 | 2.900 | 0.95 | 0.9906 |
| pressure_28 | CS/B | 299.632 | 306.677 | 296.948 | 343.134 | 13.697 | 11.983 | -5.316 | -1.74 | 1.0177 |
| pressure_28 | CS/F | 298.997 | 301.532 | 294.441 | 329.477 | 9.357 | 5.022 | -5.951 | -1.95 | 1.0199 |
| pressure_28 | CM/B | 299.459 | 301.695 | 297.202 | 328.415 | 8.520 | 1.481 | -5.489 | -1.80 | 1.0183 |
| pressure_28 | CM/F | 300.022 | 301.702 | 295.667 | 314.739 | 6.061 | 5.819 | -4.926 | -1.62 | 1.0164 |
| staggered | G | 319.133 | 319.796 | 316.335 | 324.686 | 2.667 | 4.697 | 0.000 | 0.00 | 1.0000 |
| staggered | AS/B | 317.274 | 317.617 | 314.606 | 322.985 | 2.500 | 2.789 | -1.858 | -0.58 | 1.0059 |
| staggered | AS/F | 320.391 | 322.094 | 315.099 | 348.715 | 9.200 | 6.731 | 1.259 | 0.39 | 0.9961 |
| staggered | AM/B | 318.766 | 324.255 | 314.368 | 366.765 | 15.543 | 4.290 | -0.367 | -0.11 | 1.0012 |
| staggered | AM/F | 316.454 | 317.529 | 314.583 | 323.719 | 3.062 | 2.651 | -2.679 | -0.84 | 1.0085 |
| staggered | CS/B | 318.170 | 319.680 | 314.701 | 332.402 | 5.170 | 5.057 | -0.963 | -0.30 | 1.0030 |
| staggered | CS/F | 318.409 | 318.554 | 314.789 | 324.910 | 2.886 | 3.109 | -0.724 | -0.23 | 1.0023 |
| staggered | CM/B | 318.612 | 319.744 | 314.740 | 331.229 | 5.073 | 4.594 | -0.521 | -0.16 | 1.0016 |
| staggered | CM/F | 318.699 | 323.341 | 316.120 | 354.495 | 10.665 | 7.065 | -0.434 | -0.14 | 1.0014 |
| nested | G | 262.675 | 262.991 | 260.543 | 267.322 | 1.935 | 1.691 | 0.000 | 0.00 | 1.0000 |
| nested | AS/B | 263.975 | 265.200 | 261.002 | 273.540 | 3.824 | 5.031 | 1.300 | 0.49 | 0.9951 |
| nested | AS/F | 264.361 | 267.788 | 261.841 | 296.550 | 9.576 | 4.538 | 1.686 | 0.64 | 0.9936 |
| nested | AM/B | 263.860 | 264.092 | 261.084 | 270.032 | 2.388 | 2.703 | 1.185 | 0.45 | 0.9955 |
| nested | AM/F | 260.841 | 261.620 | 259.257 | 269.588 | 2.761 | 2.171 | -1.834 | -0.70 | 1.0070 |
| nested | CS/B | 263.014 | 263.463 | 260.909 | 267.734 | 2.085 | 0.804 | 0.339 | 0.13 | 0.9987 |
| nested | CS/F | 265.509 | 266.412 | 260.858 | 285.280 | 6.539 | 4.088 | 2.834 | 1.08 | 0.9893 |
| nested | CM/B | 263.083 | 264.697 | 261.133 | 277.179 | 4.300 | 2.395 | 0.408 | 0.16 | 0.9984 |
| nested | CM/F | 265.437 | 266.708 | 261.265 | 280.255 | 5.350 | 5.108 | 2.762 | 1.05 | 0.9896 |
| branches | G | 258.784 | 262.450 | 253.655 | 292.763 | 11.044 | 9.248 | 0.000 | 0.00 | 1.0000 |
| branches | AS/B | 256.692 | 257.281 | 255.149 | 261.408 | 1.929 | 1.511 | -2.092 | -0.81 | 1.0081 |
| branches | AS/F | 257.838 | 261.274 | 255.035 | 292.459 | 10.319 | 1.835 | -0.946 | -0.37 | 1.0037 |
| branches | AM/B | 256.070 | 256.899 | 254.442 | 262.553 | 2.387 | 2.258 | -2.714 | -1.05 | 1.0106 |
| branches | AM/F | 257.759 | 258.538 | 255.555 | 269.531 | 3.835 | 3.190 | -1.025 | -0.40 | 1.0040 |
| branches | CS/B | 256.386 | 257.733 | 254.026 | 264.652 | 3.668 | 3.991 | -2.398 | -0.93 | 1.0094 |
| branches | CS/F | 257.760 | 257.730 | 254.821 | 261.368 | 1.919 | 2.815 | -1.024 | -0.40 | 1.0040 |
| branches | CM/B | 258.138 | 259.116 | 255.165 | 270.237 | 4.310 | 4.649 | -0.646 | -0.25 | 1.0025 |
| branches | CM/F | 256.423 | 257.350 | 254.303 | 263.681 | 2.776 | 2.949 | -2.361 | -0.91 | 1.0092 |
| mixed_classes | G | 169.917 | 171.837 | 167.834 | 188.194 | 5.628 | 2.287 | 0.000 | 0.00 | 1.0000 |
| mixed_classes | AS/B | 170.133 | 174.851 | 167.883 | 197.444 | 9.445 | 10.043 | 0.216 | 0.13 | 0.9987 |
| mixed_classes | AS/F | 169.794 | 170.365 | 167.917 | 180.193 | 3.210 | 1.097 | -0.124 | -0.07 | 1.0007 |
| mixed_classes | AM/B | 169.407 | 169.807 | 168.059 | 173.801 | 1.588 | 1.429 | -0.510 | -0.30 | 1.0030 |
| mixed_classes | AM/F | 169.209 | 170.610 | 168.077 | 176.668 | 2.742 | 2.367 | -0.709 | -0.42 | 1.0042 |
| mixed_classes | CS/B | 169.590 | 176.804 | 167.888 | 208.011 | 14.302 | 7.796 | -0.327 | -0.19 | 1.0019 |
| mixed_classes | CS/F | 169.576 | 171.381 | 167.962 | 185.405 | 5.258 | 1.852 | -0.341 | -0.20 | 1.0020 |
| mixed_classes | CM/B | 170.473 | 170.311 | 168.002 | 173.175 | 1.494 | 1.877 | 0.556 | 0.33 | 0.9967 |
| mixed_classes | CM/F | 170.060 | 170.315 | 167.904 | 172.771 | 1.465 | 2.360 | 0.143 | 0.08 | 0.9992 |
| calls | G | 109.418 | 111.208 | 108.492 | 120.560 | 3.845 | 2.101 | 0.000 | 0.00 | 1.0000 |
| calls | AS/B | 109.530 | 109.554 | 108.573 | 110.640 | 0.709 | 1.259 | 0.112 | 0.10 | 0.9990 |
| calls | AS/F | 109.604 | 110.502 | 108.876 | 116.099 | 2.348 | 0.959 | 0.186 | 0.17 | 0.9983 |
| calls | AM/B | 109.658 | 110.097 | 108.475 | 115.791 | 1.913 | 1.153 | 0.240 | 0.22 | 0.9978 |
| calls | AM/F | 109.431 | 109.562 | 108.795 | 110.522 | 0.531 | 0.740 | 0.012 | 0.01 | 0.9999 |
| calls | CS/B | 109.235 | 110.631 | 108.496 | 120.344 | 3.393 | 1.724 | -0.184 | -0.17 | 1.0017 |
| calls | CS/F | 109.815 | 110.007 | 108.303 | 113.106 | 1.299 | 1.330 | 0.397 | 0.36 | 0.9964 |
| calls | CM/B | 109.166 | 111.016 | 108.421 | 125.845 | 4.828 | 1.891 | -0.252 | -0.23 | 1.0023 |
| calls | CM/F | 109.218 | 109.403 | 108.496 | 111.346 | 0.861 | 0.671 | -0.200 | -0.18 | 1.0018 |
| call_live_8 | G | 3.197 | 3.201 | 3.172 | 3.245 | 0.020 | 0.021 | 0.000 | 0.00 | 1.0000 |
| call_live_8 | AS/B | 3.202 | 3.208 | 3.177 | 3.267 | 0.027 | 0.033 | 0.004 | 0.14 | 0.9986 |
| call_live_8 | AS/F | 3.238 | 3.432 | 3.191 | 5.536 | 0.664 | 0.073 | 0.040 | 1.26 | 0.9876 |
| call_live_8 | AM/B | 3.209 | 3.211 | 3.182 | 3.251 | 0.022 | 0.031 | 0.012 | 0.36 | 0.9964 |
| call_live_8 | AM/F | 3.229 | 3.232 | 3.189 | 3.319 | 0.038 | 0.045 | 0.032 | 0.99 | 0.9902 |
| call_live_8 | CS/B | 3.198 | 3.217 | 3.157 | 3.394 | 0.062 | 0.034 | 0.001 | 0.03 | 0.9997 |
| call_live_8 | CS/F | 3.211 | 3.253 | 3.174 | 3.585 | 0.113 | 0.055 | 0.013 | 0.41 | 0.9959 |
| call_live_8 | CM/B | 3.217 | 3.229 | 3.187 | 3.396 | 0.057 | 0.034 | 0.019 | 0.60 | 0.9941 |
| call_live_8 | CM/F | 3.182 | 3.210 | 3.149 | 3.395 | 0.070 | 0.049 | -0.016 | -0.49 | 1.0049 |
| call_live_12 | G | 4.402 | 4.426 | 4.348 | 4.535 | 0.068 | 0.117 | 0.000 | 0.00 | 1.0000 |
| call_live_12 | AS/B | 4.396 | 4.423 | 4.341 | 4.697 | 0.091 | 0.043 | -0.006 | -0.14 | 1.0014 |
| call_live_12 | AS/F | 4.369 | 4.384 | 4.328 | 4.491 | 0.050 | 0.065 | -0.033 | -0.76 | 1.0077 |
| call_live_12 | AM/B | 4.393 | 4.647 | 4.337 | 7.343 | 0.850 | 0.092 | -0.009 | -0.20 | 1.0020 |
| call_live_12 | AM/F | 4.375 | 4.406 | 4.345 | 4.797 | 0.124 | 0.033 | -0.027 | -0.62 | 1.0062 |
| call_live_12 | CS/B | 4.390 | 4.403 | 4.354 | 4.480 | 0.043 | 0.038 | -0.012 | -0.28 | 1.0028 |
| call_live_12 | CS/F | 4.389 | 4.407 | 4.356 | 4.587 | 0.064 | 0.037 | -0.014 | -0.31 | 1.0031 |
| call_live_12 | CM/B | 4.392 | 4.405 | 4.340 | 4.541 | 0.057 | 0.023 | -0.010 | -0.22 | 1.0022 |
| call_live_12 | CM/F | 4.422 | 4.554 | 4.372 | 5.457 | 0.333 | 0.088 | 0.020 | 0.45 | 0.9956 |

Spill/reload annotations count compiler-labeled static Spill/Reload sites, including folded stack operations; they exclude ordinary workload memory traffic and are not dynamic memory counts. The separate native RA-exit counters below precede later rewriting/frame optimizations. Native rematerialization and all available LLVM regalloc statistics are retained in `tables/llvm-statistics.csv` and raw JSON. Assembly, relocated disassembly, `.text` hashes and size output are saved per configuration. Byte-identical code is identified even when timings differ.

## D. Search, native splitting and allocation coverage

The following values describe one deterministic diagnostic compilation of each hybrid configuration; scalar counters are checked against all timed compiles. Searched/completed/exhausted count eligible root searches. Splits means successful calls to the native splitter, not individual boundary cuts. Products count NewVRegs entries; product decisions count later allocations whose vreg was created after initialization and may include retries. Spill actions count InlineSpiller requests; loads/stores are native RA-exit explicit/folded counts. They are not interchangeable with LLVM’s inserted-operation statistics or final assembly annotations.

| Workload | Policy | Decisions | Searches | Completed | Budget fallback | Nodes | Pruned | Assign | Evict | Splits/attempts | Spill actions | Product decisions | RA-exit store/load | Folded store/load | LLVM remats |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| linear | AS/B | 5 | 5 | 5 | 0 | 271 | 244 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| linear | AS/F | 5 | 5 | 5 | 0 | 271 | 244 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| linear | AM/B | 5 | 5 | 5 | 0 | 271 | 244 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| linear | AM/F | 5 | 5 | 5 | 0 | 271 | 244 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| linear | CS/B | 5 | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| linear | CS/F | 5 | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| linear | CM/B | 5 | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| linear | CM/F | 5 | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| chain | AS/B | 7 | 7 | 6 | 1 | 407 | 339 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| chain | AS/F | 7 | 7 | 7 | 0 | 425 | 384 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| chain | AM/B | 7 | 7 | 6 | 1 | 407 | 339 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| chain | AM/F | 7 | 7 | 7 | 0 | 425 | 384 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| chain | CS/B | 7 | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| chain | CS/F | 7 | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| chain | CM/B | 7 | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| chain | CM/F | 7 | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| repeated | AS/B | 5 | 5 | 5 | 0 | 267 | 240 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| repeated | AS/F | 5 | 5 | 5 | 0 | 267 | 240 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| repeated | AM/B | 5 | 5 | 5 | 0 | 267 | 240 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| repeated | AM/F | 5 | 5 | 5 | 0 | 267 | 240 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| repeated | CS/B | 5 | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| repeated | CS/F | 5 | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| repeated | CM/B | 5 | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| repeated | CM/F | 5 | 0 | 0 | 0 | 0 | 0 | 5 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| memory | AS/B | 7 | 7 | 6 | 1 | 392 | 329 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| memory | AS/F | 7 | 7 | 7 | 0 | 415 | 374 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| memory | AM/B | 7 | 7 | 6 | 1 | 392 | 329 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| memory | AM/F | 7 | 7 | 7 | 0 | 415 | 374 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| memory | CS/B | 7 | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| memory | CS/F | 7 | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| memory | CM/B | 7 | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| memory | CM/F | 7 | 0 | 0 | 0 | 0 | 0 | 7 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| pressure_6 | AS/B | 48 | 48 | 0 | 48 | 26 | 0 | 39 | 3 | 3/5 | 4 | 10 | 4/2 | 1/2 | 0 |
| pressure_6 | AS/F | 74 | 74 | 74 | 0 | 3571 | 3101 | 60 | 18 | 11/12 | 2 | 23 | 2/2 | 0/0 | 0 |
| pressure_6 | AM/B | 48 | 48 | 0 | 48 | 26 | 0 | 39 | 3 | 3/5 | 4 | 10 | 4/2 | 1/2 | 0 |
| pressure_6 | AM/F | 78 | 78 | 78 | 0 | 3619 | 3114 | 66 | 24 | 9/10 | 2 | 22 | 2/2 | 0/0 | 0 |
| pressure_6 | CS/B | 48 | 12 | 4 | 8 | 20 | 1 | 39 | 3 | 3/5 | 4 | 10 | 4/2 | 1/2 | 0 |
| pressure_6 | CS/F | 42 | 7 | 7 | 0 | 213 | 168 | 38 | 3 | 2/2 | 2 | 6 | 2/2 | 1/0 | 0 |
| pressure_6 | CM/B | 48 | 12 | 4 | 8 | 20 | 1 | 39 | 3 | 3/5 | 4 | 10 | 4/2 | 1/2 | 0 |
| pressure_6 | CM/F | 42 | 7 | 7 | 0 | 180 | 139 | 38 | 3 | 2/2 | 2 | 6 | 2/2 | 1/0 | 0 |
| pressure_14 | AS/B | 172 | 172 | 0 | 172 | 10 | 0 | 120 | 24 | 26/30 | 22 | 80 | 21/21 | 3/3 | 0 |
| pressure_14 | AS/F | 252 | 252 | 252 | 0 | 8605 | 7089 | 172 | 57 | 58/61 | 19 | 129 | 22/22 | 2/0 | 0 |
| pressure_14 | AM/B | 172 | 172 | 0 | 172 | 10 | 0 | 120 | 24 | 26/30 | 22 | 80 | 21/21 | 3/3 | 0 |
| pressure_14 | AM/F | 252 | 252 | 252 | 0 | 7019 | 5565 | 162 | 43 | 49/62 | 28 | 144 | 22/26 | 2/3 | 0 |
| pressure_14 | CS/B | 172 | 74 | 0 | 74 | 7 | 0 | 120 | 24 | 26/30 | 22 | 80 | 21/21 | 3/3 | 0 |
| pressure_14 | CS/F | 182 | 82 | 82 | 0 | 1608 | 1175 | 125 | 27 | 31/35 | 22 | 90 | 19/22 | 3/1 | 0 |
| pressure_14 | CM/B | 172 | 74 | 0 | 74 | 7 | 0 | 120 | 24 | 26/30 | 22 | 80 | 21/21 | 3/3 | 0 |
| pressure_14 | CM/F | 165 | 70 | 70 | 0 | 1326 | 936 | 115 | 23 | 25/29 | 21 | 75 | 17/19 | 3/2 | 0 |
| pressure_28 | AS/B | 680 | 680 | 0 | 680 | 5 | 0 | 349 | 97 | 160/213 | 118 | 520 | 86/90 | 18/11 | 0 |
| pressure_28 | AS/F | 601 | 601 | 601 | 0 | 14779 | 11139 | 341 | 116 | 148/182 | 78 | 409 | 79/79 | 16/2 | 0 |
| pressure_28 | AM/B | 680 | 680 | 0 | 680 | 5 | 0 | 349 | 97 | 160/213 | 118 | 520 | 86/90 | 18/11 | 0 |
| pressure_28 | AM/F | 864 | 864 | 864 | 0 | 16948 | 11915 | 481 | 173 | 220/273 | 110 | 665 | 83/89 | 17/4 | 0 |
| pressure_28 | CS/B | 680 | 418 | 0 | 418 | 7 | 0 | 349 | 97 | 160/213 | 118 | 520 | 86/90 | 18/11 | 0 |
| pressure_28 | CS/F | 641 | 407 | 407 | 0 | 5910 | 3768 | 353 | 123 | 131/180 | 108 | 454 | 82/80 | 18/10 | 0 |
| pressure_28 | CM/B | 680 | 418 | 0 | 418 | 7 | 0 | 349 | 97 | 160/213 | 118 | 520 | 86/90 | 18/11 | 0 |
| pressure_28 | CM/F | 801 | 502 | 502 | 0 | 6123 | 3542 | 419 | 124 | 204/262 | 120 | 624 | 83/87 | 18/12 | 0 |
| staggered | AS/B | 22 | 22 | 0 | 22 | 33 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| staggered | AS/F | 40 | 40 | 40 | 0 | 3125 | 2810 | 40 | 18 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| staggered | AM/B | 22 | 22 | 0 | 22 | 33 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| staggered | AM/F | 40 | 40 | 40 | 0 | 3125 | 2810 | 40 | 18 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| staggered | CS/B | 22 | 0 | 0 | 0 | 0 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| staggered | CS/F | 22 | 0 | 0 | 0 | 0 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| staggered | CM/B | 22 | 0 | 0 | 0 | 0 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| staggered | CM/F | 22 | 0 | 0 | 0 | 0 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| nested | AS/B | 22 | 22 | 0 | 22 | 18 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| nested | AS/F | 67 | 67 | 67 | 0 | 3625 | 3177 | 51 | 17 | 12/16 | 0 | 30 | 0/0 | 0/0 | 0 |
| nested | AM/B | 22 | 22 | 0 | 22 | 18 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| nested | AM/F | 68 | 68 | 68 | 0 | 3629 | 3136 | 52 | 18 | 12/16 | 0 | 30 | 0/0 | 0/0 | 0 |
| nested | CS/B | 22 | 0 | 0 | 0 | 0 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| nested | CS/F | 22 | 0 | 0 | 0 | 0 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| nested | CM/B | 22 | 0 | 0 | 0 | 0 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| nested | CM/F | 22 | 0 | 0 | 0 | 0 | 0 | 22 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| branches | AS/B | 17 | 17 | 0 | 17 | 63 | 37 | 17 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| branches | AS/F | 22 | 22 | 22 | 0 | 1483 | 1332 | 22 | 5 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| branches | AM/B | 17 | 17 | 0 | 17 | 63 | 37 | 17 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| branches | AM/F | 25 | 25 | 25 | 0 | 1665 | 1490 | 25 | 8 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| branches | CS/B | 17 | 0 | 0 | 0 | 0 | 0 | 17 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| branches | CS/F | 17 | 0 | 0 | 0 | 0 | 0 | 17 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| branches | CM/B | 17 | 0 | 0 | 0 | 0 | 0 | 17 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| branches | CM/F | 17 | 0 | 0 | 0 | 0 | 0 | 17 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| mixed_classes | AS/B | 37 | 37 | 0 | 37 | 22 | 0 | 37 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| mixed_classes | AS/F | 46 | 46 | 46 | 0 | 3566 | 3241 | 46 | 9 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| mixed_classes | AM/B | 37 | 37 | 0 | 37 | 22 | 0 | 37 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| mixed_classes | AM/F | 46 | 46 | 46 | 0 | 3566 | 3241 | 46 | 9 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| mixed_classes | CS/B | 37 | 0 | 0 | 0 | 0 | 0 | 37 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| mixed_classes | CS/F | 37 | 0 | 0 | 0 | 0 | 0 | 37 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| mixed_classes | CM/B | 37 | 0 | 0 | 0 | 0 | 0 | 37 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| mixed_classes | CM/F | 37 | 0 | 0 | 0 | 0 | 0 | 37 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| calls | AS/B | 8 | 8 | 4 | 4 | 249 | 173 | 8 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| calls | AS/F | 8 | 8 | 8 | 0 | 351 | 300 | 8 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| calls | AM/B | 8 | 8 | 4 | 4 | 249 | 173 | 8 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| calls | AM/F | 8 | 8 | 8 | 0 | 351 | 300 | 8 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| calls | CS/B | 8 | 0 | 0 | 0 | 0 | 0 | 8 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| calls | CS/F | 8 | 0 | 0 | 0 | 0 | 0 | 8 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| calls | CM/B | 8 | 0 | 0 | 0 | 0 | 0 | 8 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| calls | CM/F | 8 | 0 | 0 | 0 | 0 | 0 | 8 | 0 | 0/0 | 0 | 0 | 0/0 | 0/0 | 0 |
| call_live_8 | AS/B | 36 | 36 | 0 | 36 | 37 | 0 | 29 | 2 | 3/5 | 2 | 9 | 2/2 | 0/0 | 0 |
| call_live_8 | AS/F | 59 | 59 | 59 | 0 | 2960 | 2553 | 49 | 20 | 5/8 | 2 | 16 | 2/2 | 0/0 | 0 |
| call_live_8 | AM/B | 36 | 36 | 0 | 36 | 37 | 0 | 29 | 2 | 3/5 | 2 | 9 | 2/2 | 0/0 | 0 |
| call_live_8 | AM/F | 52 | 52 | 52 | 0 | 2860 | 2480 | 45 | 17 | 3/5 | 2 | 11 | 2/2 | 0/0 | 0 |
| call_live_8 | CS/B | 36 | 9 | 0 | 9 | 21 | 0 | 29 | 2 | 3/5 | 2 | 9 | 2/2 | 0/0 | 0 |
| call_live_8 | CS/F | 38 | 11 | 11 | 0 | 342 | 264 | 31 | 4 | 3/5 | 2 | 9 | 2/2 | 0/0 | 0 |
| call_live_8 | CM/B | 36 | 9 | 0 | 9 | 21 | 0 | 29 | 2 | 3/5 | 2 | 9 | 2/2 | 0/0 | 0 |
| call_live_8 | CM/F | 38 | 11 | 11 | 0 | 357 | 279 | 31 | 4 | 3/5 | 2 | 9 | 2/2 | 0/0 | 0 |
| call_live_12 | AS/B | 67 | 67 | 0 | 67 | 10 | 0 | 46 | 4 | 9/15 | 6 | 27 | 6/6 | 0/0 | 0 |
| call_live_12 | AS/F | 93 | 93 | 93 | 0 | 3963 | 3331 | 69 | 23 | 11/18 | 6 | 38 | 6/6 | 0/0 | 0 |
| call_live_12 | AM/B | 67 | 67 | 0 | 67 | 10 | 0 | 46 | 4 | 9/15 | 6 | 27 | 6/6 | 0/0 | 0 |
| call_live_12 | AM/F | 96 | 96 | 96 | 0 | 3965 | 3323 | 72 | 27 | 10/18 | 6 | 36 | 6/6 | 0/0 | 0 |
| call_live_12 | CS/B | 67 | 25 | 0 | 25 | 10 | 0 | 46 | 4 | 9/15 | 6 | 27 | 6/6 | 0/0 | 0 |
| call_live_12 | CS/F | 74 | 32 | 32 | 0 | 725 | 508 | 53 | 11 | 9/15 | 6 | 27 | 6/6 | 0/0 | 0 |
| call_live_12 | CM/B | 67 | 25 | 0 | 25 | 10 | 0 | 46 | 4 | 9/15 | 6 | 27 | 6/6 | 0/0 | 0 |
| call_live_12 | CM/F | 73 | 31 | 31 | 0 | 761 | 546 | 52 | 10 | 9/15 | 6 | 27 | 6/6 | 0/0 | 0 |

| Policy | Committed functions | Searches | Completed | Completion % | Budget fallback | Nodes | Splits | Spill actions | Evict | Search with free | Evict with free | Split with free | Spill with free | Sum compile medians s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| AS/B | 14 | 1133 | 26 | 2.29 | 1107 | 1810 | 201 | 152 | 130 | 595 | 0 | 0 | 0 | 0.653 |
| AS/F | 14 | 1286 | 1286 | 100.00 | 0 | 47406 | 245 | 107 | 283 | 1266 | 274 | 288 | 101 | 16.125 |
| AM/B | 14 | 1133 | 26 | 2.29 | 1107 | 1810 | 201 | 152 | 130 | 595 | 0 | 0 | 0 | 0.661 |
| AM/F | 14 | 1553 | 1553 | 100.00 | 0 | 48125 | 303 | 148 | 337 | 936 | 182 | 64 | 0 | 17.010 |
| CS/B | 14 | 538 | 4 | 0.74 | 534 | 65 | 201 | 152 | 130 | 0 | 0 | 0 | 0 | 0.509 |
| CS/F | 14 | 539 | 539 | 100.00 | 0 | 8798 | 176 | 140 | 168 | 0 | 0 | 0 | 0 | 11.481 |
| CM/B | 14 | 538 | 4 | 0.74 | 534 | 65 | 201 | 152 | 130 | 0 | 0 | 0 | 0 | 0.508 |
| CM/F | 14 | 621 | 621 | 100.00 | 0 | 8747 | 243 | 151 | 164 | 0 | 0 | 0 | 0 | 7.417 |

Allocation coverage: 112/112 completed hybrid functions, zero whole-function fallback, zero ordinary Greedy allocation selections, 0 incomplete configurations. All 24 high-pressure hybrid cases now split/reallocate successfully. The counts alone do not imply good code quality: aggressive splitting or repeated eviction can worsen code even with verified progress.

## E. Forced versus Budgeted, and Sum versus Max

Forced/Budgeted ratios use the same variant and workload in this experiment. Runtime Δ% is Forced relative to Budgeted; a negative sign favors Forced. Trace equality compares ordered vreg/stage/action/physical/victim records. Once splitting changes, subsequent product numbering and queue evolution can also differ. “Completed” is completed searches/search invocations.

| Workload | Variant | B compile ms | F compile ms | Compile F/B | RA F/B | B completed | F completed | Runtime Δ F/B % | Code same | Trace same | Break-even calls |
|---|---|---|---|---|---|---|---|---|---|---|---|
| linear | AS | 16.790 | 17.155 | 1.02 | 0.99 | 5/5 | 5/5 | 0.28 | yes | yes | not established |
| linear | AM | 17.624 | 17.582 | 1.00 | 1.02 | 5/5 | 5/5 | -0.21 | yes | yes | not established |
| linear | CS | 16.599 | 16.646 | 1.00 | 1.00 | 0/0 | 0/0 | -0.39 | yes | yes | not established |
| linear | CM | 16.304 | 15.994 | 0.98 | 0.99 | 0/0 | 0/0 | -2.30 | yes | yes | not established |
| chain | AS | 17.307 | 18.138 | 1.05 | 0.98 | 6/7 | 7/7 | -0.30 | yes | yes | not established |
| chain | AM | 17.260 | 17.611 | 1.02 | 1.00 | 6/7 | 7/7 | -0.18 | yes | yes | not established |
| chain | CS | 16.876 | 16.513 | 0.98 | 0.99 | 0/0 | 0/0 | 0.23 | yes | yes | not established |
| chain | CM | 17.546 | 16.415 | 0.94 | 0.97 | 0/0 | 0/0 | 0.18 | yes | yes | not established |
| repeated | AS | 16.551 | 17.051 | 1.03 | 1.01 | 5/5 | 5/5 | 0.03 | yes | yes | not established |
| repeated | AM | 16.940 | 16.940 | 1.00 | 0.99 | 5/5 | 5/5 | 0.57 | yes | yes | not established |
| repeated | CS | 15.827 | 16.289 | 1.03 | 1.00 | 0/0 | 0/0 | -0.48 | yes | yes | not established |
| repeated | CM | 16.355 | 16.486 | 1.01 | 0.99 | 0/0 | 0/0 | 1.42 | yes | yes | not established |
| memory | AS | 17.546 | 17.676 | 1.01 | 0.97 | 6/7 | 7/7 | 0.56 | yes | yes | not established |
| memory | AM | 18.110 | 17.480 | 0.97 | 0.95 | 6/7 | 7/7 | 0.08 | yes | yes | not established |
| memory | CS | 17.152 | 16.781 | 0.98 | 1.01 | 0/0 | 0/0 | -0.25 | yes | yes | not established |
| memory | CM | 16.538 | 16.393 | 0.99 | 0.99 | 0/0 | 0/0 | 0.37 | yes | yes | not established |
| pressure_6 | AS | 25.550 | 189.752 | 7.43 | 27.98 | 0/48 | 74/74 | -7.99 | no | no | 23619644 |
| pressure_6 | AM | 25.855 | 182.847 | 7.07 | 27.00 | 0/48 | 78/78 | -8.03 | no | no | 22413081 |
| pressure_6 | CS | 24.600 | 33.231 | 1.35 | 2.97 | 4/12 | 7/7 | -8.14 | no | no | 1215386 |
| pressure_6 | CM | 23.744 | 30.987 | 1.31 | 2.51 | 4/12 | 7/7 | -7.60 | no | no | 1094168 |
| pressure_14 | AS | 50.940 | 1753.095 | 34.42 | 63.18 | 0/172 | 252/252 | -4.81 | no | no | not established |
| pressure_14 | AM | 50.599 | 1354.186 | 26.76 | 48.45 | 0/172 | 252/252 | 3.36 | no | no | not established |
| pressure_14 | CS | 38.093 | 639.107 | 16.78 | 41.24 | 0/74 | 82/82 | -1.58 | no | no | not established |
| pressure_14 | CM | 37.838 | 491.079 | 12.98 | 32.06 | 0/74 | 70/70 | -3.55 | no | no | not established |
| pressure_28 | AS | 355.368 | 13680.863 | 38.50 | 41.89 | 0/680 | 601/601 | -3.32 | no | no | not established |
| pressure_28 | AM | 358.846 | 14982.208 | 41.75 | 45.33 | 0/680 | 864/864 | 2.27 | no | no | not established |
| pressure_28 | CS | 235.570 | 10575.693 | 44.89 | 51.24 | 0/418 | 407/407 | -0.21 | no | no | not established |
| pressure_28 | CM | 235.600 | 6660.940 | 28.27 | 32.10 | 0/418 | 502/502 | 0.19 | no | no | not established |
| staggered | AS | 21.744 | 42.532 | 1.96 | 6.35 | 0/22 | 40/40 | 0.98 | no | no | not established |
| staggered | AM | 21.991 | 42.391 | 1.93 | 6.51 | 0/22 | 40/40 | -0.73 | no | no | not established |
| staggered | CS | 20.997 | 20.232 | 0.96 | 1.00 | 0/0 | 0/0 | 0.08 | yes | yes | not established |
| staggered | CM | 20.281 | 20.761 | 1.02 | 1.01 | 0/0 | 0/0 | 0.03 | yes | yes | not established |
| nested | AS | 22.071 | 98.972 | 4.48 | 21.57 | 0/22 | 67/67 | 0.15 | no | no | not established |
| nested | AM | 22.484 | 101.208 | 4.50 | 22.29 | 0/22 | 68/68 | -1.14 | no | no | not established |
| nested | CS | 20.903 | 20.698 | 0.99 | 0.97 | 0/0 | 0/0 | 0.95 | yes | yes | not established |
| nested | CM | 20.421 | 20.846 | 1.02 | 1.03 | 0/0 | 0/0 | 0.89 | yes | yes | not established |
| branches | AS | 22.053 | 38.672 | 1.75 | 5.44 | 0/17 | 22/22 | 0.45 | no | no | not established |
| branches | AM | 22.697 | 41.212 | 1.82 | 6.10 | 0/17 | 25/25 | 0.66 | no | no | not established |
| branches | CS | 20.980 | 21.071 | 1.00 | 0.97 | 0/0 | 0/0 | 0.54 | yes | yes | not established |
| branches | CM | 21.402 | 20.896 | 0.98 | 0.98 | 0/0 | 0/0 | -0.66 | yes | yes | not established |
| mixed_classes | AS | 23.198 | 62.692 | 2.70 | 9.32 | 0/37 | 46/46 | -0.20 | no | no | not established |
| mixed_classes | AM | 22.956 | 63.209 | 2.75 | 9.61 | 0/37 | 46/46 | -0.12 | no | no | not established |
| mixed_classes | CS | 21.168 | 20.291 | 0.96 | 1.01 | 0/0 | 0/0 | -0.01 | yes | yes | not established |
| mixed_classes | CM | 20.370 | 20.787 | 1.02 | 0.99 | 0/0 | 0/0 | -0.24 | yes | yes | not established |
| calls | AS | 19.778 | 19.882 | 1.01 | 1.02 | 4/8 | 8/8 | 0.07 | yes | yes | not established |
| calls | AM | 20.615 | 20.305 | 0.98 | 0.95 | 4/8 | 8/8 | -0.21 | yes | yes | not established |
| calls | CS | 18.628 | 19.143 | 1.03 | 1.01 | 0/0 | 0/0 | 0.53 | yes | yes | not established |
| calls | CM | 19.120 | 18.890 | 0.99 | 1.02 | 0/0 | 0/0 | 0.05 | yes | yes | not established |
| call_live_8 | AS | 20.753 | 49.495 | 2.38 | 7.14 | 0/36 | 59/59 | 1.11 | no | no | not established |
| call_live_8 | AM | 21.829 | 47.396 | 2.17 | 6.72 | 0/36 | 52/52 | 0.62 | no | no | not established |
| call_live_8 | CS | 20.009 | 24.021 | 1.20 | 2.46 | 0/9 | 11/11 | 0.38 | no | no | not established |
| call_live_8 | CM | 19.879 | 24.098 | 1.21 | 2.00 | 0/9 | 11/11 | -1.08 | no | no | not established |
| call_live_12 | AS | 23.205 | 119.449 | 5.15 | 15.64 | 0/67 | 93/93 | -0.63 | no | no | not established |
| call_live_12 | AM | 23.432 | 105.692 | 4.51 | 13.66 | 0/67 | 96/96 | -0.42 | no | no | not established |
| call_live_12 | CS | 21.982 | 41.646 | 1.89 | 5.09 | 0/25 | 32/32 | -0.03 | no | no | not established |
| call_live_12 | CM | 22.279 | 42.442 | 1.91 | 5.27 | 0/25 | 31/31 | 0.67 | no | no | not established |

Risk evaluation comparisons (Max runtime relative to Sum, within trigger/mode):

| Workload | Trigger | Mode | Sum nodes | Max nodes | Trace same | Code same | Max vs Sum runtime % |
|---|---|---|---|---|---|---|---|
| linear | all | budgeted | 271 | 271 | yes | yes | 0.17 |
| linear | all | forced | 271 | 271 | yes | yes | -0.33 |
| linear | conflict | budgeted | 0 | 0 | yes | yes | 1.27 |
| linear | conflict | forced | 0 | 0 | yes | yes | -0.66 |
| chain | all | budgeted | 407 | 407 | yes | yes | -0.38 |
| chain | all | forced | 425 | 425 | yes | yes | -0.26 |
| chain | conflict | budgeted | 0 | 0 | yes | yes | -0.32 |
| chain | conflict | forced | 0 | 0 | yes | yes | -0.37 |
| repeated | all | budgeted | 267 | 267 | yes | yes | 0.22 |
| repeated | all | forced | 267 | 267 | yes | yes | 0.77 |
| repeated | conflict | budgeted | 0 | 0 | yes | yes | -0.80 |
| repeated | conflict | forced | 0 | 0 | yes | yes | 1.09 |
| memory | all | budgeted | 392 | 392 | yes | yes | -0.34 |
| memory | all | forced | 415 | 415 | yes | yes | -0.83 |
| memory | conflict | budgeted | 0 | 0 | yes | yes | -0.65 |
| memory | conflict | forced | 0 | 0 | yes | yes | -0.03 |
| pressure_6 | all | budgeted | 26 | 26 | yes | yes | 0.29 |
| pressure_6 | all | forced | 3571 | 3619 | no | no | 0.25 |
| pressure_6 | conflict | budgeted | 20 | 20 | yes | yes | -0.19 |
| pressure_6 | conflict | forced | 213 | 180 | yes | yes | 0.40 |
| pressure_14 | all | budgeted | 10 | 10 | yes | yes | -0.94 |
| pressure_14 | all | forced | 8605 | 7019 | no | no | 7.56 |
| pressure_14 | conflict | budgeted | 7 | 7 | yes | yes | 0.89 |
| pressure_14 | conflict | forced | 1608 | 1326 | no | no | -1.14 |
| pressure_28 | all | budgeted | 5 | 5 | yes | yes | 0.41 |
| pressure_28 | all | forced | 14779 | 16948 | no | no | 6.22 |
| pressure_28 | conflict | budgeted | 7 | 7 | yes | yes | -0.06 |
| pressure_28 | conflict | forced | 5910 | 6123 | no | no | 0.34 |
| staggered | all | budgeted | 33 | 33 | yes | yes | 0.47 |
| staggered | all | forced | 3125 | 3125 | yes | yes | -1.23 |
| staggered | conflict | budgeted | 0 | 0 | yes | yes | 0.14 |
| staggered | conflict | forced | 0 | 0 | yes | yes | 0.09 |
| nested | all | budgeted | 18 | 18 | yes | yes | -0.04 |
| nested | all | forced | 3625 | 3629 | no | no | -1.33 |
| nested | conflict | budgeted | 0 | 0 | yes | yes | 0.03 |
| nested | conflict | forced | 0 | 0 | yes | yes | -0.03 |
| branches | all | budgeted | 63 | 63 | yes | yes | -0.24 |
| branches | all | forced | 1483 | 1665 | no | no | -0.03 |
| branches | conflict | budgeted | 0 | 0 | yes | yes | 0.68 |
| branches | conflict | forced | 0 | 0 | yes | yes | -0.52 |
| mixed_classes | all | budgeted | 22 | 22 | yes | yes | -0.43 |
| mixed_classes | all | forced | 3566 | 3566 | yes | yes | -0.34 |
| mixed_classes | conflict | budgeted | 0 | 0 | yes | yes | 0.52 |
| mixed_classes | conflict | forced | 0 | 0 | yes | yes | 0.29 |
| calls | all | budgeted | 249 | 249 | yes | yes | 0.12 |
| calls | all | forced | 351 | 351 | yes | yes | -0.16 |
| calls | conflict | budgeted | 0 | 0 | yes | yes | -0.06 |
| calls | conflict | forced | 0 | 0 | yes | yes | -0.54 |
| call_live_8 | all | budgeted | 37 | 37 | yes | yes | 0.22 |
| call_live_8 | all | forced | 2960 | 2860 | no | no | -0.27 |
| call_live_8 | conflict | budgeted | 21 | 21 | yes | yes | 0.57 |
| call_live_8 | conflict | forced | 342 | 357 | yes | yes | -0.89 |
| call_live_12 | all | budgeted | 10 | 10 | yes | yes | -0.07 |
| call_live_12 | all | forced | 3963 | 3965 | no | no | 0.14 |
| call_live_12 | conflict | budgeted | 10 | 10 | yes | yes | 0.06 |
| call_live_12 | conflict | forced | 725 | 761 | no | no | 0.76 |

Forced completion changes final code in 28/56 variant/workload pairs. Sum/Max change final code in 10/56 trigger/mode/workload pairs and decision traces in 10/56. Budget truncation can therefore conceal risk-evaluation differences; completing the configured tree reveals different choices. This does not establish that those choices are better. Physical register, spill/reload, instruction and runtime changes must be assessed separately.

Sum/Max code differences in budgeted mode: 0/28.

Sum/Max code differences in forced mode: 10/28.

All/Sum Forced selects 101 voluntary spills, 288 splits and 274 evictions when a legal free register exists. All/Max Forced selects 0, 64 and 182, respectively. These are materially different policies, not a disguised conflict-only allocator. Their downstream split products and code can diverge; aggregate action counts cannot isolate which individual voluntary action helped or hurt runtime.

## F. Comparison with preserved Experiment 1

These are **cross-run descriptive comparisons**, not interleaved paired measurements. Each runtime percentage uses its own experiment’s stock Greedy baseline. The sources/inputs/target and batch counts match, but clock/thermal/background conditions and allocator architecture differ. New B rows are compared with the corresponding old trigger/risk policy; Experiment 1 had no Forced mode. Original F status means complete Greedy fallback and cannot be counted as old chess success.

| Workload | New policy | Old status | Old Δ vs own G % | New B Δ vs own G % | Old compile ms | New B compile ms | Old spill/reload annotations | New spill/reload annotations |
|---|---|---|---|---|---|---|---|---|
| linear | all_sum_budgeted | experimental_no_spills | 2.28 | 0.76 | 14.823 | 16.790 | 0/0 | 0/0 |
| linear | all_max_budgeted | experimental_no_spills | 2.33 | 0.92 | 14.118 | 17.624 | 0/0 | 0/0 |
| linear | conflict_sum_budgeted | experimental_no_spills | 13.77 | 0.88 | 13.166 | 16.599 | 0/0 | 0/0 |
| linear | conflict_max_budgeted | experimental_no_spills | 13.15 | 2.16 | 12.649 | 16.304 | 0/0 | 0/0 |
| chain | all_sum_budgeted | experimental_no_spills | 11.79 | -0.26 | 16.403 | 17.307 | 0/0 | 0/0 |
| chain | all_max_budgeted | experimental_no_spills | 11.19 | -0.64 | 16.758 | 17.260 | 0/0 | 0/0 |
| chain | conflict_sum_budgeted | experimental_no_spills | 11.00 | -0.50 | 13.954 | 16.876 | 0/0 | 0/0 |
| chain | conflict_max_budgeted | experimental_no_spills | 11.64 | -0.82 | 13.105 | 17.546 | 0/0 | 0/0 |
| repeated | all_sum_budgeted | experimental_no_spills | 2.20 | -0.01 | 14.216 | 16.551 | 0/0 | 0/0 |
| repeated | all_max_budgeted | experimental_no_spills | 1.61 | 0.21 | 14.300 | 16.940 | 0/0 | 0/0 |
| repeated | conflict_sum_budgeted | experimental_no_spills | 1.53 | 0.90 | 12.944 | 15.827 | 0/0 | 0/0 |
| repeated | conflict_max_budgeted | experimental_no_spills | 2.52 | 0.09 | 12.890 | 16.355 | 0/0 | 0/0 |
| memory | all_sum_budgeted | experimental_no_spills | 10.16 | -0.06 | 17.716 | 17.546 | 0/0 | 0/0 |
| memory | all_max_budgeted | experimental_no_spills | 10.37 | -0.41 | 17.363 | 18.110 | 0/0 | 0/0 |
| memory | conflict_sum_budgeted | experimental_no_spills | 20.07 | -0.43 | 13.817 | 17.152 | 0/0 | 0/0 |
| memory | conflict_max_budgeted | experimental_no_spills | 19.49 | -1.08 | 12.909 | 16.538 | 0/0 | 0/0 |
| pressure_6 | all_sum_budgeted | llvm_fallback | -0.49 | 5.76 | 24.257 | 25.550 | 4/2 | 5/4 |
| pressure_6 | all_max_budgeted | llvm_fallback | -0.19 | 6.06 | 24.171 | 25.855 | 4/2 | 5/4 |
| pressure_6 | conflict_sum_budgeted | llvm_fallback | 0.22 | 6.03 | 21.752 | 24.600 | 4/2 | 5/4 |
| pressure_6 | conflict_max_budgeted | llvm_fallback | 0.24 | 5.83 | 21.154 | 23.744 | 4/2 | 5/4 |
| pressure_14 | all_sum_budgeted | llvm_fallback | 0.99 | -2.96 | 30.647 | 50.940 | 27/28 | 24/24 |
| pressure_14 | all_max_budgeted | llvm_fallback | -0.52 | -3.87 | 30.922 | 50.599 | 27/28 | 24/24 |
| pressure_14 | conflict_sum_budgeted | llvm_fallback | 0.01 | -4.05 | 30.157 | 38.093 | 27/28 | 24/24 |
| pressure_14 | conflict_max_budgeted | llvm_fallback | 0.18 | -3.20 | 30.934 | 37.838 | 27/28 | 24/24 |
| pressure_28 | all_sum_budgeted | llvm_fallback | 0.85 | -1.69 | 50.912 | 355.368 | 106/99 | 104/101 |
| pressure_28 | all_max_budgeted | llvm_fallback | 0.54 | -1.29 | 50.100 | 358.846 | 106/99 | 104/101 |
| pressure_28 | conflict_sum_budgeted | llvm_fallback | 0.87 | -1.74 | 51.009 | 235.570 | 106/99 | 104/101 |
| pressure_28 | conflict_max_budgeted | llvm_fallback | 0.62 | -1.80 | 51.033 | 235.600 | 106/99 | 104/101 |
| staggered | all_sum_budgeted | experimental_no_spills | 0.59 | -0.58 | 22.573 | 21.744 | 0/0 | 0/0 |
| staggered | all_max_budgeted | experimental_no_spills | 0.01 | -0.11 | 21.954 | 21.991 | 0/0 | 0/0 |
| staggered | conflict_sum_budgeted | experimental_no_spills | -0.42 | -0.30 | 17.097 | 20.997 | 0/0 | 0/0 |
| staggered | conflict_max_budgeted | experimental_no_spills | 0.17 | -0.16 | 17.669 | 20.281 | 0/0 | 0/0 |
| nested | all_sum_budgeted | experimental_no_spills | -1.63 | 0.49 | 22.805 | 22.071 | 0/0 | 0/0 |
| nested | all_max_budgeted | experimental_no_spills | -1.37 | 0.45 | 22.810 | 22.484 | 0/0 | 0/0 |
| nested | conflict_sum_budgeted | experimental_no_spills | -0.73 | 0.13 | 17.269 | 20.903 | 0/0 | 0/0 |
| nested | conflict_max_budgeted | experimental_no_spills | -1.16 | 0.16 | 17.709 | 20.421 | 0/0 | 0/0 |
| branches | all_sum_budgeted | experimental_no_spills | -0.49 | -0.81 | 22.808 | 22.053 | 0/0 | 0/0 |
| branches | all_max_budgeted | experimental_no_spills | -0.81 | -1.05 | 22.486 | 22.697 | 0/0 | 0/0 |
| branches | conflict_sum_budgeted | experimental_no_spills | -0.67 | -0.93 | 17.397 | 20.980 | 0/0 | 0/0 |
| branches | conflict_max_budgeted | experimental_no_spills | -0.18 | -0.25 | 17.723 | 21.402 | 0/0 | 0/0 |
| mixed_classes | all_sum_budgeted | experimental_no_spills | -0.60 | 0.13 | 21.855 | 23.198 | 0/0 | 0/0 |
| mixed_classes | all_max_budgeted | experimental_no_spills | -0.92 | -0.30 | 22.207 | 22.956 | 0/0 | 0/0 |
| mixed_classes | conflict_sum_budgeted | experimental_no_spills | -1.17 | -0.19 | 17.281 | 21.168 | 0/0 | 0/0 |
| mixed_classes | conflict_max_budgeted | experimental_no_spills | -1.01 | 0.33 | 17.585 | 20.370 | 0/0 | 0/0 |
| calls | all_sum_budgeted | experimental_no_spills | 0.46 | 0.10 | 19.287 | 19.778 | 0/0 | 0/0 |
| calls | all_max_budgeted | experimental_no_spills | 0.51 | 0.22 | 19.678 | 20.615 | 0/0 | 0/0 |
| calls | conflict_sum_budgeted | experimental_no_spills | -0.39 | -0.17 | 15.358 | 18.628 | 0/0 | 0/0 |
| calls | conflict_max_budgeted | experimental_no_spills | -0.44 | -0.23 | 15.633 | 19.120 | 0/0 | 0/0 |
| call_live_8 | all_sum_budgeted | experimental_spills | 8.23 | 0.14 | 19.944 | 20.753 | 4/5 | 2/2 |
| call_live_8 | all_max_budgeted | experimental_spills | 8.12 | 0.36 | 20.148 | 21.829 | 4/5 | 2/2 |
| call_live_8 | conflict_sum_budgeted | experimental_spills | 8.45 | 0.03 | 17.603 | 20.009 | 4/5 | 2/2 |
| call_live_8 | conflict_max_budgeted | experimental_spills | 8.92 | 0.60 | 17.414 | 19.879 | 4/5 | 2/2 |
| call_live_12 | all_sum_budgeted | experimental_spills | 14.89 | -0.14 | 20.969 | 23.205 | 12/15 | 6/6 |
| call_live_12 | all_max_budgeted | experimental_spills | 15.62 | -0.20 | 21.821 | 23.432 | 12/15 | 6/6 |
| call_live_12 | conflict_sum_budgeted | experimental_spills | 15.53 | -0.28 | 20.288 | 21.982 | 12/15 | 6/6 |
| call_live_12 | conflict_max_budgeted | experimental_spills | 15.64 | -0.22 | 20.380 | 22.279 | 12/15 | 6/6 |

Budget truncation remains dominant (descriptive cross-architecture rates; the adapted work ledger and new split-product decisions prevent treating these as identical units):
| Variant | Old exhausted/searches | Old % | New B exhausted/searches | New B % |
|---|---|---|---|---|
| all/Sum | 426/469 | 90.83 | 1107/1133 | 97.71 |
| conflict/Sum | 97/103 | 94.17 | 534/538 | 99.26 |

Conflict-triggered configurations with zero search invocations: 36, of which 36 emit byte-identical kernel code to current Greedy. Improvements in these cases arise from LLVM queueing, hints/preferences and allocation infrastructure, not chess lookahead. The three original pressure-workload delegation cases are removed through native splitting, not by hiding a Greedy allocation rescue. Both are infrastructure/coverage advances distinct from demonstrating search quality.

The call-live cases directly test removal of the original whole-range spill penalty. Their current final assembly annotation counts and runtime comparisons above expose whether native folding/splitting reduces the old traffic. Differences from Experiment 1 combine infrastructure, scheduling and cost-model changes; attributing the entire change to chess search would be invalid.

## G. Interpretation, reliability and limitations

A conservative exploratory saving screen requires nonidentical relevant code, at least 5% median runtime saving, at least 11/12 paired rounds favoring the candidate, and a bootstrap 99.9% paired-mean difference interval below zero. Bootstrap uses 10,000 resamples, fixed seed 611213. This same-host screen is not independent replication, a proof of general superiority, or a formal family-wise guarantee. The 5% cutoff is a practical screening threshold: smaller differences may still have intervals below zero, and all their values/intervals remain visible. Omitting a break-even projection for them does not assert that no smaller benefit exists. Byte-identical code receives no allocator speedup claim regardless of timing sign.

| Workload | Policy | Δ vs G % | Paired mean Δ interval ns | Code=G | Saving screen | Break-even calls vs G |
|---|---|---|---|---|---|---|
| linear | AS/B | 0.76 | [-0.001, 0.016] | yes | no | not established |
| linear | AS/F | 1.04 | [-0.004, 0.035] | yes | no | not established |
| linear | AM/B | 0.92 | [-0.002, 0.035] | yes | no | not established |
| linear | AM/F | 0.71 | [-0.002, 0.015] | yes | no | not established |
| linear | CS/B | 0.88 | [-0.003, 0.019] | yes | no | not established |
| linear | CS/F | 0.48 | [-0.003, 0.024] | yes | no | not established |
| linear | CM/B | 2.16 | [0.001, 0.060] | yes | no | not established |
| linear | CM/F | -0.18 | [-0.007, 0.005] | yes | no | not established |
| chain | AS/B | -0.26 | [-0.007, 0.034] | yes | no | not established |
| chain | AS/F | -0.56 | [-0.016, 0.006] | yes | no | not established |
| chain | AM/B | -0.64 | [-0.013, 0.012] | yes | no | not established |
| chain | AM/F | -0.82 | [-0.017, 0.024] | yes | no | not established |
| chain | CS/B | -0.50 | [-0.012, 0.023] | yes | no | not established |
| chain | CS/F | -0.28 | [-0.004, 0.018] | yes | no | not established |
| chain | CM/B | -0.82 | [-0.017, 0.024] | yes | no | not established |
| chain | CM/F | -0.64 | [-0.013, 0.006] | yes | no | not established |
| repeated | AS/B | -0.01 | [-0.015, 0.034] | yes | no | not established |
| repeated | AS/F | 0.01 | [-0.013, 0.013] | yes | no | not established |
| repeated | AM/B | 0.21 | [-0.012, 0.019] | yes | no | not established |
| repeated | AM/F | 0.78 | [-0.010, 0.106] | yes | no | not established |
| repeated | CS/B | 0.90 | [-0.012, 0.031] | yes | no | not established |
| repeated | CS/F | 0.42 | [-0.011, 0.014] | yes | no | not established |
| repeated | CM/B | 0.09 | [-0.013, 0.026] | yes | no | not established |
| repeated | CM/F | 1.52 | [-0.008, 0.031] | yes | no | not established |
| memory | AS/B | -0.06 | [-0.024, 0.062] | yes | no | not established |
| memory | AS/F | 0.50 | [-0.017, 0.011] | yes | no | not established |
| memory | AM/B | -0.41 | [-0.025, 0.056] | yes | no | not established |
| memory | AM/F | -0.33 | [-0.013, 0.007] | yes | no | not established |
| memory | CS/B | -0.43 | [-0.030, 0.028] | yes | no | not established |
| memory | CS/F | -0.68 | [-0.027, 0.015] | yes | no | not established |
| memory | CM/B | -1.08 | [-0.025, 0.003] | yes | no | not established |
| memory | CM/F | -0.72 | [-0.013, 0.005] | yes | no | not established |
| pressure_6 | AS/B | 5.76 | [3.438, 8.490] | no | no | not established |
| pressure_6 | AS/F | -2.69 | [-4.457, -0.367] | no | no | not established |
| pressure_6 | AM/B | 6.06 | [3.190, 6.693] | no | no | not established |
| pressure_6 | AM/F | -2.45 | [-3.979, -0.848] | no | no | not established |
| pressure_6 | CS/B | 6.03 | [2.668, 23.613] | no | no | not established |
| pressure_6 | CS/F | -2.60 | [-3.758, -0.709] | no | no | not established |
| pressure_6 | CM/B | 5.83 | [3.651, 7.771] | no | no | not established |
| pressure_6 | CM/F | -2.21 | [-3.211, 0.213] | no | no | not established |
| pressure_14 | AS/B | -2.96 | [-13.083, 0.031] | no | no | not established |
| pressure_14 | AS/F | -7.63 | [-19.861, 33.689] | no | no | not established |
| pressure_14 | AM/B | -3.87 | [-14.004, -4.152] | no | no | not established |
| pressure_14 | AM/F | -0.64 | [-9.069, 24.367] | no | no | not established |
| pressure_14 | CS/B | -4.05 | [-13.526, -0.187] | no | no | not established |
| pressure_14 | CS/F | -5.56 | [-15.294, -5.605] | no | yes | 77495385 |
| pressure_14 | CM/B | -3.20 | [-12.998, -1.642] | no | no | not established |
| pressure_14 | CM/F | -6.63 | [-17.108, -4.363] | no | yes | 49385628 |
| pressure_28 | AS/B | -1.69 | [-7.871, -0.087] | no | no | not established |
| pressure_28 | AS/F | -4.96 | [-16.255, -9.001] | no | no | not established |
| pressure_28 | AM/B | -1.29 | [-5.556, 2.298] | no | no | not established |
| pressure_28 | AM/F | 0.95 | [1.416, 14.510] | no | no | not established |
| pressure_28 | CS/B | -1.74 | [-7.139, 16.480] | no | no | not established |
| pressure_28 | CS/F | -1.95 | [-9.024, 5.920] | no | no | not established |
| pressure_28 | CM/B | -1.80 | [-7.224, 4.930] | no | no | not established |
| pressure_28 | CM/F | -1.62 | [-7.771, 2.659] | no | no | not established |
| staggered | AS/B | -0.58 | [-5.281, 0.489] | yes | no | not established |
| staggered | AS/F | 0.39 | [-4.262, 11.844] | no | no | not established |
| staggered | AM/B | -0.11 | [-3.758, 22.820] | yes | no | not established |
| staggered | AM/F | -0.84 | [-5.591, 1.605] | no | no | not established |
| staggered | CS/B | -0.30 | [-4.486, 6.105] | yes | no | not established |
| staggered | CS/F | -0.23 | [-4.385, 1.359] | yes | no | not established |
| staggered | CM/B | -0.16 | [-5.051, 4.978] | yes | no | not established |
| staggered | CM/F | -0.14 | [-2.175, 14.438] | yes | no | not established |
| nested | AS/B | 0.49 | [-0.715, 5.913] | yes | no | not established |
| nested | AS/F | 0.64 | [-1.563, 16.001] | no | no | not established |
| nested | AM/B | 0.45 | [-1.175, 3.423] | yes | no | not established |
| nested | AM/F | -0.70 | [-4.382, 1.673] | no | no | not established |
| nested | CS/B | 0.13 | [-2.724, 3.721] | yes | no | not established |
| nested | CS/F | 1.08 | [-2.125, 11.369] | yes | no | not established |
| nested | CM/B | 0.16 | [-2.071, 6.585] | yes | no | not established |
| nested | CM/F | 1.05 | [-0.749, 9.538] | yes | no | not established |
| branches | AS/B | -0.81 | [-17.054, 1.787] | yes | no | not established |
| branches | AS/F | -0.37 | [-16.609, 15.418] | no | no | not established |
| branches | AM/B | -1.05 | [-17.953, 1.554] | yes | no | not established |
| branches | AM/F | -0.40 | [-15.787, 3.586] | no | no | not established |
| branches | CS/B | -0.93 | [-14.587, 1.685] | yes | no | not established |
| branches | CS/F | -0.40 | [-17.240, 2.187] | yes | no | not established |
| branches | CM/B | -0.25 | [-15.595, 4.127] | yes | no | not established |
| branches | CM/F | -0.91 | [-17.849, 2.125] | yes | no | not established |
| mixed_classes | AS/B | 0.13 | [-7.122, 14.202] | yes | no | not established |
| mixed_classes | AS/F | -0.07 | [-8.493, 1.628] | no | no | not established |
| mixed_classes | AM/B | -0.30 | [-9.015, 1.716] | yes | no | not established |
| mixed_classes | AM/F | -0.42 | [-7.591, 3.047] | no | no | not established |
| mixed_classes | CS/B | -0.19 | [-6.897, 21.341] | yes | no | not established |
| mixed_classes | CS/F | -0.20 | [-8.398, 5.743] | yes | no | not established |
| mixed_classes | CM/B | 0.33 | [-7.837, 1.432] | yes | no | not established |
| mixed_classes | CM/F | 0.08 | [-8.947, 2.380] | yes | no | not established |
| calls | AS/B | 0.10 | [-6.030, 0.979] | yes | no | not established |
| calls | AS/F | 0.17 | [-5.604, 3.442] | yes | no | not established |
| calls | AM/B | 0.22 | [-3.843, 0.743] | yes | no | not established |
| calls | AM/F | 0.01 | [-5.511, 0.496] | yes | no | not established |
| calls | CS/B | -0.17 | [-5.770, 4.789] | yes | no | not established |
| calls | CS/F | 0.36 | [-5.183, 1.694] | yes | no | not established |
| calls | CM/B | -0.23 | [-5.272, 6.562] | yes | no | not established |
| calls | CM/F | -0.18 | [-6.073, 0.648] | yes | no | not established |
| call_live_8 | AS/B | 0.14 | [-0.015, 0.030] | no | no | not established |
| call_live_8 | AS/F | 1.26 | [0.006, 1.008] | no | no | not established |
| call_live_8 | AM/B | 0.36 | [-0.017, 0.033] | no | no | not established |
| call_live_8 | AM/F | 0.99 | [-0.005, 0.061] | no | no | not established |
| call_live_8 | CS/B | 0.03 | [-0.033, 0.098] | no | no | not established |
| call_live_8 | CS/F | 0.41 | [-0.012, 0.191] | no | no | not established |
| call_live_8 | CM/B | 0.60 | [-0.005, 0.099] | no | no | not established |
| call_live_8 | CM/F | -0.49 | [-0.039, 0.093] | no | no | not established |
| call_live_12 | AS/B | -0.14 | [-0.060, 0.066] | no | no | not established |
| call_live_12 | AS/F | -0.76 | [-0.122, 0.033] | no | no | not established |
| call_live_12 | AM/B | -0.20 | [-0.071, 1.240] | no | no | not established |
| call_live_12 | AM/F | -0.62 | [-0.117, 0.154] | no | no | not established |
| call_live_12 | CS/B | -0.28 | [-0.087, 0.046] | no | no | not established |
| call_live_12 | CS/F | -0.31 | [-0.091, 0.045] | no | no | not established |
| call_live_12 | CM/B | -0.22 | [-0.078, 0.035] | no | no | not established |
| call_live_12 | CM/F | 0.45 | [-0.044, 0.467] | no | no | not established |

Configurations passing this screen against current stock Greedy: pressure_14/CS/F, pressure_14/CM/F. These are kernel/input-specific same-session observations requiring replication.

Forced mode passes the within-variant screen over Budgeted for pressure_6/all/sum, pressure_6/all/max, pressure_6/conflict/sum, pressure_6/conflict/max. This comparison can still leave both policies worse than Greedy.

Concrete findings from the completed run:

- pressure_14/CS/F: runtime median -5.56% relative to current Greedy; compilation 639.11 ms versus 21.96 ms. Screened break-even: 77495385 repeated kernel calls.

- pressure_14/CM/F: runtime median -6.63% relative to current Greedy; compilation 491.08 ms versus 21.96 ms. Screened break-even: 49385628 repeated kernel calls.

- pressure_28/AM/F: compilation 14.982 s versus Greedy 29.82 ms (502.4×). Search consumes 97.0% of median RA time; native split+spill actions consume 5.95 ms. Native LLVM splitting is not the principal compilation bottleneck in this case. Runtime median changes +0.95%.

- Native call-live spill traffic: Budgeted hybrid emits 2/2 Spill/Reload annotation sites for call_live_8 and 6/6 for call_live_12, matching current Greedy counts. Experiment 1 emitted 4/5 and 12/15. Its approximately 8–16% normalized runtime penalty disappears in the current Budgeted measurements (all differences are small); this is consistent with better native lowering, not evidence of search benefit.

- pressure_14/AS/F has a favorable -7.63% median, but its paired-mean interval [-19.86, 33.69] ns includes zero. The favorable median alone is not treated as reliable improvement.

Where established, break-even calls = additional median whole-translation-unit compilation seconds / median saving seconds per amortized kernel call. This is not a count of executable process launches. It assumes the fixed seed mix, n and repeated-call conditions persist; noisy/code-identical comparisons have no meaningful break-even.

Budget exhaustion, native machinery and heuristic limitations have separate evidence: Budgeted completion rates quantify truncation; Forced completes the same finite trees and reveals their decisions; split/spill phase timers quantify committed LLVM work; generated code/runtime quantify actual quality. Native splitting removes a coverage barrier and permits folding/rematerialization, but those mechanisms alone do not validate the search heuristic. The model does not speculate exact split products, native region outcomes or new copy chains. Costs also approximate first-use CSR reuse, copy breakage, rematerialization and normalized-density fallback tradeoffs. These errors can dominate even when search completes. More completed nodes are not automatically better allocation.

Other limitations: one X86-64-v3 Linux SysV host, 14 small scalar kernels with vectorization disabled, a fixed depth/beam/quiescence configuration, no full LLVM test-suite execution, no validation on other backends, and stronger eviction caps than all production Greedy emergency options. Native exact split boundaries are LLVM-driven. The LLVM compiler itself is not sanitizer-instrumented; sanitizers cover the independent policy libraries. Full general-purpose compatibility is not claimed. Failing unsupported allocation would be an explicit compile failure; process exhaustion would be incomplete, not whole-function fallback.

Recorded environment:

```text
Architecture:                            x86_64
CPU op-mode(s):                          32-bit, 64-bit
Address sizes:                           39 bits physical, 48 bits virtual
Byte Order:                              Little Endian
CPU(s):                                  20
On-line CPU(s) list:                     0-19
Vendor ID:                               GenuineIntel
Model name:                              13th Gen Intel(R) Core(TM) i5-13500HX
CPU family:                              6
Model:                                   191
Thread(s) per core:                      2
Core(s) per socket:                      14
Socket(s):                               1
Stepping:                                2
CPU(s) scaling MHz:                      24%
CPU max MHz:                             4700.0000
CPU min MHz:                             800.0000
BogoMIPS:                                5376.00
Flags:                                   fpu vme de pse tsc msr pae mce cx8 apic sep mtrr pge mca cmov pat pse36 clflush dts acpi mmx fxsr sse sse2 ss ht tm pbe syscall nx pdpe1gb rdtscp lm constant_tsc art arch_perfmon pebs bts rep_good nopl xtopology nonstop_tsc cpuid aperfmperf tsc_known_freq pni pclmulqdq dtes64 monitor ds_cpl vmx est tm2 ssse3 sdbg fma cx16 xtpr pdcm pcid sse4_1 sse4_2 x2apic movbe popcnt tsc_deadline_timer aes xsave avx f16c rdrand lahf_lm abm 3dnowprefetch cpuid_fault epb ssbd ibrs ibpb stibp ibrs_enhanced tpr_shadow flexpriority ept vpid ept_ad fsgsbase tsc_adjust bmi1 avx2 smep bmi2 erms invpcid rdseed adx smap clflushopt clwb intel_pt sha_ni xsaveopt xsavec xgetbv1 xsaves split_lock_detect user_shstk avx_vnni dtherm ida arat pln pts hwp hwp_notify hwp_act_window hwp_epp hwp_pkg_req hfi vnmi umip pku ospke waitpkg gfni vaes vpclmulqdq rdpid movdiri movdir64b fsrm md_clear serialize arch_lbr ibt flush_l1d arch_capabilities
Virtualization:                          VT-x
L1d cache:                               544 KiB (14 instances)
L1i cache:                               704 KiB (14 instances)
L2 cache:                                11.5 MiB (8 instances)
L3 cache:                                24 MiB (1 instance)
NUMA node(s):                            1
NUMA node0 CPU(s):                       0-19
Vulnerability Gather data sampling:      Not affected
Vulnerability Ghostwrite:                Not affected
Vulnerability Indirect target selection: Not affected
Vulnerability Itlb multihit:             Not affected
Vulnerability L1tf:                      Not affected
Vulnerability Mds:                       Not affected
Vulnerability Meltdown:                  Not affected
Vulnerability Mmio stale data:           Not affected
Vulnerability Old microcode:             Not affected
Vulnerability Reg file data sampling:    Mitigation; Clear Register File
Vulnerability Retbleed:                  Not affected
Vulnerability Spec rstack overflow:      Not affected
Vulnerability Spec store bypass:         Mitigation; Speculative Store Bypass disabled via prctl
Vulnerability Spectre v1:                Mitigation; usercopy/swapgs barriers and __user pointer sanitization
Vulnerability Spectre v2:                Mitigation; Enhanced / Automatic IBRS; IBPB conditional; PBRSB-eIBRS SW sequence; BHI BHI_DIS_S
Vulnerability Srbds:                     Not affected
Vulnerability Tsa:                       Not affected
Vulnerability Tsx async abort:           Not affected
Vulnerability Vmscape:                   Mitigation; IBPB before exit to userspace

Linux nevzat-predatorphn1671 7.0.0-43-generic #43-Ubuntu SMP PREEMPT_DYNAMIC Fri Oct 23 13:25:25 UTC 2026 x86_64 GNU/Linux

PRETTY_NAME="Ubuntu 26.04.1 LTS"
NAME="Ubuntu"
VERSION_ID="26.04"
VERSION="26.04.1 LTS (Resolute Raccoon)"
VERSION_CODENAME=resolute
ID=ubuntu
ID_LIKE=debian
HOME_URL="https://www.ubuntu.com/"
SUPPORT_URL="https://help.ubuntu.com/"
BUG_REPORT_URL="https://bugs.launchpad.net/ubuntu/"
PRIVACY_POLICY_URL="https://www.ubuntu.com/legal/terms-and-policies/privacy-policy"
UBUNTU_CODENAME=resolute
LOGO=ubuntu-logo
```

Governor: {'powersave': 20}. Turbo and current frequencies are observed rather than forced; per-round snapshots include clocks/thermals. Logical CPU 0 affinity is fixed. No LLVM build or other benchmark compile runs concurrently with the measurements; unrelated OS/SMT activity and frequency drift remain uncontrolled. The main experiment uses one compile or executable at a time.

Optional report-emission overhead probe (five sequential observations per cell, ms):
| Policy | Report off median | Compact report median | Difference |
|---|---|---|---|
| all_sum_budgeted | 14.092 | 17.012 | 2.920 |
| all_sum_forced | 12.839 | 16.124 | 3.285 |
| all_max_budgeted | 13.163 | 16.723 | 3.560 |
| all_max_forced | 13.187 | 15.635 | 2.448 |
| conflict_sum_budgeted | 12.683 | 15.682 | 2.998 |
| conflict_sum_forced | 13.094 | 15.076 | 1.982 |
| conflict_max_budgeted | 13.416 | 15.880 | 2.463 |
| conflict_max_forced | 13.427 | 15.996 | 2.569 |

This probe does not isolate always-on chess counters/timers or all LLVM ftime-trace/statistics overhead. Negative differences are noise. Main tables report the measured instrumented costs without subtracting hypothetical overhead. `tables/summary.csv` includes full median/mean/min/max/SD/IQR for compilation, RA, search, snapshots, native split/spill time, RSS and runtime.

All 126 configurations completed all five compile and 12 recorded runtime samples. No external process-limit, compilation or correctness failure occurred in the final benchmark. The earlier producer-metadata identity failure remains preserved as described above.

## H. Reproducibility and artifacts

Base repository revision: `91cb6cade2d4c17106167148bb79a3bd62851d6f`, after `f535a92`. Branch: `codex/chess-llvm-hybrid-search`. Packaged implementation revision: `bdda37b6e80ed795fc643d6aa4d2f6d9ce93e58a`. Raw runs record their pre-delivery Git HEAD; exact tested source/binary hashes resolve the uncommitted implementation during measurement. LLVM upstream revision is `3623fe661ae35c6c80ac221f14d85be76aa870f1`, tag `llvmorg-21.1.0`; archive SHA-256 `fba0618cf8de48ec05880c446edd756a2669157eab9d29949e971c77da10275f`. `llvm-21.1.0-hybrid.patch` is self-contained against the official archive, including both retained historical adapters and the hybrid hook/engine.

Selected run: `runs/1795257609757371853`. It contains every raw observation, exact command, assembly, disassembly, LLVM statistics, resource/decision trace, sizes, code hashes, environment snapshot and process-limit record. Objects/executables/detailed trace files remain in `build/hybrid-experiments/1795257609757371853`; all source, seeds and analysis inputs are saved here. Raw `.jsonl` files are append-only. Fresh runs use unique directories and completed-run pointers; incomplete evidence is never overwritten. CSV tables under `tables/` include all raw timings, descriptive summaries, Forced/Budgeted and Sum/Max comparisons, Experiment 1 comparisons, exact code equivalence, LLVM statistics and per-decision actions.

Build prerequisites: Python 3, GCC, CMake, Ninja, lld, GNU binutils/time and curl on an X86-64-v3-capable Linux host. From the repository root:

```sh
# Hash-verify/reuse stock tools, overlay pinned LLVM and build with -j2.
python3 -B native/experiments/llvm_hybrid_search/tools/build.py
# Or build stock from the pinned archive first, then the hybrid overlay:
python3 -B native/experiments/llvm_hybrid_search/tools/build.py --fresh-stock

python3 -B -m unittest discover -s tests -v
cmake -S native -B build/native -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/native -j2
ctest --test-dir build/native --output-on-failure
cmake -S native/hybrid -B build/hybrid-core -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/hybrid-core -j2
ctest --test-dir build/hybrid-core --output-on-failure
python3 -B native/experiments/llvm_hybrid_search/tools/legacy_tests.py --producer-neutral
python3 -B native/experiments/llvm_hybrid_search/tools/validate.py
python3 -B native/experiments/llvm_hybrid_search/tools/extra_tests.py

cmake -S native/hybrid -B build/hybrid-sanitize -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_CXX_FLAGS="-fsanitize=address,undefined -fno-omit-frame-pointer"
cmake --build build/hybrid-sanitize -j2
ASAN_OPTIONS=detect_leaks=0 ctest --test-dir build/hybrid-sanitize --output-on-failure
# Also configure/run retained policy sanitizer tests before benchmarking.
cmake -S native -B build/native-sanitize -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_CXX_FLAGS="-fsanitize=address,undefined -fno-omit-frame-pointer"
cmake --build build/native-sanitize -j2
ASAN_OPTIONS=detect_leaks=0 ctest --test-dir build/native-sanitize --output-on-failure

# After all builds/tests finish; one process at a time.
python3 -B native/experiments/llvm_hybrid_search/tools/benchmark.py --cpu 0 --compile-samples 5 --runtime-samples 12 --warmups 2 --process-limit 180
python3 -B native/experiments/llvm_hybrid_search/tools/provenance.py
python3 -B native/experiments/llvm_hybrid_search/tools/analyze.py
python3 -B native/experiments/llvm_hybrid_search/tools/check_artifacts.py
```

The current build reuses Experiment 1’s source archive/cache and preserved stock binaries, verifying their hashes; historical repository files are unchanged. The builder restores upstream integration files before applying overlays. Fresh-stock mode uses the same pinned historical stock builder, then reapplies the hybrid overlay. Release/assertions, X86/Clang, lld and exact cache/compiler options are preserved in `build.json`. An enclosing simulator Git revision can alter only the producer label on rebuild; binary hashes should be regenerated through validation. To reproduce Experiment 1 itself, check out `91cb6ca` or use its preserved patch; no Experiment 1 result-generation script is invoked here.

If interrupted, retain the incomplete directory and rerun benchmark.py for a new complete experiment, then regenerate tables. For a validation run whose entire executable matrix finished but postchecks were interrupted, `validate.py --resume validation/<timestamp>` verifies binary/source hashes, retains all rows and reruns postchecks. Compilation limits kill the process group; incomplete configurations are labeled separately. No timeout hit is converted to budget fallback or a timing estimate.
