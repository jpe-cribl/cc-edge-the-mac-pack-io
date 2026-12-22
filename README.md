# VisiCore - The Mac Pack

[![PR checks][badge-ci]][ci] [![Release][badge-release]][release-wf]
[![Latest release][badge-latest]][latest] [![License][badge-license]][license]

**macOS security and health telemetry for Cribl Edge, ready to turn on.**

## About This Pack

The Mac Pack adds 15 ready-made Sources to a Cribl Edge Node on macOS.
They collect security events, system and vendor logs, and host health.

The Pack uses only native Cribl Edge Sources: Apple Unified Logs, File
Monitor, and System Metrics. It runs no scripts or commands. Every Source
ships turned off, so you turn on only what you need.

It is for Cribl Edge administrators who run Edge on Macs. It suits security
teams who want macOS logins, privacy decisions, malware detections, and
firewall events. It also suits IT teams who want Mac health data.

## Deployment

### Before you install

- Run Cribl Edge on macOS. The minimum version is `minLogStreamVersion` in
  [package.json](package.json).
- Decide where the events go. The Pack has Sources and Routes, but no
  Destination. Its Routes send events on to your Fleet's own Routes, or to
  the global Routes on a single Edge Node. Events that match none of your
  Routes go to your default Destination.
- File Monitor Sources must be able to read their log files. Some macOS
  paths need Full Disk Access. See [Permissions](#permissions).

### Install

1. On a single Edge Node, open **Processing > Packs**. In a Fleet, open
   **More > Packs**.
2. Select **Add Pack**, then **Import from File**. Upload the `.crbl` file
   from the [latest release][latest].
3. Commit and deploy.

Do not add this Pack as a Pipeline in the global Routes table. Its Sources
already send events through the Pack's own Routes.

### Turn on Sources

1. Open the Pack's **Sources** and turn on the ones you need.
2. Optional: change the indexes under the Pack's **Knowledge > Variables**.
   See [Routes and fields](#routes-and-fields).
3. Commit and deploy.
4. Open **Live Data** for each Source you turned on. Check that new events
   arrive.
5. Check that the events reach your Destination with `datatype`,
   `sourcetype`, and `index`. The Pack's Pipelines add the last two.

## What you get

### Security events from Apple Unified Logs

Start with the first two Sources. Add the others only if you need them.

| Source | Collects | Turn on |
| --- | --- | --- |
| `vct_in_macos_ul_authentication` | Screen unlocks, failed unlocks, and SSH, Screen Sharing, and SMB logins | Always |
| `vct_in_macos_ul_system_security` | Malware detections, log tampering, and system extension, login item, and MDM profile changes | Always |
| `vct_in_macos_ul_tcc_privacy` | Apps denied access to private data, like files or the camera, and changes to those permissions | To review app permissions |
| `vct_in_macos_ul_application_firewall` | Blocked connections and firewall setting changes | If you use the macOS firewall |
| `vct_in_macos_ul_volume_mounts` | Disk images opened and closed | To track software from disk images |

Each Source uses a narrow predicate, so Edge collects only matching events.
The exact predicates are in the [predicate reference][predicates]. Edge
searches the macOS log separately for each Unified Log Source you turn on, so
each one adds CPU use, even when it finds few events.

To drop one kind of event, add a Drop Function to the
`vct_macos_unified_logs` Pipeline. You do not need to change the predicate.

### System and vendor log files

Each File Monitor Source reads one folder, not its subfolders. It starts at
the end of existing files, so it collects only new lines.

| Source | Folder | Files | Checks every |
| --- | --- | --- | --- |
| `vct_in_macos_file_system_log` | `/var/log` | `system.log` | 10 s |
| `vct_in_macos_file_install_log` | `/var/log` | `install.log` | 60 s |
| `vct_in_macos_file_sudo_log` | `/var/log` | `sudo.log` | 60 s |
| `vct_in_macos_file_wifi_log` | `/var/log` | `wifi.log` | 60 s |
| `vct_in_macos_file_jamf_pro` | `/var/log` | `jamf.log` | 60 s |
| `vct_in_macos_file_jamf_protect` | `/var/log` | `JamfProtect.log` | 60 s |
| `vct_in_macos_file_munki` | `/Library/Managed Installs/Logs` | `ManagedSoftwareUpdate.log`, `Install.log` | 60 s |
| `vct_in_macos_file_osquery` | `/var/log/osquery` | `osqueryd.results.log`, `osqueryd.snapshots.log` | 60 s |

If one log lives elsewhere, change that Source's **Search path**. To move
every folder, set `CRIBL_VCT_LOG_ROOT` on the Edge Node. For example,
`/example` makes the Sources read `/example/var/log`. See
[Cribl File Monitor][file-monitor].

### Host health

| Source | Collects |
| --- | --- |
| `vct_in_macos_ul_stability` | Panics, jetsam, memory pressure, thermal, GPU hangs, watchdog timeouts, and `ReportCrash` |
| `vct_in_macos_system_metrics` | Host and process CPU, memory, disk, and network metrics |

## Routes and fields

Every Source sets a `datatype` field. The Pack's Routes match on
`datatype` and send each type to its own Pipeline. Each Route and Pipeline
is named `vct_` plus its `datatype`.

| `datatype` | Sources | `index` |
| --- | --- | --- |
| `macos_unified_logs` | Security Unified Logs | `vct_index_security` |
| `macos_syslog_files` | System, install, sudo, and Wi-Fi logs | `vct_index_security` |
| `macos_agent_text_files` | Jamf Pro, Munki | `vct_index_security` |
| `macos_json_files` | Jamf Protect, osquery | `vct_index_security` |
| `macos_health` | Stability, System Metrics | `vct_index_health`; System Metrics use `vct_index_metrics` |

| Variable | Default | Sets |
| --- | --- | --- |
| `vct_index_security` | `macos_security` | Index for security events and log files |
| `vct_index_health` | `os` | Index for stability events |
| `vct_index_metrics` | `mac_perf` | Index for System Metrics. In Splunk, use a metrics index |

Each Pipeline adds these fields:

- `sourcetype`: kept if the event already has one. Otherwise it is set to
  the `datatype` value. To use your own sourcetype, add it to the Source's
  **Fields**.
- `index`: from the variables above.
- OCSF fields: `metadata.version`, `metadata.product.name`,
  `metadata.product.vendor_name`, `device.os.name`, and `device.os.type_id`.
  The Pack fills these only when the event does not already have them.
- `category_uid` and `class_uid`, on these events only:

| Events | OCSF class |
| --- | --- |
| Authentication | Authentication (3002) |
| Log tampering | Event Log Activity (1008) |
| Login items | Scheduled Job Activity (1006) |
| MDM profiles | Device Config State Change (5019) |
| XProtect, Jamf Protect | Detection Finding (2004) |
| Application Firewall | Network Activity (4001) |

- `vct_sigma_category`: `antivirus` for XProtect and Jamf Protect, and
  `firewall` for Application Firewall.

Unified Log Pipelines then write every field into `_raw` as JSON, so
Destinations that send only `_raw` keep `subsystem`, `process`, and the rest.
The message is in `eventMessage`. Only `_time`, `host`, `source`,
`sourcetype`, `index`, and `datatype` stay outside `_raw`. Log file events
keep their original line.

The Pack changes no collected values. macOS writes `<private>` in place of
private Unified Log values.

## Permissions

The Pack only reads. It changes nothing on the Mac.

- Unified Log and System Metrics Sources work under the Edge service
  identity already in use. Unified Logs keep macOS redaction on.
- File Monitor Sources need to open each folder and read the active file.
  Fix ordinary file permissions first.
- If macOS privacy controls still block Edge, use a Privacy Preferences
  Policy Control (PPPC) profile. A reference profile ships in `data/mdm/`.

**`pppc.mobileconfig`** grants Full Disk Access (`SystemPolicyAllFiles`) to
one program through MDM. Set its path and code requirement to your
installed Edge program. To read the code requirement, run
`codesign --display -r -` and copy the text after `designated =>`. See
[Apple PPPC][pppc].

Replace the example identifiers and UUIDs, then run `plutil -lint` before
you upload it. Try it on one Mac for each macOS version first. To roll
back, turn off the Sources before you remove the profile.

## Known limitations

- A vendor Source collects only when that product is installed and writes
  the file. Jamf Protect needs a file log endpoint. osquery needs its
  filesystem logger. `sudo.log` needs
  `Defaults log_allowed, logfile=/var/log/sudo.log` in `sudoers`.
- Raw-format file Destinations write only `_raw`, without the event time or
  host. Use the JSON format there.
- Keep the Source names. The Pipelines use them to set the OCSF class,
  product, and Sigma category. Events from a renamed Source still arrive,
  but without these values.

## Upgrades

### From an older version

Older versions used the Pack ID `cc-edge-the-mac-pack-io`. This version
installs as `vct-visicore-edge-the-mac-pack-io`, a separate Pack.

1. Export the old Pack and back up your deployment. Note which Sources you
   turned on and which settings you changed.
2. Turn off the old Sources and remove the old Pack. Commit and deploy.
3. Install this Pack and reapply your settings. Cribl leaves encrypted
   fields out of exports, so restore secrets from where you keep them.
4. Update Routes and saved searches that match the old Pack ID or a full
   `__inputId`, such as
   `apple_unified_logs:cc-edge-the-mac-pack-io.in_apple_unified_logs`.
5. Turn on your Sources, deploy, and check delivery.

| Old Source | Now |
| --- | --- |
| `in_apple_unified_logs` | `vct_in_macos_ul_stability` |
| `in_system_metrics` | `vct_in_macos_system_metrics` |
| `macos-thermal`, `macos-power-battery` | [Power extension][power] |
| `macos-wired-memory`, `macmon` | [GPU extension][gpu] |
| `macos-power-metrics` | Removed; `macmon` reports the same power rails |
| `in_macos_crashreports_sys`, `in_macos_crashreports_user` | Removed; `vct_in_macos_ul_stability` covers `ReportCrash` |

To roll back, remove this Pack, restore the old Pack from your export, and
deploy.

## Release Notes

### Version 0.6.1 - 2026-12-22

- Listed the authors.

### Version 0.6.0 - 2026-12-22

- New Pack ID. See [Upgrades](#upgrades).
- Native Sources only, with no scripts or commands.
- New security Sources, and OCSF and Sigma fields.
- One Source collects the system security events, to keep CPU use low.
- Every Unified Log field is now in `_raw`.
- Samples are events as the Sources collect them.
- Power and GPU data moved to two extensions.

### Version 0.5.0 - 2026-09-25

- Added the `macmon` Exec Source.

### Version 0.3.0 - 2026-05-24

- Replaced seven Exec Sources with Apple Unified Logs and System Metrics.

### Version 0.2.0 - 2026-05-21

- Added a Source for performance snapshot files.

### Version 0.1.0 - 2026-04-19

- Initial release

Full notes for each release are on the [releases page][releases].

## Sample events

The Pack ships one sample file for each Pipeline. Each event is a capture
from its Source, before any Pipeline. Only personal and machine details,
dates, and the `__metadata` field were changed.

| Sample | Origin |
| --- | --- |
| `vct_macos_unified_logs.json` | A reference Mac and a GitHub-hosted runner |
| `vct_macos_json_files.json` | Jamf's public samples (MIT) and osquery on a runner |
| The other three | A GitHub-hosted macOS runner |

Jamf Pro and XProtect have no sample events. The Jamf license is in
`data/licenses/`.

## Authors

- Jacob P Evans - <jevans@visicoretech.com>
- VisiCore Tech - <CriblPacks@VisiCoreTech.com>

## Support

### Community Built

This pack is provided as a community contribution by VisiCore Tech and is
supported on a best-effort basis. It does not carry an official support
commitment from Cribl.

## Contributing to the Pack

To report an issue, request an enhancement, or contribute, please open an
issue or pull request in the [GitHub repository][repo], or connect with
**VisiCore Tech** on [Cribl Community Slack][slack] or at
<CriblPacks@VisiCoreTech.com>.

## License

This pack is licensed under the [Apache License 2.0][license].

[predicates]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-io/blob/main/docs/predicates.md
[file-monitor]: https://docs.cribl.io/edge/sources-file-monitor/
[pppc]: https://developer.apple.com/documentation/devicemanagement/privacypreferencespolicycontrol
[power]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-power-io/releases
[gpu]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-gpu-io/releases
[repo]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-io
[slack]: https://cribl-community.slack.com
[badge-ci]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-io/actions/workflows/pr-checks.yml/badge.svg?branch=main
[ci]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-io/actions/workflows/pr-checks.yml
[badge-release]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-io/actions/workflows/release.yml/badge.svg
[release-wf]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-io/actions/workflows/release.yml
[badge-latest]: https://img.shields.io/github/v/release/vct-cribl/vct-visicore-edge-the-mac-pack-io
[latest]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-io/releases/latest
[releases]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-io/releases
[badge-license]: https://img.shields.io/github/license/vct-cribl/vct-visicore-edge-the-mac-pack-io
[license]: https://github.com/vct-cribl/vct-visicore-edge-the-mac-pack-io/blob/main/LICENSE
