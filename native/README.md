# Native policy port and LLVM experiment

The standalone C++17 policy implements the Python search allocator at commit
`516862d9f9610f2ea648452bdf049eb41c75ff68`. It has no Python dependency at
runtime. Original Python sources, tests, cost models and saved results are
unchanged. Read [COMPATIBILITY.md](COMPATIBILITY.md) before interpreting LLVM
coverage, and [RESULTS.md](RESULTS.md) for actually completed validation.

## Target-aware LLVM allocation and reproducible experiments

The current LLVM mode is `-mllvm -chessra-auto-enable`. It obtains independent
ordered legal candidates for every virtual register from LLVM, supports aliases,
fixed interference and call masks, and reserves no permanent scratch registers.
The default register limit is zero (unrestricted). Select all four policies with
`-mllvm -chessra-auto-trigger=all_decisions` or `conflict_triggered`, and
`-mllvm -chessra-auto-risk=sum` or `max`. Unsupported whole functions explicitly
fall back to stock Greedy before committing experimental state.

See [the complete report](experiments/llvm_auto_registers/REPORT.md), including
measured compilation/runtime tables, coverage, safe spill-lowering restrictions,
raw observations and exact reproduction commands. Candidate-prefix K=2/4/8
experiments are internal sensitivity ablations; they are not resource-equivalent
comparisons with unrestricted Greedy. Detailed resources and decision telemetry
are emitted as `CHESSRA_AUTO` JSON, with optional
`-mllvm -chessra-auto-dump-dir=PATH`.

The older `-chessra-enable` adapter and fixed-K fixtures below remain historical
compatibility tools. Their common-pool/scratch constraints do not describe the
new target-aware mode. Original results are preserved, including a byte-for-byte
pre-change snapshot in `experiments/llvm_auto_registers/history/`.

## Standalone build and verification

From the repository root:

```sh
python3 -B -m unittest discover -s tests -v
cmake -S native -B build/native -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/native -j2
ctest --test-dir build/native --output-on-failure
python3 -B native/tools/differential.py --depth 1 --output build/native/depth1.json
python3 -B native/tools/differential.py --depth 2 --generated 100
python3 -B native/tools/budget_sweep.py
```

`core/policy.h` is the typed library API. `tests/runner.cpp` accepts `CHESSRA1`
text records on stdin and emits JSON. Fixtures under `tests/fixtures` and `tests/llvm-fixtures` contain
fully frozen abstract inputs and expected intermediate audit events, final
state, trace, statistics and work ledger. For example:

```sh
build/native/chessra_runner < native/tests/fixtures/all_decisions_sum_d2_g100000.input
python3 -B native/tools/replay_fixtures.py
```

Fixture schema is versioned by the first token. Each record stores operation,
value count, K, eviction cap, trigger, risk, depth, width, quiescence depth,
global/local budgets and symmetry flag. Each value stores a quoted stable
name, start/end, counted use-site vector, graph-neighbor vector in exact scan
order, and optional direct-state weight/penalty. Execution costs and counted
program instructions follow. Direct-state operations additionally store
assignments (`-2` pending, `-1` spill), insertion order, sorted-priority queue,
eviction counts, attempted/unresolved sets and metrics. See `encode()` in
`tools/differential.py` for the serializer. The timed engine does not invoke
that serializer or Python.

The reference harness compares full runs and direct states. Audit mode
compares all completed actions, ordered moves, static scores, transactions,
retained beam scores/serials/root moves and selected roots, including work on
discarded branches. It does not count unfinished private transactions as
completed nodes. Tests do not regenerate checked-in fixtures by default.
For intentional regeneration, use CPython 3.14.4 with `PYTHONHASHSEED=0` and
`--freeze-fixtures` for both depths.

Sanitizers:

```sh
cmake -S native -B build/native-sanitize -G Ninja -DCMAKE_BUILD_TYPE=Debug \
  -DCMAKE_CXX_FLAGS='-fsanitize=address,undefined -fno-omit-frame-pointer'
cmake --build build/native-sanitize -j2
ctest --test-dir build/native-sanitize --output-on-failure
```

LeakSanitizer requires process inspection; a sandbox can prevent that check.
The recorded sanitizer runs were executed outside that sandbox.

## Pinned LLVM build

Official LLVM 21.1.0, commit `3623fe661ae35c6c80ac221f14d85be76aa870f1`:
[release](https://github.com/llvm/llvm-project/releases/tag/llvmorg-21.1.0).
The official tag archive SHA-256 is
`fba0618cf8de48ec05880c446edd756a2669157eab9d29949e971c77da10275f`.

```sh
python3 -B native/tools/build_llvm.py > build/llvm-build.log 2>&1
python3 -B native/tools/validate_llvm.py
python3 -B native/tools/validate_expanded.py
```

Build trees live under ignored `build/`, outside version control. The script
first builds unchanged upstream and copies its tools to `build/stock-bin`,
then applies the adapter and rebuilds. It uses GCC, Ninja, Release mode,
assertions enabled, X86 only, Clang, two compile jobs and one link job. The
recorded build started with two jobs, then resumed with four after checking
memory headroom; linking stayed at one job. The full configuration is in `tools/build_llvm.py` and the environment manifest.
To resume after a recorded stock build, use `--skip-stock`. `--jobs 4`
reproduces the later build concurrency after a resource check.

To apply to an independently extracted matching source tree:

```sh
python3 -B native/tools/prepare_llvm.py /absolute/path/to/llvm-project-llvmorg-21.1.0
```

`llvm/llvm-21.1.0-chessra.patch` is the corresponding self-contained patch.
The patch applies cleanly to the pinned source; API syntax checks use its
actual headers. Production Greedy has a single disabled-by-default early hook at the
whole-function boundary. On success, the experimental core has made all
scheduling, eviction, spill and lookahead decisions; only final legal physical
assignments are passed to LLVM. Greedy's allocation driver, splitting,
recoloring, spill weights and eviction advisers do not control that run.
LLVM's existing virtual-register rewriter completes machine-code rewriting.

## LLVM invocation

```sh
build/llvm-release/bin/llc -O2 -regalloc=greedy -verify-machineinstrs -verify-regalloc \
  -chessra-enable -chessra-trigger=all_decisions -chessra-risk=sum \
  -chessra-depth=2 -chessra-width=3 -chessra-quiescence-depth=2 \
  -chessra-global-budget=100000 -chessra-decision-budget=10000 \
  -chessra-report -chessra-trace native/tests/programs/kernel.ll -o /tmp/kernel.s
```

Use `all_decisions` or `conflict_triggered`, independently with `sum` or `max`.
Clang accepts each option after `-mllvm`. Other controls:
`-chessra-spill-scratch=N` (reserve N common legal registers outside K for
whole-range stack lowering),
`-chessra-dump-prefix=/absolute/path/prefix` (frozen input and physical map),
`-chessra-eviction-cap=2`, `-chessra-registers=N` (0 means all common legal
candidates), and `-chessra-require` (fail on unsupported LLVM functions).
Symmetry is disabled in LLVM because equivalence is unproven; the standalone
configuration reproduces Python's symmetry setting.

The `whole.c`/`whole.cpp` fixtures include `main` and require zero LLVM
delegation. Larger `pilot.c`/`pilot.cpp` units may explicitly delegate their
calling main functions; their kernels and the timed compilation units use the
experimental engine.

`CHESSRA ... status=experimental` means committed experimental allocation.
`status=llvm_fallback reason=...` means the unchanged production allocator
handled the function. `algorithmic_fallbacks` counts the Python-policy budget
fallback, which remains part of an experimental run. `policy_executed` alone
is not a successful experimental allocation.

By default, a result requiring stack lowering falls back before mutation.
Opt in with `-chessra-spill-scratch=2`; these two registers are excluded from K
before the unchanged policy runs. `-chessra-registers=1` on the pilot kernel
forces whole-range spills for validation. Lowering uses one stack slot per
spilled original value, one target store per definition and one target load
per distinct spilled source at each original instruction. Repeated operands
share a reload. All temporary locations are physical scratch registers;
Greedy does not allocate them or the original values. Insufficient or illegal
scratch placements cause preflight fallback. See the matrix for the complete
restrictions. General machine constraints and split products remain unsupported.

## Measurements

Only after correctness gates have produced their result manifests:

```sh
python3 -B native/tools/measure.py --warmups 2 --samples 7
python3 -B native/tools/measure.py --suite expanded --warmups 2 --samples 7
```

The default pilot compares unchanged Greedy and all four configurations on
one spill-free kernel with identical O2/target settings. Expand to three
validated kernels with `--suite expanded`; memory and forced-spill cases are
covered separately by the expanded correctness gate. It stores raw CSV,
commands, time-trace events, compilation time, RA pass time, native call-loop
runtime, binary/text size, search counters and fallback coverage. Policies
are interleaved in deterministic shuffled order on one CPU. Medians and MAD
are reported. CPU governors and thermal observations are recorded; they are
not forcibly controlled, so these are pilot observations, not evidence for
research speedup claims. AWU is only a fidelity diagnostic.
