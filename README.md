# VisiCore - The Mac Pack

[![Latest release][badge-latest]][latest] [![License][badge-license]][license]

## About this Pack

The Mac Pack collects security and stability events from Macs with Cribl Edge.
It uses only built-in Cribl Sources, with no scripts. Every Source is off by
default, so you turn on only what you need.

## Deployment

1. In your Fleet, open **More > Packs**. On a single Edge Node, open
   **Processing > Packs**.
2. Select **Add Pack > Import from URL** and paste this address:

   ```text
   https://github.com/VisiCore/vct-visicore-edge-the-mac-pack-io/releases/latest/download/vct-visicore-edge-the-mac-pack-io.crbl
   ```

3. Open the Pack's **Sources** and turn on the ones you need.
4. Commit and deploy, then check each Source's **Live Data**.

The Pack includes Sources but no Destination. Its events go to your Fleet's own
Routes, so one of those must send them to your Destination. Don't also select
the Pack as a Pipeline in a Fleet Route: its events would be processed twice.

### Macs that go offline

Cribl can lose the Pack's events while a Mac is offline. To keep them, turn on a
[persistent queue][queue] in your Destination:

- Set **Backpressure behavior** to **Persistent Queue**.
- In **Persistent Queue Settings**, set **Mode** to **Always On**.
- For a Cribl HTTP Destination, turn off **Load balancing**. In our tests with
  TLS and no network, the queue lost events while it was on.

Some events may arrive twice after a Mac reconnects.

## Sources

Start with the first two. Each Unified Logs Source you turn on adds some CPU
use. To collect everything through one Source, turn on `vct_in_macos_ul_all`
instead. Don't combine it with the others, or events arrive twice.

| Apple Unified Logs Source | Collects | Turn on |
| --- | --- | --- |
| `vct_in_macos_ul_authentication` | Screen unlocks, and SSH, Screen Sharing, and SMB logins | Always |
| `vct_in_macos_ul_system_security` | Malware detections, log tampering, and changes to system extensions, login items, and MDM profiles | Always |
| `vct_in_macos_ul_tcc_privacy` | App permissions added, changed, or reset, such as camera or Full Disk Access | To review app permissions |
| `vct_in_macos_ul_application_firewall` | Blocked connections and firewall changes | If you use the macOS firewall |
| `vct_in_macos_ul_volume_mounts` | Disk images and Mac-formatted drives opened and ejected | To track software from disk images |
| `vct_in_macos_ul_stability` | Crashes, memory pressure, and overheating | For IT health data |
| `vct_in_macos_ul_all` | Everything above, all with the security `datatype` | Instead of the six above |

| Log file Source | Reads by default |
| --- | --- |
| `vct_in_macos_file_system_log` | `/var/log/system.log` |
| `vct_in_macos_file_install_log` | `/var/log/install.log` |
| `vct_in_macos_file_sudo_log` | `/var/log/sudo.log`, if `sudo` is set to write it |
| `vct_in_macos_file_wifi_log` | `/var/log/wifi.log` |
| `vct_in_macos_file_jamf_pro` | `/var/log/jamf.log` |
| `vct_in_macos_file_jamf_protect` | `/var/log/JamfProtect.log` |
| `vct_in_macos_file_munki` | Munki logs in `/Library/Managed Installs/Logs` |
| `vct_in_macos_file_osquery` | osquery results in `/var/log/osquery` |

By default, log file Sources check for new lines every 60 seconds and skip
lines that were there before. You can change the folder and the interval in
each Source.

If a log file Source collects nothing, Edge may need Full Disk Access. The Pack
includes an [example MDM profile][mdm] for that.

## Fields

Every Source sets a `datatype`, and the Pack's Routes use it. To use your own
names, change the `vct_datatype_…` values under **Knowledge > Variables**. The
Routes follow.

Where they apply, events also get standard [OCSF][ocsf] fields, such as
`class_uid`.

### If you use Splunk

Splunk stores events in an `index` and labels them with a `sourcetype`. The
Pack leaves both out by default. To add them, set `vct_enable_splunk_fields` to
`true`. The `sourcetype` is then the same as the `datatype`.

| Variable | Default index | Used for |
| --- | --- | --- |
| `vct_index_security` | `macos_security` | Security events and log files |
| `vct_index_health` | `os` | Stability events |

## Upgrades

See [Upgrade an Existing Pack][upgrade] in the Cribl docs.

## Release Notes

### Version 1.0.0

Initial release.

- Six Apple Unified Logs Sources for logins, system security, app privacy,
  firewall, disk images, and stability, and one that combines all six.
- Eight log file Sources for macOS, Jamf Pro, Jamf Protect, Munki, and osquery.
- OCSF fields, and optional Splunk fields.
- Sample events for every Pipeline. Personal details are replaced with example
  values. The Jamf Protect samples come from Jamf, under the MIT license.

## Authors

- Jacob P Evans - <jevans@visicoretech.com>
- VisiCore Tech - <CriblPacks@VisiCoreTech.com>

## Contributing to the Pack

Open an issue or a pull request in the [GitHub repository][repo], or email
<CriblPacks@VisiCoreTech.com>. VisiCore Tech supports this Pack on a
best-effort basis.

## License

This Pack uses the following license: [Apache 2.0][license].

[badge-latest]: https://img.shields.io/github/v/release/VisiCore/vct-visicore-edge-the-mac-pack-io
[latest]: https://github.com/VisiCore/vct-visicore-edge-the-mac-pack-io/releases/latest
[badge-license]: https://img.shields.io/github/license/VisiCore/vct-visicore-edge-the-mac-pack-io
[license]: https://github.com/VisiCore/vct-visicore-edge-the-mac-pack-io/blob/main/LICENSE
[mdm]: https://github.com/VisiCore/vct-visicore-edge-the-mac-pack-io/blob/main/data/mdm/pppc.mobileconfig
[ocsf]: https://schema.ocsf.io/
[queue]: https://docs.cribl.io/edge/persistent-queues-destinations/
[repo]: https://github.com/VisiCore/vct-visicore-edge-the-mac-pack-io
[upgrade]: https://docs.cribl.io/edge/packs/#upgrading
