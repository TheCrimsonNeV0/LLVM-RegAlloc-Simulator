# Immutable Experiment 3 full-session dataset, version 1

This portable input dataset reconstructs all reported means, paired comparisons
and publication figures without LLVM, local compiler binaries or home-directory
paths. It is approximately 2.4 MB and is committed directly to Git. No release
asset, separate download, summary-only substitute or original machine is needed.

Source: unchanged full session `full_1795272226374717872`, committed at `004f227`.
The original approximately 49 MB session is also tracked, including detailed
preflight decisions, assembly, availability snapshots and historical provenance.

| File | Content |
|---|---|
| `configuration.json` | Complete 75-case matrix, sample settings, fixed seeds, target/flags and source/tool hashes |
| `models.json` | Outcomes, scalar allocation counters, code hashes and code-size/spill annotations |
| `compilation.jsonl` | All 375 compilation observations, elapsed/RA/search time, memory, LLVM statistics and outcomes |
| `runtime.jsonl` | All 900 recorded runtime observations plus 150 warmups, round IDs, repetitions, elapsed values, checksums and outcomes |
| `MANIFEST.json` | Version, per-file SHA-256, original input hashes, counts and allowlisted hardware context |

The projection removes local command/executable paths, duplicate stderr and the
large per-decision traces. It does not round, drop, resample, select, or replace
any timing observation or outcome. Scalar records are copied exactly. Warmups
remain identifiable by negative round numbers and are excluded from estimates.
Compiler/target/source identity remains available by hash. Original commands and
full traces remain in the preserved original session, with its historical paths.

Treat these four data files and their hash manifest as immutable. New measurement
sessions or a changed projection belong in a new dataset version. Regenerated
figures/tables are separate outputs, never written into this dataset by the
publication command. No credentials, hostnames, local absolute paths, executables
or build trees are included in this portable projection.

From the repository root, with the documented plotting environment active:

```bash
python3 native/experiments/llvm_depth_width_ablation/tools/publication_data.py
python3 native/experiments/llvm_depth_width_ablation/tools/publication_figures.py
```

The first command checks input SHA-256 values; the second recalculates statistics
from these observations. `publication_data.py --create` is the original export
operation; it verifies an existing immutable dataset rather than overwriting it.
The exporter and comparison tests document equivalence with original observations.
