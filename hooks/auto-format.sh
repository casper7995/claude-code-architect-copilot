#!/bin/bash
# PostToolUse hook — auto-formats files after Edit/Write
# Runs ruff on .py files, prettier on .ts/.tsx files
#
# Setup: Configure in settings.json under hooks.PostToolUse with matcher "Edit|Write"
# Requirements: ruff (pip install ruff) and/or prettier (npm install -g prettier)

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Skip if no file path
if [[ -z "$FILE_PATH" ]] || [[ ! -f "$FILE_PATH" ]]; then
  exit 0
fi

case "$FILE_PATH" in
  *.py)
    # Find ruff dynamically
    RUFF=$(command -v ruff 2>/dev/null)
    if [[ -z "$RUFF" ]]; then
      # ruff not installed — skip formatting silently
      exit 0
    fi

    # Format with ruff (also catches syntax errors)
    FORMAT_OUTPUT=$("$RUFF" format "$FILE_PATH" 2>&1)
    FORMAT_EXIT=$?
    if [[ $FORMAT_EXIT -ne 0 ]]; then
      echo "ruff format error in $FILE_PATH:" >&2
      echo "$FORMAT_OUTPUT" >&2
      exit 2
    fi

    # Also run syntax check as safety net (ruff format silently accepts some issues)
    SYNTAX_OUTPUT=$(python3 -m py_compile "$FILE_PATH" 2>&1)
    if [[ $? -ne 0 ]]; then
      echo "Python syntax error in $FILE_PATH:" >&2
      echo "$SYNTAX_OUTPUT" >&2
      exit 2
    fi
    ;;
  *.ts|*.tsx|*.js|*.jsx)
    # Find npx dynamically
    NPX=$(command -v npx 2>/dev/null)
    if [[ -z "$NPX" ]]; then
      # npx not installed — skip formatting silently
      exit 0
    fi

    # Format with prettier
    FORMAT_OUTPUT=$("$NPX" prettier --write "$FILE_PATH" 2>&1)
    FORMAT_EXIT=$?
    if [[ $FORMAT_EXIT -ne 0 ]]; then
      echo "prettier format error in $FILE_PATH:" >&2
      echo "$FORMAT_OUTPUT" >&2
      exit 2
    fi
    ;;
  *)
    # Other file types — skip silently
    ;;
esac

exit 0
