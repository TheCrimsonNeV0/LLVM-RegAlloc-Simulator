# Reproduce the evaluation report

Run from the repository root at revision `5a5e9bd5409ec3bcd5540d8fd1c323978af2bebd`.

```powershell
python -B generate_evaluation_report.py --run-tests
```

Command for fresh tests with the existing local bundled PDF packages (no installation):

```powershell
python -B generate_evaluation_report.py --bundled-site "C:\Program Files\WindowsApps\OpenAI.CodexPrimaryRuntime.v26-1118-904-0_26.1118.904.0_x64__3k8sg7r9htsxt\dependencies\python\Lib\site-packages" --run-tests
```

Python 3.14.0; package versions: {"matplotlib": "3.10.7", "reportlab": "4.4.9", "pypdf": "6.21.4"}.
Exact command of this generation: `python -B generate_evaluation_report.py --bundled-site "C:\Program Files\WindowsApps\OpenAI.CodexPrimaryRuntime.v26-1118-904-0_26.1118.904.0_x64__3k8sg7r9htsxt\dependencies\python\Lib\site-packages"`.
The report uses saved diagnostic and default result CSV/JSON/ASM files, not new policy runs.
Tests are captured separately in test_results.txt; their host elapsed time is not an HPC metric.
Use --run-tests after any implementation change; without it the saved test source hashes must match.

Inputs, revision and SHA-256 hashes: report_manifest.json. Historical source comparisons: source_hashes.csv.
All diagnostic source hashes match; default benchmark.py has a documented historical mismatch.
No allocator, oracle, workload or cost-model source was modified. No benchmark output was overwritten.
The generator verifies all input files are unchanged at completion.

## Saved evidence consumed

- benchmark_results/diagnostic/: results.csv, oracles.csv, oracle_calibration.csv,
  sum_max.csv, work_counters.csv, experiment.json, timing_profiles.json, summary.md,
  and workloads/*.asm.
- benchmark_results/default/: results.csv, ablations.csv, sum_max.csv,
  work_counters.csv, experiment.json, timing_profiles.json, summary.md,
  and workloads/*.asm.
- Current Python sources, tests/test_*.py, program.asm and timing_profiles.json
  establish implementation semantics and verify evidence consistency.

## Artifacts

- Register_Allocation_Evaluation_Report.pdf: self-contained report.
- figures/: PNG and vector PDF charts directly calculated from saved rows/programs.
- workload_inventory.csv: every policy/control/calibration definition and complete metadata.
- test_provenance.csv: every test method, source location, full definition, seeds and file references.
- analysis.json, paired_comparisons.csv, grouped_results.csv: unrounded derived calculations.
- verification.json: evidence checks and historical mismatches.
- report_manifest.json: exact consumed input hashes, versions, commands and PDF digest.

Regenerate benchmark results only into NEW directories if wanted (not necessary for the report):

```powershell
python -B diagnostic_benchmark.py --replay benchmark_results/diagnostic/experiment.json --output benchmark_results/diagnostic_replay
python -B benchmark.py --replay benchmark_results/default/experiment.json --output benchmark_results/default_replay
```

For the earlier control driver, recover the recorded benchmark.py hash before claiming byte-identical historical replay.
The companion hashes identify the exact evidence. Frozen manifests do not include run timestamps.
Analytical ECU/AWU/ATU quantities are hypothetical; no hardware or per-policy Python timing was recorded.

Visual verification uses Poppler, e.g. `pdftoppm -scale-to 1100 -png <report.pdf> <render-prefix>`.
The PDF contains section bookmarks. Full-size vector figures are available for reuse.
