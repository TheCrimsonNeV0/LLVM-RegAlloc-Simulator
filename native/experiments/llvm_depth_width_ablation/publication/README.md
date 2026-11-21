# Publication figures: compilation and execution

Generate from immutable observations, without a compiler or benchmark:

```bash
python3 native/experiments/llvm_depth_width_ablation/tools/publication_data.py
python3 native/experiments/llvm_depth_width_ablation/tools/publication_figures.py
```

Output defaults to `publication/figures/`; use `--output PATH` for a separate
regeneration. Every figure is supplied as 300-dpi PNG, vector PDF for Overleaf,
and SVG with editable text. All points, including regressions, remain included.
`ALL_FIGURES.pdf` collects the thirteen figures in one vector PDF for review.
No benchmark is rerun. Input files and source/dependency versions are hashed in
`figures/MANIFEST.json`. `points.csv`, `pareto.csv` and `selected.csv` make point
identity, selection and empirical dominance inspectable.

## Figure A — primary compilation–execution comparison

`A_compilation_runtime_tradeoff`: six panels, workload rows and Sum/Max columns.
X is mean whole-TU compilation time divided by same-session Greedy's mean, on a
log scale. Y is **100 × (1 − chess mean runtime / Greedy mean runtime)**: positive
means faster, negative means slower. This is a percentage reduction in time, not
`100 × (Greedy/chess − 1)`. Greedy is the black star at (1,0).

Depth uses circle/square/triangle markers. Width uses the accessible Okabe–Ito
blue/orange/green/purple palette consistently across figures. Open diamonds mark
the original d2/w3 controls. Black outlines identify empirical non-dominated
points, minimizing compilation and execution means within a workload/policy and
including Greedy. Pareto status uses point estimates, not confidence dominance.
No line connects unrelated configurations. X ranges match between policies for
each workload; the Y scale is common across all six panels.

Whiskers are **paired-round 95% bootstrap intervals for the mean-based runtime
improvement**, reusing the original analyzer's calculation and reversing its
runtime-difference sign. Twelve runtime rounds are paired with same-session
Greedy. Zero/negative outcomes remain visible. Labels identify controls, selected
observed minima and expensive endpoints where useful; depth/width encodings and
points.csv identify all configurations. Code-identical non-control counts are
annotated: timing differences in those kernels are not allocator effects.

## Figure B — absolute costs

`B_absolute_pressure_6`, `B_absolute_pressure_14`, `B_absolute_pressure_28` show
both policies: Sum filled, Max open. X is mean compilation wall time in ms
(log axis); Y is mean ns per amortized kernel call. Lower is better on both axes.
Depth/width encodings and control diamonds match A. Greedy is marked explicitly.
Runtime whiskers are pointwise 95% bootstrap intervals of absolute means; they
are not paired-difference intervals. There are no trend lines.

## Figure C — sensitivity heatmaps

`C_sensitivity_WORKLOAD_POLICY` supplies six matched pairs. Left: runtime time
reduction (%), with a common zero-centered scale (blue faster, red slower).
Right: compilation cost factor over Greedy, with a common logarithmic color
scale (larger/brighter is more costly). Percentage compilation overhead equals
100 × (displayed factor − 1); exact factors/percentages are in points.csv.
Control cells are bordered. All depth/width positions remain present; missing,
failed or timeout cells are labelled rather than replaced with timing values.

## Figure D — compact selected comparisons

`D_selected_WORKLOAD` aligns execution and compilation point/whisker plots for
Greedy, both original controls, and the lowest observed runtime mean per policy.
Selections are explicitly exploratory and made on these data. If the minimum
is a control, it appears once with both roles. Different configurations sharing
code remain distinct but are labelled as code-identical. Whiskers are pointwise
95% bootstrap intervals of means (12 runtime or 5 compilation samples), not
independent evidence for differences. Compilation uses a log axis; both costs
are lower-is-better. Per-kernel runtime and one-time compilation are distinct.

## Uncertainty, determinism and limitations

The existing mean-based paired calculation is unchanged. Additional absolute
mean intervals use the same fixed-seed bootstrap resampling method: 10,000
resamples, seed 611213, percentile bounds. Plot export metadata has no timestamp
and SVG uses a fixed hash salt. Exports are deterministic in the tested pinned
plotting environment; font/library differences on another system can change file
bytes without changing scientific values.

For Overleaf, upload the individual vector PDFs and load `graphicx`. A float-page
example for the primary six-panel comparison is:

```latex
\begin{figure}[p]
  \centering
  \includegraphics[width=\textwidth,height=.86\textheight,keepaspectratio]
    {A_compilation_runtime_tradeoff.pdf}
  \caption{Mean compilation cost versus mean runtime improvement over
    same-session Greedy. Whiskers are paired 95\% bootstrap intervals;
    Pareto markings and best observed settings are exploratory.}
\end{figure}
```

Use full-width figures rather than shrinking the six-panel primary figure into
a narrow single column. The individual B–D PDFs support smaller comparisons.

This is one full measurement session and 72 exploratory hybrid comparisons.
Intervals are descriptive and not multiplicity corrected. Neither empirical
Pareto status, an observed minimum, nor favorable medians establish confirmed
significance or a general best allocator. Code-identical timing differences are
noise/conditions, not improvements in generated code. All raw numeric inputs are
available for independent analysis and later confirmation sessions.
