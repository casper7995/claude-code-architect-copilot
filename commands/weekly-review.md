---
description: Summarize your authored commits from the past week (or custom time period)
---

## Context

The user wants a retrospective summary of their recent work — commits authored, features shipped, bugs fixed, and overall impact. Useful for standups, weekly reviews, or just reflecting on progress.

## Input

**Input:** The argument passed with this command.
- **Claude Code:** Available as `$ARGUMENTS`
- **Cursor:** Read from the user's message (text following the command trigger)

Arguments may specify:
- A time period: "2 weeks", "this month", "since Feb 1", "last 30 days"
- A specific author (defaults to the git user)
- "all" to include all authors

Default: past 7 days, current git user.

## Your Task

### Step 1: Gather commit data

```bash
# Get the git user
AUTHOR=$(git config user.name)

# Get commits from the past 7 days (or custom period)
git log --author="$AUTHOR" --since="7 days ago" --oneline --stat

# Also get branch-level view
git log --author="$AUTHOR" --since="7 days ago" --format="%h %s (%D)" --decorate
```

If arguments specify a different time period, adjust `--since` accordingly.

### Step 2: Gather PR data

```bash
# Merged PRs in the period
gh pr list --state merged --author @me --limit 20 --json number,title,mergedAt,headRefName

# Open PRs
gh pr list --state open --author @me --json number,title,headRefName
```

### Step 3: Analyze and categorize

Group work into categories:

- **Features shipped** — new functionality merged to main/develop
- **Bugs fixed** — fix: commits, closed issues
- **Refactors / Tech debt** — refactor:, chore: commits
- **Infrastructure** — CI, deploy, config changes
- **Documentation** — docs: commits
- **In progress** — open PRs, unmerged branches

### Step 4: Compute stats

```bash
# Lines changed
git log --author="$AUTHOR" --since="7 days ago" --shortstat --format="" | awk '{ins+=$4; del+=$6} END {print ins, del}'

# Files changed
git log --author="$AUTHOR" --since="7 days ago" --name-only --format="" | sort -u | wc -l

# Commits count
git log --author="$AUTHOR" --since="7 days ago" --oneline | wc -l
```

### Step 5: Present the review

```markdown
## Weekly Review: <date range>

**Author**: <name>
**Commits**: <N> | **PRs merged**: <N> | **Files touched**: <N>
**Lines**: +<added> / -<removed>

---

### Features Shipped
- **<PR title>** (#<number>) — <1-line summary of what it does>
- ...

### Bugs Fixed
- **<commit/PR>** — <what was broken and how it was fixed>
- ...

### Refactors & Tech Debt
- <description>
- ...

### In Progress
- **<open PR title>** (#<number>) — <branch>, <status>
- ...

### Key Files Changed
<top 10 most-modified files with change counts>

---

### Highlights
<2-3 sentence narrative of the week's most impactful work>
```

## Guidelines

- **Default to current git user** — don't ask who, just use `git config user.name`
- **Group by impact, not chronology** — features and fixes are more interesting than a commit-by-commit log
- **Keep it concise** — this is a summary, not a changelog
- **Include the narrative** — the "Highlights" section should read like a standup update
- **Handle empty weeks gracefully** — if no commits found, say so without judgment
- **Respect time zones** — `--since` uses local time, which is fine for personal reviews
