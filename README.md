# visicore-edge-the-mac-pack-io

Collect macOS security and health telemetry on a native Cribl Edge Node.
Unified Log predicates select events at collection time. System Metrics
and Exec Sources cover host performance, power, battery, thermal, and memory.
Forward event output to Cribl Stream, Splunk, or another configured
destination.

This pack supersedes the archived `cc-edge-macos-system` and
`cc-edge-macos-power` packs.

## Data sources

Every Source ships disabled. Enable only the Sources you need after checking
access under the deployed Edge service identity. See the
[Source reference](docs/SOURCES.md) for collection details and permissions.
If you are reading an exported README, find these guides in the
[public Mac Pack repository](https://github.com/jpe-cribl/cc-edge-the-mac-pack-io).

### Identity and access

| Source | Collects | ATT&CK coverage |
| --- | --- | --- |
| `in_macos_ul_authentication` | OS and agent logins | T1078, T1110 |
| `in_macos_ul_remote_access` | Remote logins | T1021.004, T1021.005 |

Remote access covers SSH, Screen Sharing, and SMB. ATT&CK tags describe
telemetry coverage. The
[identity and access predicates](docs/predicates/identity-access.md) record
the exact filters, citations, and observations.

### System integrity

| Source | Collects |
| --- | --- |
| `in_macos_ul_login_items_persistence` | Login item changes |
| `in_macos_ul_xprotect` | XProtect detections and remediation |
| `in_macos_ul_tcc_privacy` | TCC denials, access updates, and resets |
| `in_macos_ul_system_extensions` | Extension decisions and loads |
| `in_macos_ul_log_tampering` | Log erase and configuration events |

The [system integrity predicates](docs/predicates/system-integrity.md)
record the exact filters, ATT&CK mappings, and observations. Gatekeeper and
FileVault remain deferred until their predicates match observed events.

### Device and network

| Source | Collects |
| --- | --- |
| `in_macos_ul_application_firewall` | Firewall blocks, denies, and settings |
| `in_macos_ul_volume_mounts` | Disk image mounts, unmounts, and detachments |
| `in_macos_ul_mdm_profiles` | Profile installs and manual MDM profile removal |

The [device and network predicates](docs/predicates/device-network.md)
record the exact filters, ATT&CK mappings, and observations. Network
configuration changes and outbound file transfer remain deferred until their
predicates match observed events.

### System and installation log files

| Source | Collects |
| --- | --- |
| `in_macos_file_system_log` | macOS system log messages |
| `in_macos_file_install_log` | Installer and software update messages |
| `in_macos_file_sudo_log` | Dedicated sudo audit log |
| `in_macos_file_wifi_log` | Wi-Fi diagnostic log on hosts that write it |

The [File Monitor guide](docs/file-sources.md) lists paths, filename
allowlists, intervals, and prerequisites.

### Vendor log files

| Source | Collects |
| --- | --- |
| `in_macos_file_jamf_pro` | Jamf Pro and Jamf Protect client logs |
| `in_macos_file_intune` | Intune management daemon logs |
| `in_macos_file_defender` | Defender for Endpoint diagnostic logs |
| `in_macos_file_munki` | Munki update and installation logs |
| `in_macos_file_osquery` | osquery result and snapshot JSON |
| `in_macos_file_santa` | Santa event logs |
| `in_macos_file_okta_device_access` | Okta Device Access system log |

See [vendor log paths and prerequisites](docs/file-sources.md#vendor-log-files).
Jamf and CrowdStrike Unified Log Sources remain deferred pending matching
events. The [vendor predicates](docs/predicates/vendor-agents.md) record the
filters and verification status.

### Health and diagnostics

| Source | Collects |
| --- | --- |
| `in_macos_ul_stability` | Stability, panic, and related Unified Log events |
| `in_macos_system_metrics` | Host and process metrics |
| `macos-thermal` | Thermal, performance, and CPU power warnings |
| `macos-power-metrics` | Processor power and energy impact |
| `macos-power-battery` | Battery charge, capacity, and cycle count |
| `macos-wired-memory` | Wired memory and its ceiling |
| `macmon` | Apple Silicon power, temperature, and memory metrics |

See the [stability predicate](docs/predicates/health.md#stability) for the
exact filter and recorded evidence.

## Routing and privacy

Security Unified Logs use `macos_unified_logs` and the security index set by
`vct_index_security` (default `macos_security`). Health events use
`macos_health`. See [Routing and event fields](docs/event-routing.md) for
sourcetypes, index overrides, event fields, and Splunk anomaly searches.

Identity values pass through by default. To pseudonymize supported account
fields, paths, and message patterns, set a nonblank `vct_hash_salt` and enable
**Hash account names**. Check the output in preview before forwarding. Other
identifying values can remain in the payload.

Log files use the `macos_syslog_files` pipeline and its
[optional account masking](docs/event-routing.md#file-log-routing-and-privacy).

## Installation

Follow the [installation guide](docs/installation.md) for import steps
and Source overrides. Commit and deploy the configuration after selecting
the Sources you want to collect.

### Migrate an existing v0.5.0 installation

The v0.5.0 pack ID is `cc-edge-the-mac-pack-io`. The new pack installs under
`visicore-edge-the-mac-pack-io`.

1. Export the old pack and keep a deployment configuration backup. Record
   custom settings and enabled Sources.
2. Disable the old Sources, remove the old pack, and deploy that change.
3. Import the new pack and restore settings and secrets from their original
   sources. Update routes and searches that reference the old pack ID or full
   `__inputId`.
4. Enable your chosen Sources, deploy, and verify event delivery.

The [migration guide](docs/installation.md#migrate-an-existing-v050-installation)
lists the Source IDs and rollback steps. To roll back, disable and remove the
new pack, restore the previous deployment, and verify delivery again.

## Managed Mac permissions

Use the [Source permissions matrix](docs/permissions.md) to check access
under the deployed Edge service identity. The
[managed Mac guide](docs/mdm/README.md) describes pilot setup and rollback for
the optional [PPPC reference](data/mdm/pppc.mobileconfig) and
[SystemLogging reference](data/mdm/system-logging.mobileconfig).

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
| `osquery-results.json` | [Splunk macOS capture][osquery-capture] | Field projection. |

[thermal-capture]: https://github.com/steipete/CodexBar/issues/4208
[osquery-capture]: https://github.com/splunk/attack_data/blob/1ab5319331778dda9070637eb5221225dfec853b/datasets/attack_techniques/T1136/osquery_account_creation/osquery.log

The first osquery record is projected to its event name, action, epoch,
event type, and platform-binary flag. The pack adds preview metadata and
includes the source's [Apache 2.0 license](data/licenses/splunk-attack-data.txt).

The synthetic regression cases under `tests/fixtures/` exercise pipeline
behavior and stay outside the Sample Events catalog.

## Release notes

- Pack ID changed from `cc-edge-the-mac-pack-io` to
  `visicore-edge-the-mac-pack-io`; remove the old pack before installing.

See [`CHANGELOG.md`](CHANGELOG.md).
