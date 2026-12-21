# Unified Log predicates: Identity and access

See [the predicate index](../predicates.md) for how to read these blocks.

## Authentication

**Source id:** `vct_in_macos_ul_authentication`

**Class:** `security_event`

**Initial research:** documented before local verification

```text
(process == "loginwindow" AND subsystem == "com.apple.loginwindow.logging"
AND eventMessage CONTAINS[c] "Screen unlock succeeded") OR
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
- Observed on a reference Mac (macOS 27.2): `loginwindow` logs
  `Screen unlock succeeded` once for each successful screen unlock. The
  `authd`, `coreauthd` and AppSSO clauses matched no events there in 30 days.

**ATT&CK:**

- T1078 — Valid Accounts

- T1110 — Brute Force

`Verification: syntax ok · 3d matches 1 · status observed`

## Remote access

**Source id:** `vct_in_macos_ul_remote_access`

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
