# Recommended Official Plugins (Claude Code)

These official Claude Code plugins complement the AI Agent Solution Architect kit. Install them via Claude Code's plugin system.

For Cursor, browse the Cursor Marketplace. For Codex, use built-in and user skills under `~/.codex/skills/`.

## Highly Recommended

### commit-commands
**Commands:** `/commit`, `/commit-push-pr`, `/clean_gone`

Handles git commit workflows — conventional commit messages, push + PR creation, and stale branch cleanup. Pairs well with the `pre-commit-check.sh` hook from this kit.

### code-review
**Commands:** `/code-review`

Comprehensive code review for pull requests. Covers what the old `/review-pr` command did but with official support and updates.

### superpowers
**Skills:** brainstorming, TDD, systematic debugging, plan writing/execution, code review, git worktrees, and more

A collection of disciplined development workflows. The `post-plan-sync.sh` hook in this kit is designed to work with superpowers' plan mode.

### claude-md-management
**Commands:** `/revise-claude-md`

Audits and improves CLAUDE.md files. Useful for maintaining the project CLAUDE.md you create from the template in this kit.

## Worth Considering

### pyright-lsp
Real-time Python type checking via Pyright. Especially valuable if your project uses strict type annotations.

### frontend-design
Skill for creating polished, production-grade frontend interfaces. Use if you're building web UIs.

### agent-sdk-dev
Tools for building and verifying Claude Agent SDK applications. Use if you're developing AI agents with the Anthropic SDK.

## Installing Plugins

Plugins are managed through Claude Code's settings:

```bash
# In Claude Code, plugins are enabled/disabled in ~/.claude/settings.json
# under the "enabledPlugins" key. Refer to Claude Code documentation
# for the latest installation instructions.
```
