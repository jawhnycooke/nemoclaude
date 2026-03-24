#!/usr/bin/env bash
# sandbox_status.sh — Quick health check for NemoClaw sandbox
# Usage: bash sandbox_status.sh [sandbox-name]
# Exit codes: 0 = healthy, 1 = unhealthy or command failed.

set -euo pipefail

SANDBOX_NAME="${1:-}"

if ! command -v nemoclaw &>/dev/null; then
    echo "ERROR: nemoclaw CLI not found in PATH"
    echo "Install NemoClaw first: curl -fsSL https://nvidia.com/nemoclaw.sh | bash"
    exit 1
fi

echo "=== NemoClaw Service Status ==="
echo ""

nemoclaw status 2>&1 || {
    echo "ERROR: Failed to get service status"
    exit 1
}

echo ""
echo "=== OpenShell Sandbox Details ==="
echo ""

if command -v openshell &>/dev/null; then
    openshell sandbox list 2>&1 || true

    # Show detailed sandbox info via openshell if a name is given
    if [ -n "$SANDBOX_NAME" ]; then
        echo ""
        echo "=== Sandbox: $SANDBOX_NAME ==="
        echo ""
        openshell sandbox get "$SANDBOX_NAME" 2>&1 || true
    fi
else
    echo "openshell CLI not found — skipping detailed sandbox info"
fi
