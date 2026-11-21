# Depth–Width Ablation: smoke

This saved run planned 2 cases; 2 completed and 0 were failed, incomplete, or missing. Results are exploratory within this machine/session. Pilot/smoke observations are diagnostics, not substitutes for the full five-compilation/twelve-runtime design.

## Design and scope

Unchanged Experiment 2 allocator (`c55ae94`); LLVM `3623fe661ae35c6c80ac221f14d85be76aa870f1`. Source and tool hashes, commands, seeds, selected CPU 0, permitted CPUs, timeout, dependency versions, clock/governor records and exact matrix are saved in configuration/environment JSON. Core evaluation and allocation semantics were not edited. The new run measures its own depth-2/width-3 controls.

## Observations

Timing units below are milliseconds for compilation and nanoseconds per amortized kernel call. SD is sample SD; IQR uses inclusive quartiles. NA means unavailable, not zero. All raw observations, including warmups and failed processes, are preserved separately. Timeout wall observations are not compile/runtime performance samples.

| Workload | Policy | d/w/q | Status | Compile mean ms | Median ms | SD ms | IQR ms | Runtime mean ns | Median ns | SD ns | IQR ns | Speedup/G | Δ runtime/control % |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| pressure_6 | greedy | baseline | complete | 20.231 | 20.231 | NA | NA | 82.546 | 82.546 | 0.785 | 0.555 | 1.0000 | NA |
| pressure_6 | conflict_sum_forced | 2/3/2 | complete | 35.435 | 35.435 | NA | NA | 81.510 | 81.510 | 0.001 | 0.000 | 1.0127 | 0.00 |

## Paired mean comparisons and compilation/search behavior

Comparisons pair recorded runtime rounds. Fixed-seed 10,000-resample paired bootstrap gives descriptive 95% intervals for mean differences; these are not formal multiplicity-corrected significance tests. Differences between byte-identical kernels are timing-condition noise, not allocator improvements. The saved summary also includes paired percentage intervals, RA/search moments, memory, all counters and comparisons against the same-policy control.

| Workload | Policy | d/w | Δ mean/G % | 95% mean Δ/G ns | Δ mean/control % | 95% mean Δ/control ns | Code=G/control | RA mean ms | Search mean ms | Search completed/total | Nodes | Logical work | Spill/reload sites | Insts | Text bytes | Break-even calls/G |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| pressure_6 | conflict_sum_forced | 2/3 | -1.26 | [-1.592, -0.480] | 0.00 | [0.000, 0.000] | False/True | 14.544 | 10.375 | 7/7 | 213 | 3468333 | 3/2 | 115 | 406 | not established |

## Interpretation and limitations

0 configurations clear the predeclared conservative saving screen against Greedy. The screen requires at least twelve paired observations, nonidentical code, a negative upper 99% paired-mean difference bound, at least eleven favoring rounds, and at least 5% mean saving. Smaller changes are retained in tables and can have informative intervals; the practical cutoff does not assert they are zero. Break-even uses additional mean whole-TU compilation seconds divided by mean saving seconds per kernel call, not process executions. No break-even is projected for unsupported/noisy/code-identical comparisons.

Depth/width selection creates many comparisons and possible winner selection bias. This is one small scalar workload family on one host/session. Clock/governor and SMT/OS effects remain uncontrolled beyond affinity and sequential execution. More search can change splits, evictions and code adversely. Repeated independent full sessions are needed before dependable configuration recommendations. Register resources, LLVM version, inputs and common flags are held fixed; depth/beam limits alone change.

Control reproduction against Experiment 2 is descriptive across sessions: text hashes and scalar allocation behavior are checked, while timings use newly measured controls. Custom arbitrary C/C++ runtime inputs are not supported; only the kernel contract and minimal C/C++ smoke are implemented.

## Figures

![Depth/width heatmaps: pressure_6_conflict_sum_forced_q2.png](figures/pressure_6_conflict_sum_forced_q2.png)

![Compilation/runtime tradeoff](figures/tradeoff.png)

## Regeneration

From the repository root, activate the plotting environment and run:

```sh
python3 native/experiments/llvm_depth_width_ablation/tools/run.py --analyze-only native/experiments/llvm_depth_width_ablation/runs/smoke_1795271178390570567
```
No compiler or benchmark executable is run by this command.
