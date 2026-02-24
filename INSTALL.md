# Installation Guide

## Prerequisites

- **Claude Code** CLI installed and configured
- **jq** — used by hook scripts to parse JSON (`brew install jq` on macOS)
- **gh** — GitHub CLI, needed for `/fix-ci`, `/loop-on-ci`, `/weekly-review` (`brew install gh`)

Optional (hooks skip gracefully if not installed):
- **ruff** — Python formatter/linter (`pip install ruff`)
- **prettier** — JS/TS formatter (`npm install -g prettier`)

## Step 1: Clone the Repository

```bash
git clone https://github.com/casper7995/claude-code-architect-copilot.git
cd claude-code-architect-copilot
```

## Step 2: Create Directories

If you haven't used Claude Code customizations before:

```bash
mkdir -p ~/.claude/commands ~/.claude/skills ~/.claude/hooks
```

## Step 3: Copy Commands

```bash
cp commands/*.md ~/.claude/commands/
```

Verify: Run Claude Code and type `/feature-dev` — it should appear in autocomplete.

## Step 4: Copy Skills

```bash
cp -r skills/* ~/.claude/skills/
```

Skills are invoked automatically by Claude Code when relevant tasks are detected.

## Step 5: Copy Hooks

```bash
cp hooks/*.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh
```

## Step 6: Configure Hooks in settings.json

Hooks need to be registered in `~/.claude/settings.json`. You have two options:

### Option A: Start from the template

If you don't have a `settings.json` yet:

```bash
cp templates/settings.example.json ~/.claude/settings.json
```

### Option B: Merge into existing settings

If you already have a `settings.json`, add the hooks configuration from `templates/settings.example.json` into your existing file. The key sections to merge are:

```json
{
  "hooks": {
    "SessionStart": [...],
    "PostToolUse": [...],
    "PreToolUse": [...]
  }
}
```

## Step 7: Set Up Project CLAUDE.md (Optional)

For each project you work on, create a CLAUDE.md at the project root:

```bash
cp templates/CLAUDE.md.template /path/to/your/project/CLAUDE.md
```

Then fill in the sections with your project's specifics.

## Step 8: Update .gitignore (Optional)

Add Claude Code entries to your project's `.gitignore`:

```bash
cat templates/gitignore.claude >> /path/to/your/project/.gitignore
```

## Verification

### Commands
```bash
# Start Claude Code in any project directory
claude

# Type /feature-dev — should appear in autocomplete
# Type /deslop — should appear in autocomplete
# Type /fix-ci — should appear in autocomplete
```

### Hooks
```bash
# Edit any .py file in Claude Code — auto-format should trigger
# (Check that ruff is installed: command -v ruff)

# Try to commit — pre-commit check should run
# (Only blocks if staged .py files import untracked modules)
```

### Skills
Skills are invoked automatically by Claude Code when relevant. To test:
- Ask Claude Code to help with a task that has 3+ independent parts — `agent-team-orchestration` should activate
- Ask about Claude API usage — `claude-api-specialist` should activate

## Uninstalling

To remove everything:

```bash
# Remove commands
rm ~/.claude/commands/{feature-dev,deslop,fix-ci,loop-on-ci,fix-merge-conflicts,copilot-mode-start,copilot-mode-end,weekly-review}.md

# Remove skills
rm -r ~/.claude/skills/agent-team-orchestration ~/.claude/skills/claude-api-specialist

# Remove hooks
rm ~/.claude/hooks/{auto-format,capture-session,pre-commit-check,post-plan-sync}.sh

# Remove hook config from ~/.claude/settings.json (manual edit)
```

## Troubleshooting

### Commands don't appear in autocomplete
- Verify files are in `~/.claude/commands/` (not a subdirectory)
- Check file extension is `.md`
- Restart Claude Code

### Hooks don't fire
- Check `~/.claude/settings.json` has valid JSON (use `jq . ~/.claude/settings.json`)
- Verify hook scripts are executable (`chmod +x ~/.claude/hooks/*.sh`)
- Check hook matcher patterns match the settings template

### Auto-format does nothing
- The hook skips silently if `ruff` or `prettier` aren't installed
- Install them: `pip install ruff` / `npm install -g prettier`
- Verify: `command -v ruff` and `command -v npx`
