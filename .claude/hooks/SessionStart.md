# Session Start Checks

Automated checks that run at the start of each Claude Code session in SE-ASSISTANT.

## Git Branch Sync Status

Check if current branch is behind main and suggest syncing:

```bash
if git rev-parse --is-inside-work-tree &>/dev/null; then
  SKILL_DIR="$(git rev-parse --show-toplevel)/.claude/skills/git-branch-ops"
  if [ -f "$SKILL_DIR/scripts/check-branch-sync.sh" ]; then
    bash "$SKILL_DIR/scripts/check-branch-sync.sh" --quiet
    EXIT_CODE=$?

    if [ $EXIT_CODE -eq 1 ]; then
      BRANCH=$(git branch --show-current)
      echo "💡 Your branch '$BRANCH' is behind main. Consider running: /git-branch-ops sync"
    fi
  fi
fi
```

**Behavior:**
- Only runs in git repositories
- Only shows message if behind main (exit code 1)
- Silent if synced (exit code 0) or ahead (exit code 2)
- Shows warning if diverged (exit code 3)
- Non-blocking (doesn't prevent session start)
