# Reproducing the Depth–Width Ablation

This is Experiment 3. The allocator, its evaluation functions, and its allocation
semantics are unchanged from Experiment 2 (`c55ae94`). The branch also preserves
`8b6223f`, which added methodology documents without changing the allocator.
Experiments 1 and 2 are read-only inputs. New scripts/results live here; fresh
LLVM builds live under `build/depth-width-llvm/`.

Reproduction targets correct execution and comparable **within-machine relative
performance**, not identical absolute times on different machines.

## Fresh Linux clone

The supported build/runtime target is x86-64 Linux. The default CPU setting is
`x86-64-v3`, so AVX2/BMI2/FMA-capable hardware is required. Change `target.cpu` in
a copied manifest for an older x86-64 CPU, keeping it identical for both
allocators; cross-experiment code-control comparisons can then differ.

On Ubuntu/Debian (equivalent packages are available on other Linux distributions):

```bash
sudo apt-get update
sudo apt-get install git build-essential cmake ninja-build lld curl patch binutils time python3 python3-venv

git clone --branch codex/chess-depth-width-ablation https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git
cd LLVM-RegAlloc-Simulator
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r native/experiments/llvm_depth_width_ablation/requirements.txt

# Pinned stock build, copy stock tools, apply the checked hybrid patch,
# then incrementally build hybrid tools in the same build directory.
python native/experiments/llvm_depth_width_ablation/tools/run.py --fresh-stock --build-only --jobs 2
python native/experiments/llvm_depth_width_ablation/tools/run.py --preset smoke
python native/experiments/llvm_depth_width_ablation/tools/run.py --preset pilot
python native/experiments/llvm_depth_width_ablation/tools/run.py --preset full
```

The remote branch must have been pushed by its owner before another researcher
can clone it. Alternatively obtain the committed checkout through another Git
transport. No automated push is performed by the experiment.

Python >=3.12 and CMake >=3.20 are required. LLVM's CMake configuration checks
host C++ compiler requirements. GCC and G++ provide independent reference and
linking support. Matplotlib is needed only for figures/analysis, not compilation
or timing. `requirements-lock.txt` records all plotting dependency versions
actually used; `requirements.txt` pins the tested direct dependency. Use the lock
file for a more tightly pinned plotting environment on compatible Python/Linux.
The tested environment and tool versions are saved with each run.

A clean build can require hours, many GB of disk, and several GB of RAM. Two
compile jobs and one link job are the default. `--jobs 1` reduces memory pressure;
`--jobs 4` is available when hardware permits. No concurrent LLVM builds occur.
The builder downloads LLVM `llvmorg-21.1.0` from its official archive and requires
SHA-256 `fba0618cf8de48ec05880c446edd756a2669157eab9d29949e971c77da10275f`.
It applies the unchanged, hash-checked Experiment 2 patch against upstream commit
`3623fe661ae35c6c80ac221f14d85be76aa870f1`. It does not invoke historical result
writers or modify old experiment files. Stock is built with upstream source
lists/header restored before any hybrid files are linked. Release/assertions,
X86/Clang, lld, disabled zlib/zstd, exact flags and cache are recorded.

Existing validated local Experiment 2 binaries may be reused after hash checks.
They are an optional optimization, not a clean-clone prerequisite. A committed
run's absolute paths are observation metadata, never default toolchain settings.
The runner derives paths from its own checkout. If neither a local fresh build
nor hash-verified Experiment 2 tools exists, it prints the clean-build command.

## Study manifest and presets

`study.json` predefines depths `[1,2,3]`, widths `[1,2,3,5]`, quiescence `[2]`,
Conflict/Sum and Conflict/Max, forced mode, and the three pressure kernels.
It generates **72 hybrid cases plus three Greedy baselines**. The measured
same-policy depth-2/width-3 configuration is always included, even if a future
custom grid omits that cell. No heuristic or C++ edit is necessary to extend
supported policies, dimensions, quiescence settings, or compatible kernel inputs.

```bash
python native/experiments/llvm_depth_width_ablation/tools/run.py --preset full --dry-run
python native/experiments/llvm_depth_width_ablation/tools/run.py --manifest /path/to/study.json --preset full --cpu auto --process-limit 180
```

`--cpu auto` selects the first CPU permitted by the current affinity mask;
`--cpu N` validates an explicit allowed CPU. CPU 0 is never assumed. The manifest
is validated before expensive work. IDs and policy choices must be unique,
depth/width positive, and quiescence nonnegative. Allocator flags belong in the
matrix rather than shared workload compiler flags.

| Preset | Matrix | Compile samples | Recorded runtime samples | Warmups |
|---|---|---:|---:|---:|
| smoke | First workload/policy at d2/w3 control, plus Greedy | 1 | 2 | 2 |
| pilot | All 75 planned cases | 1 | 4 | 2 |
| full | All 75 planned cases | 5 | 12 | 2 |

Smoke/pilot measurements are diagnostic and retain their actual sample counts.
One compilation observation cannot estimate compilation SD/IQR: these are NA,
not zero. Only the full preset supports the planned twelve-round screening.
The full grid is potentially expensive in forced mode; the process-group timeout
is initially 180 seconds per command and configurable with `--process-limit`.
Timeouts are explicit failures/incomplete cases, never completed search fallback
or valid timing observations.

## Correctness before measurement

Each run first checks minimal C and C++ programs using both compilers. For every
planned kernel/configuration it then compiles with LLVM machine and allocation
verification, links to the common harness and an independent GCC reference, and
validates outputs/checksums. It saves detailed telemetry, assembly, disassembly,
LLVM statistics and code hashes. Forced-mode completion is checked. The d2/w3
controls also compare code hashes and scalar allocation counters with preserved
Experiment 2 records; source/target/toolchain differences are recorded rather
than hidden. Failed preflight configurations are excluded from timing and remain
in all summary tables. A missing/invalid Greedy baseline prevents valid timing of
that workload's configurations.

Relevant standalone gates:

```bash
python -B -m unittest discover -s tests -v
cmake -S native -B build/native -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/native -j2
ctest --test-dir build/native --output-on-failure
cmake -S native/hybrid -B build/hybrid-core -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/hybrid-core -j2
ctest --test-dir build/hybrid-core --output-on-failure
python -B -m unittest discover -s native/experiments/llvm_depth_width_ablation/tests -v
```

The new tooling tests cover CLI/matrix generation, control insertion, option
forwarding, malformed inputs, missing/failed results, paired mean comparisons,
single-sample uncertainty, and process timeout handling. They do not alter the
allocator's tests. A numeric-tolerance assertion is appropriate for bootstrap
floating-point rounding; no allocator comparison or tie rule is changed.

A completed pilot's preflight can optionally be reused for full measurements:

```bash
python native/experiments/llvm_depth_width_ablation/tools/run.py --preset full --reuse-preflight native/experiments/llvm_depth_width_ablation/runs/pilot_TIMESTAMP
```

Reuse verifies compiler/source/target/driver/GCC hashes, flags and the existing
executable hash. Missing local artifacts force fresh preflight. **No timing
observation is reused**: the full run recompiles and executes every measured
configuration and control in new interleaved rounds. Fresh machines need no
preflight cache. Omit the option to revalidate everything.

## Measurements and interpretation

All configurations use the same target, O2, input sources and seeds, GCC reference,
linker and common flags; only allocator/matrix flags differ. The original common
harness is reused byte-for-byte. Workload generation seed is `611213`; runtime
seeds cycle through `7331..7346`. It validates sixteen reference outputs before
timing and the batch checksum afterward. The kernel is invoked with `n=32` for
these workloads. Three stock-only calibration observations choose approximately
50 ms batches, rounded to a multiple of sixteen calls and held identical across
configurations. Runtime is monotonic elapsed time inside actual executables,
not a simulator cost. Per-kernel numbers include amortized driver loop/call cost.

Compilation and runtime rounds are sequential and randomized/interleaved using
recorded seed `211611`. Compiler wall time includes the driver/GNU-time wrapper,
front end, optimization and object emission; linking is excluded. Allocation time
uses the same ftime-trace Greedy Register Allocator pass boundary. Search time is
the native chess timer. Peak RSS is measured with GNU time. Instrumentation is
kept equivalent across configurations; diagnostic traces are outside timed
compiles. During each timed round no other benchmark/build is started by the
runner. Governing clocks, thermal state, SMT/OS activity and unrelated background
work are observed rather than fully controlled.

Tables contain mean/median/sample SD/inclusive IQR, same-session Greedy speedup,
same-policy control differences, paired mean-based bootstrap intervals, compiler
and allocation overhead, search completion/work/nodes, spill/reload annotation
sites, instruction count, kernel text/object/executable size and code equality.
Spill annotations are compiler-labeled static sites, not all memory accesses or
dynamic memory traffic. Failed attempts' counters are proposals/partial work,
not successful allocations.

Confidence intervals use 10,000 fixed-seed paired bootstrap resamples of recorded
rounds. The 95% intervals are descriptive and not multiplicity corrected. All 72
hybrid cells create substantial selection bias; favorable medians are not proof
of statistical significance. Byte-identical relevant code cannot establish an
allocator speedup from timing noise. Run independent full sessions, on the same
or other machines, to confirm any pattern.

For conservative break-even reporting, a saving must have >=12 paired samples,
nonidentical code, negative upper 99% paired-mean difference bound, >=11 favoring
rounds, and >=5% mean saving. These thresholds are predeclared, not chosen from
results. Smaller effects remain visible and can still have informative CIs.
Break-even calls = additional **mean** whole-TU compilation seconds / **mean**
saving seconds per kernel call, rounded up; it is not a count of executable
process launches. Uncertain or code-identical comparisons have no projection.

## Raw artifacts and analysis without rerunning

Runs get unique timestamped directories and never overwrite prior raw data.
`*-run.json` selects the last completed smoke/pilot/full session. Each run saves
configuration/source/binary hashes and environment snapshots, preflight and
completion states, append-only raw compilation/runtime JSONL, warmups, calibration,
assembly, code comparisons and detailed allocation records. Intermediate
objects/executables and ftime traces stay under `build/depth-width-runs/`.
The report explicitly lists missing/failed/unsupported/timeout cases. If a command
is interrupted, retain that run and start a new run; partial data remain analyzable.

```bash
# CSVs, JSON summaries, confidence intervals, heatmaps and tradeoff plot only:
python native/experiments/llvm_depth_width_ablation/tools/run.py --analyze-only native/experiments/llvm_depth_width_ablation/runs/full_TIMESTAMP
# Audit raw accounting, deterministic code/counters, and expected sample counts:
python native/experiments/llvm_depth_width_ablation/tools/check_results.py native/experiments/llvm_depth_width_ablation/runs/full_TIMESTAMP
# Select an analyzed/audited full session for the experiment-level report:
python native/experiments/llvm_depth_width_ablation/tools/report.py native/experiments/llvm_depth_width_ablation/runs/full_TIMESTAMP
```

Analysis invokes no compiler or executable. Saved raw data are sufficient even
when original absolute executable paths no longer exist. Run reports and figures
are inside each run; `REPORT.md` at this experiment root identifies selected runs
and observations. Heatmaps show all cells, marking failures/missing values.
The clock-dependent results must not be transplanted as absolute timing claims
to another computer.
`integrity.json` distinguishes a valid accounting of failures from a completed
experiment. `analysis/provenance.json` identifies the analyzer and plotting
versions; the raw-file hashes let researchers check that regeneration did not
alter observations. Compilation and RA paired-mean intervals are also included
in the machine-readable summary.

Repeat `--preset full` for new independent sessions: each gets a unique directory
and new measurements/controls. For confirmation with different ordering, copy
the manifest in this directory and change its `random_seed`; keep workload seeds,
flags and target fixed. Source paths resolve relative to the manifest, so adjust
them if moving the copied manifest elsewhere. The committed standalone validation
logs describe the original implementation session; run the documented correctness
commands again on a new machine and retain those logs separately.

## Future C/C++ program inputs

The workload schema already carries `sources`, `language`, common/reference
compiler flags, and a versioned `kind`. It reserves `future_program_input`
fields for arguments, stdin, expected stdout, reference executable and a
measurement procedure. Non-null reserved fields fail clearly today.

Currently runtime support is limited to one C translation unit implementing
`uint64_t kernel(uint64_t n, uint64_t seed, volatile uint64_t *p)` and the existing
`kernel_u64_v1` reference/checksum contract. Kernels must be deterministic and
compatible with repeated seed cycling and the driver's input state; the checks
reject incompatible behavior. Minimal C/C++ **compilation/execution smoke** is
implemented, but arbitrary C/C++ application benchmarking is not claimed.

A later extension should add a separate workload kind with multi-file C/C++
compilation/link recipes, explicit inputs/stdin and output verification, a
reference executable or golden outputs, timeout/exit-code policy, and clearly
defined invocation/repetition boundaries. It should validate determinism and
correctness before accepting runtime observations, preserve stdout/stderr, and
keep application-startup timing distinct from the current in-process kernel
clock. These needs cannot be met by merely compiling an arbitrary source file.

## Project-report inclusion

Only the Experiment 2 methodology unit and its preview were present, not a full
Overleaf project-report document. They are preserved. `PLANNED_ABLATION.tex`
provides the requested short planned subsection for inclusion in a future project
report; it contains design only and no fabricated results.

## Publication figures and portable data

The [root guide](../../../README.md) gives the concise clone-to-results workflow.
The immutable, path-free [exp3-full-v1 dataset](datasets/exp3-full-v1/README.md)
is committed directly to Git (about 2.4 MB), including all paired runtime rounds,
compilation samples, outcomes, checksums and scalar telemetry. Original full-run
observations remain unchanged and tracked. No external release asset is required.

```bash
python3 native/experiments/llvm_depth_width_ablation/tools/publication_data.py
python3 native/experiments/llvm_depth_width_ablation/tools/publication_figures.py
```

See [publication/README.md](publication/README.md) for A–D captions, sign conventions,
bootstrap/Pareto definitions and vector PDF/SVG exports. The existing
`run.py --analyze-only RUN` also emits the new views under `RUN/figures/publication/`
for this predefined full study. Smoke, pilot and custom matrices retain their
existing generic analysis; the publication-specific panel layout is not imposed
on them.
Use `publication_figures.py --output build/figure-check` to regenerate separately
without changing the published figures or immutable inputs.

Root README updates and the verbatim historical simulator reference in
`docs/PYTHON_SIMULATOR.md` are permitted documentation changes in the preservation
guard. LLVM sources, heuristic equations, original Python results and Experiments
1–2 remain protected. Old provenance contains collector paths/host identifiers;
these are not required by the portable dataset and are not introduced into it.

Saved-data analysis works from a source archive without Git metadata. The native
`differential_depth2` and `adapter_dump_oracle` tests intentionally require full
Git history to verify the frozen Python source revision; run those from the
documented full clone, not a ZIP/archive or shallow checkout.
