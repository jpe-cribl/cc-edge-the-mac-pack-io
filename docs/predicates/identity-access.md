# Unified Log predicates: Identity and access

See [the predicate index](../predicates.md) for how to read these blocks.

## Authentication

**Source id:** `in_macos_ul_authentication`

**Class:** `security_event`

**Initial research:** documented before local verification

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

- Jamf Protect directory: `unified_log_filters/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `lock_screen_unlock_failure.yaml`
- Jamf Protect directory: `unified_log_filters/jamf_connect/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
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

**Initial research:** documented before local verification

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

- Jamf Protect directory: `unified_log_filters/jamf_connect/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `privilege_elevation_elevate_and_demote.yaml`
  - `privilege_elevation_all.yaml`
- Jamf Protect directory: `unified_log_filters/third_party/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `sap_privileges_user_rights_elevations_and_demotions.yaml`
- Apple scope also names sudo, su, and SecurityAgent admin prompts.
- The supplied 3d templates contain only routine sudo lookup and configuration
  messages, including “Retrieve Group by ID” (7,532) and “Reading config” (302).
  They contain no sudo command-execution or authentication-failure template, and
  the SecurityAgent templates contain no admin authorization prompt.

**ATT&CK:**

- T1548.003 — Sudo and Sudo Caching

- T1548.004 — Elevated Execution with Prompt

`Verification: syntax ok · 3d matches 0 · status syntax only (no relevant event
template observed)`

## Remote access

**Source id:** `in_macos_ul_remote_access`

**Class:** `security_event`

**Initial research:** observed sshd, 4 events/3d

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

**Initial research:** documented before local verification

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

- Jamf Protect directory: `unified_log_filters/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `root_user_enabled_or_password_changed.yaml`
- The exact Jamf filter captures the root password-change message.
- Other OpenDirectory record changes are not defined by this source.
- The supplied 3d `dscl` templates include “Create a new record in a node” (2)
  and “Set value of an attribute” (2), but show no target path or attribute.
  They do not establish user/group record changes or admin-group membership
  changes.

**ATT&CK:**

- T1136.001 — Local Account

- T1098 — Account Manipulation

- T1564.002 — Hidden Users

`Verification: syntax ok · 3d matches 0 · status syntax only (no confirmed
user/group change)`
