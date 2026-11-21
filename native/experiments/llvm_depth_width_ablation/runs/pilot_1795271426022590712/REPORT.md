# Depth–Width Ablation: pilot

This saved run planned 75 cases; 75 completed and 0 were failed, incomplete, or missing. Results are exploratory within this machine/session. Pilot/smoke observations are diagnostics, not substitutes for the full five-compilation/twelve-runtime design.

## Design and scope

Unchanged Experiment 2 allocator (`c55ae94`); LLVM `3623fe661ae35c6c80ac221f14d85be76aa870f1`. Source and tool hashes, commands, seeds, selected CPU 0, permitted CPUs, timeout, dependency versions, clock/governor records and exact matrix are saved in configuration/environment JSON. Core evaluation and allocation semantics were not edited. The new run measures its own depth-2/width-3 controls.

## Observations

Timing units below are milliseconds for compilation and nanoseconds per amortized kernel call. SD is sample SD; IQR uses inclusive quartiles. NA means unavailable, not zero. All raw observations, including warmups and failed processes, are preserved separately. Timeout wall observations are not compile/runtime performance samples.

| Workload | Policy | d/w/q | Status | Compile mean ms | Median ms | SD ms | IQR ms | Runtime mean ns | Median ns | SD ns | IQR ns | Speedup/G | Δ runtime/control % |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| pressure_6 | greedy | baseline | complete | 17.947 | 17.947 | NA | NA | 82.382 | 81.907 | 1.123 | 0.627 | 1.0000 | NA |
| pressure_6 | conflict_sum_forced | 1/1/2 | complete | 26.831 | 26.831 | NA | NA | 80.497 | 80.295 | 1.087 | 0.728 | 1.0234 | 0.23 |
| pressure_6 | conflict_sum_forced | 1/2/2 | complete | 26.561 | 26.561 | NA | NA | 81.380 | 80.514 | 2.594 | 1.813 | 1.0123 | 1.33 |
| pressure_6 | conflict_sum_forced | 1/3/2 | complete | 27.032 | 27.032 | NA | NA | 84.791 | 81.370 | 7.671 | 4.816 | 0.9716 | 5.57 |
| pressure_6 | conflict_sum_forced | 1/5/2 | complete | 29.933 | 29.933 | NA | NA | 80.160 | 80.062 | 1.094 | 0.706 | 1.0277 | -0.19 |
| pressure_6 | conflict_sum_forced | 2/1/2 | complete | 29.047 | 29.047 | NA | NA | 81.301 | 81.447 | 1.008 | 0.992 | 1.0133 | 1.23 |
| pressure_6 | conflict_sum_forced | 2/2/2 | complete | 30.821 | 30.821 | NA | NA | 80.756 | 80.511 | 1.341 | 0.926 | 1.0201 | 0.55 |
| pressure_6 | conflict_sum_forced | 2/3/2 | complete | 34.244 | 34.244 | NA | NA | 80.316 | 80.221 | 0.876 | 1.052 | 1.0257 | 0.00 |
| pressure_6 | conflict_sum_forced | 2/5/2 | complete | 57.518 | 57.518 | NA | NA | 81.140 | 81.125 | 0.482 | 0.536 | 1.0153 | 1.03 |
| pressure_6 | conflict_sum_forced | 3/1/2 | complete | 28.921 | 28.921 | NA | NA | 81.165 | 81.047 | 0.853 | 0.730 | 1.0150 | 1.06 |
| pressure_6 | conflict_sum_forced | 3/2/2 | complete | 34.894 | 34.894 | NA | NA | 80.804 | 80.788 | 0.673 | 1.087 | 1.0195 | 0.61 |
| pressure_6 | conflict_sum_forced | 3/3/2 | complete | 40.338 | 40.338 | NA | NA | 80.037 | 80.111 | 0.290 | 0.216 | 1.0293 | -0.35 |
| pressure_6 | conflict_sum_forced | 3/5/2 | complete | 77.870 | 77.870 | NA | NA | 92.439 | 82.486 | 21.537 | 11.189 | 0.8912 | 15.09 |
| pressure_6 | conflict_max_forced | 1/1/2 | complete | 26.212 | 26.212 | NA | NA | 82.031 | 82.137 | 1.465 | 2.270 | 1.0043 | 2.04 |
| pressure_6 | conflict_max_forced | 1/2/2 | complete | 26.267 | 26.267 | NA | NA | 80.809 | 80.361 | 1.064 | 0.855 | 1.0195 | 0.52 |
| pressure_6 | conflict_max_forced | 1/3/2 | complete | 34.307 | 34.307 | NA | NA | 83.338 | 83.186 | 1.056 | 1.098 | 0.9885 | 3.66 |
| pressure_6 | conflict_max_forced | 1/5/2 | complete | 38.422 | 38.422 | NA | NA | 84.440 | 84.492 | 1.670 | 1.595 | 0.9756 | 5.03 |
| pressure_6 | conflict_max_forced | 2/1/2 | complete | 27.806 | 27.806 | NA | NA | 80.324 | 80.010 | 0.917 | 0.668 | 1.0256 | -0.09 |
| pressure_6 | conflict_max_forced | 2/2/2 | complete | 29.840 | 29.840 | NA | NA | 81.450 | 81.195 | 1.018 | 1.320 | 1.0114 | 1.31 |
| pressure_6 | conflict_max_forced | 2/3/2 | complete | 31.604 | 31.604 | NA | NA | 80.393 | 80.269 | 1.012 | 1.555 | 1.0247 | 0.00 |
| pressure_6 | conflict_max_forced | 2/5/2 | complete | 51.901 | 51.901 | NA | NA | 80.544 | 79.805 | 1.575 | 1.007 | 1.0228 | 0.19 |
| pressure_6 | conflict_max_forced | 3/1/2 | complete | 30.928 | 30.928 | NA | NA | 81.902 | 80.508 | 3.397 | 2.050 | 1.0059 | 1.88 |
| pressure_6 | conflict_max_forced | 3/2/2 | complete | 35.405 | 35.405 | NA | NA | 81.115 | 80.607 | 1.230 | 0.755 | 1.0156 | 0.90 |
| pressure_6 | conflict_max_forced | 3/3/2 | complete | 41.307 | 41.307 | NA | NA | 80.699 | 80.462 | 1.453 | 2.077 | 1.0209 | 0.38 |
| pressure_6 | conflict_max_forced | 3/5/2 | complete | 56.260 | 56.260 | NA | NA | 85.572 | 85.305 | 1.624 | 1.599 | 0.9627 | 6.44 |
| pressure_14 | greedy | baseline | complete | 22.381 | 22.381 | NA | NA | 146.005 | 145.228 | 3.602 | 4.924 | 1.0000 | NA |
| pressure_14 | conflict_sum_forced | 1/1/2 | complete | 146.299 | 146.299 | NA | NA | 134.963 | 135.108 | 0.622 | 0.380 | 1.0818 | -0.93 |
| pressure_14 | conflict_sum_forced | 1/2/2 | complete | 147.137 | 147.137 | NA | NA | 133.984 | 133.198 | 2.295 | 2.114 | 1.0897 | -1.65 |
| pressure_14 | conflict_sum_forced | 1/3/2 | complete | 160.464 | 160.464 | NA | NA | 141.128 | 134.572 | 14.628 | 8.404 | 1.0346 | 3.59 |
| pressure_14 | conflict_sum_forced | 1/5/2 | complete | 159.801 | 159.801 | NA | NA | 133.529 | 133.336 | 1.045 | 0.810 | 1.0934 | -1.99 |
| pressure_14 | conflict_sum_forced | 2/1/2 | complete | 289.672 | 289.672 | NA | NA | 135.412 | 135.399 | 1.268 | 2.163 | 1.0782 | -0.60 |
| pressure_14 | conflict_sum_forced | 2/2/2 | complete | 522.047 | 522.047 | NA | NA | 135.663 | 135.885 | 1.128 | 1.357 | 1.0762 | -0.42 |
| pressure_14 | conflict_sum_forced | 2/3/2 | complete | 662.680 | 662.680 | NA | NA | 136.234 | 135.826 | 1.270 | 0.765 | 1.0717 | 0.00 |
| pressure_14 | conflict_sum_forced | 2/5/2 | complete | 865.124 | 865.124 | NA | NA | 141.345 | 138.005 | 9.895 | 6.957 | 1.0330 | 3.75 |
| pressure_14 | conflict_sum_forced | 3/1/2 | complete | 420.780 | 420.780 | NA | NA | 135.340 | 134.971 | 1.547 | 1.590 | 1.0788 | -0.66 |
| pressure_14 | conflict_sum_forced | 3/2/2 | complete | 730.147 | 730.147 | NA | NA | 135.714 | 135.317 | 1.686 | 2.088 | 1.0758 | -0.38 |
| pressure_14 | conflict_sum_forced | 3/3/2 | complete | 1075.847 | 1075.847 | NA | NA | 135.248 | 135.113 | 1.215 | 1.531 | 1.0795 | -0.72 |
| pressure_14 | conflict_sum_forced | 3/5/2 | complete | 1338.850 | 1338.850 | NA | NA | 139.126 | 138.442 | 3.124 | 2.375 | 1.0494 | 2.12 |
| pressure_14 | conflict_max_forced | 1/1/2 | complete | 145.857 | 145.857 | NA | NA | 142.049 | 140.043 | 9.248 | 7.748 | 1.0279 | 4.89 |
| pressure_14 | conflict_max_forced | 1/2/2 | complete | 187.303 | 187.303 | NA | NA | 129.803 | 129.011 | 2.365 | 2.455 | 1.1248 | -4.15 |
| pressure_14 | conflict_max_forced | 1/3/2 | complete | 209.980 | 209.980 | NA | NA | 130.934 | 131.060 | 0.896 | 0.662 | 1.1151 | -3.32 |
| pressure_14 | conflict_max_forced | 1/5/2 | complete | 220.156 | 220.156 | NA | NA | 133.413 | 132.342 | 2.815 | 2.108 | 1.0944 | -1.49 |
| pressure_14 | conflict_max_forced | 2/1/2 | complete | 268.486 | 268.486 | NA | NA | 136.928 | 134.572 | 5.954 | 3.710 | 1.0663 | 1.11 |
| pressure_14 | conflict_max_forced | 2/2/2 | complete | 407.869 | 407.869 | NA | NA | 135.143 | 135.282 | 1.021 | 0.935 | 1.0804 | -0.21 |
| pressure_14 | conflict_max_forced | 2/3/2 | complete | 492.320 | 492.320 | NA | NA | 135.429 | 135.300 | 0.852 | 0.758 | 1.0781 | 0.00 |
| pressure_14 | conflict_max_forced | 2/5/2 | complete | 535.251 | 535.251 | NA | NA | 140.380 | 140.067 | 1.804 | 1.437 | 1.0401 | 3.66 |
| pressure_14 | conflict_max_forced | 3/1/2 | complete | 413.793 | 413.793 | NA | NA | 135.971 | 136.003 | 2.072 | 3.375 | 1.0738 | 0.40 |
| pressure_14 | conflict_max_forced | 3/2/2 | complete | 959.281 | 959.281 | NA | NA | 130.282 | 130.240 | 1.058 | 0.860 | 1.1207 | -3.80 |
| pressure_14 | conflict_max_forced | 3/3/2 | complete | 1334.685 | 1334.685 | NA | NA | 131.914 | 131.878 | 0.586 | 0.866 | 1.1068 | -2.60 |
| pressure_14 | conflict_max_forced | 3/5/2 | complete | 1363.958 | 1363.958 | NA | NA | 127.850 | 127.703 | 1.376 | 0.942 | 1.1420 | -5.60 |
| pressure_28 | greedy | baseline | complete | 29.762 | 29.762 | NA | NA | 306.701 | 306.025 | 3.108 | 3.717 | 1.0000 | NA |
| pressure_28 | conflict_sum_forced | 1/1/2 | complete | 2325.105 | 2325.105 | NA | NA | 298.538 | 298.757 | 3.234 | 4.197 | 1.0273 | -0.32 |
| pressure_28 | conflict_sum_forced | 1/2/2 | complete | 2879.709 | 2879.709 | NA | NA | 300.052 | 300.126 | 2.534 | 2.284 | 1.0222 | 0.19 |
| pressure_28 | conflict_sum_forced | 1/3/2 | complete | 3910.238 | 3910.238 | NA | NA | 300.313 | 299.982 | 1.676 | 2.180 | 1.0213 | 0.27 |
| pressure_28 | conflict_sum_forced | 1/5/2 | complete | 4440.746 | 4440.746 | NA | NA | 294.380 | 294.471 | 2.316 | 2.526 | 1.0419 | -1.71 |
| pressure_28 | conflict_sum_forced | 2/1/2 | complete | 4974.574 | 4974.574 | NA | NA | 298.572 | 298.794 | 2.020 | 1.575 | 1.0272 | -0.31 |
| pressure_28 | conflict_sum_forced | 2/2/2 | complete | 9187.978 | 9187.978 | NA | NA | 293.025 | 291.872 | 2.621 | 1.669 | 1.0467 | -2.16 |
| pressure_28 | conflict_sum_forced | 2/3/2 | complete | 10603.483 | 10603.483 | NA | NA | 299.497 | 299.677 | 2.560 | 4.054 | 1.0241 | 0.00 |
| pressure_28 | conflict_sum_forced | 2/5/2 | complete | 12788.517 | 12788.517 | NA | NA | 298.647 | 299.596 | 2.995 | 3.033 | 1.0270 | -0.28 |
| pressure_28 | conflict_sum_forced | 3/1/2 | complete | 7496.421 | 7496.421 | NA | NA | 300.884 | 300.975 | 2.483 | 1.864 | 1.0193 | 0.46 |
| pressure_28 | conflict_sum_forced | 3/2/2 | complete | 15153.791 | 15153.791 | NA | NA | 297.344 | 298.371 | 3.710 | 2.447 | 1.0315 | -0.72 |
| pressure_28 | conflict_sum_forced | 3/3/2 | complete | 18959.370 | 18959.370 | NA | NA | 302.526 | 302.521 | 7.437 | 9.173 | 1.0138 | 1.01 |
| pressure_28 | conflict_sum_forced | 3/5/2 | complete | 47856.380 | 47856.380 | NA | NA | 303.486 | 303.404 | 5.595 | 5.008 | 1.0106 | 1.33 |
| pressure_28 | conflict_max_forced | 1/1/2 | complete | 2201.153 | 2201.153 | NA | NA | 306.133 | 304.813 | 9.217 | 12.877 | 1.0019 | 0.47 |
| pressure_28 | conflict_max_forced | 1/2/2 | complete | 2680.842 | 2680.842 | NA | NA | 305.304 | 304.750 | 6.137 | 7.810 | 1.0046 | 0.20 |
| pressure_28 | conflict_max_forced | 1/3/2 | complete | 2693.835 | 2693.835 | NA | NA | 307.262 | 305.482 | 6.093 | 6.837 | 0.9982 | 0.84 |
| pressure_28 | conflict_max_forced | 1/5/2 | complete | 2884.033 | 2884.033 | NA | NA | 309.871 | 310.341 | 4.546 | 3.538 | 0.9898 | 1.70 |
| pressure_28 | conflict_max_forced | 2/1/2 | complete | 4001.687 | 4001.687 | NA | NA | 301.913 | 301.599 | 2.897 | 3.856 | 1.0159 | -0.92 |
| pressure_28 | conflict_max_forced | 2/2/2 | complete | 6561.912 | 6561.912 | NA | NA | 303.705 | 303.195 | 2.812 | 1.796 | 1.0099 | -0.33 |
| pressure_28 | conflict_max_forced | 2/3/2 | complete | 6634.185 | 6634.185 | NA | NA | 304.705 | 304.669 | 3.493 | 5.503 | 1.0066 | 0.00 |
| pressure_28 | conflict_max_forced | 2/5/2 | complete | 7593.284 | 7593.284 | NA | NA | 299.528 | 299.288 | 3.294 | 5.340 | 1.0239 | -1.70 |
| pressure_28 | conflict_max_forced | 3/1/2 | complete | 6011.598 | 6011.598 | NA | NA | 303.168 | 303.664 | 4.464 | 6.591 | 1.0117 | -0.50 |
| pressure_28 | conflict_max_forced | 3/2/2 | complete | 11228.477 | 11228.477 | NA | NA | 310.931 | 312.189 | 7.889 | 4.749 | 0.9864 | 2.04 |
| pressure_28 | conflict_max_forced | 3/3/2 | complete | 12972.414 | 12972.414 | NA | NA | 303.715 | 304.466 | 3.884 | 4.429 | 1.0098 | -0.32 |
| pressure_28 | conflict_max_forced | 3/5/2 | complete | 17743.157 | 17743.157 | NA | NA | 302.283 | 302.359 | 2.117 | 2.850 | 1.0146 | -0.79 |

## Paired mean comparisons and compilation/search behavior

Comparisons pair recorded runtime rounds. Fixed-seed 10,000-resample paired bootstrap gives descriptive 95% intervals for mean differences; these are not formal multiplicity-corrected significance tests. Differences between byte-identical kernels are timing-condition noise, not allocator improvements. The saved summary also includes paired percentage intervals, RA/search moments, memory, all counters and comparisons against the same-policy control.

| Workload | Policy | d/w | Δ mean/G % | 95% mean Δ/G ns | Δ mean/control % | 95% mean Δ/control ns | Code=G/control | RA mean ms | Search mean ms | Search completed/total | Nodes | Logical work | Spill/reload sites | Insts | Text bytes | Break-even calls/G |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| pressure_6 | conflict_sum_forced | 1/1 | -2.29 | [-2.158, -1.611] | 0.23 | [-0.179, 0.542] | False/True | 6.596 | 2.720 | 7/7 | 49 | 922217 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 1/2 | -1.22 | [-3.843, 2.231] | 1.33 | [-1.457, 4.357] | False/True | 6.762 | 2.988 | 7/7 | 59 | 1013027 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 1/3 | 2.92 | [-2.484, 10.505] | 5.57 | [-0.492, 12.523] | False/True | 7.526 | 3.843 | 7/7 | 76 | 1298874 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 1/5 | -2.70 | [-2.715, -1.729] | -0.19 | [-0.741, 0.429] | False/True | 9.237 | 5.417 | 7/7 | 101 | 1838928 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 2/1 | -1.31 | [-1.702, -0.460] | 1.23 | [0.573, 1.543] | False/True | 9.190 | 5.196 | 7/7 | 108 | 1817691 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 2/2 | -1.97 | [-2.059, -1.345] | 0.55 | [-0.088, 0.968] | False/True | 11.106 | 7.362 | 7/7 | 157 | 2642020 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 2/3 | -2.51 | [-2.494, -1.563] | 0.00 | [0.000, 0.000] | False/True | 13.711 | 9.890 | 7/7 | 213 | 3468333 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 2/5 | -1.51 | [-2.416, -0.284] | 1.03 | [-0.057, 1.596] | False/False | 36.139 | 31.792 | 11/11 | 681 | 11026655 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 3/1 | -1.48 | [-1.574, -0.860] | 1.06 | [0.457, 1.217] | False/True | 8.559 | 7.602 | 7/7 | 164 | 2653794 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 3/2 | -1.92 | [-2.354, -0.700] | 0.61 | [-0.153, 1.428] | False/True | 15.714 | 12.030 | 7/7 | 262 | 4378580 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 3/3 | -2.85 | [-3.380, -1.551] | -0.35 | [-1.147, 0.589] | False/True | 20.716 | 16.982 | 7/7 | 378 | 6212459 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_sum_forced | 3/5 | 12.21 | [-1.694, 31.895] | 15.09 | [0.273, 34.241] | False/False | 57.443 | 53.389 | 11/11 | 1373 | 19713218 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 1/1 | -0.43 | [-1.237, 0.925] | 2.04 | [0.027, 3.295] | False/True | 6.503 | 2.734 | 7/7 | 49 | 922217 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 1/2 | -1.91 | [-1.719, -1.418] | 0.52 | [-0.900, 2.046] | False/True | 6.781 | 3.062 | 7/7 | 61 | 1049566 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 1/3 | 1.16 | [-0.497, 2.275] | 3.66 | [1.486, 3.846] | False/False | 13.927 | 9.601 | 14/14 | 175 | 3314612 | 4/3 | 118 | 420 | not established |
| pressure_6 | conflict_max_forced | 1/5 | 2.50 | [0.383, 3.733] | 5.03 | [1.974, 5.371] | False/False | 18.978 | 14.851 | 14/14 | 280 | 5291522 | 4/3 | 118 | 420 | not established |
| pressure_6 | conflict_max_forced | 2/1 | -2.50 | [-3.452, -0.573] | -0.09 | [-0.763, 0.462] | False/True | 8.323 | 4.746 | 7/7 | 100 | 1684871 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 2/2 | -1.13 | [-2.553, 0.456] | 1.31 | [-0.052, 2.456] | False/True | 9.880 | 6.104 | 7/7 | 129 | 2143577 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 2/3 | -2.41 | [-3.637, -0.526] | 0.00 | [0.000, 0.000] | False/True | 12.023 | 8.180 | 7/7 | 180 | 2864867 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 2/5 | -2.23 | [-2.160, -1.365] | 0.19 | [-1.577, 2.215] | False/False | 32.511 | 28.519 | 11/11 | 606 | 10239028 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 3/1 | -0.58 | [-2.933, 3.268] | 1.88 | [-1.249, 5.390] | False/True | 11.197 | 7.501 | 7/7 | 179 | 2680808 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 3/2 | -1.54 | [-2.948, 0.453] | 0.90 | [-0.642, 1.739] | False/True | 15.191 | 11.448 | 7/7 | 282 | 4117873 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 3/3 | -2.04 | [-2.287, -0.966] | 0.38 | [-1.478, 2.202] | False/True | 20.607 | 16.648 | 7/7 | 403 | 5744556 | 3/2 | 115 | 406 | not established |
| pressure_6 | conflict_max_forced | 3/5 | 3.87 | [1.845, 4.893] | 6.44 | [3.859, 6.498] | False/False | 36.706 | 32.689 | 9/9 | 846 | 11819158 | 4/2 | 117 | 407 | not established |
| pressure_14 | conflict_sum_forced | 1/1 | -7.56 | [-14.324, -7.785] | -0.93 | [-2.090, -0.719] | False/False | 123.733 | 109.405 | 72/72 | 309 | 51662013 | 20/21 | 234 | 921 | not established |
| pressure_14 | conflict_sum_forced | 1/2 | -8.23 | [-16.210, -9.583] | -1.65 | [-4.615, 0.381] | False/False | 123.967 | 109.445 | 74/74 | 348 | 52102022 | 21/22 | 239 | 940 | not established |
| pressure_14 | conflict_sum_forced | 1/3 | -3.34 | [-15.623, 9.530] | 3.59 | [-3.423, 19.696] | False/False | 135.956 | 120.899 | 74/74 | 378 | 55686844 | 21/22 | 239 | 940 | not established |
| pressure_14 | conflict_sum_forced | 1/5 | -8.54 | [-15.446, -10.265] | -1.99 | [-4.126, -1.284] | False/False | 136.008 | 123.802 | 74/74 | 410 | 59217381 | 21/22 | 239 | 940 | not established |
| pressure_14 | conflict_sum_forced | 2/1 | -7.26 | [-14.338, -7.683] | -0.60 | [-1.547, 0.117] | False/False | 266.000 | 251.533 | 72/72 | 755 | 117886258 | 20/21 | 234 | 921 | not established |
| pressure_14 | conflict_sum_forced | 2/2 | -7.08 | [-14.172, -7.225] | -0.42 | [-1.400, 0.421] | False/True | 498.923 | 481.489 | 82/82 | 1279 | 227117458 | 22/23 | 245 | 953 | not established |
| pressure_14 | conflict_sum_forced | 2/3 | -6.69 | [-13.402, -6.140] | 0.00 | [0.000, 0.000] | False/True | 638.372 | 621.558 | 82/82 | 1608 | 283911928 | 22/23 | 245 | 953 | not established |
| pressure_14 | conflict_sum_forced | 2/5 | -3.19 | [-13.756, 6.910] | 3.75 | [-0.457, 13.609] | False/False | 841.166 | 823.954 | 78/78 | 2099 | 392559289 | 24/22 | 245 | 959 | not established |
| pressure_14 | conflict_sum_forced | 3/1 | -7.30 | [-14.346, -8.130] | -0.66 | [-3.203, 1.077] | False/False | 397.612 | 382.959 | 72/72 | 1257 | 180343641 | 20/21 | 234 | 921 | not established |
| pressure_14 | conflict_sum_forced | 3/2 | -7.05 | [-13.015, -8.701] | -0.38 | [-2.561, 1.521] | False/False | 705.931 | 690.099 | 74/74 | 1997 | 332651345 | 23/23 | 241 | 953 | not established |
| pressure_14 | conflict_sum_forced | 3/3 | -7.37 | [-13.398, -8.827] | -0.72 | [-2.687, 0.715] | False/False | 1052.682 | 1032.981 | 87/87 | 3155 | 486366757 | 22/25 | 243 | 960 | not established |
| pressure_14 | conflict_sum_forced | 3/5 | -4.71 | [-11.438, -2.320] | 2.12 | [0.164, 5.811] | False/False | 1316.130 | 1298.590 | 78/78 | 4060 | 635185693 | 22/24 | 242 | 956 | not established |
| pressure_14 | conflict_max_forced | 1/1 | -2.71 | [-9.557, 6.546] | 4.89 | [-0.004, 15.064] | False/False | 121.649 | 107.869 | 69/69 | 296 | 51842482 | 20/21 | 234 | 918 | not established |
| pressure_14 | conflict_max_forced | 1/2 | -11.10 | [-19.258, -14.373] | -4.15 | [-7.166, -4.086] | False/False | 164.260 | 149.365 | 76/76 | 371 | 70265864 | 22/23 | 240 | 951 | not established |
| pressure_14 | conflict_max_forced | 1/3 | -10.32 | [-17.996, -12.301] | -3.32 | [-5.417, -3.572] | False/False | 186.774 | 172.132 | 70/70 | 462 | 81450268 | 21/21 | 235 | 916 | not established |
| pressure_14 | conflict_max_forced | 1/5 | -8.62 | [-16.967, -10.039] | -1.49 | [-3.152, -0.042] | False/False | 196.684 | 182.161 | 70/70 | 487 | 85200809 | 21/21 | 235 | 916 | not established |
| pressure_14 | conflict_max_forced | 2/1 | -6.22 | [-15.493, -1.171] | 1.11 | [-1.712, 7.300] | False/False | 244.910 | 230.894 | 69/69 | 687 | 109792814 | 20/21 | 234 | 918 | not established |
| pressure_14 | conflict_max_forced | 2/2 | -7.44 | [-14.473, -7.249] | -0.21 | [-1.956, 0.825] | False/True | 385.046 | 370.575 | 70/70 | 1074 | 171616942 | 20/21 | 234 | 918 | not established |
| pressure_14 | conflict_max_forced | 2/3 | -7.24 | [-13.971, -7.810] | 0.00 | [0.000, 0.000] | False/True | 469.864 | 455.346 | 70/70 | 1326 | 215881227 | 20/21 | 234 | 918 | not established |
| pressure_14 | conflict_max_forced | 2/5 | -3.85 | [-9.842, -3.043] | 3.66 | [4.179, 5.795] | False/False | 511.313 | 494.716 | 84/84 | 1615 | 239282614 | 22/23 | 242 | 966 | not established |
| pressure_14 | conflict_max_forced | 3/1 | -6.87 | [-14.630, -6.405] | 0.40 | [-0.818, 1.903] | False/False | 390.846 | 376.556 | 69/69 | 1236 | 181142934 | 20/21 | 234 | 918 | not established |
| pressure_14 | conflict_max_forced | 3/2 | -10.77 | [-17.903, -13.544] | -3.80 | [-6.141, -3.725] | False/False | 936.649 | 915.960 | 102/102 | 3121 | 429792072 | 23/26 | 246 | 964 | not established |
| pressure_14 | conflict_max_forced | 3/3 | -9.65 | [-17.281, -11.078] | -2.60 | [-4.041, -3.056] | False/False | 1311.260 | 1290.413 | 101/101 | 4325 | 601791648 | 23/26 | 246 | 964 | not established |
| pressure_14 | conflict_max_forced | 3/5 | -12.43 | [-22.008, -14.460] | -5.60 | [-8.507, -6.404] | False/False | 1341.174 | 1324.885 | 74/74 | 3971 | 641561384 | 20/20 | 232 | 906 | not established |
| pressure_28 | conflict_sum_forced | 1/1 | -2.66 | [-11.183, -5.476] | -0.32 | [-5.240, 1.994] | False/False | 2295.598 | 2108.658 | 398/398 | 1421 | 1304172853 | 98/87 | 511 | 2315 | not established |
| pressure_28 | conflict_sum_forced | 1/2 | -2.17 | [-8.980, -4.319] | 0.19 | [-0.905, 2.014] | False/False | 2850.042 | 2654.555 | 402/402 | 1568 | 1614698941 | 99/90 | 511 | 2313 | not established |
| pressure_28 | conflict_sum_forced | 1/3 | -2.08 | [-7.661, -5.334] | 0.27 | [-0.411, 1.745] | False/False | 3880.365 | 3694.437 | 389/389 | 1736 | 2201502567 | 99/90 | 510 | 2303 | not established |
| pressure_28 | conflict_sum_forced | 1/5 | -4.02 | [-14.768, -9.174] | -1.71 | [-7.407, -2.170] | False/False | 4411.467 | 4226.842 | 386/386 | 1995 | 2512895119 | 99/90 | 510 | 2303 | not established |
| pressure_28 | conflict_sum_forced | 2/1 | -2.65 | [-12.711, -5.325] | -0.31 | [-4.040, 1.484] | False/False | 4944.814 | 4757.102 | 398/398 | 3210 | 2936449378 | 98/87 | 511 | 2315 | not established |
| pressure_28 | conflict_sum_forced | 2/2 | -4.46 | [-14.723, -12.768] | -2.16 | [-8.665, -4.989] | False/False | 9158.383 | 8949.836 | 417/417 | 5036 | 5617396189 | 97/87 | 512 | 2306 | not established |
| pressure_28 | conflict_sum_forced | 2/3 | -2.35 | [-8.671, -5.935] | 0.00 | [0.000, 0.000] | False/True | 10571.559 | 10367.925 | 407/407 | 5910 | 6451527486 | 100/89 | 516 | 2333 | not established |
| pressure_28 | conflict_sum_forced | 2/5 | -2.63 | [-10.055, -5.021] | -0.28 | [-3.275, 1.996] | False/False | 12758.697 | 12543.180 | 423/423 | 7551 | 7791835929 | 101/92 | 516 | 2347 | not established |
| pressure_28 | conflict_sum_forced | 3/1 | -1.90 | [-8.857, -1.822] | 0.46 | [-0.822, 5.174] | False/False | 7467.380 | 7270.560 | 398/398 | 4856 | 4440447870 | 98/87 | 511 | 2315 | not established |
| pressure_28 | conflict_sum_forced | 3/2 | -3.05 | [-15.440, -4.723] | -0.72 | [-6.707, 2.284] | False/False | 15124.302 | 14901.858 | 426/426 | 9062 | 9389079488 | 97/88 | 509 | 2304 | not established |
| pressure_28 | conflict_sum_forced | 3/3 | -1.36 | [-9.390, 3.283] | 1.01 | [-3.180, 10.015] | False/False | 18930.078 | 18711.383 | 422/422 | 11037 | 11621281168 | 101/94 | 517 | 2357 | not established |
| pressure_28 | conflict_sum_forced | 3/5 | -1.05 | [-7.177, 3.212] | 1.33 | [-0.254, 10.266] | False/False | 47825.126 | 47604.746 | 403/403 | 14585 | 29557108042 | 102/92 | 520 | 2367 | not established |
| pressure_28 | conflict_max_forced | 1/1 | -0.19 | [-5.736, 6.102] | 0.47 | [-3.135, 6.868] | False/False | 2138.245 | 1916.460 | 480/480 | 1541 | 1221525534 | 102/97 | 525 | 2368 | not established |
| pressure_28 | conflict_max_forced | 1/2 | -0.46 | [-5.620, 2.825] | 0.20 | [-4.263, 5.461] | False/False | 2650.351 | 2405.725 | 501/501 | 2283 | 1466707228 | 103/103 | 527 | 2399 | not established |
| pressure_28 | conflict_max_forced | 1/3 | 0.18 | [-3.249, 4.371] | 0.84 | [-1.892, 7.007] | False/False | 2664.728 | 2425.756 | 503/503 | 2602 | 1504871299 | 103/105 | 528 | 2406 | not established |
| pressure_28 | conflict_max_forced | 1/5 | 1.03 | [0.990, 4.720] | 1.70 | [3.150, 7.183] | False/False | 2854.253 | 2613.919 | 503/503 | 3031 | 1600118393 | 103/105 | 528 | 2406 | not established |
| pressure_28 | conflict_max_forced | 2/1 | -1.56 | [-5.526, -4.051] | -0.92 | [-3.754, -1.670] | False/False | 3972.078 | 3746.091 | 480/480 | 3472 | 2385767637 | 102/97 | 525 | 2368 | not established |
| pressure_28 | conflict_max_forced | 2/2 | -0.98 | [-7.640, -0.224] | -0.33 | [-5.273, 1.592] | False/False | 6531.057 | 6280.370 | 500/500 | 5229 | 3888012400 | 101/98 | 525 | 2380 | not established |
| pressure_28 | conflict_max_forced | 2/3 | -0.65 | [-2.636, -0.783] | 0.00 | [0.000, 0.000] | False/True | 6603.605 | 6359.303 | 502/502 | 6123 | 3984406137 | 101/99 | 525 | 2378 | not established |
| pressure_28 | conflict_max_forced | 2/5 | -2.34 | [-7.914, -6.144] | -1.70 | [-5.381, -4.831] | False/True | 7563.555 | 7319.677 | 502/502 | 7677 | 4549197709 | 101/99 | 525 | 2378 | not established |
| pressure_28 | conflict_max_forced | 3/1 | -1.15 | [-7.754, 0.867] | -0.50 | [-6.957, 3.424] | False/False | 5982.620 | 5755.424 | 480/480 | 5422 | 3634544625 | 102/97 | 525 | 2368 | not established |
| pressure_28 | conflict_max_forced | 3/2 | 1.38 | [-2.180, 11.765] | 2.04 | [-0.232, 14.414] | False/False | 11198.579 | 10951.768 | 499/499 | 9180 | 6868851864 | 101/98 | 524 | 2377 | not established |
| pressure_28 | conflict_max_forced | 3/3 | -0.97 | [-5.454, 0.415] | -0.32 | [-3.894, 2.611] | False/False | 12942.591 | 12700.923 | 487/487 | 11221 | 7976242192 | 102/100 | 524 | 2385 | not established |
| pressure_28 | conflict_max_forced | 3/5 | -1.44 | [-6.195, -2.439] | -0.79 | [-4.811, 0.081] | False/False | 17681.157 | 17429.188 | 488/488 | 15633 | 10725931028 | 102/100 | 525 | 2388 | not established |

## Interpretation and limitations

0 configurations clear the predeclared conservative saving screen against Greedy. The screen requires at least twelve paired observations, nonidentical code, a negative upper 99% paired-mean difference bound, at least eleven favoring rounds, and at least 5% mean saving. Smaller changes are retained in tables and can have informative intervals; the practical cutoff does not assert they are zero. Break-even uses additional mean whole-TU compilation seconds divided by mean saving seconds per kernel call, not process executions. No break-even is projected for unsupported/noisy/code-identical comparisons.

Depth/width selection creates many comparisons and possible winner selection bias. This is one small scalar workload family on one host/session. Clock/governor and SMT/OS effects remain uncontrolled beyond affinity and sequential execution. More search can change splits, evictions and code adversely. Repeated independent full sessions are needed before dependable configuration recommendations. Register resources, LLVM version, inputs and common flags are held fixed; depth/beam limits alone change.

Control reproduction against Experiment 2 is descriptive across sessions: text hashes and scalar allocation behavior are checked, while timings use newly measured controls. Custom arbitrary C/C++ runtime inputs are not supported; only the kernel contract and minimal C/C++ smoke are implemented.

## Figures

![Depth/width heatmaps: pressure_14_conflict_max_forced_q2.png](figures/pressure_14_conflict_max_forced_q2.png)

![Depth/width heatmaps: pressure_14_conflict_sum_forced_q2.png](figures/pressure_14_conflict_sum_forced_q2.png)

![Depth/width heatmaps: pressure_28_conflict_max_forced_q2.png](figures/pressure_28_conflict_max_forced_q2.png)

![Depth/width heatmaps: pressure_28_conflict_sum_forced_q2.png](figures/pressure_28_conflict_sum_forced_q2.png)

![Depth/width heatmaps: pressure_6_conflict_max_forced_q2.png](figures/pressure_6_conflict_max_forced_q2.png)

![Depth/width heatmaps: pressure_6_conflict_sum_forced_q2.png](figures/pressure_6_conflict_sum_forced_q2.png)

![Compilation/runtime tradeoff](figures/tradeoff.png)

## Regeneration

From the repository root, activate the plotting environment and run:

```sh
python3 native/experiments/llvm_depth_width_ablation/tools/run.py --analyze-only native/experiments/llvm_depth_width_ablation/runs/pilot_1795271426022590712
```
No compiler or benchmark executable is run by this command.
