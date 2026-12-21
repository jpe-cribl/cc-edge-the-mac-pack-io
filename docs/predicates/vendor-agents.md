# Unified Log predicates: Vendor agents

See [the predicate index](../predicates.md) for how to read these blocks.

## Jamf agents

**Source id:** `vct_in_macos_ul_jamf_agents`

**Class:** `agent_operational`

**Initial research:** documented before local verification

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

- Jamf Protect directory: `unified_log_filters/jamf_pro/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `jamf_pro_management_framework_removal.yaml`
  - `jamf_pro_management_binary_logging.yaml`
- Jamf Protect directory: `unified_log_filters/jamf_connect/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `local_password_change_via_jc_failure.yaml`
  - `privilege_elevation_all.yaml`
  - `local_password_sync_via_jc_menu_bar_failure.yaml`
  - `local_password_change_via_jc_attempt.yaml`
  - `privilege_elevation_elevate_and_demote.yaml`
  - `local_password_change_via_jc_success.yaml`
  - `failed_authentication_via_jc.yaml`
  - `cloud_idp_authentication_bypass_and_local_user_authentication.yaml`
  - `mfa_through_jc_login_window_failure.yaml`
- Jamf Protect directory: `unified_log_filters/jamf_trust/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `jamf_trust_enabled.yaml`
  - `jamf_trust_disabled.yaml`
- The Jamf Pro binary logging filter has no event clause.
- The password-change attempt filter uses unquoted string values.
- Those two filters are excluded from this combined predicate.

**ATT&CK:** None

`Verification: syntax ok · 3d matches 0 · status syntax only (agent not
installed)`

## CrowdStrike Falcon

**Source id:** `vct_in_macos_ul_crowdstrike_falcon`

**Class:** `agent_operational`

**Initial research:** documented before local verification

```text
(process == "falcond" AND subsystem == "com.crowdstrike.falcon" AND
eventMessage CONTAINS[c] "sensor" AND (eventMessage CONTAINS[c] "started" OR
eventMessage CONTAINS[c] "stopped" OR eventMessage CONTAINS[c] "state changed"
OR eventMessage CONTAINS[c] "enabled" OR eventMessage CONTAINS[c] "disabled"))
```

**Sources:**

- Jamf Protect filter directory: `unified_log_filters/third_party/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3`
- The local third_party filter set has no CrowdStrike predicate.
- No named local source supplies a sensor-state message, category, or
- messageType clause for com.crowdstrike.falcon.

**ATT&CK:** None

`Verification: syntax ok · 3d matches 0 · status syntax only (agent not
installed)`
