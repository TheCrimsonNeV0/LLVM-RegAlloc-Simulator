# Stage A: actual profiling access

Status: **blocked_perf_access**; downstream stages permitted: **False**.

perf_event_paranoid: `2`. Direct user-only cpu-clock perf_event_open: `{'errno': 0, 'event': 'PERF_TYPE_SOFTWARE/PERF_COUNT_SW_CPU_CLOCK', 'status': 'opened', 'user_space_only': True}`.

|Diagnostic event|Status|Exit code|Collected samples|
|---|---|---:|---:|
|cpu_core/cycles/u|profiler_failure|255|unavailable|
|cycles:u|profiler_failure|255|unavailable|
|cpu-clock:u|profiler_failure|255|unavailable|

This known-executable diagnostic is not an application hot-function result. Event listing is not permission to open events. Diagnostic events are not interchangeable measurements.

Figures A–F omitted for this attempt: the profiling gate did not pass. Existing Experiment 4 timings are preserved historical evidence, not new multi-block measurements.
