# Installation Guide

Choose your agent below. You can install on one platform or sync the same kit across Claude Code, Cursor, and Codex.

## Prerequisites

- **Claude Code**, **Cursor**, or **Codex** CLI installed
- **gh** — GitHub CLI for `/fix-ci`, `/loop-on-ci`, `/weekly-review` (`brew install gh`)

Claude Code hooks additionally need:
- **jq** (`brew install jq`)
- Optional: **ruff**, **prettier** (hooks skip gracefully if missing)

## Step 1: Clone

```bash
git clone https://github.com/casper7995/ai-agent-solution-architect.git
cd ai-agent-solution-architect
```

---

## Claude Code

### Directories

```bash
mkdir -p ~/.claude/commands ~/.claude/skills ~/.claude/hooks
```

### Install

```bash
cp commands/*.md ~/.claude/commands/
cp -r skills/* ~/.claude/skills/
cp hooks/*.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh
```

### Hooks

Merge `templates/settings.example.json` into `~/.claude/settings.json`, or copy it if you do not have one yet.

### Project memory

```bash
cp templates/CLAUDE.md.template /path/to/your/project/CLAUDE.md
```

### Verify

Start Claude Code and confirm `/feature-dev` and `/deslop` appear in autocomplete.

---

## Cursor

### Directories

```bash
mkdir -p ~/.cursor/commands ~/.cursor/skills
```

### Install

```bash
cp commands/*.md ~/.cursor/commands/
cp -r skills/* ~/.cursor/skills/
```

Commands appear as slash commands in Cursor chat. Skills are available under Settings → Rules, Skills, Subagents → User.

### Project memory

```bash
cp templates/AGENTS.md.template /path/to/your/project/AGENTS.md
```

Optional: add rules from templates into `.cursor/rules/` for project-specific guidance.

### Hooks

Cursor supports hooks via `~/.cursor/hooks.json`. The shell scripts in `hooks/` are written for Claude Code's hook format; adapt matchers if you wire them into Cursor.

### Verify

Open Cursor, type `/feature-dev` in chat, and confirm the command is recognized.

---

## Codex

Codex uses **skills** rather than separate slash-command files. Install skill folders and invoke workflows by name or natural language.

### Directories

```bash
mkdir -p ~/.codex/skills
```

### Install skills

```bash
cp -r skills/* ~/.codex/skills/
```

### Commands as skills

Codex does not use `~/.codex/commands/`. Copy command workflows into skills if you want them discoverable:

```bash
for f in commands/*.md; do
  name=$(basename "$f" .md)
  mkdir -p ~/.codex/skills/"$name"
  cp "$f" ~/.codex/skills/"$name"/SKILL.md
done
```

Adjust frontmatter per [Codex skills docs](https://developers.openai.com/codex) if needed.

### Project memory

```bash
cp templates/AGENTS.md.template /path/to/your/project/AGENTS.md
```

### Verify

Run `codex` and ask for a task that matches `agent-team-orchestration` or `/deslop`-style cleanup.

---

## Optional (all platforms)

Add agent-local ignore patterns to project `.gitignore`:

```bash
cat templates/gitignore.claude >> /path/to/your/project/.gitignore
```

## Uninstalling (Claude Code example)

```bash
rm ~/.claude/commands/{feature-dev,deslop,fix-ci,loop-on-ci,fix-merge-conflicts,copilot-mode-start,copilot-mode-end,weekly-review}.md
rm -r ~/.claude/skills/agent-team-orchestration ~/.claude/skills/claude-api-specialist
rm ~/.claude/hooks/{auto-format,capture-session,pre-commit-check,post-plan-sync}.sh
```

Remove equivalent paths under `~/.cursor/` or `~/.codex/` if you installed there.

## Troubleshooting

### Commands do not appear
- Confirm files are in the correct platform directory (see table in README)
- Restart the agent / reload the window (Cursor)
- Check file extension is `.md`

### Hooks do not fire (Claude Code)
- Validate JSON: `jq . ~/.claude/settings.json`
- Ensure scripts are executable: `chmod +x ~/.claude/hooks/*.sh`
