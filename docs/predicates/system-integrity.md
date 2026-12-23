# Unified Log predicates: System integrity

See [the predicate index](../predicates.md) for how to read these blocks.

## Login items persistence

**Source id:** `vct_in_macos_ul_system_security`

**Initial research:** observed backgroundtaskmanagementd, 23 events/3d

```text
(process == "backgroundtaskmanagementd" AND subsystem ==
"com.apple.backgroundtaskmanagement" AND category == "main" AND (eventMessage
CONTAINS "registerLaunchItem:" OR eventMessage CONTAINS
"unregisterLaunchItem:" OR eventMessage CONTAINS "Adding item") AND NOT
(eventMessage CONTAINS "found existing item" OR eventMessage CONTAINS
"checking for an updated" OR eventMessage BEGINSWITH
"registerLaunchItem: uid="))
```

When a file in a `LaunchDaemons` or `LaunchAgents` folder changes, macOS checks
every item again and logs up to three lines for each one. The `NOT` clause drops
those lines. New, changed, and removed items have their own messages.

**Sources:**

- Apple process scope: `backgroundtaskmanagementd`.
- Apple process in scope: backgroundtaskmanagementd.
- No named local source supplies an add or remove eventMessage, category,
- or messageType clause.

**ATT&CK:**

- T1547.015 — Login Items

- T1543.001 — Launch Agent

- T1543.004 — Launch Daemon

`Verification: syntax ok · 3d matches 110 · <private> 23 · status observed`

## Gatekeeper

**Candidate Source id (not shipped):** `vct_in_macos_ul_gatekeeper`

**Initial research:** documented before local verification

```text
(process == "syspolicyd" AND (eventMessage CONTAINS[c] "assessment denied" OR
eventMessage CONTAINS[c] "GK override"))
```

**Sources:**

- Apple process scope: `syspolicyd`.
- Apple process in scope: syspolicyd.
- No named local source supplies denial or override message text, category,
- or messageType values.

**ATT&CK:**

- T1553.001 — Gatekeeper Bypass

`Verification: syntax ok · 3d matches 0 · status syntax only (signed assessment
accepted)`

## XProtect

**Source id:** `vct_in_macos_ul_system_security`

**Initial research:** documented before local verification

```text
(process BEGINSWITH "XProtect" AND (eventMessage CONTAINS[c] "detected" OR
eventMessage CONTAINS[c] "remediation"))
```

**Sources:**

- Apple process scope: XProtect and its named services.
- Apple processes in scope: XProtect, XProtectRemediator, and
- XProtectBehaviorService.
- No named local source supplies a detection message, category, or
- messageType value.

**ATT&CK:**

- T1204 — User Execution

- T1685 — Disable or Modify Tools

`Verification: syntax ok · 3d matches 8 · status observed`

## TCC privacy

**Source id:** `vct_in_macos_ul_tcc_privacy`

**Initial research:** documented before local verification

```text
(process == "tccd" AND subsystem == "com.apple.TCC" AND ((eventMessage
CONTAINS "AUTHREQ_RESULT" AND eventMessage CONTAINS "authValue=0") OR
eventMessage CONTAINS[c] "Update Access Record")) OR (process == "tccutil" AND
eventMessage CONTAINS[c] "reset")
```

**Sources:**

- Apple subsystem scope: `com.apple.TCC`.
- Apple subsystem in scope: com.apple.TCC.
- No named local source distinguishes grant, deny, or reset changes from
- routine AUTHREQ checks.

**ATT&CK:**

- T1548.006 — TCC Manipulation

`Verification: syntax ok · 3d matches 1 · status observed`

## System extensions

**Source id:** `vct_in_macos_ul_system_security`

**Initial research:** observed sysextd, 13 events/3d

```text
(process == "sysextd" AND (eventMessage CONTAINS[c] "activated" OR
eventMessage CONTAINS[c] "activation" OR eventMessage CONTAINS[c] "approval"
OR eventMessage CONTAINS[c] "approved" OR eventMessage CONTAINS[c]
"rejected")) OR (process == "kernelmanagerd" AND eventMessage CONTAINS
"Received kext load notification")
```

**Sources:**

- Apple process scope: `sysextd` and kernel extension loads.
- Apple process in scope: sysextd; kernel extension loads are in scope.
- No named local source supplies an extension-load message, category, or
- messageType value.

**ATT&CK:**

- T1547.006 — Kernel Modules and Extensions

- T1685 — Disable or Modify Tools

`Verification: syntax ok · 3d matches 13 · status observed`

## Log tampering

**Source id:** `vct_in_macos_ul_system_security`

**Initial research:** documented before local verification

```text
(process == "log" AND subsystem == "com.apple.log" AND (eventMessage CONTAINS
"erase" OR (eventMessage CONTAINS "config" AND (eventMessage CONTAINS "--mode"
OR eventMessage CONTAINS "--subsystem" OR eventMessage CONTAINS "--level" OR
eventMessage CONTAINS "--persist" OR eventMessage CONTAINS "--reset"))))
```

**Sources:**

- Apple process scope: `logd` and the named `log` commands.
- Apple process in scope: logd; commands in scope: log erase and log config.
- No named local source ties these commands to a Unified Log message,
- category, or messageType.

**ATT&CK:**

- T1685.006 — Disable or Modify Tools: Clear Linux or Mac System Logs

`Verification: syntax ok · 15m matches 1 · 3d matches 2 · status observed`

## FileVault

**Candidate Source id (not shipped):** `vct_in_macos_ul_filevault`

**Initial research:** documented before local verification

```text
((process == "fdesetup" OR subsystem == "com.apple.fdesetup") AND
(eventMessage CONTAINS[c] "fdesetup enable" OR eventMessage CONTAINS[c]
"fdesetup disable" OR eventMessage CONTAINS[c] "FileVault enabled" OR
eventMessage CONTAINS[c] "FileVault disabled" OR eventMessage CONTAINS[c]
"encryption started" OR eventMessage CONTAINS[c] "decryption started"))
```

**Sources:**

- Apple process scope: `fdesetup`.
- Apple process in scope: fdesetup.
- No named local source supplies a FileVault state-change message,
- category, or messageType value.

**ATT&CK:**

- T1685 — Disable or Modify Tools

`Verification: syntax ok · 3d matches 0 · status syntax only (no FileVault
change)`
