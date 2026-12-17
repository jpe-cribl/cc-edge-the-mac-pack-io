# macOS log files

The [Source catalog](../README.md#data-sources) lists the pack's File Monitor
Sources. System, installer, sudo, and Wi-Fi Sources ship disabled. Each scans
the specified directory in manual mode at depth zero and tails new lines
only. Monitor the active file using the exact filename allowlist.

## File Monitor access

The Edge service identity needs search access to the configured directory
and read access to the active file. Check that access before enabling a
Source and confirm new lines appear in Live Data. Where a file lives in a
different directory, override its Search path to that directory.

| Source | Search path | Filename allowlist | Interval | Prerequisite |
| --- | --- | --- | --- | --- |
| System | `/private/var/log` | `*/system.log` | 10 s | Active log readable |
| Installer | `/var/log` | `*/install.log` | 60 s | Active log readable |
| Sudo | `/var/log` | `*/sudo.log` | 60 s | Dedicated log configured |
| Wi-Fi | `/var/log` | `*/wifi.log` | 60 s | Host already writes this log |

See [File log routing and privacy](event-routing.md#file-log-routing-and-privacy)
for index, sourcetype, and account masking.
