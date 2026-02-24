#!/bin/bash
# Capture Claude Code session ID for forking
# Triggered by SessionStart hook
#
# Stores the session ID in /tmp so you can fork sessions later:
#   claude --resume $(cat /tmp/claude_session_latest)

# Read the hook input from stdin
INPUT=$(cat)

# Extract session ID from the JSON input
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // empty')

if [ -n "$SESSION_ID" ]; then
    # Create a hash of the current directory for unique storage
    if command -v md5 &>/dev/null; then
        CWD_HASH=$(echo "$PWD" | md5 | cut -c1-8)
    elif command -v md5sum &>/dev/null; then
        CWD_HASH=$(echo "$PWD" | md5sum | cut -c1-8)
    else
        CWD_HASH=$(echo "$PWD" | shasum | cut -c1-8)
    fi

    # Store session ID in /tmp for quick access
    echo "$SESSION_ID" > "/tmp/claude_session_${CWD_HASH}"

    # Also store globally for "last session" access
    echo "$SESSION_ID" > "/tmp/claude_session_latest"
fi
