# macOS log files

The [Source catalog](../README.md#data-sources) lists the pack's File Monitor
Sources. System and vendor log-file Sources ship disabled. Each scans the
specified directory in manual mode at depth zero and starts at the end of
existing files.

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

## Vendor log files

Each vendor File Monitor Source scans every 60 seconds. Confirm the vendor
agent is installed and writing the expected files before enabling collection.
Verify directory and file access under the deployed Edge service identity
and check any required Full Disk Access profile on managed Macs.

### Jamf Pro

- Path `/var/log`. Allowlist `*/jamf.log` and `*/JamfProtect.log`.
- Confirm a Jamf Protect file log endpoint writes `JamfProtect.log` before
  relying on it. The allowlist excludes the temporary Jamf Connect login log.
  See [Jamf Pro components][vendor-jamf] and
  [Jamf Protect file endpoints][vendor-jamf-protect].

### Microsoft Intune

- Path `/Library/Logs/Microsoft/Intune`. Allowlist `*/IntuneMDMDaemon*.log`.
- Verify the system-level daemon writes these files. See
  [Intune macOS shell scripts][vendor-intune].

### Microsoft Defender for Endpoint

- Path `/Library/Logs/Microsoft/mdatp`. Allowlist `*/*.log`.
- Confirm access to local diagnostic files. See
  [Defender for Endpoint on macOS privacy][vendor-defender].

### Munki

- Path `/Library/Managed Installs/Logs`. Allowlists
  `*/ManagedSoftwareUpdate.log` and `*/Install.log`.
- Check the `LogFile` preference on managed Macs. The allowlist excludes
  compressed files. See [Munki preferences][vendor-munki].

### osquery

- Path `/var/log/osquery`. Allowlists
  `*/osqueryd.results.log` and `*/osqueryd.snapshots.log`.
- Enable the filesystem logger. The allowlist excludes status logs. See
  [osquery logging][vendor-osquery].

### Santa

- Path `/var/db/santa`. Allowlist `*/santa.log*`.
- Enable file logging. The allowlist excludes Santa databases. See
  [Santa logging][vendor-santa].

### Okta Device Access

- Path `/var/log/com.okta.deviceaccess`. Allowlist `*/OktaDeviceAccess.log`.
- Confirm Okta Device Access writes the system log. See
  [Okta macOS MFA troubleshooting][vendor-okta].

The local file sourcetypes differ from the API add-ons for
[Jamf Pro][splunk-jamf], [Intune][splunk-intune],
[Microsoft Security][splunk-defender], and [Okta][splunk-okta].
Check [TA-osquery][splunk-osquery] before applying its field extractions to
osquery JSON lines.

[vendor-jamf]: https://learn.jamf.com/r/en-US/jamf-pro-documentation-current/Components_Installed_on_Managed_Computers
[vendor-jamf-protect]: https://learn.jamf.com/r/en-US/jamf-protect-documentation/Action_Configuration_Settings_Reference
[vendor-intune]: https://learn.microsoft.com/en-us/intune/device-management/tools/run-shell-scripts-macos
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
