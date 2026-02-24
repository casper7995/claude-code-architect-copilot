---
description: Clean up AI-generated code slop — patterns that scream "vibe-coded"
---

## Context

AI coding assistants produce recognizable patterns — unnecessary defensiveness, over-commenting, premature abstractions, verbose variable names, and other "slop." This command identifies and cleans these patterns in files changed on the current branch.

This is NOT general tech debt cleanup. This specifically targets patterns that make code look AI-generated.

## Input

**Input:** The argument passed with this command.
- **Claude Code:** Available as `$ARGUMENTS`
- **Cursor:** Read from the user's message (text following the command trigger)

Arguments may specify:
- Specific files to check (instead of all changed files)
- "all" to scan the entire `src/` directory (expensive)
- "dry-run" to only report without fixing

## Your Task

### Step 1: Identify target files

```bash
# Default: files changed on this branch vs main (or develop if it exists)
BASE_BRANCH=$(git rev-parse --verify develop 2>/dev/null && echo develop || echo main)
git diff $BASE_BRANCH...HEAD --name-only --diff-filter=ACMR | grep -E '\.(ts|tsx|js|jsx|py|css)$'
```

If arguments specify files, use those instead. If "all", scan `src/`.

### Step 2: Scan each file for slop patterns

Read each file and look for these specific AI-generated patterns:

#### Obvious Slop (always fix)

| Pattern | Example | Fix |
|---------|---------|-----|
| **Captain Obvious comments** | `// Set x to 5` above `x = 5` | Delete the comment |
| **Narrating the code** | `// Now we need to fetch the user` | Delete unless explaining WHY |
| **Console.log / print debugging** | `console.log("here")`, `print(f"DEBUG: {x}")` | Delete |
| **Commented-out code** | `// const oldWay = ...` | Delete entirely |
| **Empty catch blocks** | `catch (e) { }` or `catch (e) { /* ignore */ }` | Either handle or remove the try/catch |
| **Unnecessary async** | `async function foo() { return 42; }` | Remove async |
| **Trivial wrapper functions** | One function that just calls another with same args | Inline it |
| **Re-export-only files** | `export { Foo } from './Foo'` as the entire file | Eliminate the intermediary |

#### Defensive Slop (fix when clearly unnecessary)

| Pattern | Example | Fix |
|---------|---------|-----|
| **Try/catch around safe operations** | `try { x.toString() } catch...` | Remove the try/catch |
| **Null checks on non-nullable types** | `if (user && user.name)` when user is guaranteed | Simplify to direct access |
| **Redundant type assertions** | `(value as string)` when value is already string | Remove the assertion |
| **Default values for required params** | `function foo(x: string = "")` when x is always provided | Remove the default |
| **Optional chaining overkill** | `obj?.prop?.sub` when obj and prop are never null | Use dot notation |
| **Unnecessary Boolean()** | `Boolean(arr.length)` | Use `arr.length > 0` |

#### Verbose Slop (fix when it hurts readability)

| Pattern | Example | Fix |
|---------|---------|-----|
| **Overly descriptive names** | `const resultOfFetchingTheUserData` | `const userData` |
| **Naming the obvious** | `const isLoadingBoolean: boolean` | `const isLoading` |
| **Single-use variables for clarity that don't clarify** | `const url = '/api/users'; fetch(url);` | Inline if used once and obvious |
| **Premature abstractions** | `createFetcher()` used in exactly one place | Inline it |
| **Over-configured functions** | 6 optional params, 1 caller | Simplify to what the caller actually needs |

### Step 3: Apply fixes

For each file with issues found:

1. List what you found (pattern name + line)
2. Apply the fix
3. Show a brief before/after for non-obvious changes

### Step 4: Report

```
## Deslop Report

**Files scanned**: <N>
**Files with slop**: <N>
**Patterns found**: <N>

### Changes by file:
| File | Patterns | Changes |
|------|----------|---------|
| <file> | <count> | <brief description> |

### Summary by pattern:
| Pattern | Count |
|---------|-------|
| Captain Obvious comments | <N> |
| Console.log leftovers | <N> |
| Defensive try/catch | <N> |
| ... | ... |

### Skipped (needs human judgment):
- <file:line> — <description of why it was skipped>
```

## Guidelines

- **Only fix clear slop** — if there's any doubt whether a pattern is intentional, skip it and list it under "Skipped"
- **Never remove error handling at system boundaries** — API calls, user input validation, file I/O are legitimate try/catch locations
- **Preserve meaningful comments** — comments explaining "why" or documenting non-obvious behavior are NOT slop
- **Don't rename variables in public APIs** — internal code is fair game, exported interfaces are not
- **Keep the style consistent** — if the file uses one convention, don't introduce another
- **This is cosmetic, not functional** — never change behavior. If removing a pattern would change behavior, skip it
- **Do NOT auto-commit** — present the changes for user review
- **TypeScript strict mode matters** — some defensive patterns exist because strict mode isn't enabled. Check tsconfig before removing null checks
