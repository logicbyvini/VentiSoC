#!/usr/bin/env bash
# =============================================================================
# run_tool.sh - batch tool launcher with license-checkout retry (BE-17)
#   usage: run_tool.sh <log> <tool> [args...]
# Runs <tool> with stdin from /dev/null and a 2 h timeout, output to <log>.
# The licenses come from a shared network server (LM_LICENSE_FILE); a busy
# feature makes the shell exit at start-up ("Unable to get shell start-up
# license keys"). Such runs are retried up to 3 times, 60 s apart; any other
# outcome is returned unchanged.
# =============================================================================
log="$1"; shift
for attempt in 1 2 3; do
  timeout 7200 "$@" < /dev/null > "$log" 2>&1
  rc=$?
  if grep -qE "Unable to get shell start-up license|Unable to checkout|Failed to check out|license.*(not available|unavailable)" "$log"; then
    echo "run_tool: license checkout failed for '$1' (attempt $attempt/3), retrying in 60 s" >&2
    cp "$log" "$log.license_fail.$attempt"
    sleep 60
    continue
  fi
  exit $rc
done
echo "run_tool: license still unavailable after 3 attempts" >&2
exit 2
