# Health Exec Sources

See the [Source reference](SOURCES.md) for other macOS Sources.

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
  is required because `plutil -convert json` cannot represent the plist
  `<date>` value in the powermetrics header. This blocked conversion before
  the v0.4.0 fix. `-remove` fails when the key is absent. `-replace` creates
  the key in that case.
- **Sourcetype**: `macos:perf:powermetrics`
- **Index**: `mac_perf`
- **Captures**: Per-process energy impact (top 10), CPU package power (mW), GPU
  power, ANE power, thermal pressure state, processor frequency
- **Anomaly**: `thermal.thermal_pressure !== 'Nominal'` sets `anomaly=true`
- **Why exec**: No native 4.18 Source exposes per-process energy / ANE power.
- **Requires**: Root privileges

### Power Metrics Events

| Field | Type | Description |
| ------- | ------ | ------------- |
| top_processes | array | Top 10 by energy: `{name, pid, energy_impact}` |
| thermal_pressure | string | States: Nominal, Moderate, Heavy, Trapping |
| processor | object | CPU package power (mW), frequency per cluster |
| gpu | object | GPU power (mW) |
| ane_power | number | Apple Neural Engine power (mW) |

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

### Battery Events

| Field | Type | Description |
| ------- | ------ | ------------- |
| charge_percent | number | Current charge percentage |
| power_source | string | `AC` or `Battery` |
| charging_state | string | `charging`, `discharging`, `charged`, or `unknown` |
| cycle_count | number | Battery charge cycle count |
| max_capacity | number | Current maximum capacity (mAh) |
| design_capacity | number | Original design capacity (mAh) |
| battery_health_percent | number | `max_capacity / design_capacity × 100` |
| temperature | number | Battery temperature (hundredths of °C) |
| voltage | number | Battery voltage (mV) |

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
- **Downstream parsing**: Configure field extraction for
  `macos:perf:wired_memory` in the destination add-on if needed.

## macmon (`macmon`) — Exec Source

- **Interval**: 60 seconds
- **Command**: `/opt/homebrew/bin/macmon pipe -s 1`. Override the binary path
  when using a different installation. Set it to an absolute path accessible
  to the Edge service account.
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
- **Requires**: The `macmon` binary installed separately and executable by
  the Edge service account.
