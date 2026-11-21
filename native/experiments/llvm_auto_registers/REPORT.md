# Target-aware chess allocation in LLVM 21.1.0

This is a completed, reproducible experiment on a bounded X86 subset. All four policies obtain per-virtual-register resources from LLVM without a manual K in the primary experiment. Whole-function Greedy fallback remains necessary at saturated instruction sites. These functions are measured and labeled as fallback, never counted as chess allocation. No primary configuration clears the conservative runtime-saving screen; successful unrestricted spill workloads are approximately 8–16% slower than Greedy. Conflict-triggered allocation usually reduces search/compilation cost, while general spill integration remains incomplete.

## A. Implementation changes

`native/llvm/ChessAuto.cpp` is a separate, opt-in whole-function hook in RAGreedy. The historical adapter and CHESSRA1 compatibility path remain available. `AllocationOrder::create` supplies each value’s target allocation order, hints and hard-hint constraints; reserved registers and unsupported operand subregisters are filtered. LiveRegMatrix rejects fixed-regunit interference and call regmasks for the entire original range. Actual LiveIntervals construct interference edges. TRI register-unit aliases are used even when two candidates have different names or dense IDs. There is no common-pool intersection. A private policy snapshot owns speculative assignments; only a validated complete result/lowering plan updates LLVM.

The historical span > 2K priority threshold becomes span > 2×individual independent candidate capacity, with a floor of one. Capacity is a deterministic greedy nonaliasing subset of that value’s legal candidates, not a manufacturer count or a global union size. Multi-block/multi-definition density and spill penalties use distinct machine definition/read sites weighted by MachineBlockFrequencyInfo, over an inclusive layout span. Layout span is still a heuristic, not a dynamic live-range length. The frozen historical path retains its original K, numeric semantics and work ledger. Target mode disables color symmetry reduction because per-value orders and aliases do not imply interchangeable colors.

Conflict variants assign the first legal noninterfering candidate immediately, without invoking search when one exists. All variants invoke bounded lookahead even with a free candidate, including voluntary spill and strict-density eviction actions. Beam width 3, depth 2, scheduled quiescence depth 2, global work budget 100,000 and decision budget 10,000 are identical across four policies. Exhaustion uses the retained deterministic density-aware internal fallback. An internal fallback decision is distinct from whole-function delegation to LLVM. Logical work is a search limit only; reported performance uses elapsed seconds.

Spill lowering permanently withholds **zero** physical registers. Each spilled operand gets an instruction-local class-legal temporary chosen against fixed operands, regmasks, original physical-unit liveness, live final assignments and other temporaries. LLVM provides VRM stack slots, target load/store insertion, SlotIndexes, conservative LiveStacks and normal VirtRegRewriter/ABI frame lowering. Physical regunit ranges touched by inserted instructions are rebuilt with LiveIntervalCalc and ABI live-in definitions. No InlineSpiller splitting, occupied-register scavenging, rematerialization or memory-operand folding is implemented. Missing safe temporaries, selected spill subregister/undef operands, excessive alignment and other unsupported constructs delegate before any experimental allocation mutation. This is whole-range spilling, not production Greedy’s general spill machinery.

## B. Correctness and validation

| Gate | Observed result |
|---|---|
| Python suite | 102 passed; original sources and frozen results unchanged |
| Native CTest | 5 passed, including full frozen/differential/numeric/oracle checks and new target tests |
| ASan + UBSan | 5 CTest targets passed; leak detection disabled for this sandbox run |
| Historical LLVM adapter | 106 commands passed before generalization |
| New executable matrix | 238/238 passed; 14 workloads × (5 unrestricted + 12 restricted configurations) |
| Additional integration | 73 commands passed: retained C/C++, 3 upstream compiler regressions, 3 generated MIR inputs |
| LLVM verification | -verify-machineinstrs and -verify-regalloc enabled for correctness compiles |
| Determinism | Repeated object bytes identical for all chess workload/configuration pairs |
| Baseline identity | Stock vs disabled-mode chain object identical; every wholly delegated corpus object equals stock |
| Zero-budget test | Verified internal fallback occurs; no invalid experimental state committed |
| Timed executable checks | Every recorded execution validates reference outputs and a batch checksum |

New core tests cover distinct per-value sets, alias/unit interference including nontransitive overlap, class legality, transaction rollback, multiple-victim eviction, free-register trigger semantics, all-decisions free-position eviction, empty candidate sets, local capacity and budgets. The new matrix covers integer and vector-register classes, loops, multiple blocks, repeated operands, calls and real stack spills. Three upstream CodeGen tests are compiler regressions, not a run of the external LLVM test-suite benchmark collection. No full LLVM suite compatibility claim is made.

Failed development attempts are retained under `history/`: 26 restricted cases first exposed incorrect physical regunit rebuilding (missing ABI live-in definitions); a subsequent attempt to accept empty undef intervals exposed 16 verifier/assert failures. Both defects were fixed before the final matrix and before the final timed runs. No final correctness/compilation failures occurred. The earlier short-batch 12-workload primary run is retained as pilot evidence; the selected final primary/ablation paths below contain the complete 14-workload experiment.

## C. Unrestricted LLVM results

G = stock Greedy; AS/AM = Chess All/Sum or Max; CS/CM = Chess Conflict/Sum or Max. NS = experimental allocation without spills; SP = experimental allocation with spills; F = complete Greedy fallback; G = baseline. F rows include attempted search overhead, but final code and spills come from Greedy. All flags and target resources are equivalent; no K restriction or scratch reservation is applied.

Five sequential randomized/interleaved compilation samples and 12 recorded runtime samples follow two warmup rounds per configuration. Runtime batches are calibrated from three stock-only pilot executions to roughly 50 ms and then held identical across policies and modes. Compilation wall time includes the driver/process and GNU time wrapper, front end, optimization, code generation, instrumentation and object emission; linking is excluded. RA time is the same ftime-trace RunPass boundary (Greedy Register Allocator) for both stock and modified tools, including the experimental hook. Search time is instrumented steady-clock time inside selection, excluding candidate extraction/lowering.

Compilation/coverage/code table (times are medians in milliseconds; RSS is peak compiler resident memory in MiB; spill/reload markers are static assembly annotations):

| Workload | Policy | Status | Compile ms | RA ms | Search ms | RSS MiB | Exe bytes | Object bytes | Insts | Spill/Reload markers | Code=G |
|---|---|---|---|---|---|---|---|---|---|---|---|
| linear | G | G | 11.160 | 0.031 | 0.000 | 98.9 | 16416 | 1128 | 5 | 0/0 | yes |
| linear | AS | NS | 14.823 | 2.180 | 1.646 | 92.9 | 16416 | 1136 | 6 | 0/0 | no |
| linear | AM | NS | 14.118 | 2.125 | 1.617 | 93.1 | 16416 | 1136 | 6 | 0/0 | no |
| linear | CS | NS | 13.166 | 0.514 | 0.000 | 92.6 | 16416 | 1136 | 7 | 0/0 | no |
| linear | CM | NS | 12.649 | 0.512 | 0.000 | 93.0 | 16416 | 1136 | 7 | 0/0 | no |
| chain | G | G | 11.666 | 0.034 | 0.000 | 99.0 | 16416 | 1136 | 8 | 0/0 | yes |
| chain | AS | NS | 16.403 | 3.538 | 3.029 | 94.1 | 16416 | 1136 | 9 | 0/0 | no |
| chain | AM | NS | 16.758 | 3.566 | 3.071 | 94.0 | 16416 | 1136 | 9 | 0/0 | no |
| chain | CS | NS | 13.954 | 0.558 | 0.000 | 93.1 | 16416 | 1136 | 9 | 0/0 | no |
| chain | CM | NS | 13.105 | 0.523 | 0.000 | 93.2 | 16416 | 1136 | 9 | 0/0 | no |
| repeated | G | G | 11.215 | 0.030 | 0.000 | 99.0 | 16416 | 1128 | 5 | 0/0 | yes |
| repeated | AS | NS | 14.216 | 1.904 | 1.390 | 93.5 | 16416 | 1136 | 6 | 0/0 | no |
| repeated | AM | NS | 14.300 | 1.908 | 1.383 | 93.2 | 16416 | 1136 | 6 | 0/0 | no |
| repeated | CS | NS | 12.944 | 0.516 | 0.000 | 93.1 | 16416 | 1136 | 6 | 0/0 | no |
| repeated | CM | NS | 12.890 | 0.502 | 0.000 | 93.3 | 16416 | 1136 | 6 | 0/0 | no |
| memory | G | G | 11.242 | 0.032 | 0.000 | 99.3 | 16416 | 1144 | 9 | 0/0 | yes |
| memory | AS | NS | 17.716 | 4.386 | 3.816 | 94.7 | 16416 | 1152 | 12 | 0/0 | no |
| memory | AM | NS | 17.363 | 4.267 | 3.715 | 94.5 | 16416 | 1152 | 12 | 0/0 | no |
| memory | CS | NS | 13.817 | 0.485 | 0.000 | 93.6 | 16416 | 1152 | 13 | 0/0 | no |
| memory | CM | NS | 12.909 | 0.520 | 0.000 | 93.6 | 16416 | 1152 | 13 | 0/0 | no |
| pressure_6 | G | G | 16.534 | 0.161 | 0.000 | 100.5 | 16416 | 1568 | 116 | 4/2 | yes |
| pressure_6 | AS | F | 24.257 | 6.482 | 5.413 | 97.4 | 16416 | 1568 | 116 | 4/2 | yes |
| pressure_6 | AM | F | 24.171 | 6.462 | 5.380 | 97.4 | 16416 | 1568 | 116 | 4/2 | yes |
| pressure_6 | CS | F | 21.752 | 3.354 | 2.156 | 97.3 | 16416 | 1568 | 116 | 4/2 | yes |
| pressure_6 | CM | F | 21.154 | 3.429 | 2.222 | 97.2 | 16416 | 1568 | 116 | 4/2 | yes |
| pressure_14 | G | G | 20.372 | 0.850 | 0.000 | 100.7 | 16424 | 2176 | 253 | 27/28 | yes |
| pressure_14 | AS | F | 30.647 | 9.704 | 6.760 | 97.0 | 16424 | 2176 | 253 | 27/28 | yes |
| pressure_14 | AM | F | 30.922 | 9.534 | 6.632 | 97.5 | 16424 | 2176 | 253 | 27/28 | yes |
| pressure_14 | CS | F | 30.157 | 9.211 | 6.170 | 97.3 | 16424 | 2176 | 253 | 27/28 | yes |
| pressure_14 | CM | F | 30.934 | 9.525 | 6.259 | 97.0 | 16424 | 2176 | 253 | 27/28 | yes |
| pressure_28 | G | G | 28.352 | 2.376 | 0.000 | 102.8 | 20520 | 3624 | 553 | 106/99 | yes |
| pressure_28 | AS | F | 50.912 | 23.398 | 14.331 | 97.6 | 20520 | 3624 | 553 | 106/99 | yes |
| pressure_28 | AM | F | 50.100 | 23.139 | 14.077 | 98.1 | 20520 | 3624 | 553 | 106/99 | yes |
| pressure_28 | CS | F | 51.009 | 23.443 | 13.405 | 97.7 | 20520 | 3624 | 553 | 106/99 | yes |
| pressure_28 | CM | F | 51.033 | 23.235 | 13.467 | 97.4 | 20520 | 3624 | 553 | 106/99 | yes |
| staggered | G | G | 15.124 | 0.054 | 0.000 | 101.0 | 16416 | 1312 | 56 | 0/0 | yes |
| staggered | AS | NS | 22.573 | 5.731 | 5.090 | 97.0 | 16416 | 1320 | 59 | 0/0 | no |
| staggered | AM | NS | 21.954 | 5.745 | 5.076 | 96.2 | 16416 | 1320 | 59 | 0/0 | no |
| staggered | CS | NS | 17.097 | 0.741 | 0.000 | 95.8 | 16416 | 1320 | 59 | 0/0 | no |
| staggered | CM | NS | 17.669 | 0.783 | 0.000 | 95.9 | 16416 | 1320 | 59 | 0/0 | no |
| nested | G | G | 15.480 | 0.058 | 0.000 | 101.4 | 16416 | 1320 | 58 | 0/0 | yes |
| nested | AS | NS | 22.805 | 5.951 | 5.180 | 97.4 | 16416 | 1336 | 62 | 0/0 | no |
| nested | AM | NS | 22.810 | 5.950 | 5.144 | 96.4 | 16416 | 1336 | 62 | 0/0 | no |
| nested | CS | NS | 17.269 | 0.837 | 0.000 | 95.8 | 16416 | 1336 | 62 | 0/0 | no |
| nested | CM | NS | 17.709 | 0.846 | 0.000 | 95.7 | 16416 | 1336 | 62 | 0/0 | no |
| branches | G | G | 15.897 | 0.056 | 0.000 | 101.4 | 16416 | 1352 | 74 | 0/0 | yes |
| branches | AS | NS | 22.808 | 5.718 | 5.090 | 96.7 | 16416 | 1368 | 80 | 0/0 | no |
| branches | AM | NS | 22.486 | 5.612 | 4.995 | 97.0 | 16416 | 1368 | 80 | 0/0 | no |
| branches | CS | NS | 17.397 | 0.690 | 0.000 | 95.9 | 16416 | 1368 | 80 | 0/0 | no |
| branches | CM | NS | 17.723 | 0.702 | 0.000 | 96.2 | 16416 | 1368 | 80 | 0/0 | no |
| mixed_classes | G | G | 15.489 | 0.062 | 0.000 | 100.5 | 16424 | 1800 | 69 | 0/0 | yes |
| mixed_classes | AS | NS | 21.855 | 5.399 | 4.633 | 96.9 | 16424 | 1816 | 72 | 0/0 | no |
| mixed_classes | AM | NS | 22.207 | 5.415 | 4.602 | 96.8 | 16424 | 1816 | 72 | 0/0 | no |
| mixed_classes | CS | NS | 17.281 | 0.859 | 0.000 | 96.6 | 16424 | 1816 | 72 | 0/0 | no |
| mixed_classes | CM | NS | 17.585 | 0.871 | 0.000 | 96.6 | 16424 | 1816 | 72 | 0/0 | no |
| calls | G | G | 13.617 | 0.050 | 0.000 | 100.4 | 16416 | 1376 | 35 | 0/0 | yes |
| calls | AS | NS | 19.287 | 4.542 | 3.984 | 95.6 | 16416 | 1360 | 34 | 0/0 | no |
| calls | AM | NS | 19.678 | 4.423 | 3.960 | 95.9 | 16416 | 1360 | 34 | 0/0 | no |
| calls | CS | NS | 15.358 | 0.544 | 0.000 | 95.9 | 16416 | 1376 | 35 | 0/0 | no |
| calls | CM | NS | 15.633 | 0.578 | 0.000 | 95.4 | 16416 | 1376 | 35 | 0/0 | no |
| call_live_8 | G | G | 13.699 | 0.148 | 0.000 | 99.5 | 16424 | 1520 | 65 | 2/2 | yes |
| call_live_8 | AS | SP | 19.944 | 5.282 | 4.552 | 95.3 | 16424 | 1560 | 74 | 4/5 | no |
| call_live_8 | AM | SP | 20.148 | 5.348 | 4.584 | 94.5 | 16424 | 1560 | 74 | 4/5 | no |
| call_live_8 | CS | SP | 17.603 | 2.558 | 1.800 | 94.8 | 16424 | 1560 | 74 | 4/5 | no |
| call_live_8 | CM | SP | 17.414 | 2.592 | 1.810 | 95.0 | 16424 | 1560 | 74 | 4/5 | no |
| call_live_12 | G | G | 14.033 | 0.203 | 0.000 | 98.8 | 16424 | 1656 | 97 | 6/6 | yes |
| call_live_12 | AS | SP | 20.969 | 5.982 | 5.114 | 94.9 | 16424 | 1752 | 116 | 12/15 | no |
| call_live_12 | AM | SP | 21.821 | 6.084 | 5.231 | 95.2 | 16424 | 1752 | 116 | 12/15 | no |
| call_live_12 | CS | SP | 20.288 | 5.343 | 4.392 | 95.1 | 16424 | 1752 | 116 | 12/15 | no |
| call_live_12 | CM | SP | 20.380 | 5.361 | 4.398 | 95.1 | 16424 | 1752 | 116 | 12/15 | no |

Runtime table: per-invocation batch averages in nanoseconds. An invocation is one kernel call with the recorded n and seed; these values include amortized harness loop/call cost, not process launch or setup. Δ is median chess minus median Greedy; speedup is Greedy/chess (below 1 means slowdown). All signs and small differences are retained.

| Workload | Policy | Median ns | Mean ns | Min ns | Max ns | SD ns | IQR ns | Δ ns | Δ % | Speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| linear | G | 0.578 | 0.581 | 0.567 | 0.604 | 0.012 | 0.009 | 0.000 | 0.00 | 1.0000 |
| linear | AS | 0.591 | 0.592 | 0.581 | 0.606 | 0.008 | 0.012 | 0.013 | 2.28 | 0.9778 |
| linear | AM | 0.591 | 0.594 | 0.581 | 0.629 | 0.013 | 0.014 | 0.013 | 2.33 | 0.9773 |
| linear | CS | 0.657 | 0.659 | 0.648 | 0.692 | 0.012 | 0.009 | 0.080 | 13.77 | 0.8790 |
| linear | CM | 0.654 | 0.660 | 0.648 | 0.714 | 0.018 | 0.008 | 0.076 | 13.15 | 0.8838 |
| chain | G | 0.655 | 0.657 | 0.646 | 0.672 | 0.009 | 0.014 | 0.000 | 0.00 | 1.0000 |
| chain | AS | 0.732 | 0.733 | 0.722 | 0.765 | 0.011 | 0.008 | 0.077 | 11.79 | 0.8946 |
| chain | AM | 0.728 | 0.730 | 0.722 | 0.758 | 0.010 | 0.005 | 0.073 | 11.19 | 0.8994 |
| chain | CS | 0.727 | 0.761 | 0.722 | 1.112 | 0.111 | 0.012 | 0.072 | 11.00 | 0.9009 |
| chain | CM | 0.731 | 0.732 | 0.721 | 0.742 | 0.007 | 0.012 | 0.076 | 11.64 | 0.8957 |
| repeated | G | 0.576 | 0.580 | 0.571 | 0.600 | 0.009 | 0.011 | 0.000 | 0.00 | 1.0000 |
| repeated | AS | 0.589 | 0.588 | 0.576 | 0.601 | 0.008 | 0.012 | 0.013 | 2.20 | 0.9784 |
| repeated | AM | 0.585 | 0.588 | 0.579 | 0.604 | 0.009 | 0.008 | 0.009 | 1.61 | 0.9842 |
| repeated | CS | 0.585 | 0.587 | 0.580 | 0.597 | 0.006 | 0.008 | 0.009 | 1.53 | 0.9849 |
| repeated | CM | 0.590 | 0.593 | 0.582 | 0.613 | 0.010 | 0.017 | 0.014 | 2.52 | 0.9755 |
| memory | G | 0.730 | 0.737 | 0.725 | 0.779 | 0.016 | 0.012 | 0.000 | 0.00 | 1.0000 |
| memory | AS | 0.805 | 0.806 | 0.796 | 0.822 | 0.008 | 0.011 | 0.074 | 10.16 | 0.9078 |
| memory | AM | 0.806 | 0.810 | 0.796 | 0.842 | 0.016 | 0.016 | 0.076 | 10.37 | 0.9060 |
| memory | CS | 0.877 | 0.877 | 0.862 | 0.888 | 0.007 | 0.009 | 0.147 | 20.07 | 0.8329 |
| memory | CM | 0.873 | 0.877 | 0.864 | 0.901 | 0.011 | 0.010 | 0.142 | 19.49 | 0.8369 |
| pressure_6 | G | 82.064 | 82.480 | 81.338 | 84.892 | 1.022 | 0.748 | 0.000 | 0.00 | 1.0000 |
| pressure_6 | AS | 81.658 | 81.662 | 80.897 | 82.479 | 0.475 | 0.587 | -0.406 | -0.49 | 1.0050 |
| pressure_6 | AM | 81.908 | 82.266 | 81.011 | 85.889 | 1.325 | 0.804 | -0.156 | -0.19 | 1.0019 |
| pressure_6 | CS | 82.242 | 82.263 | 80.825 | 85.153 | 1.308 | 1.491 | 0.177 | 0.22 | 0.9978 |
| pressure_6 | CM | 82.261 | 82.240 | 81.510 | 83.020 | 0.488 | 0.550 | 0.197 | 0.24 | 0.9976 |
| pressure_14 | G | 144.446 | 144.746 | 141.867 | 148.622 | 1.905 | 1.845 | 0.000 | 0.00 | 1.0000 |
| pressure_14 | AS | 145.883 | 145.428 | 141.832 | 149.451 | 2.494 | 4.171 | 1.437 | 0.99 | 0.9902 |
| pressure_14 | AM | 143.698 | 144.747 | 142.122 | 154.284 | 3.254 | 2.212 | -0.748 | -0.52 | 1.0052 |
| pressure_14 | CS | 144.459 | 144.599 | 142.786 | 145.938 | 1.047 | 1.671 | 0.013 | 0.01 | 0.9999 |
| pressure_14 | CM | 144.701 | 145.370 | 143.092 | 154.237 | 2.994 | 1.233 | 0.255 | 0.18 | 0.9982 |
| pressure_28 | G | 305.247 | 307.127 | 303.300 | 317.536 | 4.227 | 4.632 | 0.000 | 0.00 | 1.0000 |
| pressure_28 | AS | 307.847 | 307.464 | 302.994 | 312.006 | 3.141 | 4.949 | 2.600 | 0.85 | 0.9916 |
| pressure_28 | AM | 306.882 | 307.015 | 302.893 | 312.880 | 3.627 | 5.949 | 1.635 | 0.54 | 0.9947 |
| pressure_28 | CS | 307.893 | 308.397 | 302.308 | 321.981 | 5.584 | 5.949 | 2.647 | 0.87 | 0.9914 |
| pressure_28 | CM | 307.127 | 307.199 | 302.926 | 310.917 | 2.796 | 4.998 | 1.880 | 0.62 | 0.9939 |
| staggered | G | 321.083 | 321.506 | 316.684 | 329.845 | 3.637 | 3.559 | 0.000 | 0.00 | 1.0000 |
| staggered | AS | 322.974 | 322.016 | 316.102 | 327.248 | 3.936 | 6.593 | 1.891 | 0.59 | 0.9941 |
| staggered | AM | 321.125 | 320.672 | 315.165 | 324.780 | 3.019 | 4.328 | 0.042 | 0.01 | 0.9999 |
| staggered | CS | 319.730 | 321.387 | 316.271 | 334.662 | 5.041 | 5.065 | -1.352 | -0.42 | 1.0042 |
| staggered | CM | 321.635 | 321.609 | 316.475 | 328.906 | 3.635 | 4.920 | 0.553 | 0.17 | 0.9983 |
| nested | G | 265.333 | 265.391 | 261.421 | 269.153 | 2.364 | 2.104 | 0.000 | 0.00 | 1.0000 |
| nested | AS | 261.002 | 261.963 | 258.181 | 269.950 | 3.449 | 2.081 | -4.331 | -1.63 | 1.0166 |
| nested | AM | 261.689 | 263.138 | 259.614 | 272.127 | 3.525 | 3.290 | -3.644 | -1.37 | 1.0139 |
| nested | CS | 263.406 | 263.956 | 260.132 | 269.761 | 2.944 | 3.664 | -1.927 | -0.73 | 1.0073 |
| nested | CM | 262.254 | 262.921 | 258.953 | 268.559 | 3.050 | 3.927 | -3.079 | -1.16 | 1.0117 |
| branches | G | 259.465 | 259.448 | 255.373 | 266.186 | 2.964 | 3.709 | 0.000 | 0.00 | 1.0000 |
| branches | AS | 258.195 | 259.490 | 255.541 | 263.942 | 3.211 | 5.483 | -1.269 | -0.49 | 1.0049 |
| branches | AM | 257.366 | 258.408 | 255.509 | 264.450 | 2.822 | 3.566 | -2.098 | -0.81 | 1.0082 |
| branches | CS | 257.735 | 258.601 | 255.304 | 265.695 | 2.917 | 2.650 | -1.729 | -0.67 | 1.0067 |
| branches | CM | 258.987 | 260.712 | 256.735 | 281.593 | 6.794 | 2.549 | -0.478 | -0.18 | 1.0018 |
| mixed_classes | G | 170.294 | 170.896 | 168.363 | 177.622 | 2.597 | 1.636 | 0.000 | 0.00 | 1.0000 |
| mixed_classes | AS | 169.270 | 169.549 | 167.673 | 172.876 | 1.511 | 1.603 | -1.023 | -0.60 | 1.0060 |
| mixed_classes | AM | 168.721 | 169.227 | 167.097 | 173.539 | 1.799 | 1.705 | -1.572 | -0.92 | 1.0093 |
| mixed_classes | CS | 168.299 | 168.797 | 167.105 | 173.948 | 2.005 | 2.071 | -1.994 | -1.17 | 1.0118 |
| mixed_classes | CM | 168.566 | 169.627 | 166.484 | 175.536 | 2.606 | 2.558 | -1.727 | -1.01 | 1.0102 |
| calls | G | 110.610 | 111.124 | 108.945 | 114.312 | 1.835 | 3.029 | 0.000 | 0.00 | 1.0000 |
| calls | AS | 111.114 | 111.633 | 110.146 | 115.248 | 1.616 | 1.016 | 0.504 | 0.46 | 0.9955 |
| calls | AM | 111.179 | 111.390 | 110.335 | 113.739 | 1.121 | 1.628 | 0.570 | 0.51 | 0.9949 |
| calls | CS | 110.176 | 110.194 | 108.570 | 112.759 | 1.247 | 1.355 | -0.434 | -0.39 | 1.0039 |
| calls | CM | 110.122 | 110.329 | 108.676 | 113.141 | 1.458 | 1.787 | -0.487 | -0.44 | 1.0044 |
| call_live_8 | G | 3.233 | 3.379 | 3.156 | 4.928 | 0.490 | 0.066 | 0.000 | 0.00 | 1.0000 |
| call_live_8 | AS | 3.499 | 3.514 | 3.462 | 3.582 | 0.045 | 0.062 | 0.266 | 8.23 | 0.9240 |
| call_live_8 | AM | 3.496 | 3.515 | 3.473 | 3.617 | 0.045 | 0.064 | 0.263 | 8.12 | 0.9249 |
| call_live_8 | CS | 3.506 | 3.521 | 3.468 | 3.608 | 0.047 | 0.072 | 0.273 | 8.45 | 0.9221 |
| call_live_8 | CM | 3.522 | 3.523 | 3.462 | 3.593 | 0.037 | 0.050 | 0.288 | 8.92 | 0.9181 |
| call_live_12 | G | 4.475 | 4.470 | 4.360 | 4.570 | 0.068 | 0.105 | 0.000 | 0.00 | 1.0000 |
| call_live_12 | AS | 5.142 | 5.164 | 5.114 | 5.258 | 0.052 | 0.064 | 0.666 | 14.89 | 0.8704 |
| call_live_12 | AM | 5.175 | 5.219 | 5.095 | 5.624 | 0.148 | 0.107 | 0.699 | 15.62 | 0.8649 |
| call_live_12 | CS | 5.170 | 5.266 | 5.122 | 6.231 | 0.308 | 0.089 | 0.695 | 15.53 | 0.8656 |
| call_live_12 | CM | 5.175 | 5.179 | 5.089 | 5.338 | 0.060 | 0.032 | 0.700 | 15.64 | 0.8647 |

Code analysis uses `.text` SHA-256 equality, assembly, relocated disassembly and size reports under each run/configuration. The same source defines the same external helper call targets in every configuration. Instruction counts are regenerated from mnemonic lines in disassembly, excluding relocation records (the initial collection’s provisional count included relocation lines). Annotation counts count compiler-labeled Spill/Reload sites, including folded stack operations; they exclude ordinary workload memory accesses and are not dynamic traffic or a count of all assembly loads/stores. Custom lowering counters below count inserted instructions before later machine optimization; they need not equal final annotation counts. Full LLVM regalloc counters, including Greedy spills, reloads, evictions, slots and split statistics, are in `tables/llvm-statistics.csv`.

## D. K-ablation results

These are **internal candidate-prefix sensitivity ablations**. Requested K=2/4/8 caps each original virtual register’s target legal order independently; some values have fewer legal registers. K=0 denotes unrestricted and reuses the primary observations. Temporaries may use other locally free class-legal registers and never consume a permanent reserved pool. Stock Greedy is not restricted equivalently, so no restricted-vs-Greedy performance claim or head-to-head percentage appears in this table. ΔU compares the same policy to its own unrestricted run. Full named sets, reserved registers, temporary candidate orders, actual local temporary choices and class/capacity metadata are saved per value in resource JSON and `tables/register-resources.csv`.

| Workload | Policy | K | Effective candidates min:max | Status | Compile ms | RA ms | Search ms | Median ns | Mean ns | Min ns | Max ns | SD ns | IQR ns | ΔU % | Object bytes | Spill/Reload markers |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| branches | AM | all | 13:15 | NS | 22.486 | 5.612 | 4.995 | 257.366 | 258.408 | 255.509 | 264.450 | 2.822 | 3.566 | 0.00 | 1368 | 0/0 |
| branches | AS | all | 13:15 | NS | 22.808 | 5.718 | 5.090 | 258.195 | 259.490 | 255.541 | 263.942 | 3.211 | 5.483 | 0.00 | 1368 | 0/0 |
| branches | CM | all | 13:15 | NS | 17.723 | 0.702 | 0.000 | 258.987 | 260.712 | 256.735 | 281.593 | 6.794 | 2.549 | 0.00 | 1368 | 0/0 |
| branches | CS | all | 13:15 | NS | 17.397 | 0.690 | 0.000 | 257.735 | 258.601 | 255.304 | 265.695 | 2.917 | 2.650 | 0.00 | 1368 | 0/0 |
| branches | AM | 2 | 2:2 | F | 20.591 | 3.648 | 2.944 | 257.099 | 258.707 | 254.662 | 267.397 | 4.306 | 4.757 | -0.10 | 1352 | 0/0 |
| branches | AS | 2 | 2:2 | F | 20.625 | 3.423 | 2.760 | 260.191 | 261.074 | 255.614 | 269.288 | 4.825 | 8.461 | 0.77 | 1352 | 0/0 |
| branches | CM | 2 | 2:2 | F | 19.505 | 2.398 | 1.747 | 258.307 | 259.295 | 254.074 | 265.495 | 3.844 | 5.745 | -0.26 | 1352 | 0/0 |
| branches | CS | 2 | 2:2 | F | 19.582 | 2.405 | 1.761 | 257.078 | 259.103 | 254.517 | 278.923 | 6.468 | 2.299 | -0.25 | 1352 | 0/0 |
| branches | AM | 4 | 4:4 | F | 22.785 | 5.583 | 4.970 | 259.632 | 259.419 | 254.103 | 264.983 | 4.123 | 7.055 | 0.88 | 1352 | 0/0 |
| branches | AS | 4 | 4:4 | F | 23.323 | 5.598 | 4.938 | 261.472 | 262.338 | 254.946 | 273.483 | 6.305 | 9.859 | 1.27 | 1352 | 0/0 |
| branches | CM | 4 | 4:4 | F | 19.481 | 2.275 | 1.624 | 259.362 | 261.497 | 254.650 | 284.106 | 8.177 | 7.554 | 0.14 | 1352 | 0/0 |
| branches | CS | 4 | 4:4 | F | 19.488 | 2.386 | 1.664 | 258.293 | 260.657 | 254.604 | 272.542 | 5.420 | 3.745 | 0.22 | 1352 | 0/0 |
| branches | AM | 8 | 8:8 | F | 23.365 | 5.819 | 5.195 | 263.788 | 261.895 | 253.651 | 268.827 | 4.569 | 6.765 | 2.50 | 1352 | 0/0 |
| branches | AS | 8 | 8:8 | F | 23.345 | 5.877 | 5.198 | 256.759 | 258.018 | 255.025 | 263.914 | 3.106 | 3.669 | -0.56 | 1352 | 0/0 |
| branches | CM | 8 | 8:8 | F | 19.193 | 2.160 | 1.466 | 257.559 | 259.324 | 255.157 | 271.558 | 4.909 | 5.542 | -0.55 | 1352 | 0/0 |
| branches | CS | 8 | 8:8 | F | 19.403 | 2.211 | 1.488 | 258.116 | 259.817 | 254.887 | 267.557 | 4.459 | 5.870 | 0.15 | 1352 | 0/0 |
| call_live_12 | AM | all | 6:15 | SP | 21.821 | 6.084 | 5.231 | 5.175 | 5.219 | 5.095 | 5.624 | 0.148 | 0.107 | 0.00 | 1752 | 12/15 |
| call_live_12 | AS | all | 6:15 | SP | 20.969 | 5.982 | 5.114 | 5.142 | 5.164 | 5.114 | 5.258 | 0.052 | 0.064 | 0.00 | 1752 | 12/15 |
| call_live_12 | CM | all | 6:15 | SP | 20.380 | 5.361 | 4.398 | 5.175 | 5.179 | 5.089 | 5.338 | 0.060 | 0.032 | 0.00 | 1752 | 12/15 |
| call_live_12 | CS | all | 6:15 | SP | 20.288 | 5.343 | 4.392 | 5.170 | 5.266 | 5.122 | 6.231 | 0.308 | 0.089 | 0.00 | 1752 | 12/15 |
| call_live_12 | AM | 2 | 2:2 | SP | 21.764 | 5.771 | 4.860 | 7.898 | 7.904 | 7.788 | 8.152 | 0.102 | 0.119 | 52.63 | 2032 | 41/52 |
| call_live_12 | AS | 2 | 2:2 | SP | 21.784 | 5.769 | 4.867 | 7.870 | 7.892 | 7.770 | 8.034 | 0.085 | 0.125 | 53.06 | 2032 | 40/53 |
| call_live_12 | CM | 2 | 2:2 | SP | 21.006 | 5.599 | 4.706 | 7.878 | 7.912 | 7.793 | 8.185 | 0.122 | 0.172 | 52.23 | 2032 | 41/52 |
| call_live_12 | CS | 2 | 2:2 | SP | 20.983 | 5.599 | 4.688 | 7.715 | 7.726 | 7.579 | 7.935 | 0.103 | 0.091 | 49.21 | 2016 | 39/50 |
| call_live_12 | AM | 4 | 4:4 | SP | 21.657 | 5.996 | 5.081 | 5.600 | 5.612 | 5.520 | 5.826 | 0.080 | 0.052 | 8.22 | 1800 | 21/26 |
| call_live_12 | AS | 4 | 4:4 | SP | 22.343 | 5.927 | 5.042 | 5.648 | 5.651 | 5.541 | 5.808 | 0.091 | 0.160 | 9.84 | 1800 | 21/26 |
| call_live_12 | CM | 4 | 4:4 | SP | 21.402 | 5.605 | 4.617 | 5.296 | 5.302 | 5.192 | 5.440 | 0.087 | 0.135 | 2.33 | 1760 | 17/22 |
| call_live_12 | CS | 4 | 4:4 | SP | 21.507 | 5.597 | 4.675 | 5.292 | 5.352 | 5.172 | 5.900 | 0.207 | 0.148 | 2.36 | 1760 | 17/22 |
| call_live_12 | AM | 8 | 6:8 | SP | 21.262 | 6.013 | 5.085 | 5.213 | 5.225 | 5.068 | 5.535 | 0.132 | 0.122 | 0.74 | 1752 | 12/15 |
| call_live_12 | AS | 8 | 6:8 | SP | 21.405 | 5.994 | 5.071 | 5.165 | 5.228 | 5.094 | 5.695 | 0.170 | 0.125 | 0.44 | 1752 | 12/15 |
| call_live_12 | CM | 8 | 6:8 | SP | 21.123 | 5.430 | 4.415 | 5.235 | 5.255 | 5.116 | 5.561 | 0.139 | 0.158 | 1.15 | 1752 | 12/15 |
| call_live_12 | CS | 8 | 6:8 | SP | 20.822 | 5.384 | 4.394 | 5.217 | 5.265 | 5.118 | 5.707 | 0.169 | 0.197 | 0.90 | 1752 | 12/15 |
| call_live_8 | AM | all | 6:15 | SP | 20.148 | 5.348 | 4.584 | 3.496 | 3.515 | 3.473 | 3.617 | 0.045 | 0.064 | 0.00 | 1560 | 4/5 |
| call_live_8 | AS | all | 6:15 | SP | 19.944 | 5.282 | 4.552 | 3.499 | 3.514 | 3.462 | 3.582 | 0.045 | 0.062 | 0.00 | 1560 | 4/5 |
| call_live_8 | CM | all | 6:15 | SP | 17.414 | 2.592 | 1.810 | 3.522 | 3.523 | 3.462 | 3.593 | 0.037 | 0.050 | 0.00 | 1560 | 4/5 |
| call_live_8 | CS | all | 6:15 | SP | 17.603 | 2.558 | 1.800 | 3.506 | 3.521 | 3.468 | 3.608 | 0.047 | 0.072 | 0.00 | 1560 | 4/5 |
| call_live_8 | AM | 2 | 2:2 | SP | 20.115 | 5.404 | 4.671 | 5.074 | 5.264 | 4.978 | 7.040 | 0.577 | 0.100 | 45.15 | 1744 | 24/31 |
| call_live_8 | AS | 2 | 2:2 | SP | 19.807 | 5.366 | 4.646 | 5.058 | 5.145 | 4.968 | 5.867 | 0.247 | 0.154 | 44.53 | 1744 | 24/31 |
| call_live_8 | CM | 2 | 2:2 | SP | 18.707 | 3.743 | 2.989 | 4.914 | 4.955 | 4.785 | 5.550 | 0.205 | 0.157 | 39.55 | 1728 | 23/30 |
| call_live_8 | CS | 2 | 2:2 | SP | 18.634 | 3.806 | 3.064 | 4.858 | 4.979 | 4.787 | 6.053 | 0.355 | 0.104 | 38.55 | 1728 | 23/30 |
| call_live_8 | AM | 4 | 4:4 | SP | 20.590 | 5.656 | 4.953 | 3.741 | 3.744 | 3.665 | 3.825 | 0.057 | 0.100 | 7.01 | 1584 | 8/11 |
| call_live_8 | AS | 4 | 4:4 | SP | 20.286 | 5.533 | 4.864 | 3.683 | 3.710 | 3.644 | 3.926 | 0.079 | 0.057 | 5.24 | 1584 | 8/11 |
| call_live_8 | CM | 4 | 4:4 | SP | 18.963 | 3.985 | 3.188 | 3.684 | 3.718 | 3.658 | 3.859 | 0.061 | 0.069 | 4.60 | 1584 | 8/11 |
| call_live_8 | CS | 4 | 4:4 | SP | 18.989 | 3.946 | 3.137 | 3.719 | 3.744 | 3.673 | 3.890 | 0.071 | 0.105 | 6.08 | 1584 | 8/11 |
| call_live_8 | AM | 8 | 6:8 | SP | 19.731 | 5.381 | 4.677 | 3.514 | 3.526 | 3.453 | 3.628 | 0.057 | 0.099 | 0.53 | 1560 | 4/5 |
| call_live_8 | AS | 8 | 6:8 | SP | 20.063 | 5.379 | 4.718 | 3.495 | 3.522 | 3.459 | 3.629 | 0.053 | 0.074 | -0.13 | 1560 | 4/5 |
| call_live_8 | CM | 8 | 6:8 | SP | 17.124 | 2.600 | 1.819 | 3.539 | 3.541 | 3.455 | 3.668 | 0.063 | 0.092 | 0.49 | 1560 | 4/5 |
| call_live_8 | CS | 8 | 6:8 | SP | 17.635 | 2.554 | 1.801 | 3.525 | 3.539 | 3.470 | 3.660 | 0.060 | 0.090 | 0.52 | 1560 | 4/5 |
| calls | AM | all | 6:15 | NS | 19.678 | 4.423 | 3.960 | 111.179 | 111.390 | 110.335 | 113.739 | 1.121 | 1.628 | 0.00 | 1360 | 0/0 |
| calls | AS | all | 6:15 | NS | 19.287 | 4.542 | 3.984 | 111.114 | 111.633 | 110.146 | 115.248 | 1.616 | 1.016 | 0.00 | 1360 | 0/0 |
| calls | CM | all | 6:15 | NS | 15.633 | 0.578 | 0.000 | 110.122 | 110.329 | 108.676 | 113.141 | 1.458 | 1.787 | 0.00 | 1376 | 0/0 |
| calls | CS | all | 6:15 | NS | 15.358 | 0.544 | 0.000 | 110.176 | 110.194 | 108.570 | 112.759 | 1.247 | 1.355 | 0.00 | 1376 | 0/0 |
| calls | AM | 2 | 2:2 | SP | 17.006 | 1.900 | 1.251 | 111.541 | 112.316 | 109.619 | 117.319 | 2.533 | 4.022 | 0.33 | 1408 | 5/9 |
| calls | AS | 2 | 2:2 | SP | 15.840 | 1.531 | 0.975 | 112.673 | 115.080 | 110.132 | 141.513 | 8.480 | 2.833 | 1.40 | 1408 | 5/9 |
| calls | CM | 2 | 2:2 | SP | 16.150 | 1.160 | 0.558 | 111.914 | 112.147 | 110.169 | 115.089 | 1.592 | 1.674 | 1.63 | 1408 | 5/9 |
| calls | CS | 2 | 2:2 | SP | 15.900 | 1.151 | 0.566 | 112.796 | 113.107 | 110.417 | 116.544 | 2.038 | 2.553 | 2.38 | 1408 | 5/9 |
| calls | AM | 4 | 4:4 | SP | 17.639 | 2.904 | 2.309 | 109.869 | 112.456 | 108.752 | 132.189 | 6.578 | 3.584 | -1.18 | 1376 | 1/3 |
| calls | AS | 4 | 4:4 | SP | 17.623 | 2.876 | 2.335 | 110.617 | 114.071 | 108.572 | 134.846 | 8.216 | 5.041 | -0.45 | 1376 | 1/3 |
| calls | CM | 4 | 4:4 | SP | 15.626 | 0.769 | 0.217 | 109.520 | 110.301 | 108.633 | 114.384 | 2.108 | 1.943 | -0.55 | 1376 | 1/2 |
| calls | CS | 4 | 4:4 | SP | 16.041 | 0.835 | 0.230 | 109.860 | 110.827 | 108.744 | 114.302 | 2.055 | 2.927 | -0.29 | 1376 | 1/2 |
| calls | AM | 8 | 6:8 | NS | 19.122 | 3.976 | 3.421 | 111.411 | 111.864 | 110.066 | 114.843 | 1.466 | 1.852 | 0.21 | 1360 | 0/0 |
| calls | AS | 8 | 6:8 | NS | 19.150 | 4.063 | 3.461 | 111.689 | 112.670 | 109.909 | 120.774 | 3.282 | 2.057 | 0.52 | 1360 | 0/0 |
| calls | CM | 8 | 6:8 | NS | 15.224 | 0.533 | 0.000 | 110.473 | 110.924 | 108.719 | 114.780 | 1.952 | 1.790 | 0.32 | 1376 | 0/0 |
| calls | CS | 8 | 6:8 | NS | 15.080 | 0.556 | 0.000 | 111.082 | 111.264 | 108.747 | 113.768 | 1.424 | 1.816 | 0.82 | 1376 | 0/0 |
| chain | AM | all | 13:15 | NS | 16.758 | 3.566 | 3.071 | 0.728 | 0.730 | 0.722 | 0.758 | 0.010 | 0.005 | 0.00 | 1136 | 0/0 |
| chain | AS | all | 13:15 | NS | 16.403 | 3.538 | 3.029 | 0.732 | 0.733 | 0.722 | 0.765 | 0.011 | 0.008 | 0.00 | 1136 | 0/0 |
| chain | CM | all | 13:15 | NS | 13.105 | 0.523 | 0.000 | 0.731 | 0.732 | 0.721 | 0.742 | 0.007 | 0.012 | 0.00 | 1136 | 0/0 |
| chain | CS | all | 13:15 | NS | 13.954 | 0.558 | 0.000 | 0.727 | 0.761 | 0.722 | 1.112 | 0.111 | 0.012 | 0.00 | 1136 | 0/0 |
| chain | AM | 2 | 2:2 | SP | 14.719 | 1.131 | 0.556 | 0.872 | 0.878 | 0.862 | 0.901 | 0.014 | 0.018 | 19.81 | 1152 | 1/1 |
| chain | AS | 2 | 2:2 | SP | 14.452 | 1.116 | 0.531 | 0.879 | 0.878 | 0.861 | 0.904 | 0.013 | 0.020 | 20.03 | 1152 | 1/1 |
| chain | CM | 2 | 2:2 | SP | 13.564 | 0.678 | 0.122 | 0.876 | 0.891 | 0.863 | 0.990 | 0.038 | 0.030 | 19.83 | 1152 | 1/1 |
| chain | CS | 2 | 2:2 | SP | 13.255 | 0.629 | 0.131 | 0.878 | 0.881 | 0.863 | 0.912 | 0.017 | 0.021 | 20.74 | 1152 | 1/1 |
| chain | AM | 4 | 4:4 | NS | 14.909 | 1.449 | 0.875 | 0.728 | 0.732 | 0.718 | 0.766 | 0.015 | 0.016 | -0.05 | 1136 | 0/0 |
| chain | AS | 4 | 4:4 | NS | 14.344 | 1.426 | 0.874 | 0.726 | 0.731 | 0.718 | 0.753 | 0.011 | 0.016 | -0.87 | 1136 | 0/0 |
| chain | CM | 4 | 4:4 | NS | 13.833 | 0.552 | 0.000 | 0.728 | 0.735 | 0.720 | 0.809 | 0.024 | 0.010 | -0.42 | 1136 | 0/0 |
| chain | CS | 4 | 4:4 | NS | 13.092 | 0.507 | 0.000 | 0.735 | 0.744 | 0.718 | 0.862 | 0.040 | 0.023 | 1.11 | 1136 | 0/0 |
| chain | AM | 8 | 8:8 | NS | 15.111 | 2.240 | 1.699 | 0.727 | 0.731 | 0.717 | 0.751 | 0.013 | 0.020 | -0.09 | 1136 | 0/0 |
| chain | AS | 8 | 8:8 | NS | 14.990 | 2.201 | 1.675 | 0.733 | 0.750 | 0.721 | 0.868 | 0.041 | 0.024 | 0.17 | 1136 | 0/0 |
| chain | CM | 8 | 8:8 | NS | 13.496 | 0.523 | 0.000 | 0.733 | 0.736 | 0.717 | 0.766 | 0.014 | 0.013 | 0.25 | 1136 | 0/0 |
| chain | CS | 8 | 8:8 | NS | 13.472 | 0.537 | 0.000 | 0.739 | 0.746 | 0.726 | 0.833 | 0.028 | 0.008 | 1.71 | 1136 | 0/0 |
| linear | AM | all | 13:15 | NS | 14.118 | 2.125 | 1.617 | 0.591 | 0.594 | 0.581 | 0.629 | 0.013 | 0.014 | 0.00 | 1136 | 0/0 |
| linear | AS | all | 13:15 | NS | 14.823 | 2.180 | 1.646 | 0.591 | 0.592 | 0.581 | 0.606 | 0.008 | 0.012 | 0.00 | 1136 | 0/0 |
| linear | CM | all | 13:15 | NS | 12.649 | 0.512 | 0.000 | 0.654 | 0.660 | 0.648 | 0.714 | 0.018 | 0.008 | 0.00 | 1136 | 0/0 |
| linear | CS | all | 13:15 | NS | 13.166 | 0.514 | 0.000 | 0.657 | 0.659 | 0.648 | 0.692 | 0.012 | 0.009 | 0.00 | 1136 | 0/0 |
| linear | AM | 2 | 2:2 | SP | 13.561 | 0.773 | 0.249 | 0.731 | 0.733 | 0.719 | 0.753 | 0.013 | 0.022 | 23.60 | 1144 | 1/1 |
| linear | AS | 2 | 2:2 | SP | 13.013 | 0.746 | 0.241 | 0.733 | 0.743 | 0.718 | 0.812 | 0.027 | 0.019 | 24.04 | 1144 | 1/1 |
| linear | CM | 2 | 2:2 | SP | 12.648 | 0.559 | 0.084 | 0.723 | 0.727 | 0.717 | 0.744 | 0.008 | 0.005 | 10.64 | 1144 | 1/1 |
| linear | CS | 2 | 2:2 | SP | 13.089 | 0.595 | 0.089 | 0.737 | 0.746 | 0.722 | 0.822 | 0.030 | 0.020 | 12.08 | 1144 | 1/1 |
| linear | AM | 4 | 4:4 | NS | 13.111 | 0.973 | 0.474 | 0.593 | 0.597 | 0.579 | 0.628 | 0.014 | 0.016 | 0.28 | 1136 | 0/0 |
| linear | AS | 4 | 4:4 | NS | 14.097 | 1.009 | 0.493 | 0.593 | 0.595 | 0.581 | 0.613 | 0.011 | 0.019 | 0.38 | 1136 | 0/0 |
| linear | CM | 4 | 4:4 | NS | 13.296 | 0.519 | 0.000 | 0.653 | 0.657 | 0.648 | 0.679 | 0.009 | 0.010 | -0.15 | 1136 | 0/0 |
| linear | CS | 4 | 4:4 | NS | 13.307 | 0.516 | 0.000 | 0.658 | 0.659 | 0.644 | 0.678 | 0.012 | 0.016 | 0.09 | 1136 | 0/0 |
| linear | AM | 8 | 8:8 | NS | 14.232 | 1.424 | 0.930 | 0.585 | 0.590 | 0.582 | 0.613 | 0.010 | 0.008 | -1.01 | 1136 | 0/0 |
| linear | AS | 8 | 8:8 | NS | 13.860 | 1.403 | 0.912 | 0.591 | 0.594 | 0.580 | 0.630 | 0.014 | 0.012 | 0.03 | 1136 | 0/0 |
| linear | CM | 8 | 8:8 | NS | 13.841 | 0.552 | 0.000 | 0.657 | 0.661 | 0.648 | 0.681 | 0.012 | 0.021 | 0.49 | 1136 | 0/0 |
| linear | CS | 8 | 8:8 | NS | 13.325 | 0.575 | 0.000 | 0.650 | 0.657 | 0.646 | 0.677 | 0.011 | 0.017 | -1.07 | 1136 | 0/0 |
| memory | AM | all | 13:15 | NS | 17.363 | 4.267 | 3.715 | 0.806 | 0.810 | 0.796 | 0.842 | 0.016 | 0.016 | 0.00 | 1152 | 0/0 |
| memory | AS | all | 13:15 | NS | 17.716 | 4.386 | 3.816 | 0.805 | 0.806 | 0.796 | 0.822 | 0.008 | 0.011 | 0.00 | 1152 | 0/0 |
| memory | CM | all | 13:15 | NS | 12.909 | 0.520 | 0.000 | 0.873 | 0.877 | 0.864 | 0.901 | 0.011 | 0.010 | 0.00 | 1152 | 0/0 |
| memory | CS | all | 13:15 | NS | 13.817 | 0.485 | 0.000 | 0.877 | 0.877 | 0.862 | 0.888 | 0.007 | 0.009 | 0.00 | 1152 | 0/0 |
| memory | AM | 2 | 2:2 | SP | 14.378 | 1.400 | 0.799 | 1.225 | 1.310 | 1.192 | 1.683 | 0.181 | 0.110 | 51.96 | 1200 | 3/7 |
| memory | AS | 2 | 2:2 | SP | 14.342 | 1.266 | 0.755 | 1.205 | 1.215 | 1.194 | 1.259 | 0.022 | 0.035 | 49.77 | 1200 | 3/7 |
| memory | CM | 2 | 2:2 | SP | 13.794 | 0.844 | 0.280 | 1.200 | 1.206 | 1.188 | 1.238 | 0.017 | 0.018 | 37.53 | 1200 | 3/7 |
| memory | CS | 2 | 2:2 | SP | 14.246 | 0.886 | 0.284 | 1.204 | 1.208 | 1.188 | 1.237 | 0.016 | 0.015 | 37.25 | 1200 | 3/7 |
| memory | AM | 4 | 4:4 | SP | 14.437 | 2.166 | 1.653 | 0.877 | 0.882 | 0.865 | 0.915 | 0.017 | 0.026 | 8.83 | 1160 | 1/1 |
| memory | AS | 4 | 4:4 | SP | 15.154 | 2.101 | 1.610 | 0.872 | 0.882 | 0.862 | 0.912 | 0.020 | 0.040 | 8.36 | 1160 | 1/1 |
| memory | CM | 4 | 4:4 | NS | 14.086 | 0.780 | 0.208 | 0.797 | 0.812 | 0.791 | 0.849 | 0.022 | 0.036 | -8.69 | 1152 | 0/0 |
| memory | CS | 4 | 4:4 | NS | 13.353 | 0.747 | 0.213 | 0.811 | 0.813 | 0.791 | 0.841 | 0.015 | 0.016 | -7.54 | 1152 | 0/0 |
| memory | AM | 8 | 8:8 | NS | 17.234 | 4.127 | 3.539 | 0.734 | 0.735 | 0.718 | 0.757 | 0.013 | 0.024 | -8.98 | 1144 | 0/0 |
| memory | AS | 8 | 8:8 | NS | 17.742 | 4.026 | 3.436 | 0.728 | 0.740 | 0.721 | 0.802 | 0.024 | 0.022 | -9.54 | 1144 | 0/0 |
| memory | CM | 8 | 8:8 | NS | 13.465 | 0.531 | 0.000 | 0.873 | 0.883 | 0.862 | 0.936 | 0.023 | 0.020 | 0.01 | 1152 | 0/0 |
| memory | CS | 8 | 8:8 | NS | 13.717 | 0.563 | 0.000 | 0.868 | 0.878 | 0.861 | 0.941 | 0.024 | 0.012 | -1.03 | 1152 | 0/0 |
| mixed_classes | AM | all | 13:16 | NS | 22.207 | 5.415 | 4.602 | 168.721 | 169.227 | 167.097 | 173.539 | 1.799 | 1.705 | 0.00 | 1816 | 0/0 |
| mixed_classes | AS | all | 13:16 | NS | 21.855 | 5.399 | 4.633 | 169.270 | 169.549 | 167.673 | 172.876 | 1.511 | 1.603 | 0.00 | 1816 | 0/0 |
| mixed_classes | CM | all | 13:16 | NS | 17.585 | 0.871 | 0.000 | 168.566 | 169.627 | 166.484 | 175.536 | 2.606 | 2.558 | 0.00 | 1816 | 0/0 |
| mixed_classes | CS | all | 13:16 | NS | 17.281 | 0.859 | 0.000 | 168.299 | 168.797 | 167.105 | 173.948 | 2.005 | 2.071 | 0.00 | 1816 | 0/0 |
| mixed_classes | AM | 2 | 2:2 | F | 22.950 | 5.667 | 4.924 | 170.836 | 171.359 | 168.959 | 177.098 | 2.708 | 2.306 | 1.25 | 1800 | 0/0 |
| mixed_classes | AS | 2 | 2:2 | F | 22.062 | 5.441 | 4.674 | 170.206 | 171.623 | 168.414 | 179.662 | 3.667 | 3.971 | 0.55 | 1800 | 0/0 |
| mixed_classes | CM | 2 | 2:2 | F | 22.164 | 5.523 | 4.689 | 169.767 | 171.072 | 168.254 | 177.055 | 2.969 | 3.155 | 0.71 | 1800 | 0/0 |
| mixed_classes | CS | 2 | 2:2 | F | 20.864 | 4.779 | 3.981 | 170.811 | 170.944 | 168.016 | 175.862 | 2.541 | 3.061 | 1.49 | 1800 | 0/0 |
| mixed_classes | AM | 4 | 4:4 | F | 21.996 | 5.627 | 4.858 | 171.766 | 173.076 | 168.295 | 182.220 | 4.864 | 6.139 | 1.80 | 1800 | 0/0 |
| mixed_classes | AS | 4 | 4:4 | F | 23.197 | 5.721 | 4.959 | 171.320 | 171.442 | 167.985 | 175.708 | 2.659 | 3.737 | 1.21 | 1800 | 0/0 |
| mixed_classes | CM | 4 | 4:4 | F | 20.222 | 3.357 | 2.526 | 171.272 | 172.042 | 167.760 | 175.792 | 2.831 | 4.642 | 1.61 | 1800 | 0/0 |
| mixed_classes | CS | 4 | 4:4 | F | 20.048 | 3.312 | 2.527 | 171.667 | 173.826 | 168.535 | 193.004 | 6.766 | 5.572 | 2.00 | 1800 | 0/0 |
| mixed_classes | AM | 8 | 8:8 | NS | 22.550 | 5.422 | 4.598 | 169.659 | 170.382 | 166.662 | 175.773 | 2.927 | 4.570 | 0.56 | 1816 | 0/0 |
| mixed_classes | AS | 8 | 8:8 | NS | 22.600 | 5.402 | 4.620 | 168.726 | 169.263 | 166.584 | 174.234 | 2.385 | 3.205 | -0.32 | 1816 | 0/0 |
| mixed_classes | CM | 8 | 8:8 | NS | 17.862 | 0.844 | 0.000 | 168.848 | 169.517 | 166.695 | 174.907 | 2.583 | 2.481 | 0.17 | 1816 | 0/0 |
| mixed_classes | CS | 8 | 8:8 | NS | 17.630 | 0.863 | 0.000 | 170.517 | 170.816 | 167.708 | 173.940 | 2.039 | 3.083 | 1.32 | 1816 | 0/0 |
| nested | AM | all | 13:15 | NS | 22.810 | 5.950 | 5.144 | 261.689 | 263.138 | 259.614 | 272.127 | 3.525 | 3.290 | 0.00 | 1336 | 0/0 |
| nested | AS | all | 13:15 | NS | 22.805 | 5.951 | 5.180 | 261.002 | 261.963 | 258.181 | 269.950 | 3.449 | 2.081 | 0.00 | 1336 | 0/0 |
| nested | CM | all | 13:15 | NS | 17.709 | 0.846 | 0.000 | 262.254 | 262.921 | 258.953 | 268.559 | 3.050 | 3.927 | 0.00 | 1336 | 0/0 |
| nested | CS | all | 13:15 | NS | 17.269 | 0.837 | 0.000 | 263.406 | 263.956 | 260.132 | 269.761 | 2.944 | 3.664 | 0.00 | 1336 | 0/0 |
| nested | AM | 2 | 2:2 | F | 22.876 | 5.612 | 4.933 | 266.268 | 266.173 | 261.033 | 272.269 | 3.654 | 3.976 | 1.75 | 1320 | 0/0 |
| nested | AS | 2 | 2:2 | F | 23.016 | 5.547 | 4.943 | 265.080 | 267.242 | 261.012 | 276.337 | 5.711 | 10.206 | 1.56 | 1320 | 0/0 |
| nested | CM | 2 | 2:2 | F | 20.086 | 3.421 | 2.690 | 268.452 | 267.693 | 262.036 | 273.490 | 4.772 | 9.732 | 2.36 | 1320 | 0/0 |
| nested | CS | 2 | 2:2 | F | 20.898 | 3.388 | 2.672 | 265.246 | 267.275 | 261.604 | 276.215 | 5.186 | 9.450 | 0.70 | 1320 | 0/0 |
| nested | AM | 4 | 4:4 | F | 22.650 | 5.959 | 5.244 | 263.140 | 264.411 | 261.641 | 272.111 | 3.206 | 2.760 | 0.55 | 1320 | 0/0 |
| nested | AS | 4 | 4:4 | F | 22.818 | 5.984 | 5.213 | 264.188 | 265.821 | 261.388 | 272.743 | 3.753 | 3.238 | 1.22 | 1320 | 0/0 |
| nested | CM | 4 | 4:4 | F | 23.881 | 6.205 | 5.351 | 266.202 | 266.723 | 261.550 | 274.703 | 4.582 | 7.932 | 1.51 | 1320 | 0/0 |
| nested | CS | 4 | 4:4 | F | 23.641 | 6.344 | 5.420 | 267.211 | 267.483 | 261.871 | 276.648 | 4.519 | 6.230 | 1.44 | 1320 | 0/0 |
| nested | AM | 8 | 8:8 | SP | 23.696 | 6.060 | 5.291 | 260.560 | 262.720 | 258.039 | 271.673 | 4.660 | 5.878 | -0.43 | 1352 | 4/5 |
| nested | AS | 8 | 8:8 | SP | 22.936 | 6.006 | 5.266 | 261.076 | 263.968 | 257.649 | 294.620 | 9.882 | 3.088 | 0.03 | 1352 | 4/5 |
| nested | CM | 8 | 8:8 | SP | 22.084 | 5.074 | 4.258 | 262.481 | 262.693 | 258.351 | 269.602 | 3.402 | 4.511 | 0.09 | 1352 | 4/5 |
| nested | CS | 8 | 8:8 | SP | 22.176 | 5.060 | 4.356 | 262.122 | 264.780 | 258.933 | 277.634 | 5.696 | 6.793 | -0.49 | 1352 | 4/5 |
| pressure_14 | AM | all | 13:15 | F | 30.922 | 9.534 | 6.632 | 143.698 | 144.747 | 142.122 | 154.284 | 3.254 | 2.212 | 0.00 | 2176 | 27/28 |
| pressure_14 | AS | all | 13:15 | F | 30.647 | 9.704 | 6.760 | 145.883 | 145.428 | 141.832 | 149.451 | 2.494 | 4.171 | 0.00 | 2176 | 27/28 |
| pressure_14 | CM | all | 13:15 | F | 30.934 | 9.525 | 6.259 | 144.701 | 145.370 | 143.092 | 154.237 | 2.994 | 1.233 | 0.00 | 2176 | 27/28 |
| pressure_14 | CS | all | 13:15 | F | 30.157 | 9.211 | 6.170 | 144.459 | 144.599 | 142.786 | 145.938 | 1.047 | 1.671 | 0.00 | 2176 | 27/28 |
| pressure_14 | AM | 2 | 2:2 | SP | 28.120 | 7.169 | 5.494 | 364.796 | 367.823 | 360.386 | 389.036 | 8.529 | 6.961 | 153.86 | 3664 | 148/197 |
| pressure_14 | AS | 2 | 2:2 | SP | 29.385 | 7.192 | 5.517 | 363.526 | 366.337 | 360.544 | 376.871 | 6.258 | 12.043 | 149.19 | 3664 | 148/197 |
| pressure_14 | CM | 2 | 2:2 | SP | 28.308 | 7.142 | 5.382 | 361.921 | 363.380 | 357.776 | 372.704 | 4.851 | 5.505 | 150.12 | 3664 | 148/197 |
| pressure_14 | CS | 2 | 2:2 | SP | 28.437 | 7.122 | 5.438 | 363.506 | 365.492 | 357.705 | 384.526 | 8.054 | 4.174 | 151.63 | 3664 | 148/197 |
| pressure_14 | AM | 4 | 4:4 | SP | 30.258 | 8.058 | 6.112 | 340.218 | 341.580 | 334.032 | 359.166 | 6.853 | 7.879 | 136.76 | 3448 | 132/177 |
| pressure_14 | AS | 4 | 4:4 | SP | 29.942 | 7.779 | 5.942 | 337.967 | 344.185 | 330.867 | 415.714 | 22.807 | 3.712 | 131.67 | 3448 | 132/177 |
| pressure_14 | CM | 4 | 4:4 | SP | 29.030 | 7.663 | 5.615 | 340.049 | 341.439 | 335.347 | 354.707 | 5.970 | 7.764 | 135.00 | 3448 | 132/177 |
| pressure_14 | CS | 4 | 4:4 | SP | 28.590 | 7.691 | 5.682 | 339.621 | 343.570 | 334.666 | 366.967 | 9.729 | 8.584 | 135.10 | 3448 | 132/177 |
| pressure_14 | AM | 8 | 8:8 | SP | 30.157 | 8.461 | 6.377 | 284.046 | 291.057 | 280.124 | 348.299 | 19.231 | 8.025 | 97.67 | 3112 | 103/141 |
| pressure_14 | AS | 8 | 8:8 | SP | 30.398 | 8.789 | 6.592 | 281.855 | 285.145 | 278.866 | 299.028 | 7.204 | 9.423 | 93.21 | 3112 | 103/141 |
| pressure_14 | CM | 8 | 8:8 | SP | 29.835 | 8.290 | 5.979 | 281.279 | 282.895 | 277.693 | 295.515 | 5.077 | 3.764 | 94.39 | 3112 | 103/141 |
| pressure_14 | CS | 8 | 8:8 | SP | 30.198 | 8.310 | 6.084 | 286.192 | 285.505 | 278.137 | 296.148 | 4.784 | 5.088 | 98.11 | 3112 | 103/141 |
| pressure_28 | AM | all | 13:15 | F | 50.100 | 23.139 | 14.077 | 306.882 | 307.015 | 302.893 | 312.880 | 3.627 | 5.949 | 0.00 | 3624 | 106/99 |
| pressure_28 | AS | all | 13:15 | F | 50.912 | 23.398 | 14.331 | 307.847 | 307.464 | 302.994 | 312.006 | 3.141 | 4.949 | 0.00 | 3624 | 106/99 |
| pressure_28 | CM | all | 13:15 | F | 51.033 | 23.235 | 13.467 | 307.127 | 307.199 | 302.926 | 310.917 | 2.796 | 4.998 | 0.00 | 3624 | 106/99 |
| pressure_28 | CS | all | 13:15 | F | 51.009 | 23.443 | 13.405 | 307.893 | 308.397 | 302.308 | 321.981 | 5.584 | 5.949 | 0.00 | 3624 | 106/99 |
| pressure_28 | AM | 2 | 2:2 | SP | 38.435 | 10.332 | 6.825 | 717.879 | 739.221 | 712.556 | 945.143 | 65.394 | 12.050 | 133.93 | 6480 | 279/374 |
| pressure_28 | AS | 2 | 2:2 | SP | 37.726 | 10.363 | 6.894 | 718.480 | 720.217 | 706.049 | 754.124 | 13.626 | 14.505 | 133.39 | 6480 | 279/374 |
| pressure_28 | CM | 2 | 2:2 | SP | 37.670 | 10.042 | 6.138 | 721.648 | 720.706 | 702.445 | 741.635 | 11.417 | 14.314 | 134.97 | 6480 | 279/374 |
| pressure_28 | CS | 2 | 2:2 | SP | 38.061 | 9.899 | 6.126 | 715.591 | 716.955 | 699.678 | 739.632 | 10.576 | 12.967 | 132.42 | 6480 | 279/374 |
| pressure_28 | AM | 4 | 4:4 | SP | 40.418 | 12.776 | 8.455 | 694.385 | 696.534 | 681.659 | 719.909 | 10.217 | 7.969 | 126.27 | 6136 | 255/347 |
| pressure_28 | AS | 4 | 4:4 | SP | 40.064 | 12.681 | 8.369 | 692.635 | 694.705 | 687.352 | 711.141 | 7.789 | 7.825 | 124.99 | 6136 | 255/347 |
| pressure_28 | CM | 4 | 4:4 | SP | 40.322 | 12.472 | 7.630 | 694.658 | 709.137 | 686.083 | 850.194 | 45.449 | 13.317 | 126.18 | 6136 | 255/347 |
| pressure_28 | CS | 4 | 4:4 | SP | 40.895 | 12.552 | 7.737 | 697.013 | 702.712 | 687.456 | 728.685 | 14.584 | 22.685 | 126.38 | 6136 | 255/347 |
| pressure_28 | AM | 8 | 8:8 | SP | 43.846 | 16.664 | 11.106 | 647.213 | 648.372 | 634.023 | 669.038 | 10.358 | 11.865 | 110.90 | 5776 | 230/317 |
| pressure_28 | AS | 8 | 8:8 | SP | 46.221 | 16.883 | 11.152 | 639.470 | 643.989 | 632.374 | 686.004 | 14.678 | 12.666 | 107.72 | 5776 | 230/317 |
| pressure_28 | CM | 8 | 8:8 | SP | 43.892 | 15.957 | 9.850 | 636.750 | 642.371 | 626.822 | 668.191 | 13.298 | 19.418 | 107.32 | 5776 | 230/317 |
| pressure_28 | CS | 8 | 8:8 | SP | 44.910 | 16.241 | 10.259 | 638.985 | 643.570 | 633.644 | 663.868 | 10.247 | 8.186 | 107.53 | 5776 | 230/317 |
| pressure_6 | AM | all | 13:15 | F | 24.171 | 6.462 | 5.380 | 81.908 | 82.266 | 81.011 | 85.889 | 1.325 | 0.804 | 0.00 | 1568 | 4/2 |
| pressure_6 | AS | all | 13:15 | F | 24.257 | 6.482 | 5.413 | 81.658 | 81.662 | 80.897 | 82.479 | 0.475 | 0.587 | 0.00 | 1568 | 4/2 |
| pressure_6 | CM | all | 13:15 | F | 21.154 | 3.429 | 2.222 | 82.261 | 82.240 | 81.510 | 83.020 | 0.488 | 0.550 | 0.00 | 1568 | 4/2 |
| pressure_6 | CS | all | 13:15 | F | 21.752 | 3.354 | 2.156 | 82.242 | 82.263 | 80.825 | 85.153 | 1.308 | 1.491 | 0.00 | 1568 | 4/2 |
| pressure_6 | AM | 2 | 2:2 | F | 24.583 | 6.201 | 5.242 | 82.924 | 85.508 | 81.189 | 112.863 | 8.748 | 3.043 | 1.24 | 1568 | 4/2 |
| pressure_6 | AS | 2 | 2:2 | F | 24.214 | 6.119 | 5.226 | 82.112 | 82.884 | 80.705 | 91.885 | 3.037 | 1.358 | 0.56 | 1568 | 4/2 |
| pressure_6 | CM | 2 | 2:2 | F | 24.407 | 6.240 | 5.315 | 82.057 | 82.750 | 81.284 | 89.637 | 2.269 | 0.755 | -0.25 | 1568 | 4/2 |
| pressure_6 | CS | 2 | 2:2 | F | 24.538 | 6.107 | 5.182 | 82.773 | 86.006 | 81.376 | 120.824 | 11.025 | 2.081 | 0.65 | 1568 | 4/2 |
| pressure_6 | AM | 4 | 4:4 | F | 24.056 | 6.320 | 5.463 | 81.730 | 82.268 | 80.181 | 85.897 | 1.755 | 1.439 | -0.22 | 1568 | 4/2 |
| pressure_6 | AS | 4 | 4:4 | F | 24.549 | 6.517 | 5.576 | 82.124 | 83.209 | 81.177 | 89.319 | 2.528 | 2.703 | 0.57 | 1568 | 4/2 |
| pressure_6 | CM | 4 | 4:4 | F | 25.260 | 6.654 | 5.651 | 82.071 | 82.801 | 81.688 | 85.677 | 1.332 | 1.971 | -0.23 | 1568 | 4/2 |
| pressure_6 | CS | 4 | 4:4 | F | 25.575 | 6.803 | 5.702 | 82.130 | 83.159 | 80.813 | 88.870 | 2.393 | 3.040 | -0.14 | 1568 | 4/2 |
| pressure_6 | AM | 8 | 8:8 | F | 24.850 | 6.499 | 5.441 | 81.985 | 82.508 | 80.833 | 85.687 | 1.515 | 2.264 | 0.09 | 1568 | 4/2 |
| pressure_6 | AS | 8 | 8:8 | F | 24.017 | 6.455 | 5.402 | 82.040 | 82.504 | 80.645 | 84.612 | 1.365 | 1.860 | 0.47 | 1568 | 4/2 |
| pressure_6 | CM | 8 | 8:8 | F | 24.630 | 6.878 | 5.765 | 82.448 | 82.738 | 80.650 | 84.741 | 1.503 | 2.530 | 0.23 | 1568 | 4/2 |
| pressure_6 | CS | 8 | 8:8 | F | 25.856 | 7.033 | 5.864 | 82.543 | 85.775 | 81.516 | 115.082 | 9.478 | 1.166 | 0.37 | 1568 | 4/2 |
| repeated | AM | all | 13:15 | NS | 14.300 | 1.908 | 1.383 | 0.585 | 0.588 | 0.579 | 0.604 | 0.009 | 0.008 | 0.00 | 1136 | 0/0 |
| repeated | AS | all | 13:15 | NS | 14.216 | 1.904 | 1.390 | 0.589 | 0.588 | 0.576 | 0.601 | 0.008 | 0.012 | 0.00 | 1136 | 0/0 |
| repeated | CM | all | 13:15 | NS | 12.890 | 0.502 | 0.000 | 0.590 | 0.593 | 0.582 | 0.613 | 0.010 | 0.017 | 0.00 | 1136 | 0/0 |
| repeated | CS | all | 13:15 | NS | 12.944 | 0.516 | 0.000 | 0.585 | 0.587 | 0.580 | 0.597 | 0.006 | 0.008 | 0.00 | 1136 | 0/0 |
| repeated | AM | 2 | 2:2 | SP | 12.919 | 0.753 | 0.237 | 0.728 | 0.731 | 0.717 | 0.752 | 0.011 | 0.015 | 24.34 | 1152 | 1/1 |
| repeated | AS | 2 | 2:2 | SP | 13.516 | 0.775 | 0.227 | 0.727 | 0.733 | 0.718 | 0.765 | 0.015 | 0.017 | 23.45 | 1152 | 1/1 |
| repeated | CM | 2 | 2:2 | SP | 13.319 | 0.576 | 0.030 | 0.739 | 0.764 | 0.719 | 1.055 | 0.093 | 0.024 | 25.21 | 1152 | 1/1 |
| repeated | CS | 2 | 2:2 | SP | 12.837 | 0.561 | 0.030 | 0.738 | 0.739 | 0.719 | 0.762 | 0.016 | 0.029 | 26.21 | 1152 | 1/1 |
| repeated | AM | 4 | 4:4 | NS | 13.460 | 0.953 | 0.411 | 0.586 | 0.590 | 0.581 | 0.605 | 0.008 | 0.014 | 0.17 | 1136 | 0/0 |
| repeated | AS | 4 | 4:4 | NS | 14.069 | 1.045 | 0.430 | 0.592 | 0.595 | 0.579 | 0.639 | 0.016 | 0.015 | 0.56 | 1136 | 0/0 |
| repeated | CM | 4 | 4:4 | NS | 13.067 | 0.523 | 0.000 | 0.582 | 0.592 | 0.578 | 0.639 | 0.019 | 0.021 | -1.36 | 1136 | 0/0 |
| repeated | CS | 4 | 4:4 | NS | 12.894 | 0.500 | 0.000 | 0.593 | 0.594 | 0.580 | 0.613 | 0.010 | 0.016 | 1.46 | 1136 | 0/0 |
| repeated | AM | 8 | 8:8 | NS | 13.992 | 1.299 | 0.769 | 0.586 | 0.592 | 0.579 | 0.620 | 0.013 | 0.011 | 0.13 | 1136 | 0/0 |
| repeated | AS | 8 | 8:8 | NS | 13.612 | 1.281 | 0.763 | 0.589 | 0.591 | 0.578 | 0.603 | 0.008 | 0.014 | 0.03 | 1136 | 0/0 |
| repeated | CM | 8 | 8:8 | NS | 13.251 | 0.499 | 0.000 | 0.588 | 0.589 | 0.576 | 0.608 | 0.009 | 0.010 | -0.45 | 1136 | 0/0 |
| repeated | CS | 8 | 8:8 | NS | 13.552 | 0.544 | 0.000 | 0.590 | 0.602 | 0.581 | 0.703 | 0.034 | 0.021 | 0.96 | 1136 | 0/0 |
| staggered | AM | all | 13:15 | NS | 21.954 | 5.745 | 5.076 | 321.125 | 320.672 | 315.165 | 324.780 | 3.019 | 4.328 | 0.00 | 1320 | 0/0 |
| staggered | AS | all | 13:15 | NS | 22.573 | 5.731 | 5.090 | 322.974 | 322.016 | 316.102 | 327.248 | 3.936 | 6.593 | 0.00 | 1320 | 0/0 |
| staggered | CM | all | 13:15 | NS | 17.669 | 0.783 | 0.000 | 321.635 | 321.609 | 316.475 | 328.906 | 3.635 | 4.920 | 0.00 | 1320 | 0/0 |
| staggered | CS | all | 13:15 | NS | 17.097 | 0.741 | 0.000 | 319.730 | 321.387 | 316.271 | 334.662 | 5.041 | 5.065 | 0.00 | 1320 | 0/0 |
| staggered | AM | 2 | 2:2 | F | 22.423 | 5.827 | 5.134 | 319.925 | 321.662 | 314.453 | 342.077 | 7.123 | 5.139 | -0.37 | 1312 | 0/0 |
| staggered | AS | 2 | 2:2 | F | 22.450 | 5.426 | 4.729 | 321.405 | 322.141 | 315.736 | 330.497 | 5.062 | 7.875 | -0.49 | 1312 | 0/0 |
| staggered | CM | 2 | 2:2 | F | 21.785 | 5.145 | 4.545 | 320.901 | 321.558 | 317.282 | 329.770 | 4.299 | 5.603 | -0.23 | 1312 | 0/0 |
| staggered | CS | 2 | 2:2 | F | 20.850 | 3.759 | 3.037 | 323.214 | 324.180 | 315.491 | 335.611 | 6.766 | 10.788 | 1.09 | 1312 | 0/0 |
| staggered | AM | 4 | 4:4 | F | 22.514 | 6.134 | 5.432 | 320.844 | 322.106 | 316.041 | 331.623 | 4.905 | 4.262 | -0.09 | 1312 | 0/0 |
| staggered | AS | 4 | 4:4 | F | 22.480 | 6.040 | 5.346 | 324.327 | 324.102 | 315.481 | 335.808 | 6.811 | 10.908 | 0.42 | 1312 | 0/0 |
| staggered | CM | 4 | 4:4 | F | 23.044 | 5.857 | 5.080 | 318.968 | 322.692 | 314.609 | 338.877 | 7.610 | 8.427 | -0.83 | 1312 | 0/0 |
| staggered | CS | 4 | 4:4 | F | 22.930 | 5.980 | 5.167 | 320.606 | 321.945 | 315.708 | 337.490 | 6.214 | 4.606 | 0.27 | 1312 | 0/0 |
| staggered | AM | 8 | 8:8 | SP | 22.914 | 5.846 | 5.115 | 322.496 | 322.189 | 314.455 | 329.106 | 5.366 | 9.482 | 0.43 | 1336 | 2/2 |
| staggered | AS | 8 | 8:8 | SP | 22.352 | 5.749 | 5.010 | 317.190 | 319.322 | 315.350 | 327.800 | 4.398 | 5.174 | -1.79 | 1336 | 2/2 |
| staggered | CM | 8 | 8:8 | SP | 18.957 | 1.862 | 1.096 | 320.523 | 323.018 | 315.452 | 331.826 | 6.627 | 12.950 | -0.35 | 1336 | 2/2 |
| staggered | CS | 8 | 8:8 | SP | 18.385 | 1.772 | 1.062 | 319.517 | 320.153 | 315.054 | 328.821 | 4.231 | 5.520 | -0.07 | 1336 | 2/2 |

Coverage by budget and policy. Budget fallback is a count of decisions inside attempted search, not an additional successful function. Fallback search counters describe proposals that were discarded.

| K | Policy | NS functions | SP functions | Greedy fallback functions | Internal fallback decisions (attempted) | Committed functions with internal fallback |
|---|---|---|---|---|---|---|
| all | AS | 9 | 2 | 3 | 426 | 8 |
| all | AM | 9 | 2 | 3 | 426 | 8 |
| all | CS | 9 | 2 | 3 | 97 | 2 |
| all | CM | 9 | 2 | 3 | 97 | 2 |
| 2 | AS | 0 | 9 | 5 | 391 | 4 |
| 2 | AM | 0 | 9 | 5 | 406 | 4 |
| 2 | CS | 0 | 9 | 5 | 186 | 4 |
| 2 | CM | 0 | 9 | 5 | 192 | 4 |
| 4 | AS | 3 | 6 | 5 | 459 | 4 |
| 4 | AM | 3 | 6 | 5 | 459 | 4 |
| 4 | CS | 4 | 5 | 5 | 197 | 4 |
| 4 | CM | 4 | 5 | 5 | 197 | 4 |
| 8 | AS | 6 | 6 | 2 | 448 | 8 |
| 8 | AM | 6 | 6 | 2 | 448 | 8 |
| 8 | CS | 6 | 6 | 2 | 152 | 6 |
| 8 | CM | 6 | 6 | 2 | 152 | 6 |

## E. Search-behavior analysis

Primary per-function telemetry. Evict and spill columns are committed only for NS/SP rows; in F rows they are discarded proposals. Assign counts assignment transactions (including reassignment), while node/candidate counts describe speculation. FreeS = searches with a free register; VolS/FreeE = selected voluntary spills/evictions when a free candidate existed; B = exhausted-budget/internal fallback decisions.

| Workload | Policy | Status | Searches | Nodes | Candidates | Assign | Evict | Spilled values | Inserted loads/stores | FreeS | VolS | FreeE | B |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| linear | AS | NS | 7 | 403 | 1188 | 7 | 2 | 0 | 0/0 | 7 | 0 | 2 | 0 |
| linear | AM | NS | 7 | 403 | 1188 | 7 | 2 | 0 | 0/0 | 7 | 0 | 2 | 0 |
| linear | CS | NS | 0 | 0 | 8 | 5 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| linear | CM | NS | 0 | 0 | 8 | 5 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| chain | AS | NS | 10 | 619 | 2418 | 10 | 3 | 0 | 0/0 | 10 | 0 | 3 | 2 |
| chain | AM | NS | 10 | 619 | 2418 | 10 | 3 | 0 | 0/0 | 10 | 0 | 3 | 2 |
| chain | CS | NS | 0 | 0 | 11 | 7 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| chain | CM | NS | 0 | 0 | 11 | 7 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| repeated | AS | NS | 6 | 335 | 1076 | 6 | 1 | 0 | 0/0 | 6 | 0 | 1 | 0 |
| repeated | AM | NS | 6 | 335 | 1076 | 6 | 1 | 0 | 0/0 | 6 | 0 | 1 | 0 |
| repeated | CS | NS | 0 | 0 | 8 | 5 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| repeated | CM | NS | 0 | 0 | 8 | 5 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| memory | AS | NS | 9 | 538 | 3486 | 9 | 2 | 0 | 0/0 | 9 | 0 | 2 | 5 |
| memory | AM | NS | 9 | 538 | 3486 | 9 | 2 | 0 | 0/0 | 9 | 0 | 2 | 5 |
| memory | CS | NS | 0 | 0 | 23 | 7 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| memory | CM | NS | 0 | 0 | 23 | 7 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| pressure_6 | AS | F | 35 | 49 | 4662 | 33 | 2 | 2 | 0/0 | 31 | 0 | 0 | 35 |
| pressure_6 | AM | F | 35 | 49 | 4662 | 33 | 2 | 2 | 0/0 | 31 | 0 | 0 | 35 |
| pressure_6 | CS | F | 4 | 15 | 985 | 33 | 2 | 2 | 0/0 | 0 | 0 | 0 | 4 |
| pressure_6 | CM | F | 4 | 15 | 985 | 33 | 2 | 2 | 0/0 | 0 | 0 | 0 | 4 |
| pressure_14 | AS | F | 74 | 15 | 2976 | 57 | 3 | 17 | 0/0 | 54 | 0 | 0 | 74 |
| pressure_14 | AM | F | 74 | 15 | 2976 | 57 | 3 | 17 | 0/0 | 54 | 0 | 0 | 74 |
| pressure_14 | CS | F | 20 | 9 | 2624 | 57 | 3 | 17 | 0/0 | 0 | 0 | 0 | 20 |
| pressure_14 | CM | F | 20 | 9 | 2624 | 57 | 3 | 17 | 0/0 | 0 | 0 | 0 | 20 |
| pressure_28 | AS | F | 148 | 10 | 3458 | 101 | 18 | 47 | 0/0 | 83 | 0 | 0 | 148 |
| pressure_28 | AM | F | 148 | 10 | 3458 | 101 | 18 | 47 | 0/0 | 83 | 0 | 0 | 148 |
| pressure_28 | CS | F | 65 | 5 | 2661 | 101 | 18 | 47 | 0/0 | 0 | 0 | 0 | 65 |
| pressure_28 | CM | F | 65 | 5 | 2661 | 101 | 18 | 47 | 0/0 | 0 | 0 | 0 | 65 |
| staggered | AS | NS | 22 | 124 | 6258 | 22 | 0 | 0 | 0/0 | 22 | 0 | 0 | 22 |
| staggered | AM | NS | 22 | 124 | 6258 | 22 | 0 | 0 | 0/0 | 22 | 0 | 0 | 22 |
| staggered | CS | NS | 0 | 0 | 95 | 22 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| staggered | CM | NS | 0 | 0 | 95 | 22 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| nested | AS | NS | 22 | 83 | 4654 | 22 | 0 | 0 | 0/0 | 22 | 0 | 0 | 22 |
| nested | AM | NS | 22 | 83 | 4654 | 22 | 0 | 0 | 0/0 | 22 | 0 | 0 | 22 |
| nested | CS | NS | 0 | 0 | 162 | 22 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| nested | CM | NS | 0 | 0 | 162 | 22 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| branches | AS | NS | 17 | 163 | 5715 | 17 | 0 | 0 | 0/0 | 17 | 0 | 0 | 17 |
| branches | AM | NS | 17 | 163 | 5715 | 17 | 0 | 0 | 0/0 | 17 | 0 | 0 | 17 |
| branches | CS | NS | 0 | 0 | 76 | 17 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| branches | CM | NS | 0 | 0 | 76 | 17 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| mixed_classes | AS | NS | 37 | 93 | 6030 | 37 | 0 | 0 | 0/0 | 37 | 0 | 0 | 37 |
| mixed_classes | AM | NS | 37 | 93 | 6030 | 37 | 0 | 0 | 0/0 | 37 | 0 | 0 | 37 |
| mixed_classes | CS | NS | 0 | 0 | 118 | 37 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| mixed_classes | CM | NS | 0 | 0 | 118 | 37 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| calls | AS | NS | 15 | 517 | 3217 | 15 | 7 | 0 | 0/0 | 15 | 0 | 7 | 0 |
| calls | AM | NS | 15 | 517 | 3217 | 15 | 7 | 0 | 0/0 | 15 | 0 | 7 | 0 |
| calls | CS | NS | 0 | 0 | 19 | 8 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| calls | CM | NS | 0 | 0 | 19 | 8 | 0 | 0 | 0/0 | 0 | 0 | 0 | 0 |
| call_live_8 | AS | SP | 27 | 124 | 4043 | 25 | 2 | 2 | 5/4 | 23 | 0 | 0 | 24 |
| call_live_8 | AM | SP | 27 | 124 | 4043 | 25 | 2 | 2 | 5/4 | 23 | 0 | 0 | 24 |
| call_live_8 | CS | SP | 4 | 48 | 1452 | 25 | 2 | 2 | 5/4 | 0 | 0 | 0 | 1 |
| call_live_8 | CM | SP | 4 | 48 | 1452 | 25 | 2 | 2 | 5/4 | 0 | 0 | 0 | 1 |
| call_live_12 | AS | SP | 40 | 53 | 3609 | 34 | 4 | 6 | 15/12 | 30 | 0 | 0 | 40 |
| call_live_12 | AM | SP | 40 | 53 | 3609 | 34 | 4 | 6 | 15/12 | 30 | 0 | 0 | 40 |
| call_live_12 | CS | SP | 10 | 53 | 3602 | 34 | 4 | 6 | 15/12 | 0 | 0 | 0 | 7 |
| call_live_12 | CM | SP | 10 | 53 | 3602 | 34 | 4 | 6 | 15/12 | 0 | 0 | 0 | 7 |

| K | Policy | Searches | Nodes | Candidates | Free searches | Voluntary spills with free | Evictions with free | Budget fallback decisions | Sum median search ms |
|---|---|---|---|---|---|---|---|---|---|
| all | AS | 469 | 3126 | 52790 | 366 | 0 | 15 | 426 | 70.027 |
| all | AM | 469 | 3126 | 52790 | 366 | 0 | 15 | 426 | 69.467 |
| all | CS | 103 | 130 | 11844 | 0 | 0 | 0 | 97 | 27.923 |
| all | CM | 103 | 130 | 11844 | 0 | 0 | 0 | 97 | 28.155 |
| 2 | AS | 515 | 1166 | 35572 | 258 | 19 | 13 | 391 | 46.985 |
| 2 | AM | 526 | 1064 | 36231 | 228 | 0 | 6 | 406 | 48.119 |
| 2 | CS | 284 | 633 | 27183 | 0 | 0 | 0 | 186 | 37.050 |
| 2 | CM | 293 | 658 | 29158 | 0 | 0 | 0 | 192 | 39.273 |
| 4 | AS | 525 | 1390 | 37615 | 297 | 0 | 14 | 459 | 55.991 |
| 4 | AM | 525 | 1389 | 37562 | 297 | 0 | 14 | 459 | 56.290 |
| 4 | CS | 226 | 437 | 23870 | 0 | 0 | 0 | 197 | 42.155 |
| 4 | CM | 226 | 436 | 23860 | 0 | 0 | 0 | 197 | 41.706 |
| 8 | AS | 498 | 2316 | 47822 | 339 | 0 | 19 | 448 | 63.277 |
| 8 | AM | 498 | 2316 | 47822 | 339 | 0 | 19 | 448 | 63.244 |
| 8 | CS | 159 | 242 | 15293 | 0 | 0 | 0 | 152 | 35.308 |
| 8 | CM | 159 | 242 | 15293 | 0 | 0 | 0 | 152 | 34.648 |

| Workload | Peak original live intervals | AS RA ms | CS RA ms | All Sum/Max code | Conflict Sum/Max code | All/Conflict Sum code |
|---|---|---|---|---|---|---|
| linear | 4 | 2.180 | 0.514 | same | same | different |
| chain | 4 | 3.538 | 0.558 | same | same | different |
| repeated | 3 | 1.904 | 0.516 | same | same | different |
| memory | 6 | 4.386 | 0.485 | same | same | different |
| pressure_6 | 17 | 6.482 | 3.354 | same | same | same |
| pressure_14 | 32 | 9.704 | 9.211 | same | same | same |
| pressure_28 | 60 | 23.398 | 23.443 | same | same | same |
| staggered | 10 | 5.731 | 0.741 | same | same | same |
| nested | 12 | 5.951 | 0.837 | same | same | same |
| branches | 10 | 5.718 | 0.690 | same | same | same |
| mixed_classes | 11 | 5.399 | 0.859 | same | same | same |
| calls | 6 | 4.542 | 0.544 | same | same | different |
| call_live_8 | 11 | 5.282 | 2.558 | same | same | same |
| call_live_12 | 16 | 5.982 | 5.343 | same | same | same |

Conflict-triggered cost comparison (same workload/risk, all 14 workloads including explicit whole-function fallback overhead):
| Risk | Conflict lower total compile median (of 14) | Conflict lower RA median (of 14) | Median All/Conflict RA ratio |
|---|---|---|---|
| sum | 13 | 13 | 5.26 |
| max | 12 | 13 | 5.18 |

Complete Greedy fallback reasons (all four policies combined):
| K | Reason | Functions |
|---|---|---|
| all | no_instruction_local_temporary | 12 |
| 2 | spill_subregister_or_undef | 20 |
| 4 | spill_subregister_or_undef | 20 |
| 8 | spill_subregister_or_undef | 8 |

Selected voluntary spills with a free register occur in these committed internal ablations (all are All/Sum at K=2):
| Workload | K | Free-position spills | Δ vs own unrestricted % | Δ vs All/Max same K % | Code vs All/Max |
|---|---|---|---|---|---|
| linear | 2 | 1 | 24.04 | 0.31 | different |
| chain | 2 | 1 | 20.03 | 0.72 | different |
| memory | 2 | 2 | 49.77 | -1.63 | same |
| calls | 2 | 1 | 1.40 | 1.02 | same |
| call_live_8 | 2 | 1 | 44.53 | -0.33 | same |

These rows do not isolate the causal effect of voluntary spilling: changing K also changes many other allocations, while Sum/Max changes evaluation throughout search. Same-K Sum/Max timing differences are small, and several rows have identical code despite different search histories. There is no supported claim that voluntary spilling helped this corpus. Restricted-vs-unrestricted regressions cannot all be attributed to that one action.

Sum/Max produce different code in 4/84 restricted trigger/workload/K pairs. The ablations therefore exercise risk-evaluation differences that the unrestricted corpus does not expose.

## F. Interpretation

Runtime claims use a conservative exploratory screen: nonidentical final code, experimental allocation committed, at least 5% median saving, at least 11/12 paired rounds favoring chess, and a bootstrap 99.9% paired-mean difference interval wholly below zero. This is a same-session heuristic screen, not a substitute for independent repeated sessions, hardware counters or a universal significance guarantee. Twelve observations and varying clocks limit inference; a favorable sign alone does not establish improvement.

| Workload | Policy | Δ median % | Paired Δ interval ns | Code=G | Saving screen | Break-even kernel calls |
|---|---|---|---|---|---|---|
| linear | AS | 2.28 | [0.003, 0.020] | no | no | not established |
| linear | AM | 2.33 | [0.003, 0.025] | no | no | not established |
| linear | CS | 13.77 | [0.066, 0.091] | no | no | not established |
| linear | CM | 13.15 | [0.065, 0.097] | no | no | not established |
| chain | AS | 11.79 | [0.069, 0.085] | no | no | not established |
| chain | AM | 11.19 | [0.063, 0.082] | no | no | not established |
| chain | CS | 11.00 | [0.066, 0.229] | no | no | not established |
| chain | CM | 11.64 | [0.067, 0.083] | no | no | not established |
| repeated | AS | 2.20 | [-0.003, 0.019] | no | no | not established |
| repeated | AM | 1.61 | [-0.003, 0.020] | no | no | not established |
| repeated | CS | 1.53 | [-0.004, 0.018] | no | no | not established |
| repeated | CM | 2.52 | [0.001, 0.027] | no | no | not established |
| memory | AS | 10.16 | [0.051, 0.080] | no | no | not established |
| memory | AM | 10.37 | [0.061, 0.084] | no | no | not established |
| memory | CS | 20.07 | [0.125, 0.148] | no | no | not established |
| memory | CM | 19.49 | [0.130, 0.148] | no | no | not established |
| pressure_6 | AS | -0.49 | [-2.052, 0.151] | yes | no | not established |
| pressure_6 | AM | -0.19 | [-0.892, 0.389] | yes | no | not established |
| pressure_6 | CS | 0.22 | [-1.374, 1.087] | yes | no | not established |
| pressure_6 | CM | 0.24 | [-1.652, 0.664] | yes | no | not established |
| pressure_14 | AS | 0.99 | [-1.749, 3.607] | yes | no | not established |
| pressure_14 | AM | -0.52 | [-2.729, 2.391] | yes | no | not established |
| pressure_14 | CS | 0.01 | [-2.033, 1.751] | yes | no | not established |
| pressure_14 | CM | 0.18 | [-1.896, 3.014] | yes | no | not established |
| pressure_28 | AS | 0.85 | [-5.780, 4.907] | yes | no | not established |
| pressure_28 | AM | 0.54 | [-4.047, 4.157] | yes | no | not established |
| pressure_28 | CS | 0.87 | [-6.217, 8.230] | yes | no | not established |
| pressure_28 | CM | 0.62 | [-6.204, 4.077] | yes | no | not established |
| staggered | AS | 0.59 | [-4.078, 4.932] | no | no | not established |
| staggered | AM | 0.01 | [-5.463, 2.975] | no | no | not established |
| staggered | CS | -0.42 | [-5.400, 5.956] | no | no | not established |
| staggered | CM | 0.17 | [-3.708, 3.334] | no | no | not established |
| nested | AS | -1.63 | [-5.843, -0.684] | no | no | not established |
| nested | AM | -1.37 | [-5.745, 0.904] | no | no | not established |
| nested | CS | -0.73 | [-4.182, 2.095] | no | no | not established |
| nested | CM | -1.16 | [-4.678, -0.188] | no | no | not established |
| branches | AS | -0.49 | [-3.894, 2.877] | no | no | not established |
| branches | AM | -0.81 | [-4.809, 2.451] | no | no | not established |
| branches | CS | -0.67 | [-4.791, 2.753] | no | no | not established |
| branches | CM | -0.18 | [-3.449, 8.651] | no | no | not established |
| mixed_classes | AS | -0.60 | [-4.438, 0.707] | no | no | not established |
| mixed_classes | AM | -0.92 | [-5.267, 0.529] | no | no | not established |
| mixed_classes | CS | -1.17 | [-3.394, -0.401] | no | no | not established |
| mixed_classes | CM | -1.01 | [-3.672, 0.749] | no | no | not established |
| calls | AS | 0.46 | [-1.378, 2.209] | no | no | not established |
| calls | AM | 0.51 | [-1.807, 2.208] | no | no | not established |
| calls | CS | -0.39 | [-2.743, 0.630] | no | no | not established |
| calls | CM | -0.44 | [-2.539, 0.991] | no | no | not established |
| call_live_8 | AS | 8.23 | [-0.436, 0.311] | no | no | not established |
| call_live_8 | AM | 8.12 | [-0.449, 0.312] | no | no | not established |
| call_live_8 | CS | 8.45 | [-0.443, 0.340] | no | no | not established |
| call_live_8 | CM | 8.92 | [-0.424, 0.333] | no | no | not established |
| call_live_12 | AS | 14.89 | [0.612, 0.770] | no | no | not established |
| call_live_12 | AM | 15.62 | [0.660, 0.912] | no | no | not established |
| call_live_12 | CS | 15.53 | [0.650, 1.203] | no | no | not established |
| call_live_12 | CM | 15.64 | [0.647, 0.759] | no | no | not established |

No configuration passes this conservative runtime-saving screen. A meaningful break-even execution count is therefore not established. Additional compilation cost cannot be justified by a reliable runtime benefit in this experiment.

Of 56 primary chess configurations, 44 commit experimental allocation and 12 delegate wholly to Greedy; 12 have byte-identical relevant code to Greedy. Timing differences in byte-identical groups are execution-condition noise, not allocator quality. The saturated pressure loops cannot establish an experimental allocation-quality result because all four policies delegate. The two call-live workloads demonstrate safe unrestricted stack spilling; their explicit unoptimized whole-range spill traffic is a production-quality limitation.

All/Conflict Sum differ in final code on 5/14 workloads. Sum/Max differ on 0/28 primary trigger/workload pairs. Committed primary runs select 30 evictions with a free register and 0 voluntary spills with a free register. The all-decisions policy therefore retains materially different behavior, even when the corpus does not reward it. Where a voluntary action is absent, no empirical benefit or harm can be attributed to that action. Search telemetry and budget counts show how often truncation replaces genuine lookahead; exhausted-budget outcomes must not be described as deep-search wins.

Machine-code differences can reflect register naming, extra retained copies, frame saves and spill traffic; instruction and byte counts above expose these costs. A different physical assignment can also disappear during final copy elimination. `tables/code-equivalence.csv` records exact code equivalence separately from location equality and mnemonic-sequence equality; the latter is only a structural observation, not proof of identical performance.

Committed original assignments differing while final code is byte-identical: none in this corpus. All byte-identical policy pairs, including identical-assignment pairs and Greedy fallbacks, remain listed in the CSV.

## G. Limitations

This is one X86-64-v3 Linux SysV machine and 14 small deterministic kernels, not a representative application benchmark suite. O2 vectorization is disabled to retain scalar pressure; FP values still exercise distinct classes. Whole-range fixed/mask legality is conservative compared with splitting. Lane-subrange intervals are rejected, so full-lane interference cannot cause a false “occupied” classification in conflict mode. Inline asm, remaining PHIs, bundles, cross-value ties, virtual meta operands, unspillable registers and selected complex spill forms are unsupported. Subregister use is allowed only where a full-register candidate exists and the value remains unspilled. Empty undef carrier intervals are handled safely. No other target backend, exceptional control flow, debug-heavy workload or sanitizer-instrumented LLVM build is validated. Native policy sanitizer coverage does not imply LLVM itself was sanitized.

No permanently withheld resource biases the unrestricted comparison. Nevertheless whole-range allocation lacks Greedy’s live-range splitting, folding and occupied-register scavenging. Per-instruction free-temporary requirements cause the documented coverage loss. High-pressure fallback is a result, not a chess success; discarded search spills/evictions must not be added to final Greedy spill counts. Stack-slot lifetimes are conservative and may inflate frame size. K ablations constrain original ranges, not the temporary supply or Greedy, and cannot support resource-equivalent restricted-policy claims.

Recorded hardware/OS (raw complete snapshots and per-runtime-round governor/thermal records are preserved):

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
CPU(s) scaling MHz:                      57%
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
```

Distribution recorded at packaging: PRETTY_NAME="Ubuntu 26.04.1 LTS"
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


Governor observations: {'powersave': 20}. Affinity is pinned to logical CPU 0 for compilation and runtime; the governor/turbo settings are observed, not forced, and no claim of isolated bare-metal frequency control is made. The scripts run one compile/executable at a time, with no concurrent LLVM build. External system activity, SMT siblings, thermal drift and process scheduling can still vary timings.

Separate chain reporting-overhead probe (5 observations per cell, milliseconds):
| Policy | Report disabled median | Compact report median | Difference |
|---|---|---|---|
| AS | 15.607 | 15.886 | 0.279 |
| AM | 15.428 | 15.288 | -0.140 |
| CS | 11.103 | 12.297 | 1.194 |
| CM | 11.345 | 11.848 | 0.503 |

These probes isolate optional compact report emission approximately; they do not isolate always-on policy counters/steady-clock timing or all ftime-trace/statistics overhead. Both tools enable the same trace/statistics mechanism for main compilation samples; custom search instrumentation has no exact stock counterpart. Negative overhead estimates are measurement noise. Performance conclusions use measured instrumented costs and do not subtract hypothetical overhead.

## H. Reproducibility

Initial repository revision: `516862d9f9610f2ea648452bdf049eb41c75ff68`; implementation branch: `codex/llvm-auto-registers`. Packaged implementation revision: `f535a92149ac0d735c6b7ea70f1721ebac803040`. The previous native tree was untracked at task start and is fully preserved in `history/native-before.tar.gz` with original hashes. The exact tested working-tree source hashes and compiler hashes are in `build.json`; experiment configurations record the contemporaneous Git HEAD (before final delivery). LLVM source is `llvmorg-21.1.0`, upstream commit `3623fe661ae35c6c80ac221f14d85be76aa870f1`; official source archive SHA-256 `fba0618cf8de48ec05880c446edd756a2669157eab9d29949e971c77da10275f`. The self-contained `llvm-21.1.0-auto.patch` includes the hook, both adapters and policy sources.

Selected raw runs:

- Primary: `runs/primary_1795254187405179420`
- Internal ablations: `runs/ablation_1795254428882261864`

Each contains exact commands, all raw wall/RA/search/RSS and runtime observations (including warmups), conditions, configuration, detailed resource JSON, assembly, disassembly, LLVM statistics and size files. Executables/objects and detailed trace files remain in the corresponding `build/auto-experiments/<timestamp>` directories; source/workload seeds and all analysis inputs are versioned here. `tables/summary.csv` contains full descriptive statistics for compilation, RA, search, memory and runtime. `tables/compilation-raw.csv`, `runtime-raw.csv`, `llvm-statistics.csv`, `register-resources.csv` and `code-equivalence.csv` are regenerated without editing raw samples.

From the repository root on an X86-64-v3-capable Linux host with Python 3, GCC, CMake, Ninja, lld, curl and GNU binutils/time installed:

```sh
# Fresh pinned stock build, then patched build (2 compile jobs, 1 link job).
python3 -B native/experiments/llvm_auto_registers/tools/build.py --fresh-stock
# Reuse a hash-verified existing stock toolchain instead:
python3 -B native/experiments/llvm_auto_registers/tools/build.py

python3 -B -m unittest discover -s tests -v
cmake -S native -B build/native -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/native -j2
ctest --test-dir build/native --output-on-failure
python3 -B native/tools/validate_llvm.py
python3 -B native/experiments/llvm_auto_registers/tools/generate.py
python3 -B native/experiments/llvm_auto_registers/tools/validate.py
python3 -B native/experiments/llvm_auto_registers/tools/extra_tests.py

# Optional sanitizer verification of native policy (run before measurements).
cmake -S native -B build/native-sanitize -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_CXX_FLAGS="-fsanitize=address,undefined -fno-omit-frame-pointer"
cmake --build build/native-sanitize -j2
ASAN_OPTIONS=detect_leaks=0 ctest --test-dir build/native-sanitize --output-on-failure

# Run these sequentially, after correctness and all builds finish.
python3 -B native/experiments/llvm_auto_registers/tools/benchmark.py --mode primary --cpu 0
python3 -B native/experiments/llvm_auto_registers/tools/benchmark.py --mode ablation --cpu 0
python3 -B native/experiments/llvm_auto_registers/tools/provenance.py
python3 -B native/experiments/llvm_auto_registers/tools/analyze.py
```

The fresh-stock builder temporarily restores the two upstream integration files, removes all generated adapter/policy files from the source tree, builds/copies stock tools and records their hashes before reapplying the integration. CMake Release/assertions, X86/Clang, lld, disabled zlib/zstd, the exact compiler/cache and build configuration are recorded in `build.json`. Rebuilding with a different host compiler may change hashes; validation regenerates the accepted hashes for that toolchain. Raw run directories are timestamped and never overwritten. Rerunning validation archives the previous validation directory under history; pointers select the latest completed run. If interrupted, retain the incomplete directory as evidence and rerun the relevant mode to produce a new complete run, then regenerate analysis. Historical Python data are never rewritten.
