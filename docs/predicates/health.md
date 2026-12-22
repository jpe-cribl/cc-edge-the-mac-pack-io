# Unified Log predicates: Health

See [the predicate index](../predicates.md) for how to read these blocks.

## Stability

**Source id:** `vct_in_macos_ul_stability`

**Initial research:** documented before local verification

```text
(process == "kernel" AND (eventMessage CONTAINS[c] "jetsam" OR eventMessage
CONTAINS[c] "memorystatus" OR eventMessage CONTAINS[c] "low swap" OR
(eventMessage CONTAINS[c] "panic" AND NOT eventMessage CONTAINS
"Extensible paniclog not supported") OR eventMessage CONTAINS[c] "IOGPU" OR
eventMessage CONTAINS[c] "AGX" OR eventMessage CONTAINS[c] "thermal")) OR
eventMessage CONTAINS[c] "memory pressure" OR process == "DumpPanic" OR
process == "ReportCrash" OR process == "thermalmonitord" OR subsystem ==
"com.apple.thermalmonitord" OR eventMessage CONTAINS[c]
"userspace watchdog timeout" OR eventMessage CONTAINS[c] "GPU restart" OR
eventMessage CONTAINS[c] "gpu hang"
```

The `NOT` clause skips a repeated kernel debug message that reports no panic.

**Sources:**

- Apple Unified Logging baseline:
  - File: `default/inputs.yml`
  - Commit: `5602824ab8004dce7800cf4356e8de00549bc63f`
- Source: `default/inputs.yml`, input `in_apple_unified_logs`, at commit
- `5602824ab8004dce7800cf4356e8de00549bc63f`.

**ATT&CK:** None

`Verification: syntax ok · 3d matches 1224 · <private> 70 · status observed`
