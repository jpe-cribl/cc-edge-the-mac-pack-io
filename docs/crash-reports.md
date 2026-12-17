# Crash Report Sources

See the [Source reference](SOURCES.md) for other macOS Sources.

Sources: `in_macos_crashreports_sys`, `in_macos_crashreports_user` (File
inputs).

- **Interval**: 60 seconds (file poll), `tailOnly: true` (new reports only)
- **Paths**: `/Library/Logs/DiagnosticReports/` and
  `$HOME/Library/Logs/DiagnosticReports/`
- **Filenames**: `*.ips`, `*.panic`, `*.crash`, `*.diag`, `*.hang`, `*.spin`,
  `*.shutdownStall` — `.spin` and `.shutdownStall` added in v0.4.0; `.spin`
  carries the blocked-thread stack for a hung process (the single most
  diagnostic artifact for a blocked main-thread hang) and `.shutdownStall` marks
  an unclean shutdown.
- **Sourcetype**: `macos:crashreport`
- **Index**: `vct_index_health` (default: `os`)
- The disabled hash group can pseudonymize the account component of the per-user
  `source` path; set `vct_hash_salt` before enabling it.
- **Event breaker**: `MacOS Crash Reports` (see
  [`default/breakers.yml`](../default/breakers.yml)) — **one event per file**, not
  per line. The default newline-delimited breaker shattered a single
  WindowServer `.ips` into 2,560 separate events, scattering the
  `ws_main_thread` stack across unreadable rows and stamping `_time` on only the
  one line that carried a timestamp. The custom `eventBreakerRegex` fires only
  on a report's opening line: an object whose first key's value is a quoted
  timestamp string (`{"timestamp":"..."`), or `Date/Time:`/`Use spindump` for
  `.spin`/`.shutdownStall`. A plain `{"` anchor is not enough — some `.diag`
  bodies (the `SFA-*` family) are compact single-line JSON starting at column 0,
  so `{"` alone matches the header *and* the body and splits the file in two,
  one half stamped at arrival time. Requiring the quoted `"timestamp":"` value
  excludes those bodies structurally, since their embedded timestamp (when
  present) is a bare epoch float, not a quoted string — verified against the recorded
  crash-report set swept by these globs (`/Library` + `$HOME`
  DiagnosticReports, recursive, Retired/ included), one event each, zero
  exceptions. `maxEventBytes` is 16MiB — the largest observed `.spin` is already
  3.6MB against the prior 4MB ceiling, and `.spin` size tracks live thread
  count.
- **`crash_time_in_band`** (boolean, every event): true when the event's own
  bytes carry a report timestamp the breaker could parse; false for
  `.shutdownStall`, which has no timestamp anywhere in the breaker's scan window
  and always falls back to arrival time. Never writes `_time` itself — the
  breaker remains the sole `_time` writer — and is a claim about the bytes, not
  about provenance, so it stays true regardless of whether the breaker's own
  parse happened to succeed.
- **Requires**: Read access to `/Library/Logs/DiagnosticReports/` (root-owned
  directory, world-readable listing; per-file permissions vary)
- **Downstream parsing**: Configure field extraction for
  `macos:crashreport` in the destination add-on if needed.
