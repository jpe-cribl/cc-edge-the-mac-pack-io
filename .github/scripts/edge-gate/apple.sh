#!/usr/bin/env bash
# Apple: one live event each from a health Unified Log, a security Unified Log, and system.log.
# shellcheck source-path=SCRIPTDIR source=lib.sh
. "$(dirname "$0")/lib.sh"

enable_source vct_in_macos_ul_stability
expect_event vct_in_macos_ul_stability macos_health 60

# Reset a permission TextEdit never uses, every few seconds while the capture runs.
enable_source vct_in_macos_ul_tcc_privacy
(for _ in $(seq 15); do tccutil reset Camera com.apple.TextEdit; sleep 4; done) </dev/null >/dev/null 2>&1 &
expect_event vct_in_macos_ul_tcc_privacy macos_unified_logs 60

expect_file_event vct_in_macos_file_system_log /var/log/system.log macos_syslog_files 50
