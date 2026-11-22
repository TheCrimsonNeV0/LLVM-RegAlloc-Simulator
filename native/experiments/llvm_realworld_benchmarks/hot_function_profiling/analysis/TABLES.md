# Multi-block observations

Runtime is seconds per original program invocation, averaged within each batch. A batch is one observation. Intervals use paired hierarchical bootstrap: resample the three blocks, then matched rounds within each sampled block (10,000 deterministic draws). Three sequential blocks on one host are not three independent machines/days. Comparisons are exploratory and unadjusted for multiplicity.

|Workload|Policy|Status|Runtime n|Mean (s)|SD (s)|Runtime change (%)|95% interval (%)|Compile n|Build mean (s)|Compile change (%)|
|---|---|---|---:|---:|---:|---:|---|---:|---:|---:|
|llvm_mst|greedy|complete|30|0.0262239|0.00135248|0|[0.000, 0.000]|10|0.2618|0|
|llvm_mst|conflict_max_d1_w2|complete|30|0.0261198|0.00118224|-0.396634|[-2.951, 2.863]|10|0.278246|6.28194|
|llvm_mst|conflict_max_d2_w3|complete|30|0.0258814|0.00105287|-1.30598|[-3.161, 0.142]|10|0.298724|14.1038|
|llvm_mst|conflict_sum_d2_w3|complete|30|0.026151|0.0013566|-0.277772|[-2.825, 1.937]|10|0.298855|14.1541|
|llvm_uuencode|greedy|complete|30|0.00579172|7.64949e-05|0|[0.000, 0.000]|10|0.1538|0|
|llvm_uuencode|conflict_max_d1_w2|complete|30|0.0058266|9.31733e-05|0.602248|[-0.253, 1.482]|10|0.334214|117.304|
|llvm_uuencode|conflict_max_d2_w3|complete|30|0.00580367|5.23616e-05|0.206393|[-0.495, 0.753]|10|0.742695|382.896|
|llvm_uuencode|conflict_sum_d2_w3|complete|30|0.0058276|0.000101266|0.61946|[0.289, 1.059]|10|0.597323|288.376|
|llvm_stepanov|greedy|complete|30|2.73842|0.0254018|0|[0.000, 0.000]|10|0.289614|0|
|llvm_stepanov|conflict_max_d1_w2|complete|30|2.74396|0.025282|0.202275|[-0.302, 0.787]|10|0.30105|3.94886|
|llvm_stepanov|conflict_max_d2_w3|complete|30|2.73513|0.024636|-0.120235|[-0.544, 0.200]|10|0.31166|7.61244|
|llvm_stepanov|conflict_sum_d2_w3|complete|30|2.74082|0.0301686|0.0874505|[-0.318, 0.524]|10|0.312667|7.95989|
|llvm_basicmath|greedy|complete|30|0.107638|0.00170331|0|[0.000, 0.000]|10|0.284482|0|
|llvm_basicmath|conflict_max_d1_w2|complete|30|0.107631|0.00108467|-0.00563799|[-0.747, 0.704]|10|0.304119|6.90263|
|llvm_basicmath|conflict_max_d2_w3|complete|30|0.107384|0.00107608|-0.235604|[-0.871, 0.340]|10|0.332384|16.8383|
|llvm_basicmath|conflict_sum_d2_w3|complete|30|0.107691|0.00130718|0.0499234|[-0.708, 0.849]|10|0.329999|16|
|llvm_siod|greedy|no_valid_experimental_configuration|0|NA|NA|NA|NA|0|NA|NA|
|llvm_siod|conflict_max_d1_w2|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_siod|conflict_max_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_siod|conflict_sum_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_minisat|greedy|complete|30|0.629976|0.00696969|0|[0.000, 0.000]|3|0.84909|0|
|llvm_minisat|conflict_max_d1_w2|complete|30|0.625366|0.00771866|-0.731749|[-1.595, 0.153]|3|3.03376|257.295|
|llvm_minisat|conflict_max_d2_w3|complete|30|0.635633|0.00534231|0.897891|[0.395, 1.413]|3|13.5622|1497.27|
|llvm_minisat|conflict_sum_d2_w3|complete|30|0.649425|0.0113385|3.08725|[2.314, 4.182]|3|9.14373|976.885|
|llvm_sgefa|greedy|no_valid_experimental_configuration|0|NA|NA|NA|NA|0|NA|NA|
|llvm_sgefa|conflict_max_d1_w2|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_sgefa|conflict_max_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_sgefa|conflict_sum_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|
|llvm_amgmk|greedy|complete|30|2.85234|0.125572|0|[0.000, 0.000]|3|0.864978|0|
|llvm_amgmk|conflict_max_d1_w2|complete|30|2.94491|0.019012|3.24557|[0.896, 4.513]|3|14.6495|1593.63|
|llvm_amgmk|conflict_max_d2_w3|complete|30|2.95524|0.0442014|3.60756|[1.213, 5.025]|3|56.8397|6471.23|
|llvm_amgmk|conflict_sum_d2_w3|timeout|0|NA|NA|NA|NA|0|NA|NA|
