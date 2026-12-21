#!/usr/bin/env bash
# osquery: one live event from the results log. The capture outlasts the Source's 60-second scan interval.
# shellcheck source-path=SCRIPTDIR source=lib.sh
. "$(dirname "$0")/lib.sh"

expect_file_event vct_in_macos_file_osquery /var/log/osquery/osqueryd.results.log macos_json_files 80
