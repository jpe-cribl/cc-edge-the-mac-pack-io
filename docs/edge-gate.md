# Edge gate

## What it proves

On a GitHub-hosted macOS runner, the gate installs Edge 4.20.4.
It imports the built `.crbl` pack.
It checks that every pack Source loads disabled.
Then it enables one Source of each type: Unified Log, File Monitor, and Exec.
It checks that each Source works.
It runs for pack changes and manual dispatch.

## Inputs

| Input | Value |
| --- | --- |
| `CRIBL_VERSION` | `4.20.4` |
| `GATE_UL_INPUT` | `in_apple_unified_logs` |
| `GATE_FILE_INPUT` | `in_macos_crashreports_sys` |
| `GATE_EXEC_INPUT` | `macos-thermal` |
| `CRIBL_GATE_USER` | `admin` |
| `CRIBL_GATE_PASS` | `admin` |

These are the throwaway runner's documented first-login values.

## Pass rule

The Unified Log and Exec legs pass with more than zero events.
The File Monitor leg passes with events, or when the Source is enabled
and its health is 0 (green).
Crash-report folders can stay quiet during a run.
The gate fails if it cannot find a metric for an enabled Source.

## Output

The gate prints one line per leg, then a final pass line:

```text
edge-gate <leg> <input-id> events=<n> health=<h> result=<pass|fail>
edge-gate PASS
```

## Sources

- [Install Cribl Edge on macOS](https://docs.cribl.io/edge/4.20/deploy-macos/)
- [Authenticate with the Cribl API](https://docs.cribl.io/cribl-as-code/4.20/api-auth/)
- [Copy, Export, and Install Packs](https://docs.cribl.io/cribl-as-code/4.20/copy-export-install-packs/)
