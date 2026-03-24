#!/usr/bin/env bash
# preflight_check.sh — Verify host requirements for NemoClaw setup.
# Checks OS, Docker, Node.js, npm, disk space, and RAM.
# Exit codes: 0 = all checks passed, 1 = one or more critical checks failed.

set -euo pipefail

FAIL_COUNT=0

pass() {
    echo "  [PASS] $1"
}

fail() {
    echo "  [FAIL] $1"
    FAIL_COUNT=$((FAIL_COUNT + 1))
}

warn() {
    echo "  [WARN] $1"
}

echo "=== NemoClaw Preflight Check ==="
echo ""

# ── OS Check ──────────────────────────────────────────────────────────────────

echo "Operating System:"
case "$(uname -s)" in
    Linux)
        if [ -f /etc/os-release ]; then
            . /etc/os-release
            echo "  Detected: $PRETTY_NAME"
            if [[ "${ID:-}" == "ubuntu" ]]; then
                pass "Ubuntu detected (preferred)"
            else
                warn "Non-Ubuntu Linux detected. Ubuntu 22.04 LTS+ is recommended."
            fi
        else
            echo "  Detected: Linux (unknown distribution)"
            warn "Could not determine distribution. Ubuntu 22.04 LTS+ is recommended."
        fi
        ;;
    Darwin)
        MACOS_VERSION=$(sw_vers -productVersion 2>/dev/null || echo "unknown")
        echo "  Detected: macOS $MACOS_VERSION"
        warn "macOS is supported via Docker Desktop or Colima. Ubuntu is the primary target."
        ;;
    *)
        echo "  Detected: $(uname -s)"
        fail "Unsupported operating system. NemoClaw requires Linux (Ubuntu 22.04 LTS+) or macOS."
        ;;
esac
echo ""

# ── Docker Check ──────────────────────────────────────────────────────────────

echo "Container Runtime:"
DOCKER_FOUND=false

if command -v docker &>/dev/null; then
    DOCKER_VERSION=$(docker --version 2>/dev/null || echo "unknown")
    echo "  Detected: $DOCKER_VERSION"
    if docker info &>/dev/null 2>&1; then
        pass "Docker is installed and running"
        DOCKER_FOUND=true
    else
        fail "Docker is installed but not running. Start Docker Desktop or run: sudo systemctl start docker"
    fi
elif command -v colima &>/dev/null; then
    COLIMA_VERSION=$(colima version 2>/dev/null || echo "unknown")
    echo "  Detected: Colima $COLIMA_VERSION"
    if colima status &>/dev/null 2>&1; then
        pass "Colima is installed and running"
        DOCKER_FOUND=true
    else
        fail "Colima is installed but not running. Start with: colima start"
    fi
else
    fail "No container runtime found. Install Docker Engine, Docker Desktop, or Colima."
fi
echo ""

# ── Node.js Check ─────────────────────────────────────────────────────────────

echo "Node.js:"
if command -v node &>/dev/null; then
    NODE_VERSION_RAW=$(node --version 2>/dev/null)
    NODE_MAJOR=$(echo "$NODE_VERSION_RAW" | sed 's/^v//' | cut -d. -f1)
    echo "  Detected: $NODE_VERSION_RAW"
    if [ "$NODE_MAJOR" -ge 20 ] 2>/dev/null; then
        pass "Node.js >= 20"
    else
        fail "Node.js $NODE_VERSION_RAW is too old. Version 20+ is required. Install via nvm or nodesource."
    fi
else
    fail "Node.js not found. Version 20+ is required."
fi
echo ""

# ── npm Check ─────────────────────────────────────────────────────────────────

echo "npm:"
if command -v npm &>/dev/null; then
    NPM_VERSION_RAW=$(npm --version 2>/dev/null)
    NPM_MAJOR=$(echo "$NPM_VERSION_RAW" | cut -d. -f1)
    echo "  Detected: v$NPM_VERSION_RAW"
    if [ "$NPM_MAJOR" -ge 10 ] 2>/dev/null; then
        pass "npm >= 10"
    else
        fail "npm $NPM_VERSION_RAW is too old. Version 10+ is required."
    fi
else
    fail "npm not found. Version 10+ is required."
fi
echo ""

# ── Disk Space Check ──────────────────────────────────────────────────────────

echo "Disk Space:"
REQUIRED_GB=20
case "$(uname -s)" in
    Darwin)
        # macOS df reports 512-byte blocks by default; use -g for GB
        AVAILABLE_GB=$(df -g / | awk 'NR==2 {print $4}')
        ;;
    *)
        # Linux: use df -BG for gigabyte blocks
        AVAILABLE_GB=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')
        ;;
esac

echo "  Available: ${AVAILABLE_GB}GB"
if [ "$AVAILABLE_GB" -ge "$REQUIRED_GB" ] 2>/dev/null; then
    pass "At least ${REQUIRED_GB}GB free disk space"
else
    fail "Insufficient disk space. ${REQUIRED_GB}GB required, ${AVAILABLE_GB}GB available."
fi
echo ""

# ── RAM Check ─────────────────────────────────────────────────────────────────

echo "Memory:"
REQUIRED_MB=8192
case "$(uname -s)" in
    Darwin)
        TOTAL_BYTES=$(sysctl -n hw.memsize 2>/dev/null || echo 0)
        TOTAL_MB=$((TOTAL_BYTES / 1024 / 1024))
        ;;
    *)
        TOTAL_MB=$(awk '/MemTotal/ {printf "%d", $2 / 1024}' /proc/meminfo 2>/dev/null || echo 0)
        ;;
esac

TOTAL_GB=$(( (TOTAL_MB + 512) / 1024 ))
echo "  Detected: ${TOTAL_GB}GB RAM"
if [ "$TOTAL_MB" -ge "$REQUIRED_MB" ] 2>/dev/null; then
    pass "RAM >= 8GB"
else
    fail "Insufficient RAM. 8GB required, ${TOTAL_GB}GB detected."
fi
echo ""

# ── Summary ───────────────────────────────────────────────────────────────────

echo "=== Summary ==="
if [ "$FAIL_COUNT" -eq 0 ]; then
    echo "  All checks passed. Ready to run: nemoclaw onboard"
    exit 0
else
    echo "  $FAIL_COUNT check(s) failed. Resolve the issues above before running setup."
    exit 1
fi
