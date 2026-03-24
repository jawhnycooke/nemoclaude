#!/usr/bin/env bash
# full_diagnostic.sh — Run host-side NemoClaw diagnostics in one pass.
# Usage: bash full_diagnostic.sh [sandbox-name]
# Exit codes: 0 = all checks passed, 1 = one or more checks failed.

set -euo pipefail

SANDBOX_NAME="${1:-nemoclaw}"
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

for cmd in nemoclaw openshell; do
    if ! command -v "$cmd" &>/dev/null; then
        echo "ERROR: $cmd CLI not found in PATH"
        echo "Run 'nemoclaw onboard' to install dependencies."
        exit 1
    fi
done

# -------------------------------------------------------------------
# Check 1: Sandbox status
# -------------------------------------------------------------------
echo "[1/4] Sandbox Status"
echo ""

SANDBOX_OUTPUT=$(openshell sandbox get "$SANDBOX_NAME" 2>&1) || {
    record_fail "Could not retrieve sandbox '$SANDBOX_NAME'. Is it created?"
    SANDBOX_OUTPUT=""
}

if [ -n "$SANDBOX_OUTPUT" ]; then
    # Extract phase from output
    PHASE=$(echo "$SANDBOX_OUTPUT" | grep -i "Phase:" | head -1 | sed 's/.*Phase:[[:space:]]*//' | tr -d '[:cntrl:]')
    echo "  Phase: ${PHASE:-unknown}"

    if [[ "$PHASE" == *"Ready"* ]]; then
        record_pass
    else
        record_fail "Sandbox phase is '$PHASE' (expected 'Ready')"
    fi
fi

divider

# -------------------------------------------------------------------
# Check 2: Inference configuration
# -------------------------------------------------------------------
echo "[2/4] Inference Configuration"
echo ""

INFERENCE_OUTPUT=$(openshell inference get 2>&1) || {
    record_fail "Could not retrieve inference configuration."
    INFERENCE_OUTPUT=""
}

if [ -n "$INFERENCE_OUTPUT" ]; then
    echo "$INFERENCE_OUTPUT" | head -10
    if echo "$INFERENCE_OUTPUT" | grep -qi "provider"; then
        record_pass
    else
        record_fail "Inference provider not configured"
    fi
fi

divider

# -------------------------------------------------------------------
# Check 3: Active policy
# -------------------------------------------------------------------
echo "[3/4] Active Policy for '$SANDBOX_NAME'"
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
# Check 4: Recent logs
# -------------------------------------------------------------------
echo "[4/4] Last 20 Log Lines"
echo ""

LOG_OUTPUT=$(openshell logs "$SANDBOX_NAME" -n 20 2>&1) || {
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
    echo "    1. If the sandbox is not running: nemoclaw onboard (or openshell sandbox create)"
    echo "    2. If the policy is missing or wrong: openshell policy set $SANDBOX_NAME --policy <file> --wait"
    echo "    3. If logs show errors: connect to the sandbox and run 'openclaw plugins doctor'"
    echo "    4. Run 'nemoclaw debug' for a full diagnostic tarball."
    echo "    5. See reference/common-errors.md for a table of known issues and fixes."
    exit 1
else
    echo ""
    echo "  All host-side checks passed."
    echo "  To continue debugging inside the sandbox: nemoclaw $SANDBOX_NAME connect"
    exit 0
fi
