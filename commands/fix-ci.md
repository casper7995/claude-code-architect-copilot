---
description: Find failing CI jobs on current branch, read logs, apply targeted fixes
---

## Context

The user wants to fix failing CI/CD checks (GitHub Actions) on the current branch. This is NOT about production errors — it's about pipeline failures (lint, type-check, test, build, dependency issues).

## Input

**Input:** The argument passed with this command.
- **Claude Code:** Available as `$ARGUMENTS`
- **Cursor:** Read from the user's message (text following the command trigger)

If an argument is provided, it may specify a particular run ID or workflow name to focus on.

## Your Task

### Step 1: Identify failing CI runs

Run these commands to understand the current state:

```bash
# Get current branch
git branch --show-current

# List recent CI runs for this branch
gh run list --branch $(git branch --show-current) --limit 10

# If there's an open PR, also check its checks
gh pr checks 2>/dev/null
```

If no failing runs exist, tell the user "All CI checks are passing" and stop.

### Step 2: Read failure logs

For each failing run:

```bash
# Get the failed run's logs (use the run ID from step 1)
gh run view <run-id> --log-failed
```

If `--log-failed` output is too large or unclear:

```bash
# Get specific job logs
gh run view <run-id> --log --job <job-id> | tail -100
```

### Step 3: Diagnose the failure

Categorize the error:

| Category | Symptoms | Approach |
|----------|----------|----------|
| **Lint/Format** | ESLint, Prettier, Ruff errors | Read file, apply fix |
| **Type errors** | TypeScript, Pyright, mypy | Read file + types, fix signature/types |
| **Test failures** | Jest, pytest assertion errors | Read test + source, determine if test or code is wrong |
| **Build errors** | Vite, webpack, compilation | Read config + source, fix imports/syntax |
| **Dependency** | Module not found, version conflict | Check package.json/requirements.txt |
| **Environment** | Missing secrets, env vars | Report to user (can't fix secrets) |

### Step 4: Apply the fix

1. Read the relevant source file(s) — don't guess at content
2. Apply the **minimal fix** that addresses the CI error
3. Do NOT refactor surrounding code, add comments, or "improve" anything beyond the fix
4. If the fix requires environment/secrets changes, explain what's needed but don't attempt it

### Step 5: Report

Present a summary:

```
## CI Fix Applied

**Run**: #<run-id> — <workflow-name>
**Error**: <one-line description>
**Category**: <lint|type|test|build|dependency|environment>
**Fix**: <what you changed and why>
**Files modified**: <list>

Ready to commit and push? If the fix doesn't work, try `/loop-on-ci` to iterate.
```

## Guidelines

- **One fix at a time** — if multiple jobs fail, fix the first one. The user can re-run to catch cascading fixes
- **Never auto-commit** — present the fix and let the user decide
- **Minimal changes** — fix the CI error, nothing more
- **If you can't fix it** — explain the error clearly and suggest manual steps
- **Environment issues** — always report these to the user, never try to modify secrets or CI config without approval
- **Read before fixing** — always read the failing file before editing it
