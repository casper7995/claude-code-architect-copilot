---
description: Keep iterating on CI failures until all checks pass (max 5 rounds)
---

## Context

The user wants to run a fix-iterate-push loop until CI goes green. This is the "don't stop until it works" command. It builds on the same logic as `/fix-ci` but adds the commit-push-watch cycle.

## Input

**Input:** The argument passed with this command.
- **Claude Code:** Available as `$ARGUMENTS`
- **Cursor:** Read from the user's message (text following the command trigger)

Arguments may specify: max iterations (default 5), a specific workflow, or a branch name.

## Your Task

### Initialization

```bash
BRANCH=$(git branch --show-current)
echo "Starting CI fix loop on branch: $BRANCH"
```

Check for uncommitted changes first. If there are unstaged changes, warn the user and ask whether to stash or include them.

### The Loop (max 5 iterations)

For each iteration:

#### 1. Check CI status

```bash
gh run list --branch $BRANCH --limit 5
```

If all runs are passing → **stop and celebrate**. Print the summary and exit.

#### 2. Read failure logs

```bash
# Find the most recent failing run
gh run view <latest-failing-run-id> --log-failed
```

#### 3. Diagnose and fix

Follow the same diagnosis logic as `/fix-ci`:
- Categorize the error (lint, type, test, build, dependency, environment)
- Read the relevant source files
- Apply the minimal fix
- If the error is an environment/secrets issue, **stop the loop** and report to the user

#### 4. Commit and push

```bash
git add <specific-files-changed>
git commit -m "fix: <describe the CI fix>"
git push
```

Use a descriptive commit message that references what CI error was fixed.

#### 5. Wait for CI

```bash
# Watch the triggered run until it completes
gh run watch --exit-status
```

If `gh run watch` isn't available or times out after 10 minutes, fall back to polling:

```bash
# Poll every 30 seconds, max 20 polls (10 min)
gh run list --branch $BRANCH --limit 1 --json status,conclusion
```

#### 6. Evaluate result

- **All passing** → exit the loop, print summary
- **Still failing** → go to next iteration
- **New/different failure** → that's fine, diagnose the new one
- **Same failure after fix** → the fix didn't work. Try a different approach or stop and report

### After the loop

Print a summary regardless of outcome:

```
## CI Fix Loop Summary

**Branch**: <branch>
**Iterations**: <N> of 5
**Result**: All passing | Still failing after 5 attempts

### Fixes applied:
1. [iteration 1] — <description> (<files>)
2. [iteration 2] — <description> (<files>)
...

### Remaining issues (if any):
- <description of what's still failing>
- <suggested next steps>
```

## Guidelines

- **Max 5 iterations** — hard stop. After 5 failed attempts, the issue needs human judgment
- **Each fix should be a separate commit** — makes it easy to revert individual fixes
- **If the same error persists after a fix** — don't retry the same approach. Try something different or stop
- **Environment issues stop the loop immediately** — can't fix missing secrets automatically
- **Never force-push** — always regular push
- **Track what you've tried** — avoid repeating the same fix strategy
- **If the CI workflow takes >10 minutes, tell the user** and suggest they run `/fix-ci` manually after it completes
