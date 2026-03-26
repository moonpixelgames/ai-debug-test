#!/bin/bash
# Spawn Checker - Diagnostic tool for subagent spawning
# Part of Debug Test project

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RESULTS_DIR="${SCRIPT_DIR}/results"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Create results directory
mkdir -p "$RESULTS_DIR"

echo "🔍 Spawn Diagnostic Tool"
echo "========================="
echo ""

# Initialize results JSON
RESULTS_FILE="${RESULTS_DIR}/spawn-check-${TIMESTAMP}.json"
echo '{"timestamp": "'$(date -Iseconds)'", "checks": {' > "$RESULTS_FILE"

# Check 1: OpenClaw CLI available
echo "Check 1: OpenClaw CLI availability..."
if command -v openclaw &> /dev/null; then
    CLI_VERSION=$(openclaw --version 2>&1 | head -1)
    echo "  ✅ CLI available: $CLI_VERSION"
    echo '"cli_available": true,' >> "$RESULTS_FILE"
else
    echo "  ❌ CLI not found in PATH"
    echo '"cli_available": false,' >> "$RESULTS_FILE"
fi

# Check 2: Gateway status
echo ""
echo "Check 2: Gateway status..."
GATEWAY_STATUS=$(openclaw gateway status 2>&1 || echo "ERROR")
if echo "$GATEWAY_STATUS" | grep -qi "running"; then
    echo "  ✅ Gateway is running"
    echo '"gateway_running": true,' >> "$RESULTS_FILE"
else
    echo "  ⚠️  Gateway status: $GATEWAY_STATUS"
    echo '"gateway_running": false,' >> "$RESULTS_FILE"
fi

# Check 3: Subagent spawn capability
echo ""
echo "Check 3: Subagent spawning capability..."
# Test actual command, not just --help (disable set -e temporarily)
set +e
SPAWN_TEST=$(openclaw subagents list 2>&1)
SPAWN_EXIT=$?
set -e
if echo "$SPAWN_TEST" | grep -qi "unknown command" || [ $SPAWN_EXIT -ne 0 ]; then
    echo "  ❌ 'openclaw subagents' command not available"
    echo "     Output: $SPAWN_TEST"
    echo '"spawn_command_available": false,' >> "$RESULTS_FILE"
    SPAWN_AVAILABLE=false
else
    echo "  ✅ Subagents command available"
    echo '"spawn_command_available": true,' >> "$RESULTS_FILE"
    SPAWN_AVAILABLE=true
fi

# Check 4: Agents list
echo ""
echo "Check 4: Configured agents..."
AGENTS=$(openclaw agents list 2>&1 || echo "ERROR")
echo "  Agents: $AGENTS"

# Finalize JSON
echo '"check_complete": true}}' >> "$RESULTS_FILE"

echo ""
echo "========================="
echo "📋 Results saved to: $RESULTS_FILE"

# Return code based on spawn availability
if [ "$SPAWN_AVAILABLE" = true ]; then
    exit 0
else
    exit 1
fi
