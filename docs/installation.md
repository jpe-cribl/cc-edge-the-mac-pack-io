# Install and migrate the Mac Pack

See the [Source catalog](../README.md#data-sources) before enabling collection.

## Installation

1. Copy pack to Cribl Edge or install via API:

   ```bash
   cp visicore-edge-the-mac-pack-io.crbl /opt/cribl/state/packs/

   curl -X POST http://localhost:9000/api/v1/packs \
     -H "Content-Type: application/json" \
     -d '{"source":"visicore-edge-the-mac-pack-io.crbl"}'
   ```

2. Commit and restart:

   ```bash
   curl -X POST http://localhost:9000/api/v1/version/commit
   curl -X POST http://localhost:9000/api/v1/system/settings/restart
   ```

### Migrate an existing v0.5.0 installation

The v0.5.0 pack uses `cc-edge-the-mac-pack-io`. Releases with
`visicore-edge-the-mac-pack-io` install as a separate pack. Use the
[Cribl Edge Packs guide][cribl-packs] for export and import.

1. Export the installed pack with its local changes and original pack ID.
   Retain the export, the previous artifact, and a deployment configuration
   backup. Record which Sources you enabled and which settings you changed.
2. Disable the old Sources, then remove the old pack. Commit the change and
   deploy it to the affected Fleet before enabling any replacement Sources.
3. Import the new release under `visicore-edge-the-mac-pack-io`. Apply your
   settings to the corresponding Sources and restore any required secrets
   from their original store. Cribl removes encrypted fields from merge
   exports.
4. Update routes and saved searches that match the old pack ID or full
   `__inputId`. Enable the selected Sources, deploy, and confirm that events
   reach the intended destinations.

The foundation retains these v0.5.0 Source IDs. Keep each Source ID and change
the pack segment in any fully qualified reference. For example,
`exec:cc-edge-the-mac-pack-io.macos-thermal` becomes
`exec:visicore-edge-the-mac-pack-io.macos-thermal`.

| Source group | IDs retained in the foundation |
| --- | --- |
| Native | `in_apple_unified_logs`, `in_system_metrics` |
| Exec, thermal and power | `macos-thermal`, `macos-power-metrics` |
| Exec, battery | `macos-power-battery` |
| Exec, memory and performance | `macos-wired-memory`, `macmon` |
| File Monitor | `in_macos_crashreports_sys`, `in_macos_crashreports_user` |

Later Source changes will document any replacements or removals.

To roll back, disable the new Sources, remove the new pack, and redeploy the
old pack under `cc-edge-the-mac-pack-io` from the saved export or deployment
backup. Restore its settings and secrets as needed, point references back to
the old ID, and verify event delivery after deploying.

[cribl-packs]: https://docs.cribl.io/edge/packs/

## Local Source overrides

To customize, create local overrides in
`/opt/cribl/local/visicore-edge-the-mac-pack-io/`:

```yaml
# /opt/cribl/local/visicore-edge-the-mac-pack-io/inputs.yml
inputs:
  in_apple_unified_logs:
    # Capture everything, not just the panic signal path.
    predicate: 'TRUEPREDICATE'
  in_system_metrics:
    pollingInterval: 30          # increase metric frequency
  macos-power-metrics:
    disabled: true               # disable if root unavailable
  macos-wired-memory:
    interval: 30                 # tighten the panic-predictor sample rate
```
