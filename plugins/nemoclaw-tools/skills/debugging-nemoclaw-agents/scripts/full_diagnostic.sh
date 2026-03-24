#!/usr/bin/env bash
# full_diagnostic.sh — Run host-side NemoClaw diagnostics in one pass.
# Usage: bash full_diagnostic.sh [sandbox-name]
# Exit codes: 0 = all checks passed, 1 = one or more checks failed.

set -euo pipefail

SANDBOX_NAME="${1:-default}"
PASSED=0
FAILED=0
FAILURES=()

divider() {
    echo ""
    echo "================================================================"
    echo ""
}

record_pass() {
    PASSED=$((PASSED + 1))
    echo "  Result: PASS"
}

record_fail() {
    local msg="$1"
    FAILED=$((FAILED + 1))
    FAILURES+=("$msg")
    echo "  Result: FAIL — $msg"
}

# -------------------------------------------------------------------
# Pre-flight: verify required CLIs
# -------------------------------------------------------------------
echo "=== NemoClaw Full Diagnostic ==="
echo "Sandbox: $SANDBOX_NAME"
echo "Date:    $(date '+%Y-%m-%d %H:%M:%S')"
divider

for cmd in openclaw openshell; do
    if ! command -v "$cmd" &>/dev/null; then
        echo "ERROR: $cmd CLI not found in PATH"
        echo "Run 'nemoclaw setup' to install dependencies."
        exit 1
    fi
done

# -------------------------------------------------------------------
# Check 1: Sandbox status
# -------------------------------------------------------------------
echo "[1/3] Sandbox Status"
echo ""

STATUS_JSON=$(openclaw nemoclaw status --json 2>&1) || {
    record_fail "Could not retrieve sandbox status. Is the sandbox running?"
    STATUS_JSON=""
}

if [ -n "$STATUS_JSON" ]; then
    echo "$STATUS_JSON" | python3 -c "
import json, sys

try:
    data = json.load(sys.stdin)
    sandbox_state = data.get('sandbox', {}).get('state', 'unknown')
    blueprint_status = data.get('blueprint', {}).get('status', 'unknown')
    provider = data.get('inference', {}).get('provider', 'unknown')
    model = data.get('inference', {}).get('model', 'unknown')

    print(f'  Sandbox:    {sandbox_state}')
    print(f'  Blueprint:  {blueprint_status}')
    print(f'  Inference:  {provider}')
    print(f'  Model:      {model}')

    issues = []
    if sandbox_state != 'running':
        issues.append(f'sandbox state is {sandbox_state}')
    if blueprint_status not in ('success', 'running'):
        issues.append(f'blueprint status is {blueprint_status}')
    if provider == 'unknown':
        issues.append('inference provider not configured')

    if issues:
        print(f'  FAIL: {'; '.join(issues)}')
        sys.exit(1)
    else:
        print('  PASS')
        sys.exit(0)
except json.JSONDecodeError:
    print('  FAIL: could not parse status JSON')
    sys.exit(1)
" 2>&1 && record_pass || record_fail "Sandbox status check found issues (see above)"
fi

divider

# -------------------------------------------------------------------
# Check 2: Active policy
# -------------------------------------------------------------------
echo "[2/3] Active Policy for '$SANDBOX_NAME'"
echo ""

POLICY_OUTPUT=$(openshell policy get "$SANDBOX_NAME" 2>&1) || {
    record_fail "Could not retrieve policy for sandbox '$SANDBOX_NAME'."
    POLICY_OUTPUT=""
}

if [ -n "$POLICY_OUTPUT" ]; then
    echo "$POLICY_OUTPUT" | head -30
    if echo "$POLICY_OUTPUT" | grep -qi "error\|not found\|denied"; then
        record_fail "Policy output contains errors (see above)"
    else
        record_pass
    fi
fi

divider

# -------------------------------------------------------------------
# Check 3: Recent logs
# -------------------------------------------------------------------
echo "[3/3] Last 20 Log Lines"
echo ""

LOG_OUTPUT=$(openclaw nemoclaw logs --lines 20 2>&1) || {
    record_fail "Could not retrieve logs. Sandbox may not be running."
    LOG_OUTPUT=""
}

if [ -n "$LOG_OUTPUT" ]; then
    echo "$LOG_OUTPUT"
    if echo "$LOG_OUTPUT" | grep -qi "error\|panic\|fatal\|exception"; then
        record_fail "Errors detected in recent log output (see above)"
    else
        record_pass
    fi
fi

divider

# -------------------------------------------------------------------
# Summary
# -------------------------------------------------------------------
echo "=== Diagnostic Summary ==="
echo ""
echo "  Passed: $PASSED"
echo "  Failed: $FAILED"

if [ "$FAILED" -gt 0 ]; then
    echo ""
    echo "  Failures:"
    for f in "${FAILURES[@]}"; do
        echo "    - $f"
    done
    echo ""
    echo "  Suggested next steps:"
    echo "    1. If the sandbox is not running: openclaw nemoclaw launch"
    echo "    2. If the policy is missing or wrong: openshell policy set $SANDBOX_NAME --policy <file> --wait"
    echo "    3. If logs show errors: connect to the sandbox and run 'openclaw plugins doctor'"
    echo "    4. See reference/common-errors.md for a table of known issues and fixes."
    exit 1
else
    echo ""
    echo "  All host-side checks passed."
    echo "  To continue debugging inside the sandbox: nemoclaw $SANDBOX_NAME connect"
    exit 0
fi
