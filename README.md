# Claude Code Starter Kit

Battle-tested commands, skills, and hooks for Claude Code — extracted from daily use and generalized for any project.

## What's Inside

### Commands (8)

Copy to `~/.claude/commands/` to make them available as `/command-name` in Claude Code.

| Command | What It Does |
|---------|-------------|
| `/feature-dev` | Guided feature development: explore codebase → clarify requirements → design architecture → implement → review |
| `/deslop` | Find and clean AI-generated code patterns (over-commenting, defensive slop, premature abstractions) |
| `/fix-ci` | Read failing CI logs, diagnose the error, apply the minimal fix |
| `/loop-on-ci` | Iterate fix → commit → push → wait → check until CI goes green (max 5 rounds) |
| `/fix-merge-conflicts` | Understand both sides of conflicts, resolve intelligently, validate the build |
| `/copilot-mode-start` | Enter collaborative mode with architecture review and decision checkpoints |
| `/copilot-mode-end` | Exit copilot mode, return to autonomous execution |
| `/weekly-review` | Summarize your commits, PRs, and impact for standup or retro |

### Skills (2)

Copy to `~/.claude/skills/` to make them available for Claude Code to invoke automatically.

| Skill | What It Does |
|-------|-------------|
| `agent-team-orchestration` | Parallel sub-agent orchestration with quality gates and `/deslop` integration |
| `claude-api-specialist` | Claude API/SDK/Agent SDK expert that fetches latest docs at runtime |

### Hooks (4)

Copy to `~/.claude/hooks/` and configure in `settings.json` (see template).

| Hook | Trigger | What It Does |
|------|---------|-------------|
| `auto-format.sh` | After Edit/Write | Runs `ruff` on .py files, `prettier` on .ts/.tsx/.js/.jsx files |
| `capture-session.sh` | Session start | Saves session ID to `/tmp` for easy session forking |
| `pre-commit-check.sh` | Before git commit | Blocks commit if staged .py files import untracked modules + syntax check |
| `post-plan-sync.sh` | After exiting plan mode | Prompts Claude to sync the plan to the project's `.claude/plans/` directory |

### Templates

| Template | What It Does |
|----------|-------------|
| `settings.example.json` | Sensible permission allow/deny lists + hook configuration |
| `CLAUDE.md.template` | Project CLAUDE.md starting point with fill-in sections |
| `gitignore.claude` | Lines to add to your `.gitignore` for Claude Code files |

## Quick Start

```bash
# 1. Clone
git clone https://github.com/casper7995/claude-code-architect-copilot.git
cd claude-code-architect-copilot

# 2. Copy commands
cp commands/*.md ~/.claude/commands/

# 3. Copy skills
cp -r skills/* ~/.claude/skills/

# 4. Copy hooks
cp hooks/*.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh

# 5. Configure hooks in settings.json
# Either merge templates/settings.example.json into your ~/.claude/settings.json
# or copy it as a starting point:
# cp templates/settings.example.json ~/.claude/settings.json
```

For detailed installation instructions, see [INSTALL.md](INSTALL.md).

## Requirements

- [Claude Code](https://claude.com/claude-code) CLI
- For auto-format hook: `ruff` (Python) and/or `prettier` (JS/TS) — hook skips gracefully if not installed
- For CI commands: `gh` CLI authenticated with GitHub
- `jq` for hook JSON parsing

## Recommended Official Plugins

This kit works great alongside these official Claude Code plugins:

- **commit-commands** — `/commit`, `/commit-push-pr`
- **code-review** — `/code-review` for PR reviews
- **superpowers** — brainstorming, TDD, debugging, plan workflows
- **claude-md-management** — `/revise-claude-md`

See [docs/recommended-plugins.md](docs/recommended-plugins.md) for the full list.

## Philosophy

This isn't a framework or a plugin system. It's a curated set of files you copy into your `~/.claude/` directory. Fork it, modify it, delete what you don't need.

Every command, skill, and hook here was extracted from daily production use — nothing theoretical, nothing aspirational.

## License

MIT
