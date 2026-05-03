# Example Skills (Slash Commands)

These are example Claude Code skills for convenient access to settings-protection scripts.

## Installation

Copy these directories to your Claude Code skills location:

```bash
# If your Claude Code structure uses system/.claude/
cp -r example-skills/* system/.claude/skills/

# Or if it uses .claude/ directly
cp -r example-skills/* .claude/skills/
```

## Available Commands

### /approve-settings
Approve current settings.json as verified baseline. Use after reviewing changes.

### /revert-settings  
Revert settings.json to last verified state. Creates backup before reverting.

## Customization

You can modify the `SKILL.md` files to:
- Change command names
- Add custom descriptions
- Adjust script paths if your setup differs

## Notes

- Skills are optional - you can call scripts directly via bash
- Slash commands provide convenient shortcuts
- Customize freely for your workflow
