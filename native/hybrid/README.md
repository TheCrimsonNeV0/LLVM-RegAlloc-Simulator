# Hybrid chess allocation

See [architecture and policy semantics](../experiments/llvm_hybrid_search/ARCHITECTURE.md)
and [measured results and reproduction commands](../experiments/llvm_hybrid_search/REPORT.md).

This independent policy engine and LLVM member-method overlay do not modify the
Experiment 1 core or adapters. Use `-mllvm -chess-hybrid-enable`,
`-mllvm -chess-hybrid-trigger=all|conflict`, `-mllvm -chess-hybrid-risk=sum|max`,
and `-mllvm -chess-hybrid-mode=budgeted|forced`.

Standalone policy tests:

```sh
cmake -S native/hybrid -B build/hybrid-core -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/hybrid-core -j2
ctest --test-dir build/hybrid-core --output-on-failure
```
