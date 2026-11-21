# Saved-data results

Exploratory single session; wall time per complete executable invocation, not function timing. Missing/failed cases remain listed. Paired percentile bootstrap intervals resample matched rounds (10,000 deterministic draws); no multiplicity correction. Short tests and low sample counts do not establish reliable improvements.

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
