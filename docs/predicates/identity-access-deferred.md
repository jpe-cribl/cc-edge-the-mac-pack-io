# Deferred identity and access predicates

These predicates remain syntax only. See [Identity and access](identity-access.md)
for the shipped Sources and [the predicate index](../predicates.md) for the
observation summary.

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
