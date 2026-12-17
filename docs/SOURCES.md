# macOS Source reference

See the [pack overview](../README.md) for the full Source list and install
guidance. The [routing and event fields guide](event-routing.md) describes
indexes, masking, and anomaly fields.

- [Health Exec Sources](health-exec.md) cover thermal status, power and battery
  metrics, wired memory, and macmon.
- [File Monitor Sources](file-sources.md) list access for system, installer,
  sudo, Wi-Fi, and vendor agent logs.
- [Crash Report Sources](crash-reports.md) explains File Monitor paths, access,
  report breaking, and timestamp behavior.

## Identity and access Unified Logs

Both Sources read new entries from Unified Logs under the deployed Edge
service identity. Review the target Mac's Apple System Logging privacy
settings before relying on account or endpoint values. macOS may redact both.
Authentication and remote access have distinct predicates and ATT&CK tags.
See [Identity and access predicates](predicates/identity-access.md) for the
exact filters, citations, and observations.

## System integrity Unified Logs

These Sources need a native macOS Edge Node with access to Unified Logs
under the Edge service identity. Verify visibility under the target Mac's
logging settings. macOS may redact values as `<private>`. See the
[Cribl Apple Unified Logs Source guide][apple-unified-logs] for collection.

| Category | Required access | Values macOS may redact |
| --- | --- | --- |
| Login items and persistence | Unified Logs | Accounts and paths |
| XProtect | Unified Logs | Paths |
| TCC privacy | Unified Logs | Accounts and client details |
| System extensions | Unified Logs | Paths and extension details |
| Log tampering | Unified Logs | Command arguments |

Check log-tampering coverage against existing events. For exact conditions,
evidence, and technique coverage, see the
[system integrity predicates](predicates/system-integrity.md).

## Device and network Unified Logs

These Sources need access to Apple Unified Logs under the deployed service
identity on a native macOS Edge Node. Enable the selected Source and check
its Live Data. macOS can redact paths and account names as `<private>`. The
[device and network predicates](predicates/device-network.md) document
coverage and observation windows.

[apple-unified-logs]: https://docs.cribl.io/edge/sources-apple-unified-logs/

## Apple Unified Logs (`in_apple_unified_logs`) — Native 4.18 Source

- **Type**: `apple_unified_logs` (macOS Edge only)
- **Polling**: 5 second internal poll (Cribl-managed)
- **Predicate**: narrowed (v0.4.0) to the panic/thermal/jetsam signal path —
  kernel jetsam/memorystatus/panic/thermal/IOGPU/AGX events, DumpPanic,
  ReportCrash, thermalmonitord, and the WindowServer
  watchdog-timeout/GPU-restart strings. The prior broad `subsystem BEGINSWITH
  "com.apple"` predicate ran 1.33M events/day (dominated by
  runningboardd/WallpaperAgent noise) and buried the one line that mattered;
  this predicate measures 63k/day, a 21x reduction, while still catching it.
  Full expression in [`default/inputs.yml`](../default/inputs.yml).
- **Read mode**: no `readMode` key is set. `lastEntry` is **not** a valid enum
  value (validator only accepts `oldest`/`newest`) — it silently rejected this
  input on every restart and it had never run once. Do not set it; the default
  (`newest`) is correct.
- **Sourcetype** (assigned in pipeline): `macos:unified_log`
- **Index**: `vct_index_health` (default: `os`)
- **Replaces**: v0.2 exec sources `macos-windowserver-health` and
  `macos-jetsam-events`. Filtering for those specific signals now lives in
  Stream pipelines.
- **`memory pressure` is deliberately unscoped**, unlike the other clauses in
  its group — see the comment in [`default/inputs.yml`](../default/inputs.yml) for
  the measurement that found the kernel-scoped form matches zero events, versus
  73–93 unscoped over the same window.
- **Known unverified clause**: `GPU restart` / `gpu hang` have no confirmed
  macOS emitter — kept on a rare-vs-invented judgment call, not evidence.
- **Known gap**: `low swap` is kernel-scoped by assumption only, the same
  assumption already found wrong for `memory pressure`; unverified because no
  observed window has had a nonzero swap rate.
- **Known gap, deliberate**: `Metal` and `SkyLight` are not in the predicate —
  they would add roughly 26% volume from routine compositor chatter, and the
  compositor-starvation signal that matters is already caught by `DumpPanic` and
  `userspace watchdog timeout`.

## System Metrics (`in_system_metrics`) — Native 4.18 Source

- **Type**: `system_metrics` (Linux + macOS Edge)
- **Polling**: 60 seconds
- **Collectors**: CPU, memory, disk, network, system, process (configure detail
  level per category in Cribl UI). Container + GPU collectors stay disabled on
  macOS.
- **Sourcetype** (assigned in pipeline): `macos:system:metrics`
- **Index**: `mac_perf`
- **Replaces**: v0.2 exec sources `macos-memory-pressure`, `macos-vm-stat`,
  `macos-disk-io`, `macos-process-top`.
