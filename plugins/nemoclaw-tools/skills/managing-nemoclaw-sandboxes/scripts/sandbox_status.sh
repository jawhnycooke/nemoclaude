#!/usr/bin/env bash
# sandbox_status.sh — Quick health check for NemoClaw sandbox
# Runs openclaw nemoclaw status --json and formats the output.
# Exit codes: 0 = healthy, 1 = unhealthy or command failed.

set -euo pipefail

if ! command -v openclaw &>/dev/null; then
    echo "ERROR: openclaw CLI not found in PATH"
    echo "Install NemoClaw first: nemoclaw setup"
    exit 1
fi

echo "=== NemoClaw Sandbox Status ==="
echo ""

STATUS_JSON=$(openclaw nemoclaw status --json 2>&1) || {
    echo "ERROR: Failed to get sandbox status"
    echo "$STATUS_JSON"
    exit 1
}

echo "$STATUS_JSON" | python3 -c "
import json, sys
try:
    data = json.load(sys.stdin)
    print(f\"Sandbox:    {data.get('sandbox', {}).get('state', 'unknown')}\")
    print(f\"Blueprint:  {data.get('blueprint', {}).get('status', 'unknown')}\")
    print(f\"Inference:  {data.get('inference', {}).get('provider', 'unknown')}\")
    print(f\"Model:      {data.get('inference', {}).get('model', 'unknown')}\")

    state = data.get('sandbox', {}).get('state', '')
    if state == 'running':
        print()
        print('Status: HEALTHY')
        sys.exit(0)
    else:
        print()
        print(f'Status: UNHEALTHY (sandbox state: {state})')
        sys.exit(1)
except json.JSONDecodeError:
    print('ERROR: Could not parse status JSON')
    sys.exit(1)
" 2>&1

exit $?
