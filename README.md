# visicore-edge-the-mac-pack-io

Cribl Edge Pack for comprehensive macOS system, power, and performance
monitoring.

> Supersedes `cc-edge-macos-system` and `cc-edge-macos-power` — both repos are
> archived.

## Overview

Collects macOS telemetry on a Cribl Edge Node running natively on macOS. As of
v0.3.0 the pack uses Cribl 4.18's native macOS Sources for broad host-metrics
and Unified-Log capture, falling back to Exec sources only for data the native
Sources don't yet expose (per-process energy via `powermetrics`, battery
cycle/health via `ioreg`, and macOS thermal pressure via `pmset`).

Design rule: **Edge captures broadly, Stream filters — unless volume makes that
uneconomical.** `in_apple_unified_logs`'s predicate is the one exception
(v0.4.0): `subsystem BEGINSWITH "com.apple"` ran 1.33M events/day, most of it
noise, and that cost was itself why the one signal that mattered got lost. New
use-case filtering still belongs in Stream; this predicate stays narrow at the
Edge on purpose.

Events flow through Cribl Stream into Splunk (or any destination).

This pack is the macOS equivalent of Splunk's Splunk_TA_nix and
Splunk_TA_windows — delivering comprehensive operating system telemetry via
Cribl Edge instead of scripted inputs on a forwarder.

## Origin Story

This pack was born from a real incident: a 60-second MacBook UI freeze went
undetected because WindowServer ping timeout events required manual log
forensics to discover.

In v0.1–v0.2 the pack ran a tightly-filtered `log show ... WindowServer ...
ping` exec loop. In v0.3 that filtering moves to Stream — the Edge now captures
the full Apple Unified Log stream broadly, and Stream pipelines extract the
ping-timeout signal (and any other subsystem-of-interest) downstream.

## Data sources

Seven inputs: Apple Unified Logs, system metrics, thermal status, power metrics,
battery health, wired memory, macmon, and crash reports. Per-source detail —
what each one collects, which binaries it calls, and the sourcetype it lands
under — is in [`docs/SOURCES.md`](docs/SOURCES.md).

Every Source ships disabled. Enable only the Sources you need.

## Data Flow

```text
Apple Unified Logging (narrowed predicate)                Cribl native
   jetsam/panic/thermal/watchdog signal path ┐              4.18 Source
macOS kernel/system metrics                  ┤
   CPU, memory, disk, network, processes     ┘
pmset / powermetrics / ioreg / vm_stat       ┐              Cribl Exec
macmon / DiagnosticReports crash files       ┤              + File
                                             ┘              Sources
                       │
                       ▼
                 Cribl Edge (native macOS, /opt/cribl/)
                       │ TLS
                       ▼
                 Cribl Stream (per-use-case routing/filtering happens here)
                       │ HEC
                       ▼
                 Splunk:
                   index=os         sourcetype=macos:unified_log | macos:system:thermal
                                    | macos:power:battery | macos:crashreport
                   index=mac_perf   sourcetype=macos:system:metrics | macos:perf:powermetrics
                                    | macos:perf:wired_memory | macos:perf:macmon
                                    (macmon also published as macos.macmon.* metrics)
```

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

## Usage

| Sourcetype namespace | Index | Source type |
| --- | --- | --- |
| `macos:unified_log` | `vct_index_health` | Native (`apple_unified_logs`) |
| `macos:system:metrics` | `mac_perf` | Native (system_metrics) |
| `macos:system:thermal` | `vct_index_health` (default `os`) | Exec |
| `macos:power:battery` | `vct_index_health` (default `os`) | Exec |
| `macos:perf:powermetrics` | `mac_perf` | Exec |
| `macos:perf:wired_memory` | `mac_perf` | Exec |
| `macos:perf:macmon` | `mac_perf` | Exec |
| `macos:crashreport` | `vct_index_health` (default `os`) | File |

All current Sources set `datatype` to `macos_health`, which routes to the
`macos_health` Pipeline. Its `sourcetype` eval uses an explicit per-source-ID
map rather than a fallback chain. A Source that is not mapped remains visibly
unmapped instead of receiving a guessed sourcetype.

The `vct_index_health` variable defaults to `os`. The macmon command uses the
Apple Silicon Homebrew path. Override the command with the absolute path to
your installation. The disabled hash group can
pseudonymize the `/Users/<account>` source-path component for per-user crash
reports. Set `vct_hash_salt` before enabling the group.

To customize, create local overrides in
`/opt/cribl/local/visicore-edge-the-mac-pack-io/`:

```yaml
# /opt/cribl/local/visicore-edge-the-mac-pack-io/inputs.yml
inputs:
  in_apple_unified_logs:
    # Capture everything, not just the panic signal path.
    predicate: 'TRUEPREDICATE'
  in_system_metrics:
    pollingInterval: 30          # increase metric frequency
  macos-power-metrics:
    disabled: true               # disable if root unavailable
  macos-wired-memory:
    interval: 30                 # tighten the panic-predictor sample rate
```

## Installation

1. Copy pack to Cribl Edge or install via API:

   ```bash
   cp visicore-edge-the-mac-pack-io.crbl /opt/cribl/state/packs/

   curl -X POST http://localhost:9000/api/v1/packs \
     -H "Content-Type: application/json" \
     -d '{"source":"visicore-edge-the-mac-pack-io.crbl"}'
   ```

2. Commit and restart:

   ```bash
   curl -X POST http://localhost:9000/api/v1/version/commit
   curl -X POST http://localhost:9000/api/v1/system/settings/restart
   ```

### Migrate an existing v0.5.0 installation

The v0.5.0 pack uses `cc-edge-the-mac-pack-io`. Releases with
`visicore-edge-the-mac-pack-io` install as a separate pack. Use the
[Cribl Edge Packs guide][cribl-packs] for export and import.

1. Export the installed pack with its local changes and original pack ID.
   Retain the export, the previous artifact, and a deployment configuration
   backup. Record which Sources you enabled and which settings you changed.
2. Disable the old Sources, then remove the old pack. Commit the change and
   deploy it to the affected Fleet before enabling any replacement Sources.
3. Import the new release under `visicore-edge-the-mac-pack-io`. Apply your
   settings to the corresponding Sources and restore any required secrets
   from their original store. Cribl removes encrypted fields from merge
   exports.
4. Update routes and saved searches that match the old pack ID or full
   `__inputId`. Enable the selected Sources, deploy, and confirm that events
   reach the intended destinations.

The foundation retains these v0.5.0 Source IDs. Keep each Source ID and change
the pack segment in any fully qualified reference. For example,
`exec:cc-edge-the-mac-pack-io.macos-thermal` becomes
`exec:visicore-edge-the-mac-pack-io.macos-thermal`.

| Source group | IDs retained in the foundation |
| --- | --- |
| Native | `in_apple_unified_logs`, `in_system_metrics` |
| Exec, thermal and power | `macos-thermal`, `macos-power-metrics` |
| Exec, battery | `macos-power-battery` |
| Exec, memory and performance | `macos-wired-memory`, `macmon` |
| File Monitor | `in_macos_crashreports_sys`, `in_macos_crashreports_user` |

Later Source changes will document any replacements or removals.

To roll back, disable the new Sources, remove the new pack, and redeploy the
old pack under `cc-edge-the-mac-pack-io` from the saved export or deployment
backup. Restore its settings and secrets as needed, point references back to
the old ID, and verify event delivery after deploying.

[cribl-packs]: https://docs.cribl.io/edge/packs/

## Sample Events

New Sample Events use real output from public, independent sources. Prefer vendor
documentation with confirmed capture provenance and terms that allow
redistribution. Exclude data from our own environments, even if redacted.
Keep identifying values out of the payload, including usernames, hostnames,
addresses, and device IDs. Leave a Source without a sample until suitable
evidence is available.

| Sample | Origin | Packaging changes |
| --- | --- | --- |
| `macmon.json` | Existing sample. Capture source unknown. | Unchanged. |
| `pmset-thermal.json` | [Recorded `pmset -g therm` output][thermal-capture] | One event per line plus `__inputId` and `datatype`. |

[thermal-capture]: https://github.com/steipete/CodexBar/issues/4208

The synthetic regression cases under `tests/fixtures/` exercise pipeline
behavior and stay outside the Sample Events catalog.

## Fields

### Power Metrics Events (`macos:perf:powermetrics`)

| Field | Type | Description |
| ------- | ------ | ------------- |
| top_processes | array | Top 10 by energy: `{name, pid, energy_impact}` |
| thermal_pressure | string | States: Nominal, Moderate, Heavy, Trapping |
| processor | object | CPU package power (mW), frequency per cluster |
| gpu | object | GPU power (mW) |
| ane_power | number | Apple Neural Engine power (mW) |

### Battery Events (`macos:power:battery`)

| Field | Type | Description |
| ------- | ------ | ------------- |
| charge_percent | number | Current charge percentage |
| power_source | string | `AC` or `Battery` |
| charging_state | string | `charging`, `discharging`, `charged`, or `unknown` |
| cycle_count | number | Battery charge cycle count |
| max_capacity | number | Current maximum capacity (mAh) |
| design_capacity | number | Original design capacity (mAh) |
| battery_health_percent | number | `max_capacity / design_capacity × 100` |
| temperature | number | Battery temperature (hundredths of °C) |
| voltage | number | Battery voltage (mV) |

### Native Source Events

The native `apple_unified_logs` and `system_metrics` Sources emit Cribl-defined
event shapes. See Cribl's System Metrics Details and Apple Unified Logs Source
for full field listings:

- System Metrics Details:
  <https://docs.cribl.io/edge/system-metrics-macos-output>
- Apple Unified Logs Source:
  <https://docs.cribl.io/edge/sources-apple-unified-logs>

Edge passes them through unchanged; Stream pipelines do downstream extraction.

### Common Fields (all sourcetypes)

| Field | Type | Description |
| ------- | ------ | ------------- |
| index | string | Health: `vct_index_health` (`os`); performance: `mac_perf` |
| sourcetype | string | See namespace table above |
| host | string | Hostname of the Edge node |
| anomaly | boolean | `true` for Exec Source anomalies; see Anomaly Detection |
| anomaly_reason | string | Anomaly type identifier |

## Release notes

- Pack ID changed from `cc-edge-the-mac-pack-io` to
  `visicore-edge-the-mac-pack-io`; remove the old pack before installing.

See [`CHANGELOG.md`](CHANGELOG.md).
