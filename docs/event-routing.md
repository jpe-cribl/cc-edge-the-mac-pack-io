# Routing and event fields

Cribl Edge routes tagged events to a pipeline using the Source `datatype`.
Security Unified Logs use `macos_unified_logs`. Health Sources use
`macos_health`. Each route can forward the pipeline's output to Cribl Stream
or another configured destination. On the Splunk path, Stream can send the
processed events over HTTP Event Collector. macmon also publishes
`macos.macmon.*` metrics.

## Index and sourcetype

| Sourcetype namespace | Index | Source type |
| --- | --- | --- |
| `macos:unified_log` | `vct_index_security` | Security Unified Logs |
| `macos:unified_log` | `vct_index_health` (default `os`) | Health |
| `macos:system:metrics` | `mac_perf` | Native (system_metrics) |
| `macos:system:thermal` | `vct_index_health` (default `os`) | Exec |
| `macos:power:battery` | `vct_index_health` (default `os`) | Exec |
| `macos:perf:powermetrics` | `mac_perf` | Exec |
| `macos:perf:wired_memory` | `mac_perf` | Exec |
| `macos:perf:macmon` | `mac_perf` | Exec |
| `macos:crashreport` | `vct_index_health` (default `os`) | File |
| `macos:system_log` | `vct_index_security` | File |
| `macos:install_log` | `vct_index_security` | File |
| `macos:sudo_log` | `vct_index_security` | File |
| `macos:wifi_log` | `vct_index_security` | File |
| `jamf:pro:log` | `vct_index_security` | File |
| `microsoft:intune:log` | `vct_index_security` | File |
| `microsoft:defender:log` | `vct_index_security` | File |
| `munki:log` | `vct_index_security` | File |
| `osquery:results` | `vct_index_security` | File |
| `osquery:snapshots` | `vct_index_security` | File |
| `santa:log` | `vct_index_security` | File |
| `okta:device_access:log` | `vct_index_security` | File |

Security Unified Log Sources use `datatype: macos_unified_logs`. The
matching Pipeline preserves the Unified Log fields and sets the sourcetype
and security index. The `vct_index_security` variable defaults to
`macos_security`. Use `vct_log_category` to filter security events by category.
Health Sources route separately through `macos_health`.

Identity values pass through by default. Set a nonblank `vct_hash_salt` and
enable **Hash account names** in the `macos_unified_logs` Pipeline to
pseudonymize supported structured account fields, home paths, recognized
authentication messages, and explicit account labels in `eventMessage` and
`_raw` such as `user=`, `username:`, and `account=`. Preview your events
before enabling forwarding. Review other identity and endpoint fields
separately.

The `vct_index_health` variable defaults to `os`. The macmon command uses the
Apple Silicon Homebrew path. Override the command with the absolute path to
your installation. The disabled hash group can
pseudonymize the `/Users/<account>` source-path component for per-user crash
reports. Set `vct_hash_salt` before enabling the group.

## File log routing and privacy

System, installer, sudo, and Wi-Fi Sources use `macos_syslog_files`. The
Pipeline preserves the file payload, sets the security index, and selects
the sourcetype by Source ID. See [File Monitor access](file-sources.md).

To pseudonymize supported account fields and common home path, session,
and sudo account formats, set a nonblank `vct_hash_salt` and enable
**Optional account pseudonymization** in the `macos_syslog_files` Pipeline.
The group ships disabled. Review the output before forwarding. Wi-Fi
identifiers and other sensitive values can remain in the payload.

Vendor text logs use `macos_agent_text_files` and select a sourcetype by
Source ID. The `macos_json_files` Pipeline identifies osquery results and
snapshots by filename. Both preserve the raw record by default. Set a
nonblank `vct_hash_salt` and enable **Hash accounts** in the relevant
Pipeline to pseudonymize supported account keys and home paths in `_raw`.
See [vendor log files](file-sources.md#vendor-log-files) for collection.

## Anomaly Detection

Edge keeps anomaly detection ONLY for events that come from the exec sources
(powermetrics, battery). Anomaly detection for memory pressure, WindowServer
ping timeouts, and Jetsam events moves to Stream — the broad Apple Unified Logs
/ System Metrics streams already carry the underlying data; Stream pipelines
extract the signal.

| Condition | anomaly_reason | Detected at |
| ----------- | ---------------- | ------------- |
| Battery health < 80% | `battery_health_degraded` | Edge (this pack) |
| Thermal pressure not Nominal | `thermal_pressure_elevated` | Edge |
| Memory pressure critical | (Stream-side, future) | Stream |
| WindowServer ping timeout | (Stream-side, future) | Stream |
| Jetsam event | (Stream-side, future) | Stream |

Use these fields in Splunk to alert on what Edge does flag:

```spl
(index=os OR index=mac_perf) anomaly=true
| stats count by host, anomaly_reason, _time
```

## Fields

See the health Exec Source reference for
[power metrics fields](health-exec.md#power-metrics-events) and
[battery fields](health-exec.md#battery-events).

### Native Source Events

The native `apple_unified_logs` and `system_metrics` Sources emit Cribl-defined
event shapes. See Cribl's System Metrics Details and Apple Unified Logs Source
for full field listings:

- System Metrics Details:
  <https://docs.cribl.io/edge/system-metrics-macos-output>
- Apple Unified Logs Source:
  <https://docs.cribl.io/edge/sources-apple-unified-logs>

The pack preserves native telemetry fields and adds routing metadata.

### Common Fields (all sourcetypes)

| Field | Type | Description |
| ------- | ------ | ------------- |
| index | string | Health: `vct_index_health` (`os`); performance: `mac_perf` |
| sourcetype | string | See namespace table above |
| host | string | Hostname of the Edge node |
| anomaly | boolean | `true` for Exec Source anomalies; see Anomaly Detection |
| anomaly_reason | string | Anomaly type identifier |
