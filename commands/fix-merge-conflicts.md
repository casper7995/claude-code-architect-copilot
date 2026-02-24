---
description: Resolve merge conflicts non-interactively, then validate the build
---

## Context

The user has merge conflicts — either from a merge, rebase, or pull. This command resolves them intelligently by understanding both sides of the conflict, then validates the result builds and passes tests.

## Input

**Input:** The argument passed with this command.
- **Claude Code:** Available as `$ARGUMENTS`
- **Cursor:** Read from the user's message (text following the command trigger)

Arguments may specify:
- A target branch to merge from/into (e.g., "develop", "main")
- "rebase" to indicate a rebase conflict
- A specific file to focus on

## Your Task

### Step 1: Assess the situation

```bash
# What's the current state?
git status

# Are we mid-merge or mid-rebase?
git status | head -5

# What files have conflicts?
git diff --name-only --diff-filter=U
```

If there are no conflicts, tell the user and stop.

If we're not in a conflict state but the user wants to merge:

```bash
# Start the merge (e.g., merging develop into current branch)
git merge <target-branch>
```

### Step 2: Understand each conflict

For each conflicted file:

1. **Read the full file** including conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`)
2. **Understand both sides**:
   - "Ours" (HEAD) — what's on the current branch
   - "Theirs" (incoming) — what's being merged in
3. **Check recent commits** for context on both changes:
   ```bash
   git log --oneline -5 HEAD -- <file>
   git log --oneline -5 MERGE_HEAD -- <file>
   ```

### Step 3: Resolve each conflict

Apply intelligent resolution based on the conflict type:

| Conflict Type | Resolution Strategy |
|--------------|-------------------|
| **Both modified same lines** | Read surrounding context, combine changes if compatible. If incompatible, prefer the more recent/intentional change and explain why |
| **Import conflicts** | Keep both imports (deduplicate) |
| **Package.json/lock** | Keep higher versions, regenerate lock file after |
| **Schema/migration** | STOP — ask user. Schema conflicts need human judgment |
| **Config files** | Merge settings from both sides, flag any contradictions |
| **Deleted vs modified** | Check if the deletion was intentional (part of a refactor). If so, apply the deletion. If the modification is newer, keep the modified version |

**Resolution rules:**
- Never silently drop changes from either side without explaining
- When in doubt, keep both changes and let the build/tests catch issues
- For non-obvious resolutions, add a brief comment explaining the merge decision (remove later if not needed)

### Step 4: Mark resolved and validate

```bash
# Stage resolved files
git add <resolved-files>

# Check that it builds
npm run build 2>&1 || echo "BUILD FAILED"

# Run tests
npm test 2>&1 || echo "TESTS FAILED"
```

If build or tests fail after resolution:
- Read the error
- Determine if the merge resolution caused the failure
- Fix and re-validate

### Step 5: Complete the merge/rebase

```bash
# If mid-merge:
git commit --no-edit

# If mid-rebase:
git rebase --continue
```

### Step 6: Report

```
## Merge Conflict Resolution

**Operation**: merge <source> → <target> | rebase onto <target>
**Conflicts resolved**: <N> files

### Resolutions:
| File | Conflict | Resolution |
|------|----------|------------|
| <file> | <description> | <what was chosen and why> |

### Validation:
- Build: passing | failing
- Tests: passing | failing

### Notes:
- <any non-obvious decisions made>
```

## Guidelines

- **Schema/migration conflicts always need user approval** — never auto-resolve these
- **Read both sides fully** before resolving — don't just pick "ours" or "theirs" blindly
- **Validate after resolution** — a clean merge that doesn't build is worse than unresolved conflicts
- **Explain your reasoning** — for each non-trivial resolution, briefly note why you chose that approach
- **If a conflict is truly ambiguous** — ask the user rather than guessing
- **Lock files** (package-lock.json, poetry.lock) — delete and regenerate rather than manually merging
- **Never use `git checkout --ours/--theirs` on the entire repo** — only on specific files when appropriate and explained
