#!/bin/bash
# PreToolUse hook — blocks git commit if staged .py files import untracked modules
# Prevents the known deploy failure: tracked code importing untracked files
#
# Setup: Configure in settings.json under hooks.PreToolUse with matcher "Bash(git commit:*)"

# Get staged Python files
STAGED_PY=$(git diff --cached --name-only -- '*.py' 2>/dev/null)
if [[ -z "$STAGED_PY" ]]; then
  exit 0
fi

# Get all untracked files (potential missing imports)
UNTRACKED=$(git ls-files --others --exclude-standard 2>/dev/null)
if [[ -z "$UNTRACKED" ]]; then
  exit 0
fi

ERRORS=""

while IFS= read -r staged_file; do
  [[ ! -f "$staged_file" ]] && continue

  # Extract import statements: "from X import" and "import X"
  # Only look at relative imports within the project (not stdlib/third-party)
  while IFS= read -r import_line; do
    # Extract module path from "from X.Y.Z import ..." or "import X.Y.Z"
    module=""
    if [[ "$import_line" =~ ^from[[:space:]]+([a-zA-Z_][a-zA-Z0-9_.]*)[[:space:]]+import ]]; then
      module="${BASH_REMATCH[1]}"
    elif [[ "$import_line" =~ ^import[[:space:]]+([a-zA-Z_][a-zA-Z0-9_.]*) ]]; then
      module="${BASH_REMATCH[1]}"
    fi

    [[ -z "$module" ]] && continue

    # Convert dotted module path to file path candidates
    # e.g., "services.llm.claude_service" -> "services/llm/claude_service.py"
    module_path=$(echo "$module" | tr '.' '/')

    # Check if any untracked file matches this module
    while IFS= read -r untracked_file; do
      # Match module_path.py or module_path/__init__.py anywhere in the tree
      if [[ "$untracked_file" == *"${module_path}.py" ]] || [[ "$untracked_file" == *"${module_path}/__init__.py" ]]; then
        ERRORS="${ERRORS}\n  STAGED: ${staged_file}\n  IMPORTS: ${module}\n  UNTRACKED: ${untracked_file}\n"
      fi
    done <<< "$UNTRACKED"
  done < <(grep -E '^(from|import) ' "$staged_file" 2>/dev/null)
done <<< "$STAGED_PY"

if [[ -n "$ERRORS" ]]; then
  echo "BLOCKED: Staged files import untracked modules!" >&2
  echo "These imports will cause ModuleNotFoundError in production:" >&2
  echo -e "$ERRORS" >&2
  echo "Fix: git add the untracked files, or remove the imports." >&2
  exit 2
fi

# Also run py_compile on all staged .py files as safety net
while IFS= read -r staged_file; do
  [[ ! -f "$staged_file" ]] && continue
  SYNTAX_OUTPUT=$(python3 -m py_compile "$staged_file" 2>&1)
  if [[ $? -ne 0 ]]; then
    echo "Syntax error in staged file $staged_file:" >&2
    echo "$SYNTAX_OUTPUT" >&2
    exit 2
  fi
done <<< "$STAGED_PY"

exit 0
