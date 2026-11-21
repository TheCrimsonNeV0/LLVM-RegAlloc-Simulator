# Saved-data results

Exploratory single session; wall time per complete executable invocation, not function timing. Missing/failed cases remain listed. Paired percentile bootstrap intervals resample matched rounds (10,000 deterministic draws); no multiplicity correction. Short tests and low sample counts do not establish reliable improvements.

|Workload|Configuration|Status|Build mean (s)|RA mean (s)|Search mean (s)|Runtime mean (s)|Runtime SD (s)|Runtime vs Greedy (%)|Build vs Greedy (%)|Code equal|
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
|example_c|greedy|complete|0.175289|0.00028|0|0.0503688|0.0115733|0|0|True|
|example_c|conflict_max_d1_w2|complete|0.178182|0.000927|0|0.0420325|5.04528e-05|-16.5505|1.65054|True|
|example_cpp|greedy|complete|0.362738|0.000264|0|0.0785713|0.000256359|0|0|True|
|example_cpp|conflict_max_d1_w2|complete|0.448421|0.080303|0.0777751|0.0787264|4.95279e-05|0.197384|23.6212|False|
