# Stage A: actual profiling access

Status: **passed**; downstream stages permitted: **True**.

perf_event_paranoid: `2`. Direct user-only cpu-clock perf_event_open: `{'errno': 0, 'event': 'PERF_TYPE_SOFTWARE/PERF_COUNT_SW_CPU_CLOCK', 'status': 'opened', 'user_space_only': True}`.

|Diagnostic event|Status|Exit code|Collected samples|
|---|---|---:|---:|
|cpu_core/cycles/u|validated|0|656|
|cycles:u|validated|0|654|
|cpu-clock:u|validated|0|650|

This known-executable diagnostic is not an application hot-function result. Event listing is not permission to open events. Diagnostic events are not interchangeable measurements.

Stage A passed with the declared primary event; see the separate application evaluation for baseline hot functions and performance.
