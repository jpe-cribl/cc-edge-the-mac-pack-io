# Unified Log predicates: Device and network

See [the predicate index](../predicates.md) for how to read these blocks.

## Application firewall

**Source id:** `vct_in_macos_ul_application_firewall`

**Initial research:** observed alf, 202 events/3d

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

- Jamf Protect directory: `unified_log_filters/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `application_firewall_logging.yaml`
- The supplied Jamf filter matches only subsystem com.apple.alf.
- It has no eventMessage, category, or messageType clause.

**ATT&CK:**

- T1686 — Disable or Modify System Firewall

`Verification: syntax ok · 3d matches 203 · status observed`

## Network configuration changes

**Candidate Source id (not shipped):** `vct_in_macos_ul_network_config_changes`

**Initial research:** documented before local verification

```text
(subsystem == "com.apple.networkextension" AND process == "nehelper" AND
eventMessage CONTAINS "DNS settings are enabled") OR (subsystem ==
"com.apple.networkextension" AND process == "nesessionmanager" AND
eventMessage CONTAINS
"status changed to disconnected, last stop reason Configuration was disabled")
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `modifications_dns_settings.yaml`
- The Jamf filter covers DNS settings enable and disable messages.
- The local source set has no separate proxy or VPN change filter.

**ATT&CK:**

- T1090 — Proxy

`Verification: syntax ok · 3d matches 0 · status syntax only (no network
configuration change)`

## Outbound file transfer

**Candidate Source id (not shipped):** `vct_in_macos_ul_file_transfer_outbound`

**Initial research:** documented before local verification

```text
(subsystem == "com.apple.sharing" AND process == "AirDrop" AND
processImagePath BEGINSWITH "/System/Library" AND eventMessage BEGINSWITH
"Successfully issued sandbox extension for") OR (process ==
"Bluetooth File Exchange" AND eventMessage CONTAINS[c] "[sendFile]:")
```

**Sources:**

- Jamf Protect directory: `unified_log_filters/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `airdrop_transfer_outbound.yaml`
  - `bluetooth_file_exchange_transfer_outbound.yaml`

**ATT&CK:**

- T1048 — Exfiltration Over Alternative Protocol

- T1011 — Exfiltration Over Other Network Medium

`Verification: syntax ok · 3d matches 0 · status syntax only (no matching
transfer)`

## Volume mounts

**Source id:** `vct_in_macos_ul_volume_mounts`

**Initial research:** collected with Cribl Edge on test Macs

```text
process == "kernel" AND ((eventMessage BEGINSWITH "apfs_log_op_with_proc" AND
(eventMessage CONTAINS " mount-complete volume " OR eventMessage CONTAINS
" unmounting volume ") AND NOT eventMessage CONTAINS "com.apple.TimeMachine")
OR eventMessage BEGINSWITH "hfs: mounted " OR eventMessage BEGINSWITH
"hfs: unmount initiated on ")
```

**Sources:**

- Apple process scope: `kernel`, for the APFS and HFS+ file systems.
- The event names the volume. For APFS, it also names the process that asked.
- Drives in a Windows format, such as exFAT, are not covered. The kernel does
  not log their names.
- Some Macs keep kernel messages for only a few seconds. Cribl Edge can miss
  these events there.

**ATT&CK:**

- T1052.001 — Exfiltration over Physical Medium: Exfiltration over USB

- T1553.001 — Gatekeeper Bypass

`Verification: syntax ok · collected on macOS 15, 26, and 27 · status observed`

## MDM profiles

**Source id:** `vct_in_macos_ul_system_security`

**Initial research:** documented before local verification

```text
(subsystem == "com.apple.ManagedClient" AND eventMessage CONTAINS
"Removed configuration profile: MDM Profile" AND eventMessage CONTAINS
"Source: Manual") OR (subsystem == "com.apple.ManagedClient" AND (eventMessage
CONTAINS[c] "Installed configuration profile" OR eventMessage CONTAINS[c]
"Installing configuration profile" OR eventMessage CONTAINS[c]
"Profile installed") AND NOT eventMessage CONTAINS
"checking installed configuration profiles")
```

The `NOT` clause drops a routine check that macOS logs even when no profile
changes.

**Sources:**

- Jamf Protect directory: `unified_log_filters/` Commit:
  `999823472492eab1f82bee26d0f4d7be773ca8a3` Files:
  - `mdm_profile_manual_removal.yaml`
- The Jamf filter captures manual removal only.
- Installation uses the documented ManagedClient profile install message.

**ATT&CK:**

- T1072 — Software Deployment Tools

- T1685 — Disable or Modify Tools

`Verification: syntax ok · 3d matches 80 · status observed`
