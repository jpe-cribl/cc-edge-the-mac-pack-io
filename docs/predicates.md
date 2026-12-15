# Unified Log predicates

This corpus defines one focused macOS Unified Log Source per concern. It
reuses local Jamf Protect predicate text where a source supplies a sound
event clause. Predicate blocks wrap only between tokens outside quoted
strings. Join wrapped lines with one space to reconstruct each one-line TSV
predicate. A `TBD` predicate marks a category without a sound local clause.

Pinned Jamf Protect commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`.
ATT&CK version: v20.1
Date: 2026-12-15
Verification: 2026-12-15 · macOS 26 reference Mac

## Authentication

**Source id:** `in_macos_ul_authentication`

**Class:** `security_event`

**Evidence:** documented, not observed

```text
(processImagePath BEGINSWITH "/System/Library/CoreServices" AND process ==
"loginwindow" AND eventMessage CONTAINS[c] "INCORRECT") OR (process ==
"Jamf Connect" AND eventMessage CONTAINS[c] "Authentication failed") OR
(subsystem == "com.jamf.connect.login" AND eventMessage CONTAINS[c]
"Local auth success, allowing login for user") OR (subsystem ==
"com.jamf.connect.login" AND eventMessage CONTAINS[c]
"completeAuthFailed(shortName:isOtpRunning:error:completion") OR (process ==
"authd" AND subsystem == "com.apple.Authorization" AND category == "authd" AND
(eventMessage CONTAINS[c] "authentication failed" OR eventMessage CONTAINS[c]
"authentication succeeded")) OR (process == "coreauthd" AND subsystem ==
"com.apple.LocalAuthentication" AND category == "Server,Biometry" AND
(eventMessage CONTAINS[c] "authentication failed" OR eventMessage CONTAINS[c]
"authentication succeeded")) OR ((process == "AppSSOAgent" OR process ==
"AppSSODaemon") AND (eventMessage CONTAINS[c] "authentication failed" OR
eventMessage CONTAINS[c] "authentication succeeded"))
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `lock_screen_unlock_failure.yaml`
- Jamf Protect directory: `unified_log_filters/jamf_connect/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `failed_authentication_via_jc.yaml`
  - `cloud_idp_authentication_bypass_and_local_user_authentication.yaml`
  - `mfa_through_jc_login_window_failure.yaml`
- The exact Jamf MFA failure predicate is included in the predicate block.

**ATT&CK:**

- T1078 — Valid Accounts

- T1110 — Brute Force

`Verification: syntax ok · 3d matches 1 · status observed`

## Privilege escalation

**Source id:** `in_macos_ul_privilege_escalation`

**Class:** `security_event`

**Evidence:** documented, not observed

```text
(subsystem BEGINSWITH "com.jamf.connect.daemon" AND category ==
"PrivilegeElevation" AND (eventMessage CONTAINS "Added user" OR eventMessage
CONTAINS "Removed user")) OR (process == "corp.sap.privileges.helper" AND
eventMessage CONTAINS "SAPCorp") OR (process == "sudo" AND ((eventMessage
CONTAINS "TTY=" AND eventMessage CONTAINS "COMMAND=") OR eventMessage
CONTAINS[c] "incorrect password attempts")) OR (process == "su" AND
(eventMessage CONTAINS[c] "FAILED SU" OR eventMessage CONTAINS[c]
"pam_authenticate: authentication failure" OR eventMessage CONTAINS[c]
" SU ")) OR (process == "SecurityAgent" AND ((eventMessage CONTAINS[c]
"administrator" AND (eventMessage CONTAINS[c] "authorization" OR eventMessage
CONTAINS[c] "password")) OR eventMessage CONTAINS[c] "authorization prompt"))
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/jamf_connect/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `privilege_elevation_elevate_and_demote.yaml`
  - `privilege_elevation_all.yaml`
- Jamf Protect directory: `unified_log_filters/third_party/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `sap_privileges_user_rights_elevations_and_demotions.yaml`
- Apple scope also names sudo, su, and SecurityAgent admin prompts.
- The supplied 3d templates contain only routine sudo lookup and configuration
  messages, including “Retrieve Group by ID” (7,532) and “Reading config”
  (302). They contain no sudo command-execution or authentication-failure
  template, and the SecurityAgent templates contain no admin authorization
  prompt.

**ATT&CK:**

- T1548.003 — Sudo and Sudo Caching

- T1548.004 — Elevated Execution with Prompt

`Verification: syntax ok · 3d matches 0 · status syntax only (no relevant event template observed)`

## Remote access

**Source id:** `in_macos_ul_remote_access`

**Class:** `security_event`

**Evidence:** observed: sshd, 4 events/3d

```text
((process == "sshd" OR process == "sshd-session" OR process == "sshd-auth")
AND (eventMessage CONTAINS "Accepted publickey" OR eventMessage CONTAINS
"Accepted password" OR eventMessage CONTAINS "Failed password" OR eventMessage
CONTAINS "Invalid user")) OR (process == "screensharingd" AND (eventMessage
CONTAINS[c] "authentication failed" OR eventMessage CONTAINS[c]
"authentication succeeded" OR eventMessage CONTAINS[c] "authenticated")) OR
(process == "smbd" AND (eventMessage CONTAINS[c] "authentication failed" OR
eventMessage CONTAINS[c] "authentication succeeded" OR eventMessage
CONTAINS[c] "authenticated"))
```

**Sources:**

- Apple process scope: macOS services named in the request.
- Apple process names in scope: sshd, sshd-session, sshd-auth, screensharingd,
- ARDAgent, and smbd.
- The named local source set has no eventMessage, category, or messageType
- clause for these processes.

**ATT&CK:**

- T1021.004 — SSH

- T1021.005 — VNC

`Verification: syntax ok · 3d matches 4 · status observed`

## Account management

**Source id:** `in_macos_ul_account_management`

**Class:** `security_event`

**Evidence:** documented, not observed

```text
(processImagePath == "/usr/libexec/opendirectoryd" AND process ==
"opendirectoryd" AND subsystem == "com.apple.opendirectoryd" AND eventMessage
CONTAINS "Password changed for root") OR (process == "sysadminctl" AND
eventMessage CONTAINS[c] "user" AND (eventMessage CONTAINS[c] "created" OR
eventMessage CONTAINS[c] "deleted" OR eventMessage CONTAINS[c] "modified")) OR
(process == "dscl" AND (eventMessage CONTAINS "Create a new record in a node"
OR eventMessage CONTAINS "Delete record" OR eventMessage CONTAINS
"Set record attribute") AND (eventMessage CONTAINS[c] "/Users/" OR
eventMessage CONTAINS[c] "/Groups/" OR eventMessage CONTAINS[c] "admin"))
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `root_user_enabled_or_password_changed.yaml`
- The exact Jamf filter captures the root password-change message.
- Other OpenDirectory record changes are not defined by this source.
- The supplied 3d `dscl` templates include “Create a new record in a node”
  (2) and “Set value of an attribute” (2), but show no target path or
  attribute. They do not establish user/group record changes or
  admin-group membership changes.

**ATT&CK:**

- T1136.001 — Local Account

- T1098 — Account Manipulation

- T1564.002 — Hidden Users

`Verification: syntax ok · 3d matches 0 · status syntax only (no confirmed user/group change)`

## Login items persistence

**Source id:** `in_macos_ul_login_items_persistence`

**Class:** `security_event`

**Evidence:** observed: backgroundtaskmanagementd, 23 events/3d

```text
(process == "backgroundtaskmanagementd" AND subsystem ==
"com.apple.backgroundtaskmanagement" AND category == "main" AND (eventMessage
CONTAINS "registerLaunchItem:" OR eventMessage CONTAINS
"unregisterLaunchItem:" OR eventMessage CONTAINS "Adding item"))
```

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

**Source id:** `in_macos_ul_gatekeeper`

**Class:** `security_event`

**Evidence:** documented, not observed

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

`Verification: syntax ok · 3d matches 0 · status syntax only (signed assessment accepted)`

## XProtect

**Source id:** `in_macos_ul_xprotect`

**Class:** `security_event`

**Evidence:** documented, not observed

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

**Source id:** `in_macos_ul_tcc_privacy`

**Class:** `security_event`

**Evidence:** documented, not observed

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

## MDM profiles

**Source id:** `in_macos_ul_mdm_profiles`

**Class:** `security_event`

**Evidence:** documented, not observed

```text
(subsystem == "com.apple.ManagedClient" AND eventMessage CONTAINS
"Removed configuration profile: MDM Profile" AND eventMessage CONTAINS
"Source: Manual") OR (subsystem == "com.apple.ManagedClient" AND (eventMessage
CONTAINS[c] "Installed configuration profile" OR eventMessage CONTAINS[c]
"Installing configuration profile" OR eventMessage CONTAINS[c]
"Profile installed"))
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `mdm_profile_manual_removal.yaml`
- The Jamf filter captures manual removal only.
- Installation uses the documented ManagedClient profile install message.

**ATT&CK:**

- T1072 — Software Deployment Tools

- T1685 — Disable or Modify Tools

`Verification: syntax ok · 3d matches 80 · status observed`

## Application firewall

**Source id:** `in_macos_ul_application_firewall`

**Class:** `security_event`

**Evidence:** observed: alf, 202 events/3d

```text
(process == "socketfilterfw" AND subsystem ==
"com.apple.ALF.ApplicationFirewall" AND category == "fw" AND (eventMessage
CONTAINS[c] "blocked" OR eventMessage CONTAINS[c] "denied" OR eventMessage
CONTAINS[c] "Starting Application Firewall" OR eventMessage CONTAINS[c]
"Stopping Application Firewall")) OR (process == "socketfilterfw" AND
subsystem == "com.apple.ALF.ApplicationFirewall" AND category == "message" AND
eventMessage CONTAINS[c]
"Application firewall preferences saved successfully")
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `application_firewall_logging.yaml`
- The supplied Jamf filter matches only subsystem com.apple.alf.
- It has no eventMessage, category, or messageType clause.

**ATT&CK:**

- T1686 — Disable or Modify System Firewall

`Verification: syntax ok · 3d matches 203 · status observed`

## Network configuration changes

**Source id:** `in_macos_ul_network_config_changes`

**Class:** `security_event`

**Evidence:** documented, not observed

```text
(subsystem == "com.apple.networkextension" AND process == "nehelper" AND
eventMessage CONTAINS "DNS settings are enabled") OR (subsystem ==
"com.apple.networkextension" AND process == "nesessionmanager" AND
eventMessage CONTAINS
"status changed to disconnected, last stop reason Configuration was disabled")
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `modifications_dns_settings.yaml`
- The Jamf filter covers DNS settings enable and disable messages.
- The local source set has no separate proxy or VPN change filter.

**ATT&CK:**

- T1090 — Proxy

`Verification: syntax ok · 3d matches 0 · status syntax only (no network configuration change)`

## Outbound file transfer

**Source id:** `in_macos_ul_file_transfer_outbound`

**Class:** `security_event`

**Evidence:** documented, not observed

```text
(subsystem == "com.apple.sharing" AND process == "AirDrop" AND
processImagePath BEGINSWITH "/System/Library" AND eventMessage BEGINSWITH
"Successfully issued sandbox extension for") OR (process ==
"Bluetooth File Exchange" AND eventMessage CONTAINS[c] "[sendFile]:")
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `airdrop_transfer_outbound.yaml`
  - `bluetooth_file_exchange_transfer_outbound.yaml`

**ATT&CK:**

- T1048 — Exfiltration Over Alternative Protocol

- T1011 — Exfiltration Over Other Network Medium

`Verification: syntax ok · 3d matches 0 · status syntax only (no matching transfer)`

## Log tampering

**Source id:** `in_macos_ul_log_tampering`

**Class:** `security_event`

**Evidence:** documented, not observed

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

## System extensions

**Source id:** `in_macos_ul_system_extensions`

**Class:** `security_event`

**Evidence:** observed: sysextd, 13 events/3d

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

## Volume mounts

**Source id:** `in_macos_ul_volume_mounts`

**Class:** `security_event`

**Evidence:** observed: diskimagesiod, 15 events/3d

```text
(process == "diskimagesiod" AND subsystem == "com.apple.DiskImages2" AND
category == "Default" AND (eventMessage CONTAINS
"Disk arbitration mount completed" OR eventMessage CONTAINS[c]
"Disk image unmounted" OR eventMessage CONTAINS[c] "Disk image detached"))
```

**Sources:**

- Apple process scope: `diskarbitrationd` and `diskimagesiod`.
- Apple processes in scope: diskarbitrationd and diskimagesiod.
- No named local source supplies a mount message, category, or messageType
- value.

**ATT&CK:**

- T1052.001 — Exfiltration over Physical Medium: Exfiltration over USB

- T1553.001 — Gatekeeper Bypass

`Verification: syntax ok · 15m matches 1 · 3d matches 15 · status observed`

## FileVault

**Source id:** `in_macos_ul_filevault`

**Class:** `security_event`

**Evidence:** documented, not observed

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

`Verification: syntax ok · 3d matches 0 · status syntax only (no FileVault change)`

## Jamf agents

**Source id:** `in_macos_ul_jamf_agents`

**Class:** `agent_operational`

**Evidence:** documented, not observed

```text
(subsystem == "com.jamf.management.binary" AND process == "jamf" AND
processImagePath == "/usr/local/jamf/bin/jamf" AND (eventMessage CONTAINS
"Removing JAMF Preferences file" OR eventMessage CONTAINS
"Removing JAMF Daemon Log files" OR eventMessage CONTAINS
"Removing self service" OR eventMessage CONTAINS "Removing scheduled tasks"))
OR (process == "Jamf Connect" AND subsystem == "com.jamf.connect" AND category
== "OpenDirectory" AND eventMessage CONTAINS "Password change failed") OR
(subsystem BEGINSWITH "com.jamf.connect.daemon" AND category ==
"PrivilegeElevation") OR (process == "Jamf Connect" AND eventMessage
CONTAINS[c] "Error: noSavedCredentials") OR (subsystem BEGINSWITH
"com.jamf.connect.daemon" AND category == "PrivilegeElevation" AND
(eventMessage CONTAINS "Added user" OR eventMessage CONTAINS "Removed user"))
OR (process == "Jamf Connect" AND subsystem == "com.jamf.connect" AND category
== "OpenDirectory" AND eventMessage CONTAINS
"Succesfully changed password for:") OR (process == "Jamf Connect" AND
eventMessage CONTAINS[c] "Authentication failed") OR (subsystem ==
"com.jamf.connect.login" AND eventMessage CONTAINS[c]
"Local auth success, allowing login for user") OR (subsystem ==
"com.jamf.connect.login" AND eventMessage CONTAINS[c]
"completeAuthFailed(shortName:isOtpRunning:error:completion") OR
(processImagePath ENDSWITH[c] "Jamf Trust" AND eventMessage CONTAINS[c]
"WGLOG: Tunnel activation succeeded.") OR (processImagePath ENDSWITH[c]
"Jamf Trust" AND eventMessage CONTAINS[c]
"WGLOG: Tunnel deactivation succeeded.")
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/jamf_pro/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `jamf_pro_management_framework_removal.yaml`
  - `jamf_pro_management_binary_logging.yaml`
- Jamf Protect directory: `unified_log_filters/jamf_connect/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `local_password_change_via_jc_failure.yaml`
  - `privilege_elevation_all.yaml`
  - `local_password_sync_via_jc_menu_bar_failure.yaml`
  - `local_password_change_via_jc_attempt.yaml`
  - `privilege_elevation_elevate_and_demote.yaml`
  - `local_password_change_via_jc_success.yaml`
  - `failed_authentication_via_jc.yaml`
  - `cloud_idp_authentication_bypass_and_local_user_authentication.yaml`
  - `mfa_through_jc_login_window_failure.yaml`
- Jamf Protect directory: `unified_log_filters/jamf_trust/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
  Files:
  - `jamf_trust_enabled.yaml`
  - `jamf_trust_disabled.yaml`
- The Jamf Pro binary logging filter has no event clause.
- The password-change attempt filter uses unquoted string values.
- Those two filters are excluded from this combined predicate.

**ATT&CK:** None

`Verification: syntax ok · 3d matches 0 · status syntax only (agent not installed)`

## CrowdStrike Falcon

**Source id:** `in_macos_ul_crowdstrike_falcon`

**Class:** `agent_operational`

**Evidence:** documented, not observed

```text
(process == "falcond" AND subsystem == "com.crowdstrike.falcon" AND
eventMessage CONTAINS[c] "sensor" AND (eventMessage CONTAINS[c] "started" OR
eventMessage CONTAINS[c] "stopped" OR eventMessage CONTAINS[c] "state changed"
OR eventMessage CONTAINS[c] "enabled" OR eventMessage CONTAINS[c] "disabled"))
```

**Sources:**

- Jamf Protect filter directory: `unified_log_filters/third_party/`
  Commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`
- The local third_party filter set has no CrowdStrike predicate.
- No named local source supplies a sensor-state message, category, or
- messageType clause for com.crowdstrike.falcon.

**ATT&CK:** None

`Verification: syntax ok · 3d matches 0 · status syntax only (agent not installed)`

## Stability

**Source id:** `in_macos_ul_stability`

**Class:** `health`

**Evidence:** documented, not observed

```text
(process == "kernel" AND (eventMessage CONTAINS[c] "jetsam" OR eventMessage
CONTAINS[c] "memorystatus" OR eventMessage CONTAINS[c] "low swap" OR
eventMessage CONTAINS[c] "panic" OR eventMessage CONTAINS[c] "IOGPU" OR
eventMessage CONTAINS[c] "AGX" OR eventMessage CONTAINS[c] "thermal")) OR
eventMessage CONTAINS[c] "memory pressure" OR process == "DumpPanic" OR
process == "ReportCrash" OR process == "thermalmonitord" OR subsystem ==
"com.apple.thermalmonitord" OR eventMessage CONTAINS[c]
"userspace watchdog timeout" OR eventMessage CONTAINS[c] "GPU restart" OR
eventMessage CONTAINS[c] "gpu hang"
```

**Sources:**

- Apple Unified Logging baseline:
  - File: `default/inputs.yml`
  - Commit: `5602824ab8004dce7800cf4356e8de00549bc63f`
- Source: `default/inputs.yml`, input `in_apple_unified_logs`, at commit
- `5602824ab8004dce7800cf4356e8de00549bc63f`.

**ATT&CK:** None

`Verification: syntax ok · 3d matches 1224 · <private> 70 · status observed`

## Summary

|category|class|ATT&CK v20.1|status|
|---|---|---|---|
|authentication|security_event|T1078,T1110|observed|
|privilege_escalation|security_event|T1548.003,T1548.004|syntax only (no relevant event template observed)|
|remote_access|security_event|T1021.004,T1021.005|observed|
|account_management|security_event|T1136.001,T1098,T1564.002|syntax only (no confirmed user/group change)|
|login_items_persistence|security_event|T1547.015,T1543.001,T1543.004|observed|
|gatekeeper|security_event|T1553.001|syntax only (signed assessment accepted)|
|xprotect|security_event|T1204,T1685|observed|
|tcc_privacy|security_event|T1548.006|observed|
|mdm_profiles|security_event|T1072,T1685|observed|
|application_firewall|security_event|T1686|observed|
|network_config_changes|security_event|T1090|syntax only (no network configuration change)|
|file_transfer_outbound|security_event|T1048,T1011|syntax only (no matching transfer)|
|log_tampering|security_event|T1685.006|observed|
|system_extensions|security_event|T1547.006,T1685|observed|
|volume_mounts|security_event|T1052.001,T1553.001|observed|
|filevault|security_event|T1685|syntax only (no FileVault change)|
|jamf_agents|agent_operational|—|syntax only (agent not installed)|
|crowdstrike_falcon|agent_operational|—|syntax only (agent not installed)|
|stability|health|—|observed|
