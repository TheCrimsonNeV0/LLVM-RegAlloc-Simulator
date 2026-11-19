# Reproducible synthetic allocation benchmark

Hypothetical analytical costs only; these programs are not representative real compiler workloads. No Python runtime measurements are used. ATU, AWU, and ECU remain distinct dimensions.

Suite: `default`; profile: `baseline`; rows: **925**; failures/unsupported: **0**.

[Full per-run results](results.csv), [all primitive counters](work_counters.csv), [sum/max pairs](sum_max.csv), [matched ablations](ablations.csv), [exact inputs and settings](experiment.json).

Replay: `python benchmark.py --replay benchmark_results/default/experiment.json --output benchmark_results/replay`.

## Settings and workload metadata

Anchor search configuration: `{"decision_work_budget": 10000, "depth": 2, "global_work_budget": 100000, "quiescence_depth": 2, "risk": "sum", "symmetry_reduction": true, "trigger": "conflict_triggered", "width": 3}`. Depth {1,2,3}, width {1,2,3}, and quiescence {0,2} are one-factor comparisons, not a Cartesian sweep. The same budgets, symmetry setting, cap, costs, and frequencies are used for each matched pair.

All totals exclude common preprocessing and original instruction costs. Search sees the selected execution prices; Greedy retains its unchanged density heuristic. Budget exhaustion is a valid bounded-search outcome, not a failed allocation.

| Workload | Category | Use distribution | Frequency | Instructions | Vregs | Density | Peak live | Penalty range |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| regression_five_registers | regression | regression | uniform | 6 | 5 | 0.4 | 3 | 2.0–3.0 |
| low_6_uniform_s7391_uniform | low | uniform | uniform | 12 | 6 | 0.2 | 2 | 2.0–2.0 |
| low_6_uniform_s7391_nonuniform | low | uniform | nonuniform | 12 | 6 | 0.2 | 2 | 11.0–11.0 |
| low_12_moderate_s7551_uniform | low | moderate | uniform | 36 | 12 | 0.09091 | 2 | 2.0–4.0 |
| low_12_moderate_s7551_nonuniform | low | moderate | nonuniform | 36 | 12 | 0.09091 | 2 | 11.0–31.0 |
| medium_6_moderate_s8491_uniform | medium | moderate | uniform | 18 | 6 | 0.4 | 3 | 2.0–4.0 |
| medium_6_moderate_s8491_nonuniform | medium | moderate | nonuniform | 18 | 6 | 0.4 | 3 | 11.0–31.0 |
| medium_12_skewed_s8651_uniform | medium | skewed | uniform | 35 | 12 | 0.4545 | 6 | 2.0–13.0 |
| medium_12_skewed_s8651_nonuniform | medium | skewed | nonuniform | 35 | 12 | 0.4545 | 6 | 11.0–121.0 |
| high_6_skewed_s9591_uniform | high | skewed | uniform | 23 | 6 | 1 | 6 | 2.0–13.0 |
| high_6_skewed_s9591_nonuniform | high | skewed | nonuniform | 23 | 6 | 1 | 6 | 11.0–121.0 |
| high_12_uniform_s9451_uniform | high | uniform | uniform | 24 | 12 | 1 | 12 | 2.0–2.0 |
| high_12_uniform_s9451_nonuniform | high | uniform | nonuniform | 24 | 12 | 1 | 12 | 11.0–11.0 |

## Primary per-algorithm results

Regression workload and ablations are excluded from aggregates. Means weight each workload/frequency/K case equally; these are descriptive, not statistical population estimates.

| Algorithm | Cases | Mean ECU | Mean AWU | Mean allocation ATU | ECU better/tied/worse | Budget-limited cases | Wins at R=10000 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| greedy | 36 | 21.97 | 833.7 | 833.7 | reference | 0 | 0 |
| all_decisions/sum | 36 | 21.97 | 4.075e+04 | 4.075e+04 | 0/36/0 | 8 | 0 |
| all_decisions/max | 36 | 21.97 | 4.102e+04 | 4.102e+04 | 0/36/0 | 8 | 0 |
| conflict_triggered/sum | 36 | 21.97 | 2.675e+04 | 2.675e+04 | 0/36/0 | 8 | 0 |
| conflict_triggered/max | 36 | 21.97 | 2.69e+04 | 2.69e+04 | 0/36/0 | 8 | 0 |

## Aggregate results by workload category

| Dimension | Category | Algorithm | Cases | Mean ECU | Mean AWU |
| --- | --- | --- | --- | --- | --- |
| density_category | high | greedy | 16 | 32.5 | 1348 |
| density_category | high | all_decisions/sum | 16 | 32.5 | 6.123e+04 |
| density_category | high | all_decisions/max | 16 | 32.5 | 6.183e+04 |
| density_category | high | conflict_triggered/sum | 16 | 32.5 | 5.207e+04 |
| density_category | high | conflict_triggered/max | 16 | 32.5 | 5.236e+04 |
| density_category | low | greedy | 8 | 0 | 193 |
| density_category | low | all_decisions/sum | 8 | 0 | 1.89e+04 |
| density_category | low | all_decisions/max | 8 | 0 | 1.89e+04 |
| density_category | low | conflict_triggered/sum | 8 | 0 | 884.5 |
| density_category | low | conflict_triggered/max | 8 | 0 | 884.5 |
| density_category | medium | greedy | 12 | 22.58 | 575.5 |
| density_category | medium | all_decisions/sum | 12 | 22.58 | 2.8e+04 |
| density_category | medium | all_decisions/max | 12 | 22.58 | 2.803e+04 |
| density_category | medium | conflict_triggered/sum | 12 | 22.58 | 1.023e+04 |
| density_category | medium | conflict_triggered/max | 12 | 22.58 | 1.028e+04 |
| distribution | moderate | greedy | 10 | 3.7 | 218.2 |
| distribution | moderate | all_decisions/sum | 10 | 3.7 | 1.931e+04 |
| distribution | moderate | all_decisions/max | 10 | 3.7 | 1.931e+04 |
| distribution | moderate | conflict_triggered/sum | 10 | 3.7 | 1241 |
| distribution | moderate | conflict_triggered/max | 10 | 3.7 | 1241 |
| distribution | skewed | greedy | 14 | 25.07 | 666.9 |
| distribution | skewed | all_decisions/sum | 14 | 25.07 | 2.911e+04 |
| distribution | skewed | all_decisions/max | 14 | 25.07 | 2.963e+04 |
| distribution | skewed | conflict_triggered/sum | 14 | 25.07 | 1.207e+04 |
| distribution | skewed | conflict_triggered/max | 14 | 25.07 | 1.245e+04 |
| distribution | uniform | greedy | 12 | 33.58 | 1541 |
| distribution | uniform | all_decisions/sum | 12 | 33.58 | 7.219e+04 |
| distribution | uniform | all_decisions/max | 12 | 33.58 | 7.241e+04 |
| distribution | uniform | conflict_triggered/sum | 12 | 33.58 | 6.513e+04 |
| distribution | uniform | conflict_triggered/max | 12 | 33.58 | 6.513e+04 |
| frequency_category | nonuniform | greedy | 18 | 37.22 | 833.7 |
| frequency_category | nonuniform | all_decisions/sum | 18 | 37.22 | 4.075e+04 |
| frequency_category | nonuniform | all_decisions/max | 18 | 37.22 | 4.102e+04 |
| frequency_category | nonuniform | conflict_triggered/sum | 18 | 37.22 | 2.675e+04 |
| frequency_category | nonuniform | conflict_triggered/max | 18 | 37.22 | 2.69e+04 |
| frequency_category | uniform | greedy | 18 | 6.722 | 833.7 |
| frequency_category | uniform | all_decisions/sum | 18 | 6.722 | 4.075e+04 |
| frequency_category | uniform | all_decisions/max | 18 | 6.722 | 4.102e+04 |
| frequency_category | uniform | conflict_triggered/sum | 18 | 6.722 | 2.675e+04 |
| frequency_category | uniform | conflict_triggered/max | 18 | 6.722 | 2.69e+04 |

## Sum versus max

Primary synthetic: 72 available pairs; decisions_differ=16; assignments_differ=8; spills_differ=8; execution_cost_differs=0; identical_allocations_different_work=14.

All settings including regression: 444 available pairs; decisions_differ=112; assignments_differ=72; spills_differ=66; execution_cost_differs=0; identical_allocations_different_work=68.

Examples (first 12 in fixed suite order; complete cases in sum_max.csv):

| Workload | K | Trigger | Setting | Different decisions | Different spills | ECU sum/max | AWU sum/max |
| --- | --- | --- | --- | --- | --- | --- | --- |
| medium_12_skewed_s8651_uniform | 2 | all_decisions | primary | True | True | 16.0/16.0 | 22469.0/24211.0 |
| medium_12_skewed_s8651_uniform | 2 | all_decisions | depth_1 | True | True | 16.0/16.0 | 8715.0/10564.0 |
| medium_12_skewed_s8651_uniform | 2 | all_decisions | depth_3 | True | True | 16.0/16.0 | 40760.0/42702.0 |
| medium_12_skewed_s8651_uniform | 2 | all_decisions | quiescence_0 | True | True | 16.0/16.0 | 20246.0/20899.0 |
| medium_12_skewed_s8651_uniform | 2 | all_decisions | width_1 | True | True | 16.0/16.0 | 13957.0/16492.0 |
| medium_12_skewed_s8651_uniform | 2 | all_decisions | width_2 | True | True | 16.0/16.0 | 20738.0/22238.0 |
| medium_12_skewed_s8651_uniform | 3 | all_decisions | primary | True | False | 12.0/12.0 | 45561.0/48081.0 |
| medium_12_skewed_s8651_uniform | 3 | all_decisions | depth_1 | True | True | 12.0/12.0 | 16378.0/16458.0 |
| medium_12_skewed_s8651_uniform | 3 | all_decisions | depth_3 | True | False | 12.0/12.0 | 75255.0/81233.0 |
| medium_12_skewed_s8651_uniform | 3 | all_decisions | quiescence_0 | True | False | 12.0/12.0 | 38213.0/38860.0 |
| medium_12_skewed_s8651_uniform | 3 | all_decisions | width_1 | True | False | 12.0/12.0 | 25515.0/28149.0 |
| medium_12_skewed_s8651_uniform | 3 | all_decisions | width_2 | True | False | 12.0/12.0 | 38382.0/39675.0 |

## Controlled ablations

Synthetic cases only (the CSV also includes regression). Deltas are candidate minus the depth=2/width=3/quiescence=2 anchor; budget truncation can mask the intended factor. Each pair differs in one factor only.

| Algorithm | Factor | Value | Pairs | Mean ECU delta | Mean AWU delta | Mean budget-exhaustion delta |
| --- | --- | --- | --- | --- | --- | --- |
| all_decisions/sum | depth | 1 | 36 | 0 | -1.644e+04 | -2.111 |
| all_decisions/sum | depth | 3 | 36 | 0 | 1.139e+04 | 0.8889 |
| all_decisions/sum | quiescence_depth | 0 | 36 | 0 | -3470 | -1.167 |
| all_decisions/sum | width | 1 | 36 | 0 | -1.026e+04 | -1.722 |
| all_decisions/sum | width | 2 | 36 | 0 | -3286 | -0.5556 |
| all_decisions/max | depth | 1 | 36 | 0 | -1.511e+04 | -2.5 |
| all_decisions/max | depth | 3 | 36 | 0 | 1.131e+04 | 0.3333 |
| all_decisions/max | quiescence_depth | 0 | 36 | 0 | -3346 | -1 |
| all_decisions/max | width | 1 | 36 | 0 | -7742 | -2.056 |
| all_decisions/max | width | 2 | 36 | 0 | -2947 | -0.2222 |
| conflict_triggered/sum | depth | 1 | 36 | 0 | -9377 | -2 |
| conflict_triggered/sum | depth | 3 | 36 | 0 | 2767 | 0.2778 |
| conflict_triggered/sum | quiescence_depth | 0 | 36 | 0 | -1565 | -1.222 |
| conflict_triggered/sum | width | 1 | 36 | 0 | -3047 | -1.222 |
| conflict_triggered/sum | width | 2 | 36 | 0 | -654.3 | -0.3333 |
| conflict_triggered/max | depth | 1 | 36 | 0 | -9559 | -1.944 |
| conflict_triggered/max | depth | 3 | 36 | 0 | 2912 | 0.2778 |
| conflict_triggered/max | quiescence_depth | 0 | 36 | 0 | -1256 | -1.111 |
| conflict_triggered/max | width | 1 | 36 | 0 | -3194 | -1.222 |
| conflict_triggered/max | width | 2 | 36 | 0 | -801.4 | -0.3333 |

## Largest search-work contributors

Sum across successful primary synthetic search rows; includes reused primitives as well as search-specific overhead. Composite informational counters remain zero-priced.

| Operation | AWU | Share |
| --- | --- | --- |
| neighbor_inspections | 2.499e+06 | 51.3% |
| state_clone_entries | 8.94e+05 | 18.3% |
| conflict_queries | 3.586e+05 | 7.4% |
| evaluation_features | 1.671e+05 | 3.4% |
| conflicts_collected | 1.556e+05 | 3.2% |
| evaluation_order_units | 1.502e+05 | 3.1% |
| action_candidates | 9.246e+04 | 1.9% |
| candidate_evaluations | 6.892e+04 | 1.4% |
| victim_weight_reads | 6.892e+04 | 1.4% |
| eviction_limit_checks | 5.062e+04 | 1.0% |

## Regression, correctness, and limitations

| Algorithm | Status | Spills | ECU | AWU | Total R=1 | Total R=100 |
| --- | --- | --- | --- | --- | --- | --- |
| greedy | ok | ['v1'] | 3 | 160 | 163 | 460 |
| all_decisions/sum | ok | ['v3'] | 2 | 3393 | 3395 | 3593 |
| all_decisions/max | ok | ['v3'] | 2 | 3393 | 3395 | 3593 |
| conflict_triggered/sum | ok | ['v3'] | 2 | 1091 | 1093 | 1291 |
| conflict_triggered/max | ok | ['v3'] | 2 | 1091 | 1093 | 1291 |

All rows: 925 successful; 174 budget-limited; 2102 exhaustion events; 2102 fallback events.

No correctness failures or unsupported configurations occurred.

Synthetic programs use single-definition INPUT/OUTPUT groups: they deliberately exercise live-value overlap, not realistic arithmetic, CFGs, or compiler input distributions. Nonuniform profiles annotate definitions at 1 and uses at 10; no actual loops are simulated. Distribution labels describe use-count generation; measured penalty range/CV is exported. The default suite is a small balanced coverage subset, not a full factorial experiment. Cloning costs and budget fallbacks can dominate; hypothetical ATU coefficients are not CPU measurements. Static sum/max risks are correlated heuristic estimates. No policy was tuned or changed based on outcomes.
