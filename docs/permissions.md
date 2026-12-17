# Source permissions on macOS

Every Source ships disabled. Select only the Sources you need, and test
each prerequisite under the deployed Edge service identity. The Pack
imports without the optional profiles. See the
[managed Mac guide](mdm/README.md) for the pilot and rollback procedure.

**Existing** means start with the Edge service identity already in use.
**Check access** means verify directory list and traversal permissions and
read permission on the file. Resolve ordinary filesystem permissions
before considering Privacy Preferences Policy Control (PPPC). Consider
PPPC when the Edge process encounters a macOS privacy restriction.

## Unified Logs and host metrics

| Source ID | Identity | Check before enabling |
| --- | --- | --- |
| `in_macos_ul_authentication` | Existing | OS or agent authentication event. |
| `in_macos_ul_remote_access` | Existing | An authorized connection test. |
| `in_macos_ul_login_items_persistence` | Existing | Login item activity. |
| `in_macos_ul_xprotect` | Existing | Matching XProtect system event. |
| `in_macos_ul_tcc_privacy` | Existing | Redacted permission decision. |
| `in_macos_ul_system_extensions` | Existing | Extension decision or load. |
| `in_macos_ul_log_tampering` | Existing | A match in existing logs. |
| `in_macos_ul_application_firewall` | Existing | Local firewall event. |
| `in_macos_ul_volume_mounts` | Existing | Matching disk image event. |
| `in_macos_ul_mdm_profiles` | Existing | A test Mac profile operation. |
| `in_macos_ul_stability` | Existing | A match in existing stability logs. |
| `in_macos_system_metrics` | Existing | Each enabled metric family emits. |

Start with macOS Unified Log redaction in place. Verify the fields that the
use case needs on a managed test Mac. Validate log tampering predicates
against existing events and preserve the log store. See
[Cribl Apple Unified Logs][unified-logs] and
[Cribl macOS System Metrics][system-metrics].

## File Monitor

Use the [File Monitor guide](file-sources.md) for exact paths, allowlists,
and polling intervals. Check the file producer and retention policy on each
supported macOS or agent version. Leave Sources disabled where the producer
or file is absent. Verify readability and delivery of new events through the
Edge process on the target Mac. See [Cribl File Monitor][file-monitor].

| Source ID | Identity | Check before enabling |
| --- | --- | --- |
| `in_macos_file_system_log` | Check access | Active `system.log`. |
| `in_macos_file_install_log` | Check access | Active `install.log`. |
| `in_macos_file_sudo_log` | Check access | Sudo writes `sudo.log`. |
| `in_macos_file_wifi_log` | Check access | Active `wifi.log`. |
| `in_macos_file_jamf_pro` | Check access | Jamf client logging. |
| `in_macos_file_intune` | Check access | Intune daemon logging. |
| `in_macos_file_defender` | Check access | Defender diagnostic logs. |
| `in_macos_file_munki` | Check access | Munki update or install logs. |
| `in_macos_file_osquery` | Check access | osquery filesystem logger. |
| `in_macos_file_santa` | Check access | Santa text event logging. |
| `in_macos_file_okta_device_access` | Check access | Device Access log. |

## Exec

Exec runs commands with the deployed Edge service identity. Confirm the
command and output on the target Mac. Keep power metrics disabled where
Edge runs unprivileged. Verify privacy permissions independently of root
privileges. See the [Health Exec guide](health-exec.md),
[Cribl Exec Source][exec], and [Apple powermetrics guidance][power].

| Source ID | Identity | Check before enabling |
| --- | --- | --- |
| `macos-thermal` | Existing | `pmset -g therm` returns output. |
| `macos-power-metrics` | Root | Configured `powermetrics` samplers run. |
| `macos-power-battery` | Existing | Usable `AppleSmartBattery` fields. |
| `macos-wired-memory` | Existing | Required sysctls and memory counters. |
| `macmon` | Existing | Working binary on supported Apple Silicon. |

[unified-logs]: https://docs.cribl.io/edge/4.20/sources-apple-unified-logs/
[system-metrics]: https://docs.cribl.io/edge/4.20/system-metrics-macos-output/
[file-monitor]: https://docs.cribl.io/edge/4.20/sources-file-monitor/
[exec]: https://docs.cribl.io/edge/4.20/sources-exec/
[power]: https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/PrioritizeWorkAtTheTaskLevel.html
