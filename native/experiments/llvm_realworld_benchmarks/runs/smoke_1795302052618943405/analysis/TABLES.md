# Saved-data results

Exploratory single session; wall time per complete executable invocation, not function timing. Missing/failed cases remain listed. Paired percentile bootstrap intervals resample matched rounds (10,000 deterministic draws); no multiplicity correction. Short tests and low sample counts do not establish reliable improvements.

|Workload|Configuration|Status|Build mean (s)|RA mean (s)|Search mean (s)|Runtime mean (s)|Runtime SD (s)|Runtime vs Greedy (%)|Build vs Greedy (%)|Code equal|
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
|example_c|greedy|complete|0.175913|0.000273|0|0.0417307|0.000338876|0|0|True|
|example_c|conflict_max_d1_w2|complete|0.177254|0.000951|0|0.0426217|0.000369153|2.13516|0.762459|True|
|example_cpp|greedy|complete|0.371284|0.000278|0|0.0785421|0.000503091|0|0|True|
|example_cpp|conflict_max_d1_w2|complete|0.445343|0.080534|0.0779028|0.0794691|0.00085272|1.18028|19.9465|False|
