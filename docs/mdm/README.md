# Managed Mac permissions

Every Source ships disabled. Select only the Sources you need in the
macOS fleet. Start with the permissions that the Edge service already has.
These profiles are references for a managed pilot. The Pack imports
without either profile.

## Source permissions

**Standard** means start with the existing Edge service identity and verify
the stated prerequisite. **If restricted** means check the directory and
file as that identity. Resolve ordinary filesystem permissions first.
Consider Privacy Preferences Policy Control (PPPC) only after the Edge
process shows that macOS privacy controls are blocking access.

### Apple Unified Logs and system metrics

| Source or category | Service identity | Check before enabling |
| --- | --- | --- |
| Authentication | Standard | An OS or agent authentication event. |
| Remote access | Standard | An authorized connection test. |
| Login items and persistence | Standard | A matching login item event. |
| XProtect | Standard | A matching system event. |
| TCC privacy | Standard | A redacted permission decision. |
| Log tampering | Standard | A match in existing logs. |
| System extensions | Standard | A matching extension event. |
| MDM profiles | Standard | A profile operation on the managed test Mac. |
| Application firewall | Standard | Events under the local logging policy. |
| Volume mounts | Standard | A matching mount event. |
| Stability | Standard | A match in existing stability logs. |
| System Metrics | Standard | Each enabled metric family produces events. |

Unified Log collection starts with macOS redaction in place. Use an
independent pilot to verify the specific fields a use case needs.
Validate log tampering predicates with existing events and preserve the
log store.
The optional SystemLogging setting is separate from Edge permissions.
It changes what macOS records, while PPPC governs access to protected
resources. [Cribl Apple Unified Logs][unified-logs] ·
[Cribl macOS System Metrics][system-metrics] · [Apple SystemLogging][logging]

### File Monitor

Each Source uses manual discovery, a filename allowlist and a fixed
directory. The service identity needs permission to list and traverse the
directory and read the matching file. Confirm the configured filename,
producer, and retention policy on each supported macOS or agent version.
[Cribl File Monitor][file-monitor]

| Source | Directory | Access | Prerequisite |
| --- | --- | --- | --- |
| System log | `/private/var/log` | If restricted | Active `system.log`. |
| Install log | `/var/log` | If restricted | Active `install.log`. |
| Sudo log | `/var/log` | If restricted | Sudo writes `sudo.log`. |
| Wi-Fi log | `/var/log` | If restricted | Active `wifi.log`. |
| Jamf Pro | `/var/log` | If restricted | Jamf file logging. |
| Intune | `/Library/Logs/Microsoft/Intune` | If restricted | Agent logging. |
| Defender | `/Library/Logs/Microsoft/mdatp` | If restricted | Agent logs. |
| Munki | `/Library/Managed Installs/Logs` | If restricted | Agent logging. |
| osquery | `/var/log/osquery` | If restricted | Results or snapshot logger. |
| Santa | `/var/db/santa` | If restricted | Text event logging. |
| Okta | `/var/log/com.okta.deviceaccess` | If restricted | Device Access log. |

If a product or logfile is absent, leave its Source disabled. An empty
collection on an unmanaged runner does not establish that the same Source
can read a managed Mac. Use the Source configuration as the authority for
the exact paths and allowlists in the installed Pack version.

### Exec

Exec runs under the Edge service identity. Verify command availability and
output on the target Mac before enabling each Source.
[Cribl Exec Source][exec]

| Source | Service identity | Check before enabling |
| --- | --- | --- |
| Thermal status | Standard | `pmset -g therm` returns output. |
| Power metrics | Root | `powermetrics` supports the configured samplers. |
| Battery health | Standard | Usable `AppleSmartBattery` fields. |
| Wired memory | Standard | Required sysctls and memory counters. |
| macmon | Standard | A working binary on supported Apple silicon. |

Root is specific to the power metrics Source. Keep it disabled where Edge
runs unprivileged. Root eligibility does not establish PPPC access.
[Apple powermetrics guidance][power]

## Profile references

- [PPPC template](../../data/mdm/pppc.mobileconfig) applies to a single,
  explicitly named binary on the macOS device channel. Its path and signing
  requirement are placeholders. Complete both before uploading to an
  authorized MDM service. The example uses `SystemPolicyAllFiles` to grant
  broad file access to the identified binary. Use that service only when a
  narrower grant cannot meet an established need and the pilot approves
  the scope.
  [Apple PPPC payload][pppc] · [Apple deployment settings][pppc-settings]
- [SystemLogging reference](../../data/mdm/system-logging.mobileconfig)
  leaves the global private-data setting off. No Pack Source requires a
  global override.
  Setting `Enable-Private-Data` to `true` enables private logging across
  macOS, including activity outside this Pack. Keep that setting off
  unless a separate authorized pilot has approved its data handling and
  retention. [Apple SystemLogging][logging]

On macOS 27 and later, consult your MDM provider and Apple's current
settings for the declarative App Settings `Privacy` configuration. Apple
deprecates legacy PPPC identity keys on macOS 27.
[Apple PPPC identity keys][pppc-identity]

To fill the PPPC template on a representative managed Mac, find the
executable that the installed Edge service actually runs. For an
unbundled executable, use its absolute path in `Identifier` and `path`
in `IdentifierType`. Verify the signature and read the designated
requirement from that exact executable. Copy only the expression after
`designated =>` into `CodeRequirement`.

```sh
codesign --verify --strict "/path/to/installed/cribl"
codesign --display -r - "/path/to/installed/cribl"
plutil -lint data/mdm/pppc.mobileconfig data/mdm/system-logging.mobileconfig
```

Replace the example profile identifiers with values from your
organization and assign unique UUIDs for the profiles and their payloads.
Use the same assignments when intentionally updating those profiles.
`plutil` checks the plist syntax. Confirm MDM installs the profile and
assigns it to the intended binary before enabling affected Sources.

## Pilot and rollback

1. Select a managed test Mac for each target OS and relevant agent.
   Record the Edge version, effective service identity, enabled Sources,
   and any pre-existing MDM profiles.
2. Verify each intended File Monitor directory is traversable and each
   representative file is readable by that service account. Enable the
   Source and confirm the actual Edge process receives a matching new
   event in Live Data. A successful read from an administrator's shell
   alone leaves Edge's privacy access unverified.
3. Capture one representative Unified Log, File Monitor and Exec event
   from the Pack. Check exact Source attribution and verify routing and
   any enabled masking before adding the Mac to a production scope.
4. Record unavailable products, paths and event types as unverified on
   that pilot. Repeat the checks after an Edge binary or macOS upgrade.
5. To roll back, disable the affected Sources first. Remove the pilot
   profiles through MDM, verify their removal on the Mac, then confirm
   ingestion from the affected Sources has stopped. Preserve any
   pre-existing profiles.

The macOS CI runner can prove ingestion through Edge. Profile assignment,
TCC decisions and vendor-agent access require the corresponding managed
Mac and actual service binary. These reference profiles have not been
deployed as part of this guide.

[unified-logs]: https://docs.cribl.io/edge/4.20/sources-apple-unified-logs/
[system-metrics]: https://docs.cribl.io/edge/4.20/system-metrics-macos-output/
[file-monitor]: https://docs.cribl.io/edge/4.20/sources-file-monitor/
[exec]: https://docs.cribl.io/edge/4.20/sources-exec/
[power]: https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/PrioritizeWorkAtTheTaskLevel.html
[pppc]: https://developer.apple.com/documentation/devicemanagement/privacypreferencespolicycontrol
[pppc-settings]: https://support.apple.com/guide/deployment/privacy-preferences-policy-control-dep38df53c2a/web
[pppc-identity]: https://developer.apple.com/documentation/devicemanagement/privacypreferencespolicycontrol/services-data.dictionary/identity
[logging]: https://developer.apple.com/documentation/devicemanagement/systemlogging
