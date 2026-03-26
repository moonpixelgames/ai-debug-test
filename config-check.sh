#!/bin/bash
# Config Checker - Validate OpenClaw configuration for spawning
# Part of Debug Test project

set -e

echo "⚙️  Configuration Validator"
echo "============================"
echo ""

# Check gateway config
echo "Gateway Configuration:"
if openclaw config get gateway.remote.url 2>/dev/null; then
    echo "  ✅ Remote URL configured"
else
    echo "  ⚠️  No remote URL set"
fi

if openclaw config get gateway.port 2>/dev/null; then
    echo "  ✅ Gateway port configured"
else
    echo "  ℹ️  Using default port"
fi

echo ""
echo "Agent Configuration:"
if openclaw agents list --json 2>/dev/null | head -20; then
    echo "  ✅ Agents configured"
else
    echo "  ℹ️  No additional agents"
fi

echo ""
echo "Environment:"
echo "  OPENCLAW_STATE_DIR: ${OPENCLAW_STATE_DIR:-'not set'}"
echo "  OPENCLAW_CONFIG_PATH: ${OPENCLAW_CONFIG_PATH:-'not set'}"

echo ""
echo "✅ Configuration check complete"
