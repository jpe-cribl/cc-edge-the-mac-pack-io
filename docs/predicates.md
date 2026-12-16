# Unified Log predicates

This corpus defines one focused macOS Unified Log Source per concern. It reuses
local Jamf Protect predicate text where a source supplies a sound event clause.
Predicate blocks wrap only between tokens outside quoted strings. Join wrapped
lines with one space to reconstruct each one-line TSV predicate. A `TBD`
predicate marks a category without a sound local clause.

Pinned Jamf Protect commit: `999823472492eab1f82bee26d0f4d7be773ca8a3`.
Technique references use ATT&CK v20.1.

The group pages distinguish initial research from the December 15, 2026
verification on a macOS 26 reference Mac. The table shows that three-day
baseline alongside a separate 24-hour check on December 16, 2026.
The windows overlap. Do not add their counts.

The 24-hour check used `/usr/bin/log show --last 24h --style ndjson` with
each exact predicate passed to `--predicate`. Counts include default-level
`logEvent` records and exclude the log reader itself. A match establishes
that the predicate returned an event. It does not verify every clause,
confirm a detection or measure Edge throughput.

Keep syntax-only candidates in Later until a real event matches.
Retain earlier observations even when the latest window has no matches.

## Groups

- [Identity and access](predicates/identity-access.md)
- [System integrity](predicates/system-integrity.md)
- [Device and network](predicates/device-network.md)
- [Vendor agents](predicates/vendor-agents.md)
- [Health](predicates/health.md)

## Summary

|category|class|ATT&CK v20.1|3d|24h|status|
|---|---|---|---:|---:|---|
|authentication|security_event|T1078,T1110|1|0|observed|
|privilege_escalation|security_event|T1548.003,T1548.004|0|0|Later (syntax only)|
|remote_access|security_event|T1021.004,T1021.005|4|0|observed|
|account_management|security_event|T1136.001,T1098,T1564.002|0|0|Later (syntax only)|
|login_items_persistence|security_event|T1547.015,T1543.001,T1543.004|110|84|observed|
|gatekeeper|security_event|T1553.001|0|0|Later (syntax only)|
|xprotect|security_event|T1204,T1685|8|54|observed|
|tcc_privacy|security_event|T1548.006|1|0|observed|
|mdm_profiles|security_event|T1072,T1685|80|76|observed|
|application_firewall|security_event|T1686|203|0|observed|
|network_config_changes|security_event|T1090|0|0|Later (syntax only)|
|file_transfer_outbound|security_event|T1048,T1011|0|0|Later (syntax only)|
|log_tampering|security_event|T1685.006|2|0|observed|
|system_extensions|security_event|T1547.006,T1685|13|4|observed|
|volume_mounts|security_event|T1052.001,T1553.001|15|6|observed|
|filevault|security_event|T1685|0|0|Later (syntax only)|
|jamf_agents|agent_operational|—|0|0|Later (syntax only)|
|crowdstrike_falcon|agent_operational|—|0|0|Later (syntax only)|
|stability|health|—|1224|2128|observed|
