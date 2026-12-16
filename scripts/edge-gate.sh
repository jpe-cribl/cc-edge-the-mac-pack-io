#!/usr/bin/env bash
set -euo pipefail

CRIBL_VERSION=${CRIBL_VERSION:-4.20.4}
GATE_UL_INPUT=${GATE_UL_INPUT:-in_apple_unified_logs}
GATE_FILE_INPUT=${GATE_FILE_INPUT:-in_macos_crashreports_sys}
GATE_EXEC_INPUT=${GATE_EXEC_INPUT:-macos-thermal}
API_BASE=http://127.0.0.1:9420/api/v1

: "${CRIBL_GATE_USER:?CRIBL_GATE_USER is required}"
: "${CRIBL_GATE_PASS:?CRIBL_GATE_PASS is required}"

TMP_DIR=$(mktemp -d /tmp/cribl-edge-gate.XXXXXX)
METRIC_NAMES_FILE="$TMP_DIR/metric-names"
: > "$METRIC_NAMES_FILE"

print_log_tail() {
  local log_file
  log_file=$1
  if [[ -f "$log_file" ]]; then
    printf '%s\n' "--- $log_file (last 50 lines) ---"
    if ! sudo tail -n 50 "$log_file" 2>/dev/null; then
      tail -n 50 "$log_file" 2>/dev/null || true
    fi
  fi
}

print_logs() {
  local worker_log
  print_log_tail /opt/cribl/log/cribl.log
  if [[ -d /opt/cribl/log/worker ]]; then
    while IFS= read -r -d '' worker_log; do
      print_log_tail "$worker_log"
    done < <(sudo find /opt/cribl/log/worker -type f -name cribl.log -print0 2>/dev/null || true)
  fi
}

on_error() {
  local status=$?
  trap - ERR
  print_logs
  exit "$status"
}

GATE_PASSED=0

# Fails the run unless the script reached the final PASS line, so no early exit can pass the gate.
cleanup() {
  local status=$?
  rm -rf "$TMP_DIR"
  if [[ "$status" -eq 0 && "$GATE_PASSED" != 1 ]]; then
    printf '::error::Edge gate exited before reaching PASS\n' >&2
    exit 1
  fi
}

trap on_error ERR
trap cleanup EXIT

for tool in curl jq tar awk grep; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    printf '::error::Required command is missing: %s\n' "$tool" >&2
    exit 1
  fi
done

if ! command -v yq >/dev/null 2>&1; then
  if ! command -v brew >/dev/null 2>&1; then
    printf '::error::yq is missing and Homebrew is unavailable\n' >&2
    exit 1
  fi
  brew install yq
fi

PACK=$(jq -er '.name | strings | select(length > 0)' package.json)
ARCHIVE="/tmp/$PACK.crbl"
REPO_NAME="$PACK" TAG_NAME=gate bash .gh-shared/scripts/build-crbl.sh

if [[ ! -f "$ARCHIVE" ]]; then
  printf '::error::Pack archive was not created: %s\n' "$ARCHIVE" >&2
  exit 1
fi
if ! tar -tf "$ARCHIVE" | awk '$0 == "package.json" || $0 == "./package.json" { found = 1 } END { exit !found }'; then
  printf '::error::Pack archive does not contain package.json at its root\n' >&2
  exit 1
fi

URLS_FILE="$TMP_DIR/cribl-version-urls.json"
INSTALLER_FILE="$TMP_DIR/cribl-edge.pkg"
curl -fsS https://cdn.cribl.io/dl/cribl_version_urls.json -o "$URLS_FILE"
INSTALLER_URL=$(jq -r --arg version "$CRIBL_VERSION" '
  if type == "array" then
    [.[] | select(.version == $version) | .macos_edge_pkg | strings | select(length > 0)][0] // ""
  elif type == "object" then
    .[$version].macos_edge_pkg // ""
  else
    ""
  end
  | if type == "string" then . else "" end
' "$URLS_FILE")

if [[ -z "$INSTALLER_URL" ]]; then
  printf '::error::No macos_edge_pkg installer URL found for Cribl Edge %s\n' "$CRIBL_VERSION" >&2
  exit 1
fi

curl -fsS "$INSTALLER_URL" -o "$INSTALLER_FILE"
sudo installer -pkg "$INSTALLER_FILE" -target /

health_ok() {
  curl -fsS -o /dev/null "$API_BASE/health" >/dev/null 2>&1
}

if ! health_ok; then
  sudo /opt/cribl/bin/cribl start
fi

health_ready=false
for ((attempt = 0; attempt < 24; attempt += 1)); do
  if health_ok; then
    health_ready=true
    break
  fi
  sleep 5
done
if [[ "$health_ready" != true ]] && health_ok; then
  health_ready=true
fi
if [[ "$health_ready" != true ]]; then
  printf '::error::Cribl Edge API health did not answer within 120 seconds\n' >&2
  exit 1
fi

LOGIN_BODY=$(jq -n --arg username "$CRIBL_GATE_USER" --arg password "$CRIBL_GATE_PASS" '{username: $username, password: $password}')
# The API answers health checks before authentication is ready, so login retries.
LOGIN_FILE="$TMP_DIR/login.json"
LOGIN_RESPONSE=""
for ((attempt = 1; attempt <= 24; attempt += 1)); do
  login_status=$(curl -sS -o "$LOGIN_FILE" -w '%{http_code}' -H 'Content-Type: application/json' \
    --data-binary "$LOGIN_BODY" "$API_BASE/auth/login" || true)
  if [[ "$login_status" == 200 ]]; then
    LOGIN_RESPONSE=$(cat "$LOGIN_FILE")
    break
  fi
  printf 'edge-gate login attempt=%s status=%s\n' "$attempt" "$login_status"
  sleep 5
done
if [[ -z "$LOGIN_RESPONSE" ]]; then
  printf '::error::Cribl Edge login did not succeed within 120 seconds\n' >&2
  print_logs
  exit 1
fi
SESSION_TOKEN=$(printf '%s' "$LOGIN_RESPONSE" | jq -er '.token | strings | select(length > 0)')
printf '::add-mask::%s\n' "$SESSION_TOKEN"

API_BODY_FILE="$TMP_DIR/api-body"

# Prints the response body on success; on an HTTP error prints the status and body to stderr.
api() {
  local status
  status=$(curl -sS -o "$API_BODY_FILE" -w '%{http_code}' -H "Authorization: Bearer $SESSION_TOKEN" "$@")
  if [[ "$status" -lt 200 || "$status" -ge 300 ]]; then
    printf '::error::API call failed: status=%s args=%s\n' "$status" "${*: -1}" >&2
    head -c 2000 "$API_BODY_FILE" >&2
    printf '\n' >&2
    return 1
  fi
  cat "$API_BODY_FILE"
}

# The API accepts logins before the inputs service is ready, and pack install needs that service.
inputs_ready=false
for ((attempt = 1; attempt <= 24; attempt += 1)); do
  if api "$API_BASE/system/inputs" >/dev/null 2>&1; then
    inputs_ready=true
    break
  fi
  sleep 5
done
if [[ "$inputs_ready" != true ]]; then
  printf '::error::Cribl Edge inputs API was not ready within 120 seconds\n' >&2
  exit 1
fi

printf 'edge-gate step upload\n'
PACK_UPLOAD=$(api -X PUT -H 'Content-Type: application/octet-stream' --data-binary "@$ARCHIVE" "$API_BASE/packs?filename=pack.crbl")
PACK_SOURCE=$(printf '%s' "$PACK_UPLOAD" | jq -er '.source | strings | select(length > 0)')
IMPORT_BODY=$(jq -n --arg source "$PACK_SOURCE" --arg id "$PACK" '{source: $source, id: $id}')
printf 'edge-gate step install\n'
api -X POST -H 'Content-Type: application/json' --data-binary "$IMPORT_BODY" "$API_BASE/packs" >/dev/null

EXPECTED=$(yq '.inputs | length' default/inputs.yml)
printf 'edge-gate step list-inputs\n'
INPUTS_RESPONSE=$(api "$API_BASE/p/$PACK/system/inputs")
printf '%s' "$INPUTS_RESPONSE" | jq -r '.items[] | select(.type == "apple_unified_logs") | "edge-gate ul-config \(.id) readMode=\(.readMode // "unset")"'
ACTUAL=$(printf '%s' "$INPUTS_RESPONSE" | jq -er '.items | length')
if [[ "$ACTUAL" != "$EXPECTED" ]]; then
  printf '::error::Input count mismatch: expected=%s actual=%s\n' "$EXPECTED" "$ACTUAL" >&2
  exit 1
fi
if ! printf '%s' "$INPUTS_RESPONSE" | jq -e '.items | all(.disabled == true)' >/dev/null; then
  printf '::error::Not every imported pack input is disabled\n' >&2
  exit 1
fi
printf 'edge-gate load inputs=%s all-disabled=yes\n' "$ACTUAL"

ANY_LEG_FAILED=0

run_leg() {
  local leg input_id input_url detail patch enabled_detail metrics_response metric_names metric_records matching_records matching_count
  local events health_value health_numeric attempt result pass_reason
  leg=$1
  input_id=$2
  input_url="$API_BASE/p/$PACK/system/inputs/$input_id"

  detail=$(api "$input_url")
  patch=$(printf '%s' "$detail" | jq -ce '.items[0] | .disabled = false')
  api -X PATCH -H 'Content-Type: application/json' --data-binary "$patch" "$input_url" >/dev/null
  enabled_detail=$(api "$input_url")
  if ! printf '%s' "$enabled_detail" | jq -e '.items[0].disabled == false' >/dev/null; then
    printf '::error::Input %s did not remain enabled after PATCH\n' "$input_id" >&2
    result=fail
    events=0
    health_value=unknown
    pass_reason=none
  else
    result=fail
    events=0
    health_value=unknown
    pass_reason=none

    for ((attempt = 0; attempt <= 24; attempt += 1)); do
      metrics_response=$(api "$API_BASE/system/metrics")
      metric_names=$(printf '%s' "$metrics_response" | jq -r '
        [.. | objects
         | (.name // .metric // .metricName // .key) as $metric_name
         | select(($metric_name | type) == "string")
         | select($metric_name | test("in_events|health"; "i"))
         | $metric_name]
        | unique[]
      ')
      while IFS= read -r metric_name; do
        if [[ -n "$metric_name" ]] && ! grep -Fqx "$metric_name" "$METRIC_NAMES_FILE"; then
          printf '%s\n' "$metric_name" >> "$METRIC_NAMES_FILE"
          printf 'edge-gate metric %s\n' "$metric_name"
        fi
      done <<< "$metric_names"

      metric_records=$(printf '%s' "$metrics_response" | jq -c '
        [.. | objects
         | (.name // .metric // .metricName // .key) as $metric_name
         | select(($metric_name | type) == "string")
         | select($metric_name | test("in_events|health"; "i"))
         | {name: $metric_name, value: (.value // .count // .currentValue // .current), dimensions: (.dimensions // .dims // {})}]
      ')
      matching_records=$(printf '%s' "$metric_records" | jq -c --arg id "$input_id" '
        [.[] | select([.dimensions | .. | scalars] | any(. == $id))]
      ')
      matching_count=$(printf '%s' "$matching_records" | jq -r 'length')

      if (( matching_count > 0 )); then
        events=$(printf '%s' "$matching_records" | jq -r '
          [.[] | select(.name | test("in_events"; "i"))
           | (.value | if type == "number" then . elif type == "string" then tonumber? else empty end)]
          | add // 0
        ')
        health_value=$(printf '%s' "$matching_records" | jq -r '
          [.[] | select(.name | test("health"; "i")) | (.value // empty) | tostring][0] // "unknown"
        ')
        health_numeric=$(jq -nr --arg health "$health_value" '
          ($health | tonumber?) as $number
          | if $number == 0 then "yes" else "no" end
        ')

        if (( events > 0 )); then
          result=pass
          pass_reason=events
          break
        fi
        if [[ "$leg" == file && "$health_numeric" == yes ]]; then
          result=pass
          pass_reason=health
          break
        fi
      fi

      if (( attempt < 24 )); then
        sleep 5
      fi
    done
  fi

  if [[ "$leg" == file ]]; then
    printf 'edge-gate file %s pass_reason=%s\n' "$input_id" "$pass_reason"
  fi
  printf 'edge-gate %s %s events=%s health=%s result=%s\n' "$leg" "$input_id" "$events" "$health_value" "$result"
  if [[ "$result" != pass ]]; then
    ANY_LEG_FAILED=1
  fi
}

run_leg ul "$GATE_UL_INPUT"
run_leg file "$GATE_FILE_INPUT"
run_leg exec "$GATE_EXEC_INPUT"

if [[ "$ANY_LEG_FAILED" == 1 ]]; then
  print_logs
  exit 1
fi

GATE_PASSED=1
printf 'edge-gate PASS\n'

