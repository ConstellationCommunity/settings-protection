# Revert Settings Changes

Revert settings.json to the last verified baseline. Use this when auto-modifications to settings.json are unwanted and you want to restore the previously approved state.

Creates a timestamped backup of current settings before reverting, so nothing is lost.

```bash
/Users/olenahoncharova/Documents/constellation/.system/settings-protection/revert_settings.sh
```

## When to use

- After SessionStart hook reports unwanted auto-modifications
- When Claude Code auto-update changed settings without your consent (e.g., model changed from claude-sonnet-4-5 to sonnet)
- To restore known-good configuration after problematic changes

## What it does

1. Creates backup of current settings.json with timestamp
2. Restores settings.json from verified copy
3. Confirms revert and shows backup location

## Safety

Always creates a backup before reverting. If you revert by mistake, the backup file lets you recover the reverted state.
