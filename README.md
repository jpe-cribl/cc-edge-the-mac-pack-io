# visicore-edge-the-mac-pack-io

Cribl Edge Pack for comprehensive macOS system, power, and performance
monitoring.

> Supersedes `cc-edge-macos-system` and `cc-edge-macos-power` — both repos are
> archived.

## Overview

Collects macOS telemetry on a native Cribl Edge Node. Unified Log Sources use
predicates to collect specific security and health events on the Mac. Host
metrics use the native System Metrics Source. Exec Sources collect additional
power, battery, thermal, and memory measurements.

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

Health inputs collect Unified Logs, system metrics, thermal status, power
metrics, battery health, wired memory, macmon, and crash reports. See
[Health Sources](docs/SOURCES.md) for collection details and command usage.

Every Source ships disabled. Enable only the Sources you need.

### Identity and access

- `in_macos_ul_authentication` collects macOS and identity agent
  authentication events. ATT&CK coverage includes T1078 and T1110.
- `in_macos_ul_remote_access` collects SSH, Screen Sharing, and SMB
  authentication attempts. ATT&CK coverage includes T1021.004 and T1021.005.

ATT&CK references describe the telemetry each Source can contribute. See the
[identity and access predicates](docs/predicates/identity-access.md) for the
collection filters and recorded observations.

#### Identity and access permissions

| Source | Required access | Values macOS may redact |
| --- | --- | --- |
| Authentication | Unified Logs | Accounts |
| Remote access | Unified Logs | Accounts and endpoints |

Both Sources read new Unified Log entries and require no File Monitor path.
Review your organization's Apple System Logging privacy settings before
collecting private values. Check access under the deployed Edge service
identity with the logging settings your organization uses.

### System integrity

- `in_macos_ul_login_items_persistence` records background and login item
  registration changes. Coverage includes T1547.015, T1543.001, and T1543.004.
- `in_macos_ul_xprotect` records XProtect detections and remediation
  activity. Coverage includes T1204 and T1685.
- `in_macos_ul_tcc_privacy` records TCC denials, access record updates, and
  resets. Coverage includes T1548.006.
- `in_macos_ul_system_extensions` records extension decisions and kernel
  extension load notifications. Coverage includes T1547.006 and T1685.
- `in_macos_ul_log_tampering` records log erase commands and selected logging
  configuration changes. Coverage includes T1685.006.

#### System integrity permissions

| Source | Required access | Values macOS may redact |
| --- | --- | --- |
| Login items | Unified Logs | Accounts and paths |
| XProtect | Unified Logs | Paths |
| TCC privacy | Unified Logs | Accounts and client details |
| System extensions | Unified Logs | Paths and extension details |
| Log tampering | Unified Logs | Command arguments |

Each Source needs a native macOS Edge Node with access to Apple Unified Logs
under its service identity. These Sources collect no monitored files and
run no Exec commands. macOS may redact details as `<private>`. Verify
visibility under the deployed service identity and follow the
[Cribl Apple Unified Logs Source guide][apple-unified-logs] for collection.

The [system-integrity predicate corpus](docs/predicates/system-integrity.md)
records the exact predicates and observations. Gatekeeper and FileVault
remain deferred pending a real match.

[apple-unified-logs]: https://docs.cribl.io/edge/sources-apple-unified-logs/

### Device and network Unified Logs

These Sources use the native Apple Unified Logs input on macOS. Events route to
`macos:unified_log` in the index configured by `vct_index_security`.
The pipeline keeps the original fields and adds routing fields.

- `in_macos_ul_application_firewall` collects blocks, denies, and configuration
  activity from Application Firewall logs. It matched 203 events over three days
  and zero in 24 hours.
- `in_macos_ul_volume_mounts` collects disk image mounts, unmounts, and detachments
  from DiskImages2 logs. It matched 15 events over three days and six in 24 hours.
- `in_macos_ul_mdm_profiles` collects configuration profile installation and
  manual MDM removal from ManagedClient logs. It matched 80 events over three days
  and 76 in 24 hours.

These inputs have no File Monitor path to grant or probe. Enable a Source on a
representative node and verify Live Data for the events you need. Apple can
redact fields as `<private>`. The observation counts describe the recorded
windows and do not predict throughput. See
[the predicate corpus](docs/predicates/device-network.md) for conditions,
source attribution, and ATT&CK mappings.

Network configuration changes and outbound file transfer remain deferred until
their predicates have observed matches.

### macOS log-file Sources

These File Monitor Sources scan `/var/log` every 60 seconds at depth zero.
Each watches one exact filename and starts at the end of existing files.
If the log resides in a different directory, override its Search path.
Confirm the file exists and the Edge service identity can read it.

| Source ID | File |
| --- | --- |
| `in_macos_file_system_log` | `system.log` |
| `in_macos_file_install_log` | `install.log` |
| `in_macos_file_sudo_log` | `sudo.log` |
| `in_macos_file_wifi_log` | `wifi.log` |

Configure sudo to write the dedicated log before enabling the sudo Source.
Enable the Wi-Fi Source only on hosts that write `wifi.log`.

These Sources read existing files. They do not change logging settings or
require the Unified Logging private-data profile.

Account names and home-directory paths may be present in the original logs.
To pseudonymize matching account values, set `vct_hash_salt` and enable the
functions in the **Optional account pseudonymization** group. The functions
ship disabled. Review raw payloads for other sensitive values before
forwarding. The mask does not cover Wi-Fi network identifiers or arbitrary
message text.

### Vendor log files

All vendor File Monitor Sources scan one directory and start at the end of
existing files. Change the Source path if the vendor writes logs elsewhere.

| Source | Directory | File allowlist | Sourcetype |
| --- | --- | --- | --- |
| [Jamf Pro][vendor-jamf] | `/var/log` | `jamf.log`, `JamfProtect.log` if present | `jamf:pro:log` |
| [Microsoft Intune][vendor-intune] | `/Library/Logs/Microsoft/Intune` | `IntuneMDMDaemon*.log` | `microsoft:intune:log` |
| [Microsoft Defender][vendor-defender] | `/Library/Logs/Microsoft/mdatp` | `*.log` | `microsoft:defender:log` |
| [Munki][vendor-munki] | `/Library/Managed Installs/Logs` | `ManagedSoftwareUpdate.log`, `Install.log` | `munki:log` |
| [osquery][vendor-osquery] | `/var/log/osquery` | `osqueryd.results.log`, `osqueryd.snapshots.log` | `osquery:results`, `osquery:snapshots` |
| [Santa][vendor-santa] | `/var/db/santa` | `santa.log*` | `santa:log` |
| [Okta Device Access][vendor-okta] | `/var/log/com.okta.deviceaccess` | `OktaDeviceAccess.log` | `okta:device_access:log` |

The Edge service account needs directory traversal and read access to the
listed files. On a managed Mac, check permissions and any required Full Disk
Access profile under the Edge service identity. File collection uses the
vendor's on-disk logging and requires no Unified Logging profile.

Enable the osquery filesystem logger or Santa file logging before enabling
those Sources. The allowlists exclude osquery status logs, Santa databases,
and Munki compressed logs. Jamf Connect's temporary login log is excluded.
Vendor installation and file access vary by host and were not verified on a
managed Mac.

Both Pipelines use `vct_index_security` and preserve the vendor payload by
default. To hash supported accounts, set a nonblank `vct_hash_salt` and enable
**Hash accounts**. It covers common account keys and `/Users/` path segments.
Review the other fields and free text separately before forwarding to a
Destination that should receive no identifiers.

Local-file sourcetypes use separate names from the
[Jamf Pro][splunk-jamf], [Intune][splunk-intune], [Microsoft Security][splunk-defender],
and [Okta][splunk-okta] API add-ons. Check [TA-osquery][splunk-osquery] before
reusing existing Splunk field extractions with the osquery JSON lines.

[vendor-jamf]: https://learn.jamf.com/r/en-US/jamf-pro-documentation-current/Components_Installed_on_Managed_Computers
[vendor-intune]: https://learn.microsoft.com/mem/intune/apps/macos-shell-scripts
[vendor-defender]: https://learn.microsoft.com/en-us/defender-endpoint/mac-privacy
[vendor-munki]: https://github.com/munki/munki/wiki/Preferences#logfile
[vendor-osquery]: https://osquery.readthedocs.io/en/stable/deployment/logging/
[vendor-santa]: https://santa.dev/concepts/logs.html
[vendor-okta]: https://help.okta.com/oie/en-us/Content/topics/oda/macos-mfa/troubleshoot-macos-mfa.htm
[splunk-jamf]: https://splunkbase.splunk.com/app/4729
[splunk-intune]: https://splunkbase.splunk.com/app/10651
[splunk-defender]: https://splunkbase.splunk.com/app/6207
[splunk-okta]: https://splunkbase.splunk.com/app/6553
[splunk-osquery]: https://splunkbase.splunk.com/app/8574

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
| `macos:unified_log` | `vct_index_security` | Security Unified Logs |
| `macos:unified_log` | `vct_index_health` (default `os`) | Health |
| `macos:system:metrics` | `mac_perf` | Native (system_metrics) |
| `macos:system:thermal` | `vct_index_health` (default `os`) | Exec |
| `macos:power:battery` | `vct_index_health` (default `os`) | Exec |
| `macos:perf:powermetrics` | `mac_perf` | Exec |
| `macos:perf:wired_memory` | `mac_perf` | Exec |
| `macos:perf:macmon` | `mac_perf` | Exec |
| `macos:crashreport` | `vct_index_health` (default `os`) | File |
| `macos:system_log` | `vct_index_security` (default `macos_security`) | File |
| `macos:install_log` | `vct_index_security` (default `macos_security`) | File |
| `macos:sudo_log` | `vct_index_security` (default `macos_security`) | File |
| `macos:wifi_log` | `vct_index_security` (default `macos_security`) | File |

Security Unified Log Sources use `datatype: macos_unified_logs`. The matching
Pipeline preserves the Unified Log fields and sets the sourcetype and security
index. The `vct_index_security` variable defaults to `macos_security`. Use
`vct_log_category` to distinguish log categories. Health
Sources route separately through `macos_health`. The system, install, sudo,
and Wi-Fi file Sources use `macos_syslog_files`. Its Pipeline selects the
sourcetype by Source ID.

Identity values pass through by default. Set a nonblank `vct_hash_salt` and
enable **Hash account names** in the `macos_unified_logs` Pipeline to
pseudonymize supported structured account fields, home paths, and account
names in recognized authentication messages and explicit account labels. Preview
your events before enabling forwarding. Review any other identity or
endpoint fields separately.

The `vct_index_health` variable defaults to `os`. `vct_macmon_path` is reference
only because Exec commands stay literal. The disabled hash group can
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

See [Managed Mac permissions](docs/mdm/README.md) for service-identity checks,
reference MDM profiles, and pilot rollback.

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

The pack preserves native telemetry fields and adds routing metadata.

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
