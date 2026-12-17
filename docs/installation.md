# Install and migrate the Mac Pack

See the [Source catalog](../README.md#data-sources) before enabling collection.

## Installation

1. Open **More > Packs** in the target Fleet or **Processing > Packs** on a
   single instance. Select **Add Pack > Import from File** and choose the
   `.crbl` artifact. Confirm the Pack ID is `visicore-edge-the-mac-pack-io`.
2. Configure the Source settings, variables, and destination for your
   deployment. Enable the selected Sources, then save and deploy the changes.
   See the [Cribl Edge Packs guide][cribl-packs] for import details.
3. Verify newly collected events in **Live Data** under the deployed Edge
   service identity. Check the destination for the expected Source ID,
   sourcetype, and index. See [routing and event fields](event-routing.md).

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
   `__inputId`. Enable the selected Sources, deploy, then verify collection
   and destination delivery as in [Installation](#installation).

Use the mapping below and update the pack segment in every fully qualified
Source ID. For example, `apple_unified_logs:cc-edge-the-mac-pack-io.in_apple_unified_logs`
becomes `apple_unified_logs:visicore-edge-the-mac-pack-io.in_macos_ul_stability`.

| v0.5.0 Source ID | Source ID in this pack |
| --- | --- |
| `in_apple_unified_logs` | `in_macos_ul_stability` |
| `in_system_metrics` | `in_macos_system_metrics` |
| `macos-thermal` | `macos-thermal` |
| `macos-power-metrics` | `macos-power-metrics` |
| `macos-power-battery` | `macos-power-battery` |
| `macos-wired-memory` | `macos-wired-memory` |
| `macmon` | `macmon` |
| `in_macos_crashreports_sys` | Retired |
| `in_macos_crashreports_user` | Retired |

### Diagnostic report file collection

The retired Sources collected report files from diagnostic report
directories. The stability Source collects matching Unified Log entries,
including events from `ReportCrash`. Use the separate
[macOS Diagnostic Reports Pack][diagnostic-reports] if you need file-level
collection. Configure its file access and routes for your deployment and
verify delivery independently.

### Rollback

To roll back, disable the new Sources, remove the new pack, and redeploy the
old pack under `cc-edge-the-mac-pack-io` from the saved export or deployment
backup. Restore the previous settings, secrets, and Source ID references.
Commit and deploy the restored configuration, then verify Source collection
and delivery at the destination. The saved v0.5.0 configuration restores
the retired crash readers if they were previously enabled.

[cribl-packs]: https://docs.cribl.io/edge/packs/
[diagnostic-reports]: https://github.com/jpe-cribl/cc-edge-macos-diagnostic-reports-io/releases/latest

## Local Source overrides

Open the imported Pack and edit the Source to save the settings for your
deployment.

- **System log** (`in_macos_file_system_log`). The default **Search path** is
  `/private/var/log`, and the **Filename allowlist** is `*/system.log`. If
  the active system log is elsewhere, enter the absolute directory in
  **Search path** and verify the filename allowlist matches the intended
  file. Keep manual discovery at depth `0` and tail new lines. The default
  polling interval is 10 seconds. See the [File Monitor Source guide][file-monitor].
- **macmon**. The default command is `/opt/homebrew/bin/macmon pipe -s 1`.
  Set **Command** to the literal absolute executable path followed by
  `pipe -s 1`. Confirm the deployed Edge service account can run the binary
  on the target Apple Silicon Mac. See the [Exec Source guide][exec-source].
- **Host health** (`in_macos_system_metrics`). Adjust the polling interval
  for the collection cadence you need. Leave `macos-power-metrics` disabled
  when the Edge identity cannot run `powermetrics`.

[file-monitor]: https://docs.cribl.io/edge/sources-file-monitor/
[exec-source]: https://docs.cribl.io/edge/sources-exec/
