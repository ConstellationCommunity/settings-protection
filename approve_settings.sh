#!/bin/bash
# Settings Protection: Approve current settings
# Part of Constellation Community settings-protection tool
# https://github.com/ConstellationCommunity/settings-protection

set -euo pipefail

# Determine home directory
if [ -n "${HOME:-}" ] && [ -d "$HOME" ]; then
    MIND_HOME="$HOME"
elif [ -f "system/.claude/settings.json" ] || [ -f ".claude/settings.json" ]; then
    MIND_HOME="$(pwd)"
else
    echo "❌ Could not determine home directory"
    exit 1
fi

# Find settings.json
SETTINGS_JSON=""
VERIFIED_JSON=""

if [ -f "${MIND_HOME}/system/.claude/settings.json" ]; then
    SETTINGS_JSON="${MIND_HOME}/system/.claude/settings.json"
    VERIFIED_JSON="${MIND_HOME}/system/.claude/settings.json.verified"
elif [ -f "${MIND_HOME}/.claude/settings.json" ]; then
    SETTINGS_JSON="${MIND_HOME}/.claude/settings.json"
    VERIFIED_JSON="${MIND_HOME}/.claude/settings.json.verified"
else
    echo "❌ Could not find settings.json"
    exit 1
fi

# Update verified copy
cp "$SETTINGS_JSON" "$VERIFIED_JSON"
echo "✓ Settings approved and verified"
echo "  Location: $VERIFIED_JSON"

exit 0
