# macOS Source reference

See the [pack overview](../README.md) for the full Source list and install
guidance. The [routing and event fields guide](event-routing.md) describes
indexes, masking, and anomaly fields.
Use the [Source permissions matrix](permissions.md) to check prerequisites
under the deployed Edge service identity.

- [Health Exec Sources](health-exec.md) cover thermal status, power and battery
  metrics, wired memory, and macmon.
- [File Monitor Sources](file-sources.md) list access for system, installer,
  sudo, Wi-Fi, and vendor agent logs.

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

## Stability Unified Logs (`in_macos_ul_stability`)

- **Type**: `apple_unified_logs` on native macOS Edge.
- **Read mode**: `newest`. The deployed Edge service identity must have access
  to Apple Unified Logs. macOS may redact private values.
- **Predicate**: Selects stability events, including kernel panic, jetsam,
  memory and thermal pressure, watchdog messages, and events from
  `DumpPanic`, `ReportCrash`, and `thermalmonitord`. The memory-pressure
  clause spans all processes. See the
  [stability predicate and observed matches](predicates/health.md#stability).
  The recorded validation covers the combined predicate. Individual
  low-swap and GPU clauses need representative events to verify coverage.
- **Sourcetype**: `macos:unified_log` in the index configured by
  `vct_index_health` (default `os`).

## Host and process metrics (`in_macos_system_metrics`)

- **Type**: `system_metrics` (Linux + macOS Edge)
- **Polling**: 60 seconds
- **Collectors**: CPU, memory, disk, network, system, process (configure detail
  level per category in Cribl UI). Container + GPU collectors stay disabled on
  macOS.
- **Sourcetype** (assigned in pipeline): `macos:system:metrics`
- **Index**: `mac_perf`
- **Replaces**: v0.2 exec sources `macos-memory-pressure`, `macos-vm-stat`,
  `macos-disk-io`, `macos-process-top`.
