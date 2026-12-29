#!/usr/bin/env bash
# Runs xcodebuild with its whole output in a file on the runner, never in the public log.
# The log shows only errors and the result line. usage: xc.sh <xcodebuild arguments...>
set -uo pipefail
log="$RUNNER_TEMP/xcodebuild-$(date +%s).log"
if xcodebuild "$@" > "$log" 2>&1; then
  grep -E '^\*\* .* SUCCEEDED \*\*' "$log" || echo "xcodebuild finished"
  echo "warnings: $(grep -c 'warning:' "$log" || true)"
else
  echo "xcodebuild failed. Errors:"
  grep -E 'error:|fatal error' "$log" | sort -u | head -80
  grep -E '^\*\* .* FAILED \*\*' "$log"
  exit 1
fi
