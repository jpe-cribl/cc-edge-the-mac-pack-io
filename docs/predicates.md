# Unified Log predicates

This corpus defines one focused macOS Unified Log Source per concern. It reuses
local Jamf Protect predicate text where a source supplies a sound event clause.
Predicate blocks wrap only between tokens outside quoted strings. Join wrapped
lines with one space to reconstruct each one-line TSV predicate. A `TBD`
predicate marks a category without a sound local clause.

Pinned Jamf Protect commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`. ATT&CK
version: v20.1 Date: 2026-12-15 Verification: 2026-12-15 · macOS 26 reference
Mac

## Groups

- [Identity and access](predicates/identity-access.md)
- [System integrity](predicates/system-integrity.md)
- [Device and network](predicates/device-network.md)
- [Vendor agents](predicates/vendor-agents.md)
- [Health](predicates/health.md)

## Summary

|category|class|ATT&CK v20.1|status|
|---|---|---|---|
|authentication|security_event|T1078,T1110|observed|
|privilege_escalation|security_event|T1548.003,T1548.004|syntax only|
|remote_access|security_event|T1021.004,T1021.005|observed|
|account_management|security_event|T1136.001,T1098,T1564.002|syntax only|
|login_items_persistence|security_event|T1547.015,T1543.001,T1543.004|observed|
|gatekeeper|security_event|T1553.001|syntax only (signed assessment accepted)|
|xprotect|security_event|T1204,T1685|observed|
|tcc_privacy|security_event|T1548.006|observed|
|mdm_profiles|security_event|T1072,T1685|observed|
|application_firewall|security_event|T1686|observed|
|network_config_changes|security_event|T1090|syntax only|
|file_transfer_outbound|security_event|T1048,T1011|syntax only|
|log_tampering|security_event|T1685.006|observed|
|system_extensions|security_event|T1547.006,T1685|observed|
|volume_mounts|security_event|T1052.001,T1553.001|observed|
|filevault|security_event|T1685|syntax only (no FileVault change)|
|jamf_agents|agent_operational|—|syntax only (agent not installed)|
|crowdstrike_falcon|agent_operational|—|syntax only (agent not installed)|
|stability|health|—|observed|
