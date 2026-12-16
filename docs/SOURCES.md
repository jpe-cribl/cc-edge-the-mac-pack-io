# Data sources

Per-source reference for this pack: what each input collects, the binaries it
calls, and the sourcetype it lands under. Overview, data flow and field tables
stay in [`README.md`](../README.md).

## Unified Log Stability (`in_macos_ul_stability`)

- **Type**: `apple_unified_logs` (macOS Edge only)
- **Polling**: 5-second Cribl-managed poll
- **Predicate**: See the [stability predicate](predicates/health.md) for the
  exact expression, provenance, and observed event counts.
- **Read mode**: `newest`
- **Sourcetype**: `macos:unified_log`
- **Index**: `vct_index_health` (default `os`)
- **Privacy**: macOS may redact dynamic values as `<private>`. The health
  pipeline preserves these values. Its optional hash group can also
  pseudonymize recognized account fields and home directory paths.

## System Metrics (`in_macos_system_metrics`)

- **Type**: `system_metrics` (Linux + macOS Edge)
- **Polling**: 60 seconds
- **Collectors**: CPU, memory, disk, network, system, process (configure detail
  level per category in Cribl UI). Container + GPU collectors stay disabled on
  macOS.
- **Sourcetype** (assigned in pipeline): `macos:system:metrics`
- **Index**: `mac_perf`
- **Replaces**: v0.2 exec sources `macos-memory-pressure`, `macos-vm-stat`,
  `macos-disk-io`, `macos-process-top`.

## Thermal Status (`macos-thermal`) — Exec Source

- **Interval**: 60 seconds
- **Command**: `pmset -g therm`
- **Sourcetype**: `macos:system:thermal`
- **Captures**: Thermal warning level, performance warning level, CPU power
  status
- **Why exec**: System Metrics Source on macOS doesn't yet surface system-wide
  thermal pressure / CPU power throttling state.
- **Requires**: No special privileges

## Power Metrics (`macos-power-metrics`) — Exec Source

- **Interval**: 300 seconds (5 minutes)
- **Command**: `powermetrics --samplers
  tasks,battery,cpu_power,gpu_power,ane_power,thermal ...` piped through `plutil
  -replace timestamp -string "" -o - -` then `plutil -convert json` — full
  command in [`default/inputs.yml`](../default/inputs.yml). The `-replace` step
  converts powermetrics' plist timestamp to a string before JSON conversion.
  It also supplies the timestamp key if a sample omits it.
- **Sourcetype**: `macos:perf:powermetrics`
- **Index**: `mac_perf`
- **Captures**: Per-process energy impact (top 10), CPU package power (mW), GPU
  power, ANE power, thermal pressure state, processor frequency
- **Anomaly**: `thermal.thermal_pressure !== 'Nominal'` sets `anomaly=true`
- **Why exec**: No native 4.18 Source exposes per-process energy / ANE power.
- **Requires**: Root privileges

## Battery Health (`macos-power-battery`) — Exec Source

- **Interval**: 60 seconds
- **Command**: Bash combining `pmset -g batt` + `ioreg -r -c AppleSmartBattery`
- **Sourcetype**: `macos:power:battery`
- **Captures**: Charge percentage, power source (AC/Battery), charging state,
  cycle count, max/design/current capacity, temperature, voltage
- **Derived**: `battery_health_percent = max_capacity / design_capacity × 100`
- **Anomaly**: `battery_health_percent < 80` sets `anomaly=true`
- **Why exec**: No native Source exposes battery cycle count / design capacity /
  IOKit `AppleSmartBattery` properties.
- **Requires**: No special privileges

## Wired Memory (`macos-wired-memory`) — Exec Source

- **Interval**: 60 seconds
- **Command**: chained stock binaries (`vm_stat`, `sysctl`, `ps`, `awk`) — no
  script file; full command in [`default/inputs.yml`](../default/inputs.yml)
- **Sourcetype**: `macos:perf:wired_memory`
- **Index**: `mac_perf`
- **Captures**: `wired_bytes` (from `vm_stat` "Pages wired down" × `sysctl
  hw.pagesize`, never hardcoded), `wired_ceiling_mb`/`wired_ceiling_bytes`
  (`sysctl iogpu.wired_limit_mb`), `wired_ratio`, and `resident_bytes` (summed
  across all processes via `ps`, so leaked wired memory — `wired - resident -
  baseline` — is directly calculable)
- **Why**: Wired memory vs. the `iogpu.wired_limit_mb` ceiling predicts this
  failure class — a wired/ceiling ratio above ~0.9 has preceded a crash in
  observed data, and nothing tracked that ratio before this input. Neither wired
  memory nor the ceiling is a native `system_metrics` field (checked 4.19 docs;
  only `memory_percent` is exposed).
- **Requires**: No special privileges
- **Downstream parsing**: This pack assigns `macos:perf:wired_memory`.
  Configure additional field extraction in the destination as needed.

## macmon (`macmon`) — Exec Source

- **Interval**: 60 seconds
- **Command**: `/opt/homebrew/bin/macmon pipe -s 1`. Override the binary
  path in the Source command for installations outside this path.
- **Sourcetype**: `macos:perf:macmon`
- **Index**: `mac_perf`
- **Captures**: GPU frequency and utilization (derived from macmon's `gpu_usage`
  tuple), per-rail power in Watts (CPU, GPU, ANE, RAM, GPU RAM, combined,
  system), CPU/GPU temperature, RAM used/total. Published as Cribl metrics
  (`macos.macmon.*`) via the `publish_metrics` function in
  `default/pipelines/macos_health/conf.yml`, alongside the raw event.
- **Why exec**: No native 4.18 Source exposes GPU frequency/utilization or
  per-rail power on Apple Silicon; `macos-power-metrics` (`powermetrics`) needs
  root and samples only every 5 minutes, macmon is sudoless and can sample
  tighter.
- **Requires**: A compatible Apple Silicon Mac and a macmon binary the Edge
  service account can run. The pack does not install macmon.

## System Log (`in_macos_file_system_log`)

- **Type**: File Monitor, manual discovery at depth zero
- **Path**: `/private/var/log`
- **Filename**: `system.log`
- **Interval**: 10 seconds. Reads new lines only.
- **Sourcetype**: `macos:system_log`
- **Index**: `vct_index_security` (default `macos_security`)
- **Requires**: The Edge service account can read the active system log.
  See the [managed Mac permissions guide](mdm/README.md).
