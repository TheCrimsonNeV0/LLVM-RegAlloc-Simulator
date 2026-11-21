# Publication validation (2026-11-21)

No benchmarks were rerun. Original Experiment 3 observations, source revisions,
reports' existing numerical content, and all Experiment 1–2/allocator files remain
unchanged. The new report section and figures are derived from saved observations.

## Passed checks

- All 75 original cases remain complete: 375 compilation observations, 900 recorded
  runtime observations and 150 warmups. Immutable dataset hashes match its inputs.
- Projection/equivalence tests compare every observation, scalar counter and
  original summary field. The numerical anchors requested for pressure_14 Max
  d1/w2 and d2/w3, Greedy, and pressure_28 Sum d3/w5 pass at reported precision.
- 25 tooling/publication tests and 102 existing Python tests pass both in the
  development checkout and a clean temporary full Git clone.
- The clean clone freshly configures/builds the native and hybrid C++ cores, and
  all five native CTest groups plus the hybrid group pass.
- A fresh temporary Python 3.14 environment installed the pinned plotting lock
  file from public dependencies without using an existing compiler/build cache.
  The development plotting environment uses Python 3.12. Both produce identical
  numerical point data from the portable observations.
- Standalone publication generation and the documented legacy `--analyze-only`
  interface work without LLVM binaries or ignored local files. Two independent
  regeneration commands in the clean environment produce byte-identical exports.
- PNG and Poppler-rendered vector PDF pages were visually checked. The bundle has
  thirteen pages. Tick/label crowding and footer overlap found during review were
  corrected before the final exports.
- Root/detailed README commands, relative figure links and dataset availability
  were checked. Missing LLVM binaries give the documented `--fresh-stock` error;
  matrix dry-run generates all 75 cases.
- Original simulator README text is preserved verbatim in
  `docs/PYTHON_SIMULATOR.md`; allocator equations and Python results are unchanged.
- Credential-pattern scanning covers reachable Git history and new candidate
  files. No credential match, new executable binary or tracked build tree was
  found. New portable data/output files contain no collector home-directory paths.

## Preserved initial archive failure

Saved-data analysis, figure generation and Python/tooling tests also pass in a
Git archive with no `.git`. Two historical native groups (`differential_depth2`
and `adapter_dump_oracle`) initially fail there because they intentionally call
`git show` to verify the frozen Python source revision. The initial failure log
is retained; tests were not weakened. All six CTest groups pass in the full
history clone. Root README now explains why native provenance tests need a full
clone. The required frozen revision is reachable from the published branch.

## Evidence and limits

`clean-clone.json` identifies checks, final plotting-source hash and deterministic
export results. Logs use `${CHECKOUT}`/`${VALIDATION_ROOT}` placeholders to omit
collector paths. `preservation-and-publication-audit.json` records unchanged
protected files and publication audit scope. The private origin's visibility is
not changed and no public GitHub release asset is created.

Inherited historical metadata still contains original collector paths/host
identifiers. They are not required for regeneration and are not copied into the
portable dataset. Removing them from prior Git history would conflict with the
instruction not to rewrite history; this update preserves that history openly.

No end-to-end new LLVM compiler build, second physical machine validation, new
LLVM sanitizer campaign, or new performance measurement was performed in this
figure update. The fresh C++ builds above are standalone policy cores, not LLVM.
The prior pinned LLVM source/patch/build evidence remains available unchanged.
