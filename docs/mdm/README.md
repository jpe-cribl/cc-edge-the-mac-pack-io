# Managed Mac profiles and pilot

The Pack imports without either reference profile. Start with the
[Source permissions matrix](../permissions.md) and use the optional
profiles only for an authorized managed Mac pilot.

## Profile references

- The [PPPC reference](../../data/mdm/pppc.mobileconfig) targets a single
  named binary through the macOS MDM device channel. Replace its binary path
  and signing requirement before uploading it to MDM.
  `SystemPolicyAllFiles` grants broad file access to the identified binary.
  Use it only when narrower permissions cannot meet the need and the pilot
  scope includes the grant. See [Apple's PPPC payload][pppc] and
  [deployment settings][pppc-settings].
- The [SystemLogging reference](../../data/mdm/system-logging.mobileconfig)
  leaves system-wide private logging off. The Pack can collect Unified Logs
  with macOS redaction enabled. `Enable-Private-Data` applies across macOS,
  so keep it off unless an authorized pilot approves the data handling and
  retention. See [Apple SystemLogging][logging].

For macOS 27 and later, check Apple's [declarative App Settings][app-settings]
and your MDM provider for current privacy support. Apple deprecates legacy
[PPPC identity keys][pppc-identity] on macOS 27.

## Prepare a PPPC profile

Find the executable the installed Edge service actually runs on the pilot
Mac. For an unbundled executable, use its absolute path in `Identifier`
and set `IdentifierType` to `path`. Verify the binary's signature and read
its designated code requirement. Copy the expression after `designated =>`
into `CodeRequirement`.

```sh
codesign --verify --strict "/path/to/installed/cribl"
codesign --display -r - "/path/to/installed/cribl"
```

Replace the example profile identifiers with values from your organization.
Assign distinct UUIDs to the profiles and payloads and keep those UUIDs
when intentionally updating them. Lint the completed copies before uploading
them to MDM. Run this command from the repository or extracted Pack root to
lint the reference copies.

```sh
plutil -lint data/mdm/pppc.mobileconfig data/mdm/system-logging.mobileconfig
```

Assign the prepared profile to the pilot device through MDM. Confirm macOS
installed it and that it matches the intended Edge binary before enabling
the affected Sources.

## Pilot and rollback

1. Select a managed test Mac for each target OS and relevant agent. Record
   the Edge version, service identity, enabled Sources, and existing profiles.
2. Check directory traversal and file readability under the Edge service
   identity. Enable the intended Source and verify a matching new event in
   Edge Live Data. A read from an administrator's shell leaves the Edge
   process's privacy access unverified.
3. Check representative Unified Log, File Monitor, and Exec events. Confirm
   Source attribution, destination delivery, and any enabled masking on the
   pilot before expanding rollout.
4. Record unavailable products, paths, and event types as unverified. Repeat
   the checks after an Edge binary or macOS upgrade.
5. To roll back, disable the affected Sources first. Remove the pilot
   profiles through MDM, confirm their removal on the Mac, and verify that
   ingestion from those Sources has stopped. Preserve existing profiles.

Profile assignment, TCC decisions, and vendor-agent access require a
representative managed Mac and the installed Edge binary. These profiles are
reference files for that verification.

[pppc]: https://developer.apple.com/documentation/devicemanagement/privacypreferencespolicycontrol
[pppc-settings]: https://support.apple.com/en-asia/guide/deployment/dep38df53c2a/web
[pppc-identity]: https://developer.apple.com/documentation/devicemanagement/privacypreferencespolicycontrol/services-data.dictionary/identity
[app-settings]: https://developer.apple.com/documentation/devicemanagement/appsettings
[logging]: https://developer.apple.com/documentation/devicemanagement/systemlogging
