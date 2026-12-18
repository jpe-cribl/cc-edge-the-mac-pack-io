# VisiCore - The Mac Pack

## About This Pack

The Mac Pack gives a Cribl Edge Node on macOS a ready set of security and
health Sources, so you can collect the macOS telemetry most organizations
need without writing predicates or file paths yourself.

- **Security events from Apple Unified Logs**: logins, remote access, login
  items, XProtect, TCC privacy decisions, system extensions, log tampering,
  Application Firewall, disk image mounts, and MDM profiles. Each Source uses
  a narrow predicate, so Edge collects only matching events.
- **System and vendor log files**: `system.log`, `install.log`, `sudo.log`,
  `wifi.log`, and the local logs of Jamf Pro, Microsoft Intune, Microsoft
  Defender for Endpoint, Munki, osquery, Santa, and Okta Device Access.
- **Host health**: stability events (panics, jetsam, memory pressure,
  thermal, GPU hangs) and native macOS System Metrics.

The Pack uses only native Cribl Edge Sources: Apple Unified Logs, File
Monitor, and System Metrics. It runs no scripts or external commands. Every
Source ships disabled, so you enable only what you need.

The Pack sets `sourcetype` and `index` on each event and forwards it to the
Edge Node's default Destination, such as Cribl Stream or Splunk. It contains
Sources and Routes but no Destination. Do not add this Pack as a Pipeline in
the global Routes table: its Sources already send events through the Pack's
own Routes.

Power, thermal, and detailed GPU metrics are in two companion Packs:
**VisiCore - The Mac Pack Extension (Power)** and **VisiCore - The Mac Pack
Extension (Detailed GPU)**.

## Data Sources

### Security Unified Logs

| Source | Collects |
| --- | --- |
| `in_macos_ul_authentication` | OS and agent logins (ATT&CK T1078, T1110) |
| `in_macos_ul_remote_access` | SSH, Screen Sharing, and SMB logins (T1021.004, T1021.005) |
| `in_macos_ul_login_items_persistence` | Login item and launch item changes |
| `in_macos_ul_xprotect` | XProtect detections and remediation |
| `in_macos_ul_tcc_privacy` | TCC denials, access updates, and resets |
| `in_macos_ul_system_extensions` | System extension decisions and loads |
| `in_macos_ul_log_tampering` | Log erase and logging configuration events |
| `in_macos_ul_application_firewall` | Application Firewall blocks, denies, and setting changes |
| `in_macos_ul_volume_mounts` | Disk image mounts, unmounts, and detachments |
| `in_macos_ul_mdm_profiles` | Profile installs and manual MDM profile removal |

Each Source tags its events with `vct_log_category`, `vct_log_class`, and,
where it applies, `vct_mitre_coverage`. ATT&CK tags describe telemetry
coverage, not detections. The exact predicates, their sources, and the
events observed on a reference Mac are in the
[predicate reference][predicates].

### System and vendor log files

Each File Monitor Source scans one directory at depth zero and starts at the
end of existing files.

| Source | Path | Files | Interval |
| --- | --- | --- | --- |
| `in_macos_file_system_log` | `/private/var/log` | `system.log` | 10 s |
| `in_macos_file_install_log` | `/var/log` | `install.log` | 60 s |
| `in_macos_file_sudo_log` | `/var/log` | `sudo.log` | 60 s |
| `in_macos_file_wifi_log` | `/var/log` | `wifi.log` | 60 s |
| `in_macos_file_jamf_pro` | `/var/log` | `jamf.log`, `JamfProtect.log` | 60 s |
| `in_macos_file_intune` | `/Library/Logs/Microsoft/Intune` | `IntuneMDMDaemon*.log` | 60 s |
| `in_macos_file_defender` | `/Library/Logs/Microsoft/mdatp` | `*.log` | 60 s |
| `in_macos_file_munki` | `/Library/Managed Installs/Logs` | `ManagedSoftwareUpdate.log`, `Install.log` | 60 s |
| `in_macos_file_osquery` | `/var/log/osquery` | `osqueryd.results.log`, `osqueryd.snapshots.log` | 60 s |
| `in_macos_file_santa` | `/var/db/santa` | `santa.log*` | 60 s |
| `in_macos_file_okta_device_access` | `/var/log/com.okta.deviceaccess` | `OktaDeviceAccess.log` | 60 s |

A vendor Source collects only when that product is installed and writes the
file: Jamf Protect needs a file log endpoint, osquery its filesystem logger,
Santa file logging, and `sudo.log` a dedicated sudo log file.

### Health

| Source | Collects |
| --- | --- |
| `in_macos_ul_stability` | Panics, jetsam, memory pressure, thermal, GPU hangs, watchdog timeouts, and `ReportCrash` |
| `in_macos_system_metrics` | Host and process CPU, memory, disk, and network metrics |

## Deployment

### Install and enable Sources

1. On a single Edge Node, open **Processing > Packs**; in a Fleet, open
   **More > Packs**. Select **Add Pack** and choose **Add from Dispensary**
   or **Import from File**.
2. Open the Pack's **Sources** and enable the ones you need. Check each
   prerequisite in [Permissions](#permissions) first.
3. Optional: change the indexes under the Pack's **Knowledge > Variables**
   (see [Routes and indexes](#routes-and-indexes)).
4. Commit and deploy.
5. In **Live Data** for each enabled Source, confirm new events arrive with
   the expected `sourcetype` and `index`. Then confirm them at your
   Destination.

### Routes and indexes

Each Source sets a `datatype` field. The Pack's Routes match on it and send
each type to its own Pipeline. Each Pipeline keeps the event as collected and
adds `sourcetype` and `index`. The Pack changes no event values; macOS
itself writes `<private>` for private Unified Log values.

| Route and Pipeline | Sources | `sourcetype` | `index` |
| --- | --- | --- | --- |
| `macos_unified_logs` | Security Unified Logs | `macos:unified_log` | `vct_index_security` |
| `macos_syslog_files` | System, install, sudo, Wi-Fi logs | `macos:system_log`, `macos:install_log`, `macos:sudo_log`, `macos:wifi_log` | `vct_index_security` |
| `macos_agent_text_files` | Jamf, Intune, Defender, Munki, Santa, Okta | One per product, listed below | `vct_index_security` |
| `macos_json_files` | osquery | `osquery:results`, `osquery:snapshots` | `vct_index_security` |
| `macos_health` | Stability, System Metrics | `macos:unified_log`, `macos:system:metrics` | `vct_index_health`; System Metrics use `mac_perf` |

Vendor sourcetypes: `jamf:pro:log`, `microsoft:intune:log`,
`microsoft:defender:log`, `munki:log`, `santa:log`, and
`okta:device_access:log`.

| Variable | Default | Sets |
| --- | --- | --- |
| `vct_index_security` | `macos_security` | Index for security events and log files |
| `vct_index_health` | `os` | Index for stability events |

### Override a file path

If a log file lives elsewhere on your Macs, edit that Source and enter the
absolute directory in **Search path**. Keep the filename allowlist matched to
the file you want, depth `0`, and tailing of new lines. See
[Cribl File Monitor][file-monitor].

### Permissions

Unified Log and System Metrics Sources work under the Edge service identity
already in use. Unified Log Sources collect with macOS redaction on.

File Monitor Sources need directory search access and read access to the
active file under that identity. Fix ordinary file permissions first. If the
Edge process still hits a macOS privacy restriction, use a Privacy
Preferences Policy Control (PPPC) profile.

The Pack ships two reference profiles in `data/mdm/`:

- **`pppc.mobileconfig`** grants one named binary access through MDM.
  Replace its binary path and code requirement with the installed Edge
  binary's: run `codesign --display -r - "/path/to/cribl"` and copy the text
  after `designated =>`. It grants `SystemPolicyAllFiles`, which is broad, so
  use it only when narrower access cannot work. See [Apple PPPC][pppc].
- **`system-logging.mobileconfig`** keeps system-wide private logging off.
  Turning `Enable-Private-Data` on affects every app on the Mac, so leave it
  off unless your organization approves it. See
  [Apple SystemLogging][system-logging].

Replace the example identifiers and UUIDs, then check the profiles with
`plutil -lint` before uploading. Pilot on one managed Mac per macOS version:
enable a Source, confirm a new event in Live Data, then widen the rollout. To
roll back, disable the Sources first, then remove the profiles through MDM.

## Upgrades

### From v0.5.0

Version 0.5.0 used the Pack ID `cc-edge-the-mac-pack-io`. This version
installs as `visicore-edge-the-mac-pack-io`, a separate Pack.

1. Export the old Pack and back up your deployment. Note which Sources you
   enabled and which settings you changed.
2. Disable the old Sources, remove the old Pack, then commit and deploy.
3. Install this Pack and reapply your settings. Cribl leaves encrypted
   fields out of exports, so restore secrets from their store.
4. Update Routes and saved searches that match the old Pack ID or a full
   `__inputId`, such as
   `apple_unified_logs:cc-edge-the-mac-pack-io.in_apple_unified_logs`.
5. Enable your Sources, deploy, and confirm delivery.

| v0.5.0 Source | Now |
| --- | --- |
| `in_apple_unified_logs` | `in_macos_ul_stability` |
| `in_system_metrics` | `in_macos_system_metrics` |
| `macos-thermal` | The Mac Pack Extension (Power) |
| `macos-power-metrics` | The Mac Pack Extension (Power) |
| `macos-power-battery` | The Mac Pack Extension (Power) |
| `macos-wired-memory` | The Mac Pack Extension (Power) |
| `macmon` | The Mac Pack Extension (Detailed GPU) |
| `in_macos_crashreports_sys` | Removed; see `in_macos_ul_stability` |
| `in_macos_crashreports_user` | Removed; see `in_macos_ul_stability` |

To roll back, disable and remove this Pack, restore the old Pack from your
export, and deploy.

## Release Notes

### Version 0.6.0 - 2026-12-18

- Pack ID is now `visicore-edge-the-mac-pack-io`, with display name
  **VisiCore - The Mac Pack**. See [Upgrades](#upgrades).
- New security Unified Log Sources with focused predicates: authentication,
  remote access, login items, XProtect, TCC, system extensions, log
  tampering, Application Firewall, disk image mounts, and MDM profiles.
- New File Monitor Sources for system, installer, sudo, and Wi-Fi logs and
  for Jamf Pro, Intune, Defender, Munki, osquery, Santa, and Okta Device
  Access.
- Removed every Exec Source. Power and thermal metrics moved to The Mac Pack
  Extension (Power); `macmon` moved to The Mac Pack Extension (Detailed GPU).
- Removed the crash report file Sources; `in_macos_ul_stability` covers
  `ReportCrash` events.
- Requires Cribl Edge 4.20.4 or later.

### Version 0.5.0 - 2026-09-25

- Added the `macmon` Exec Source for GPU and power metrics.

### Version 0.4.0 - 2026-08-23

- Fixed the Unified Log Source, which never started, and narrowed its
  predicate.
- Fixed powermetrics JSON conversion.
- Added crash report Sources and a crash report event breaker.
- Added the wired memory Exec Source.
- Replaced the sourcetype fallback chain with an explicit map.
- Removed the `mac-perf-snapshots` Source and its sourcetype.

### Version 0.3.1 - 2026-07-08

- Moved the Pipeline to Cribl's on-disk layout and corrected the Pack
  manifest.

### Version 0.3.0 - 2026-05-20

- Added native Apple Unified Logs and System Metrics Sources and retired six
  Exec Sources they replace.
- Requires Cribl Edge 4.18.0 or later.

### Version 0.2.0 - 2026-04-29

- Added the `mac-perf-snapshots` File Source and moved powermetrics to the
  `mac_perf` index.

### Version 0.1.0 - 2026-04-18

- Initial release.

## Sample Events

New Sample Events use real output from public, independent sources. Prefer vendor
documentation with confirmed capture provenance and terms that allow
redistribution. Exclude data from our own environments, even if redacted.
Keep identifying values out of the payload, including usernames, hostnames,
addresses, and device IDs. Leave a Source without a sample until suitable
evidence is available.

| Sample | Origin | Packaging changes |
| --- | --- | --- |
| `osquery-results.json` | [Splunk macOS capture][osquery-capture] | Field projection. |

The first osquery record is projected to its event name, action, epoch,
event type, and platform-binary flag. The pack adds preview metadata and
includes the source's Apache 2.0 license in `data/licenses/`.

## Contributing to the Pack

To contribute, open an issue or pull request in the
[Mac Pack repository][repo], or connect with us on
[Cribl Community Slack][slack]. A new Source needs a predicate or path that
matched a real event on a current macOS version.

## License

This Pack uses the following license:
[Apache 2.0](https://www.apache.org/licenses/LICENSE-2.0).

[predicates]: https://github.com/jpe-cribl/cc-edge-the-mac-pack-io/blob/main/docs/predicates.md
[file-monitor]: https://docs.cribl.io/edge/sources-file-monitor/
[pppc]: https://developer.apple.com/documentation/devicemanagement/privacypreferencespolicycontrol
[system-logging]: https://developer.apple.com/documentation/devicemanagement/systemlogging
[osquery-capture]: https://github.com/splunk/attack_data/blob/1ab5319331778dda9070637eb5221225dfec853b/datasets/attack_techniques/T1136/osquery_account_creation/osquery.log
[repo]: https://github.com/jpe-cribl/cc-edge-the-mac-pack-io
[slack]: https://cribl-community.slack.com/
