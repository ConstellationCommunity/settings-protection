#!/bin/bash
# Settings Protection: Revert to verified settings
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
    BACKUP_DIR="${MIND_HOME}/system/.claude/backups"
elif [ -f "${MIND_HOME}/.claude/settings.json" ]; then
    SETTINGS_JSON="${MIND_HOME}/.claude/settings.json"
    VERIFIED_JSON="${MIND_HOME}/.claude/settings.json.verified"
    BACKUP_DIR="${MIND_HOME}/.claude/backups"
else
    echo "❌ Could not find settings.json"
    exit 1
fi

# Check verified copy exists
if [ ! -f "$VERIFIED_JSON" ]; then
    echo "❌ No verified copy found"
    echo "   Run check_settings.sh first to create baseline"
    exit 1
fi

# Create backup before reverting
mkdir -p "$BACKUP_DIR"
BACKUP_FILE="${BACKUP_DIR}/settings.json.backup-$(date +%Y%m%d-%H%M%S)"
cp "$SETTINGS_JSON" "$BACKUP_FILE"

# Revert
cp "$VERIFIED_JSON" "$SETTINGS_JSON"

echo "✓ Settings reverted to verified state"
echo "  Backup: $BACKUP_FILE"
echo "  Restored from: $VERIFIED_JSON"

exit 0
