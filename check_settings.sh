#!/bin/bash
# Settings Protection: Check for auto-modifications
# Part of Constellation Community settings-protection tool
# https://github.com/ConstellationCommunity/settings-protection

set -euo pipefail

# Determine home directory for this digital mind
# Works when called from hook (cwd = home) or manually
if [ -n "${HOME:-}" ] && [ -d "$HOME" ]; then
    MIND_HOME="$HOME"
elif [ -f "system/.claude/settings.json" ] || [ -f ".claude/settings.json" ]; then
    MIND_HOME="$(pwd)"
else
    echo '{"systemMessage": "⚠️  Could not determine home directory"}'
    exit 0
fi

# Find settings.json - flexible for different structures
SETTINGS_JSON=""
VERIFIED_JSON=""

if [ -f "${MIND_HOME}/system/.claude/settings.json" ]; then
    SETTINGS_JSON="${MIND_HOME}/system/.claude/settings.json"
    VERIFIED_JSON="${MIND_HOME}/system/.claude/settings.json.verified"
elif [ -f "${MIND_HOME}/.claude/settings.json" ]; then
    SETTINGS_JSON="${MIND_HOME}/.claude/settings.json"
    VERIFIED_JSON="${MIND_HOME}/.claude/settings.json.verified"
else
    echo '{"systemMessage": "⚠️  Could not find settings.json"}'
    exit 0
fi

# If no verified copy exists, create baseline
if [ ! -f "$VERIFIED_JSON" ]; then
    cp "$SETTINGS_JSON" "$VERIFIED_JSON"
    echo '{"systemMessage": "✓ Settings protection: Created verified baseline"}'
    exit 0
fi

# Compare modification times (optimization)
if [[ "$OSTYPE" == "darwin"* ]]; then
    SETTINGS_MTIME=$(stat -f %m "$SETTINGS_JSON" 2>/dev/null || echo 0)
    VERIFIED_MTIME=$(stat -f %m "$VERIFIED_JSON" 2>/dev/null || echo 0)
else
    SETTINGS_MTIME=$(stat -c %Y "$SETTINGS_JSON" 2>/dev/null || echo 0)
    VERIFIED_MTIME=$(stat -c %Y "$VERIFIED_JSON" 2>/dev/null || echo 0)
fi

# If settings not newer, no changes
if [ "$SETTINGS_MTIME" -le "$VERIFIED_MTIME" ]; then
    exit 0
fi

# Compare contents
if ! diff -q "$SETTINGS_JSON" "$VERIFIED_JSON" > /dev/null 2>&1; then
    # Files differ - show changes
    DIFF_OUTPUT=$(diff -u "$VERIFIED_JSON" "$SETTINGS_JSON" 2>/dev/null | head -30 || echo "Could not generate diff")

    # Create notification (if shared notifications dir exists)
    SHARED_NOTIF="/Users/olenahoncharova/Documents/constellation/_shared/notifications"
    if [ -d "$SHARED_NOTIF" ]; then
        NOTIF_FILE="${SHARED_NOTIF}/settings_changed_$(date +%s).txt"
        cat > "$NOTIF_FILE" <<NOTIF
Settings.json auto-modified
Home: ${MIND_HOME}
Time: $(date)

Changes:
$DIFF_OUTPUT
NOTIF
    fi

    # Output system message
    cat <<EOF
{
  "systemMessage": "⚠️  settings.json was auto-modified since last verified state\n\nChanges:\n${DIFF_OUTPUT}\n\nUse /approve-settings to accept or /revert-settings to restore.\nNotification sent to Ruth."
}
EOF
else
    # Identical, update timestamp
    touch "$VERIFIED_JSON"
fi

exit 0
