# Diagnostic allocation evaluation

Hypothetical simulator workloads and costs, not SPEC/LLVM or hardware runtime measurements.

Policy runs: 435; valid: 435; errors/unsupported: 0. K values: [1, 2, 3, 4, 8]; execution counts: [1, 100, 1000, 10000].

[Policy results](results.csv), [oracle certificates/witnesses](oracles.csv), [oracle calibration](oracle_calibration.csv), [sum/max cases](sum_max.csv), [primitive work](work_counters.csv), [frozen inputs/settings](experiment.json).

Search: `{"decision_work_budget": 10000, "depth": 2, "global_work_budget": 100000, "quiescence_depth": 2, "risk": "sum", "symmetry_reduction": true, "trigger": "conflict_triggered", "width": 3}`. Oracle limits: `{"max_frontier": 20000, "max_network_edges": 100000, "max_network_nodes": 20000, "max_work": 1000000}`; reference work cap: 50000.

Oracle work is excluded from every allocator's AWU/ATU. Exact rational solvers optimize supplied numeric penalties; displayed gaps use a 1e-12 relative rounding tolerance. Incomplete incumbent costs are never labeled optima. Unit-ECU and selected-profile execution objectives are solved separately when prices differ.

## Per-policy results

| Policy | Cases | Mean ECU | Mean AWU | Mean allocation ATU | Certified cases | At optimum | Better/tie/worse vs Greedy | Budget limited |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| greedy | 87 | 9.172 | 1625 | 1625 | 87 | 58 | reference | 0 |
| all_decisions/sum | 87 | 7.724 | 5.936e+04 | 5.936e+04 | 87 | 76 | 19/66/2 | 34 |
| all_decisions/max | 87 | 7.782 | 6.045e+04 | 6.045e+04 | 87 | 73 | 19/67/1 | 36 |
| conflict_triggered/sum | 87 | 8.126 | 2.332e+04 | 2.332e+04 | 87 | 70 | 16/68/3 | 16 |
| conflict_triggered/max | 87 | 8.115 | 2.372e+04 | 2.372e+04 | 87 | 70 | 17/69/1 | 16 |

Example improvements and regressions (first three in fixed suite order, excluding regression; all outcomes are in CSV):

| Outcome | Workload | K | Policy | ECU | Optimum ECU | Overhead delta vs Greedy |
| --- | --- | --- | --- | --- | --- | --- |
| improves | independent_cliques_n6_s1907337_uniform_nonuniform | 2 | all_decisions/sum | 4 | 4 | -7 |
| improves | independent_cliques_n6_s1907337_uniform_nonuniform | 2 | all_decisions/max | 4 | 4 | -7 |
| improves | independent_cliques_n6_s1907337_uniform_nonuniform | 2 | conflict_triggered/sum | 4 | 4 | -7 |
| worsens | eviction_chains_n6_s1912337_skewed_uniform | 2 | conflict_triggered/sum | 9 | 6 | 3 |
| worsens | eviction_chains_n12_s1912343_uniform_uniform | 2 | all_decisions/sum | 23 | 19 | 3 |
| worsens | eviction_chains_n12_s1912343_uniform_uniform | 2 | conflict_triggered/sum | 22 | 19 | 2 |

## Aggregates by family, size, K, and use-cost pattern

Means weight each successful case equally; the design is deterministic coverage, not a population sample.

| Dimension | Value | Policy | Cases | Mean ECU | Mean AWU | Mean proven absolute gap |
| --- | --- | --- | --- | --- | --- | --- |
| family | regression | greedy | 3 | 3 | 136 | 0.6667 |
| size_category | small | greedy | 27 | 4.815 | 238.5 | 2.037 |
| k | 1 | greedy | 1 | 6 | 133 | 1 |
| distribution | regression | greedy | 3 | 3 | 136 | 0.6667 |
| family | regression | all_decisions/sum | 3 | 2.333 | 3531 | 0 |
| size_category | small | all_decisions/sum | 27 | 2.778 | 1.035e+04 | 0 |
| k | 1 | all_decisions/sum | 1 | 5 | 1853 | 0 |
| distribution | regression | all_decisions/sum | 3 | 2.333 | 3531 | 0 |
| family | regression | all_decisions/max | 3 | 2.333 | 3531 | 0 |
| size_category | small | all_decisions/max | 27 | 2.778 | 1.082e+04 | 0 |
| k | 1 | all_decisions/max | 1 | 5 | 1853 | 0 |
| distribution | regression | all_decisions/max | 3 | 2.333 | 3531 | 0 |
| family | regression | conflict_triggered/sum | 3 | 2.333 | 825 | 0 |
| size_category | small | conflict_triggered/sum | 27 | 3.407 | 2440 | 0.6296 |
| k | 1 | conflict_triggered/sum | 1 | 5 | 1005 | 0 |
| distribution | regression | conflict_triggered/sum | 3 | 2.333 | 825 | 0 |
| family | regression | conflict_triggered/max | 3 | 2.333 | 825 | 0 |
| size_category | small | conflict_triggered/max | 27 | 3.296 | 2622 | 0.5185 |
| k | 1 | conflict_triggered/max | 1 | 5 | 1005 | 0 |
| distribution | regression | conflict_triggered/max | 3 | 2.333 | 825 | 0 |
| k | 2 | greedy | 27 | 11.56 | 447 | 4 |
| k | 2 | all_decisions/sum | 27 | 7.741 | 2.236e+04 | 0.1852 |
| k | 2 | all_decisions/max | 27 | 7.926 | 2.595e+04 | 0.3704 |
| k | 2 | conflict_triggered/sum | 27 | 8.741 | 1.062e+04 | 1.185 |
| k | 2 | conflict_triggered/max | 27 | 8.704 | 1.184e+04 | 1.148 |
| k | 3 | greedy | 13 | 2.769 | 232.2 | 1.692 |
| k | 3 | all_decisions/sum | 13 | 1.077 | 1.301e+04 | 0 |
| k | 3 | all_decisions/max | 13 | 1.077 | 1.284e+04 | 0 |
| k | 3 | conflict_triggered/sum | 13 | 1.692 | 1748 | 0.6154 |
| k | 3 | conflict_triggered/max | 13 | 1.692 | 1748 | 0.6154 |
| family | independent_cliques | greedy | 12 | 3.167 | 492.5 | 1.083 |
| distribution | uniform | greedy | 28 | 9.607 | 973.6 | 3.679 |
| family | independent_cliques | all_decisions/sum | 12 | 2.083 | 5.928e+04 | 0 |
| distribution | uniform | all_decisions/sum | 28 | 8.214 | 5.504e+04 | 2.286 |
| family | independent_cliques | all_decisions/max | 12 | 2.083 | 5.931e+04 | 0 |
| distribution | uniform | all_decisions/max | 28 | 8.071 | 5.713e+04 | 2.143 |
| family | independent_cliques | conflict_triggered/sum | 12 | 2.083 | 5498 | 0 |
| distribution | uniform | conflict_triggered/sum | 28 | 8.607 | 2.058e+04 | 2.679 |
| family | independent_cliques | conflict_triggered/max | 12 | 2.083 | 5498 | 0 |
| distribution | uniform | conflict_triggered/max | 28 | 8.5 | 2.103e+04 | 2.571 |
| size_category | medium | greedy | 28 | 8.821 | 602.1 | 2.964 |
| distribution | moderate | greedy | 28 | 12.18 | 2343 | 5.036 |
| size_category | medium | all_decisions/sum | 28 | 6.286 | 4.524e+04 | 0.4286 |
| distribution | moderate | all_decisions/sum | 28 | 10.82 | 6.545e+04 | 3.679 |
| size_category | medium | all_decisions/max | 28 | 6.464 | 4.816e+04 | 0.6071 |
| distribution | moderate | all_decisions/max | 28 | 11 | 6.593e+04 | 3.857 |
| size_category | medium | conflict_triggered/sum | 28 | 6.929 | 1.345e+04 | 1.071 |
| distribution | moderate | conflict_triggered/sum | 28 | 11.04 | 2.712e+04 | 3.893 |
| size_category | medium | conflict_triggered/max | 28 | 7 | 1.444e+04 | 1.143 |
| distribution | moderate | conflict_triggered/max | 28 | 11.21 | 2.764e+04 | 4.071 |
| k | 4 | greedy | 30 | 11.83 | 2085 | 4.8 |
| k | 4 | all_decisions/sum | 30 | 11.83 | 8.593e+04 | 4.8 |
| k | 4 | all_decisions/max | 30 | 11.83 | 8.594e+04 | 4.8 |
| k | 4 | conflict_triggered/sum | 30 | 11.83 | 3.881e+04 | 4.8 |
| k | 4 | conflict_triggered/max | 30 | 11.83 | 3.887e+04 | 4.8 |
| size_category | large | greedy | 32 | 13.16 | 3689 | 5.281 |
| distribution | skewed | greedy | 28 | 6.393 | 1717 | 2.179 |
| size_category | large | all_decisions/sum | 32 | 13.16 | 1.131e+05 | 5.281 |
| distribution | skewed | all_decisions/sum | 28 | 4.714 | 6.358e+04 | 0.5 |
| size_category | large | all_decisions/max | 32 | 13.16 | 1.131e+05 | 5.281 |
| distribution | skewed | all_decisions/max | 28 | 4.857 | 6.44e+04 | 0.6429 |
| size_category | large | conflict_triggered/sum | 32 | 13.16 | 4.959e+04 | 5.281 |
| distribution | skewed | conflict_triggered/sum | 28 | 5.357 | 2.468e+04 | 1.143 |
| size_category | large | conflict_triggered/max | 32 | 13.16 | 4.964e+04 | 5.281 |
| distribution | skewed | conflict_triggered/max | 28 | 5.25 | 2.495e+04 | 1.036 |
| k | 8 | greedy | 16 | 5.562 | 3972 | 2 |
| k | 8 | all_decisions/sum | 16 | 5.562 | 1.132e+05 | 2 |
| k | 8 | all_decisions/max | 16 | 5.562 | 1.132e+05 | 2 |
| k | 8 | conflict_triggered/sum | 16 | 5.562 | 3.464e+04 | 2 |
| k | 8 | conflict_triggered/max | 16 | 5.562 | 3.464e+04 | 2 |
| family | staggered | greedy | 12 | 11.75 | 1148 | 6.333 |
| family | staggered | all_decisions/sum | 12 | 9.75 | 4.696e+04 | 4.333 |
| family | staggered | all_decisions/max | 12 | 10.08 | 4.75e+04 | 4.667 |
| family | staggered | conflict_triggered/sum | 12 | 10.83 | 2.155e+04 | 5.417 |
| family | staggered | conflict_triggered/max | 12 | 10.83 | 2.144e+04 | 5.417 |
| family | nested | greedy | 12 | 20.58 | 4196 | 5.917 |
| family | nested | all_decisions/sum | 12 | 18.83 | 7.537e+04 | 4.167 |
| family | nested | all_decisions/max | 12 | 18.83 | 8.047e+04 | 4.167 |
| family | nested | conflict_triggered/sum | 12 | 18.83 | 6.341e+04 | 4.167 |
| family | nested | conflict_triggered/max | 12 | 18.83 | 6.495e+04 | 4.167 |
| family | shared_peaks | greedy | 12 | 7.333 | 1162 | 2.667 |
| family | shared_peaks | all_decisions/sum | 12 | 4.667 | 5.341e+04 | 0 |
| family | shared_peaks | all_decisions/max | 12 | 5.083 | 5.417e+04 | 0.4167 |
| family | shared_peaks | conflict_triggered/sum | 12 | 4.667 | 1.333e+04 | 0 |
| family | shared_peaks | conflict_triggered/max | 12 | 5.083 | 1.477e+04 | 0.4167 |
| family | skewed_short_long | greedy | 12 | 1.833 | 634.2 | 1.083 |
| family | skewed_short_long | all_decisions/sum | 12 | 0.75 | 5.247e+04 | 0 |
| family | skewed_short_long | all_decisions/max | 12 | 0.75 | 5.35e+04 | 0 |
| family | skewed_short_long | conflict_triggered/sum | 12 | 0.75 | 4541 | 0 |
| family | skewed_short_long | conflict_triggered/max | 12 | 0.75 | 4541 | 0 |
| family | eviction_chains | greedy | 12 | 12.33 | 829.7 | 7.167 |
| family | eviction_chains | all_decisions/sum | 12 | 10.5 | 4.728e+04 | 5.333 |
| family | eviction_chains | all_decisions/max | 12 | 10.17 | 4.742e+04 | 5 |
| family | eviction_chains | conflict_triggered/sum | 12 | 12.33 | 7491 | 7.167 |
| family | eviction_chains | conflict_triggered/max | 12 | 11.83 | 7485 | 6.667 |
| family | mixed | greedy | 12 | 8.75 | 3282 | 1.167 |
| family | mixed | all_decisions/sum | 12 | 8.833 | 9.475e+04 | 1.25 |
| family | mixed | all_decisions/max | 12 | 8.833 | 9.503e+04 | 1.25 |
| family | mixed | conflict_triggered/sum | 12 | 8.833 | 5.308e+04 | 1.25 |
| family | mixed | conflict_triggered/max | 12 | 8.833 | 5.308e+04 | 1.25 |

## Cases with nonzero Greedy gaps

| Workload | K | Greedy ECU | Optimal ECU | Gap |
| --- | --- | --- | --- | --- |
| regression_five_registers | 1 | 6 | 5 | 1 |
| regression_five_registers | 2 | 3 | 2 | 1 |
| independent_cliques_n6_s1907337_uniform_nonuniform | 2 | 11 | 4 | 7 |
| independent_cliques_n12_s1907343_moderate_nonuniform | 2 | 15 | 9 | 6 |
| staggered_n6_s1908337_moderate_nonuniform | 2 | 11 | 5 | 6 |
| staggered_n12_s1908343_skewed_uniform | 2 | 10 | 8 | 2 |
| staggered_n12_s1908343_skewed_nonuniform | 2 | 24 | 8 | 16 |
| staggered_n32_s1908363_uniform_uniform | 4 | 32 | 20 | 12 |
| staggered_n32_s1908363_uniform_nonuniform | 4 | 60 | 20 | 40 |
| nested_n6_s1909337_skewed_nonuniform | 2 | 11 | 4 | 7 |
| nested_n6_s1909337_skewed_nonuniform | 3 | 9 | 2 | 7 |
| nested_n12_s1909343_uniform_nonuniform | 2 | 24 | 17 | 7 |
| nested_n12_s1909343_uniform_nonuniform | 4 | 13 | 6 | 7 |
| nested_n32_s1909363_moderate_nonuniform | 4 | 63 | 45 | 18 |
| nested_n32_s1909363_moderate_nonuniform | 8 | 49 | 24 | 25 |
| shared_peaks_n6_s1910337_uniform_nonuniform | 2 | 11 | 6 | 5 |
| shared_peaks_n6_s1910337_uniform_nonuniform | 3 | 9 | 2 | 7 |
| shared_peaks_n12_s1910343_moderate_uniform | 2 | 11 | 8 | 3 |
| shared_peaks_n12_s1910343_moderate_nonuniform | 2 | 32 | 15 | 17 |
| skewed_short_long_n6_s1911337_moderate_nonuniform | 2 | 9 | 3 | 6 |
| skewed_short_long_n12_s1911343_skewed_nonuniform | 2 | 9 | 2 | 7 |
| eviction_chains_n6_s1912337_skewed_uniform | 3 | 6 | 3 | 3 |
| eviction_chains_n6_s1912337_skewed_nonuniform | 3 | 8 | 3 | 5 |
| eviction_chains_n12_s1912343_uniform_uniform | 2 | 20 | 19 | 1 |
| eviction_chains_n12_s1912343_uniform_nonuniform | 2 | 40 | 23 | 17 |
| eviction_chains_n32_s1912363_moderate_uniform | 4 | 20 | 0 | 20 |
| eviction_chains_n32_s1912363_moderate_nonuniform | 4 | 40 | 0 | 40 |
| mixed_n64_s1913395_skewed_nonuniform | 4 | 28 | 21 | 7 |
| mixed_n64_s1913395_skewed_nonuniform | 8 | 13 | 6 | 7 |

## Sum/max and trigger differences

decisions_differ: 34; spills_differ: 15; execution_cost_differs: 9; identical_allocations_different_work: 22.

Trigger pairs: 174; execution costs differ in 13.

## Oracle proof/computational limits

{('interval_flow', 'optimal'): 87, ('exhaustive_reference', 'optimal'): 73, ('exhaustive_reference', 'incomplete'): 14}

| Calibration | K | Status | Work | Network nodes | Residual edges | Reason |
| --- | --- | --- | --- | --- | --- | --- |
| calibration_staggered_n32_s1950032_moderate_uniform | 2 | optimal | 1890 | 64 | 190 |  |
| calibration_staggered_n32_s1950032_moderate_uniform | 8 | optimal | 7305 | 64 | 190 |  |
| calibration_staggered_n128_s1950128_moderate_uniform | 2 | optimal | 7778 | 256 | 766 |  |
| calibration_staggered_n128_s1950128_moderate_uniform | 8 | optimal | 29577 | 256 | 766 |  |
| calibration_staggered_n512_s1950512_moderate_uniform | 2 | optimal | 31330 | 1024 | 3070 |  |
| calibration_staggered_n512_s1950512_moderate_uniform | 8 | optimal | 118665 | 1024 | 3070 |  |
| calibration_nested_n32_s1950032_moderate_uniform | 2 | optimal | 3712 | 64 | 190 |  |
| calibration_nested_n32_s1950032_moderate_uniform | 8 | optimal | 9435 | 64 | 190 |  |
| calibration_nested_n128_s1950128_moderate_uniform | 2 | optimal | 37912 | 256 | 766 |  |
| calibration_nested_n128_s1950128_moderate_uniform | 8 | optimal | 61999 | 256 | 766 |  |
| calibration_nested_n512_s1950512_moderate_uniform | 2 | optimal | 520312 | 1024 | 3070 |  |
| calibration_nested_n512_s1950512_moderate_uniform | 8 | optimal | 615823 | 1024 | 3070 |  |

## Search work and failures

| Operation | Total AWU |
| --- | --- |
| neighbor_inspections | 6.334e+06 |
| state_clone_entries | 3.64e+06 |
| evaluation_order_units | 1.318e+06 |
| conflict_queries | 8.608e+05 |
| evaluation_features | 5.069e+05 |
| conflicts_collected | 3.678e+05 |
| neighbor_order_units | 1.831e+05 |
| heap_pop_units | 1.355e+05 |
| action_candidates | 1.328e+05 |
| physical_register_comparisons | 1.048e+05 |

Budget-limited policy runs: 102; fallback events: 2593.

| Workload | K | Policy | Error |
| --- | --- | --- | --- |

Each workload's structural contract and graph/interval equality are checked before measurement. Families describe interference opportunities, not guaranteed eviction events or wins. Nonuniform frequencies are annotations, not a CFG model. Old control suite definitions/outputs remain unchanged. Scoring, policies, and search budgets are not tuned from outcomes. Bellman-Ford and rational arithmetic favor auditability over speed; diagnostic work counts do not account for bigint bit complexity and are not allocator AWU or CPU cycles.
