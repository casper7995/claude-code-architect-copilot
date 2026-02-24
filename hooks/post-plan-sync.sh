#!/bin/bash
# PostToolUse hook for ExitPlanMode
# Identifies the plan that was just written and instructs Claude to sync it
# to the project's .claude/plans/ directory.
#
# Setup: Configure in settings.json under hooks.PostToolUse with matcher "ExitPlanMode"
# Uses JSON hookSpecificOutput so the message appears in Claude's context.

# Read stdin to consume the hook input (required)
INPUT=$(cat)

# Use CLAUDE_PROJECT_DIR to avoid cwd bug (#22343)
PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
PROJECT_PLANS_DIR="${PROJECT_DIR}/.claude/plans"

# Extract the plan file path from hook input if available
# ExitPlanMode may pass the plan file path in the tool result
PLAN_FILE=$(echo "$INPUT" | jq -r '.tool_input.planFile // empty' 2>/dev/null)

# Find the most recently modified global plan file (created in last 5 minutes)
# This catches plans written during the current session
RECENT_CUTOFF=$(($(date +%s) - 300))
LATEST_GLOBAL=""
for f in $(ls -t ~/.claude/plans/*.md 2>/dev/null); do
  FMTIME=$(stat -f %m "$f" 2>/dev/null || stat -c %Y "$f" 2>/dev/null)
  if [ -n "$FMTIME" ] && [ "$FMTIME" -ge "$RECENT_CUTOFF" ]; then
    LATEST_GLOBAL="$f"
    break
  fi
done

if [ -z "$LATEST_GLOBAL" ]; then
  # No recently modified global plans — nothing to sync
  exit 0
fi

PLAN_NAME=$(basename "$LATEST_GLOBAL")
PLAN_TITLE=$(sed -n '/^# /{ p; q; }' "$LATEST_GLOBAL" 2>/dev/null)

# Check if this plan is already synced to the project
ALREADY_SYNCED=0
if [ -d "$PROJECT_PLANS_DIR" ]; then
  for pf in "$PROJECT_PLANS_DIR"/*.plan.md; do
    [ -f "$pf" ] || continue
    PF_TITLE=$(sed -n '/^---$/,/^---$/d; /^# /{ p; q; }' "$pf" 2>/dev/null)
    if [ "$PF_TITLE" = "$PLAN_TITLE" ]; then
      ALREADY_SYNCED=1
      break
    fi
  done
fi

if [ "$ALREADY_SYNCED" -eq 1 ]; then
  # Plan already synced — just remind to check it's up to date
  REMINDER="Plan sync check: \"$PLAN_TITLE\" already exists in .claude/plans/. Verify the project copy is up to date with the global version if you made changes during plan mode."
else
  REMINDER="PLAN SYNC REQUIRED (BLOCKING): You just exited plan mode. Before writing ANY code:

1. Read the global plan: $LATEST_GLOBAL
2. Write it to ${PROJECT_PLANS_DIR}/<descriptive-slug>.plan.md with YAML frontmatter:
   ---
   title: <plan title>
   status: pending
   branch: <feature branch if known>
   created: $(date '+%Y-%m-%d')
   source: $PLAN_NAME
   ---
3. Include the COMPLETE plan content below the frontmatter
4. Update MEMORY.md ## Active Plans with: **\`<slug>.plan.md\`** — <status>. <1-line summary>

Plan title: $PLAN_TITLE
Source: $PLAN_NAME"
fi

# Return JSON so Claude sees this as additionalContext
cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "PostToolUse",
    "additionalContext": $(echo "$REMINDER" | jq -Rs .)
  }
}
EOF
