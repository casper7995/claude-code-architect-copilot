# MCP Servers & Skills Setup Guide

Complete guide for configuring Model Context Protocol (MCP) servers and Skills in Claude Code for enhanced AI assistant capabilities.

---

## Table of Contents

1. [Overview](#overview)
2. [MCP Server Configuration](#mcp-server-configuration)
3. [Skills Configuration](#skills-configuration)
4. [OAuth Authentication](#oauth-authentication)
5. [Integration with Agents](#integration-with-agents)
6. [Troubleshooting](#troubleshooting)
7. [Quick Reference](#quick-reference)

---

## Overview

### What is MCP?

**Model Context Protocol (MCP)** is an open standard that enables AI assistants like Claude to interact with external services, databases, and tools. It provides a standardized way for LLMs to access data sources and execute actions.

### Architecture

```
┌─────────────────────────────────────────────────────────┐
│  Claude Code (AI Assistant)                             │
│  ├─ Uses MCP tools for external integrations           │
│  ├─ Activates Skills based on context                  │
│  └─ Routes requests through specialized agents         │
└─────────────────────────────────────────────────────────┘
                          ↓ MCP Protocol
┌─────────────────────────────────────────────────────────┐
│  MCP Servers (External Services)                        │
│  ├─ Vercel    → Deployment management                  │
│  ├─ Supabase  → Database operations                    │
│  ├─ HuggingFace → Model/dataset discovery              │
│  ├─ GitHub    → Repository management                  │
│  └─ Notion    → Workspace access                       │
└─────────────────────────────────────────────────────────┘
```

### Scopes Hierarchy

MCP servers can be configured at different scopes with the following priority:

1. **Local** (highest priority) - Project-specific, personal
2. **Project** - Shared with team via git
3. **User** (global) - Personal, across all projects
4. **Enterprise** - Managed by organization

---

## MCP Server Configuration

### Currently Configured Servers

| Server | URL | Authentication | Scope | Purpose |
|--------|-----|----------------|-------|---------|
| **Vercel** | `https://mcp.vercel.com` | OAuth 2.0 | User | Deploy management, project access, docs search |
| **Supabase** | `https://mcp.supabase.com/mcp` | OAuth 2.1 | User | Database queries, project management |
| **HuggingFace** | `https://huggingface.co/mcp` | OAuth | User | Model/dataset discovery, ML workflows |
| **Notion** | `https://mcp.notion.com/mcp` | OAuth | User | Workspace access, page management |
| **GitHub** | `https://api.githubcopilot.com/mcp/` | OAuth | User | Repository management, PR/issue tools |
| **Filesystem** | Local | None | User | Local file operations |
| **Fetch** | HTTP | None | User | Web content retrieval |
| **Memory Bank** | Local | None | User | Session memory and context |
| **Puppeteer** | Local | None | User | Browser automation |
| **Context7** | HTTP | None | User | Up-to-date library documentation |
| **Sequential Thinking** | Local | None | User | Structured reasoning tool |

### Adding New MCP Servers

#### User Scope (Global - Recommended for Personal Tools)

```bash
# Basic syntax
claude mcp add --transport http <name> <url> --scope user

# Examples
claude mcp add --transport http vercel https://mcp.vercel.com --scope user
claude mcp add --transport http supabase https://mcp.supabase.com/mcp --scope user
claude mcp add --transport http huggingface https://huggingface.co/mcp --scope user
```

**Stored in:** `~/.claude.json`

#### Project Scope (Team Shared)

```bash
# Add to project (committed to git)
claude mcp add --transport http team-api https://internal.api.com --scope project
```

**Stored in:** `.mcp.json` (in project root)

### Managing MCP Servers

```bash
# List all configured servers
claude mcp list

# Get details for a specific server
claude mcp get vercel

# Remove a server
claude mcp remove vercel

# Reset project-level approval choices
claude mcp reset-project-choices
```

### Configuration File Structure

**User Config:** `~/.claude.json`

```json
{
  "mcpServers": {
    "vercel": {
      "type": "http",
      "url": "https://mcp.vercel.com"
    },
    "supabase": {
      "type": "http",
      "url": "https://mcp.supabase.com/mcp"
    },
    "huggingface": {
      "type": "http",
      "url": "https://huggingface.co/mcp"
    }
  }
}
```

---

## Skills Configuration

### What are Skills?

**Skills** are reusable knowledge modules that Claude activates automatically based on context. Unlike slash commands (which require explicit invocation), skills work in the background.

### Current Skills

| Skill | Location | Purpose | Trigger Keywords |
|-------|----------|---------|------------------|
| **huggingface-ml** | `~/.claude/skills/huggingface-ml/` | HuggingFace Hub integration | "HuggingFace", "model download", "dataset", "transformers" |

### Creating a New Skill

#### 1. Create Skill Directory

```bash
# Personal skill (global)
mkdir -p ~/.claude/skills/my-skill

# Project skill (team shared)
mkdir -p .claude/skills/team-skill
```

#### 2. Create SKILL.md File

**Template:**

```markdown
---
name: skill-name
description: Brief description of what this skill does and when to use it (max 1024 chars)
allowed-tools: Read, Grep, Glob, Bash  # Optional - restrict tool access
---

# Skill Title

## Instructions
Step-by-step guidance for Claude on how to use this skill.

## Examples
Concrete examples of using the skill.

## Best Practices
Guidelines for effective use.
```

**Example: HuggingFace ML Skill**

Location: `~/.claude/skills/huggingface-ml/SKILL.md`

```markdown
---
name: huggingface-ml
description: Interact with HuggingFace Hub for model discovery, dataset operations, and ML workflows. Use when working with pretrained models, transformers, datasets, or model cards.
allowed-tools: Read, Write, Bash, Grep
---

# HuggingFace ML Integration

## Quick Setup
\`\`\`bash
pip install huggingface-hub transformers datasets
huggingface-cli login
\`\`\`

## Common Operations
[Examples of model discovery, dataset loading, inference pipelines]

## Best Practices
[Guidelines for model selection, caching, authentication]
```

### How Skills Work

1. **Auto-activation**: Claude scans the `description` field to determine relevance
2. **Context-based**: Activated when keywords or concepts match user's request
3. **No explicit invocation**: Works transparently in the background
4. **Tool restrictions**: Optional `allowed-tools` limits what the skill can do

---

## OAuth Authentication

### Setup Process

All OAuth-based MCP servers (Vercel, Supabase, HuggingFace, GitHub, Notion) require one-time browser authentication.

#### Step 1: Trigger Authentication

Inside Claude Code:

```
/mcp
```

#### Step 2: Select Server

Navigate to the server you want to authenticate (e.g., Vercel).

#### Step 3: Follow Browser Flow

1. Claude Code opens your default browser
2. Log in to the service (e.g., Vercel)
3. Authorize Claude Code access
4. Browser redirects back with success message

#### Step 4: Verify Connection

```bash
claude mcp list
# Look for "✓ Connected" next to the server name
```

### Token Management

- **Storage**: Tokens stored securely in system keychain
- **Auto-refresh**: OAuth tokens automatically refreshed before expiration
- **Re-authentication**: If you see "OAuth authentication required", run `/mcp` again

### Troubleshooting OAuth

**Problem:** "OAuth authentication failed"

**Solutions:**
1. Check browser blocked the popup window
2. Ensure you're logged into the service (e.g., Vercel.com)
3. Clear browser cookies and try again
4. Check firewall/proxy settings

**Problem:** "Token expired" errors

**Solutions:**
1. Run `/mcp` to re-authenticate
2. Check system time is correct (OAuth uses timestamps)

---

## Integration with Agents

### How MCP Servers Work with Agents

Agents in Claude Code can declare which MCP tools they want to use:

```yaml
# Example: databricks-agent.md
---
name: databricks-agent
description: Expert on Databricks platform...
tools:
  - mcp__databricks-functions
  - mcp__context7__get-library-docs
---
```

### Agent + MCP + Skill Workflow

```
User Request: "Search for a BERT model on HuggingFace"
      ↓
1. Claude identifies keywords → Activates huggingface-ml skill
      ↓
2. Skill provides context about HuggingFace operations
      ↓
3. Claude uses HuggingFace MCP server to search models
      ↓
4. Results returned to user with skill-guided formatting
```

### Plugin Integration

The `claude-code-architect-copilot` plugin architecture includes:

- **Agents**: Specialized subagents (databricks-agent, ml-agent, etc.)
- **Commands**: Slash commands for workflows (/review-pr, /commit)
- **Skills**: Domain knowledge (mlflow-deployment, python-ml-datascience)

**All work together:**
- Agents use MCP servers for external data
- Commands orchestrate multi-step workflows
- Skills provide domain expertise

---

## Troubleshooting

### MCP Servers Not Appearing

**Check configuration:**
```bash
claude mcp list
```

**Verify file permissions:**
```bash
ls -la ~/.claude.json
# Should be readable
```

**Check for typos:**
```bash
cat ~/.claude.json | python3 -m json.tool
# Should parse without errors
```

### Skills Not Activating

**Verify skill file exists:**
```bash
ls ~/.claude/skills/*/SKILL.md
```

**Check YAML syntax:**
```yaml
---
name: skill-name  # lowercase, hyphens only
description: Must end with period.
---
# Content must have opening and closing ---
```

**Make description specific:**
- ❌ Bad: "Helpful for working with data"
- ✅ Good: "Data analysis with pandas, numpy for exploratory data analysis (EDA), statistical tests, and visualizations. Use when analyzing CSV, Excel files, or performing data transformations."

### Permission Issues

**MCP tools blocked:**
```bash
# Open permissions interface
/permissions

# Add allow rule for specific MCP tool
# Example: mcp__github__*
```

**Reset project choices:**
```bash
claude mcp reset-project-choices
```

---

## Quick Reference

### Essential Commands

```bash
# MCP Management
claude mcp list                                    # List all servers
claude mcp add --transport http <name> <url> --scope user  # Add global server
claude mcp get <name>                              # Get server details
claude mcp remove <name>                           # Remove server

# In Claude Code
/mcp                                               # Authenticate OAuth servers
/permissions                                       # Manage tool permissions

# Skills
mkdir -p ~/.claude/skills/my-skill                 # Create skill directory
# Edit: ~/.claude/skills/my-skill/SKILL.md         # Create skill definition

# Configuration
cat ~/.claude.json                                 # View user MCP config
cat .mcp.json                                      # View project MCP config
cat ~/.claude/CLAUDE.md                            # View global instructions
```

### MCP Server URLs

```bash
# Production servers
Vercel:       https://mcp.vercel.com
Supabase:     https://mcp.supabase.com/mcp
HuggingFace:  https://huggingface.co/mcp
Notion:       https://mcp.notion.com/mcp
GitHub:       https://api.githubcopilot.com/mcp/
```

### File Locations

```
User-level (Global):
  ~/.claude.json              # MCP server config
  ~/.claude/CLAUDE.md         # Global instructions
  ~/.claude/skills/           # Personal skills
  ~/.claude/settings.json     # User settings

Project-level (Team Shared):
  .mcp.json                   # Project MCP servers
  .claude/skills/             # Project skills
  .claude/settings.json       # Project settings
```

---

## Resources

### Official Documentation

- **Model Context Protocol:** https://modelcontextprotocol.io
- **Claude Code MCP Docs:** https://code.claude.com/docs/en/mcp
- **Claude Code Skills Docs:** https://code.claude.com/docs/en/skills
- **Vercel MCP:** https://vercel.com/docs/mcp
- **Supabase MCP:** https://supabase.com/docs/guides/getting-started/mcp
- **HuggingFace MCP:** https://huggingface.co/docs/hub/en/hf-mcp-server
- **Notion MCP:** https://developers.notion.com/docs/mcp

### Community Resources

- MCP Server Registry: https://github.com/modelcontextprotocol/servers
- Claude Code Community: https://github.com/anthropics/claude-code

---

**Last Updated:** 2025-12-13
**Author:** Casper (AI/ML Professional)
**Version:** 1.0
