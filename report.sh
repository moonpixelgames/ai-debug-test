#!/bin/bash
# Report Generator - Create diagnostic report
# Part of Debug Test project

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RESULTS_DIR="${SCRIPT_DIR}/results"

echo "📊 Report Generator"
echo "===================="
echo ""

# Find latest results
LATEST_RESULTS=$(ls -t "${RESULTS_DIR}"/spawn-check-*.json 2>/dev/null | head -1)

if [ -z "$LATEST_RESULTS" ]; then
    echo "⚠️  No results found. Run spawn-check.sh first."
    exit 1
fi

echo "Processing: $LATEST_RESULTS"
echo ""

# Parse and display results
echo "═══════════════════════════════════════════"
echo "       SPAWN DIAGNOSTIC REPORT"
echo "═══════════════════════════════════════════"
echo ""

cat "$LATEST_RESULTS" | while read -r line; do
    echo "$line"
done

echo ""
echo "───────────────────────────────────────────"
echo "RECOMMENDATIONS:"
echo "───────────────────────────────────────────"

# Check for issues and provide recommendations
if grep -q '"spawn_command_available": false' "$LATEST_RESULTS"; then
    echo ""
    echo "❌ Issue: Subagent spawning not available"
    echo ""
    echo "Possible causes:"
    echo "  1. The 'sessions_spawn' tool may only be available within"
    echo "     the agent runtime, not via CLI"
    echo "  2. Subagent spawning may require gateway connection"
    echo "  3. Feature may require specific OpenClaw version"
    echo ""
    echo "Suggested actions:"
    echo "  • Verify OpenClaw version supports subagent spawning"
    echo "  • Check if spawning is available via API/gateway RPC"
    echo "  • Review OpenClaw documentation for subagent usage"
fi

if grep -q '"gateway_running": false' "$LATEST_RESULTS"; then
    echo ""
    echo "⚠️  Warning: Gateway not running"
    echo "  • Start gateway with: openclaw gateway start"
fi

echo ""
echo "═══════════════════════════════════════════"
echo "Report generated: $(date)"
echo "═══════════════════════════════════════════"
