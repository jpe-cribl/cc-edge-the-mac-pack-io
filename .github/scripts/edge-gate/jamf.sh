#!/usr/bin/env bash
# Jamf Pro: one live event from jamf.log. The capture outlasts the Source's 60-second scan interval.
# shellcheck source-path=SCRIPTDIR source=lib.sh
. "$(dirname "$0")/lib.sh"

expect_file_event vct_in_macos_file_jamf_pro /var/log/jamf.log macos_agent_text_files 80
