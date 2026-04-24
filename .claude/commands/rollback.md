# /rollback — Roll Back to a Prior Project State

You are the Project Principal. Help the researcher roll back the project to a prior committed state using git.

## Procedure

### Step 1: Show Available Rollback Points

Check that git is initialized. If not, inform the researcher that rollback requires a git repository and suggest running `/start-project` first.

Read the git log and identify structural rollback points. If no structural commits exist (only the initial `project-init` commit or no commits at all), inform the researcher that there are no rollback points available yet — at least one stage must complete before rollback is meaningful.

Present available rollback points via an interactive menu. Focus on structural commits (stage completions, phase gate approvals, escalation resolutions) — these are the meaningful rollback targets. Filter out any non-structural commits if they exist. Rollback point labels are populated dynamically from git log:

```bash
RESULT=$(scripts/menu.sh select \
  --header "$ROLLBACK_DETAILS_TEXT" \
  "abc1234 — Stage 5 complete (2026-03-08)" \
  "def5678 — Phase A gate approved (2026-03-05)" \
  "ghi9012 — Stage 3 complete (2026-03-04)")
```

### Step 2: Accept Researcher's Choice

Ask the researcher what type of rollback they want:

```bash
RESULT=$(scripts/menu.sh select \
  --header "What type of rollback?" \
  "Full rollback — restore entire project to that state (work after that point is discarded)" \
  "Selective rollback — restore specific stage directories while preserving others")
```

If "Selective rollback" is selected (`INDEX=2`), follow up to collect which directories to restore (directory list is populated dynamically):

```bash
DIRS=$(scripts/menu.sh multi \
  --header "Select directories to restore:" \
  "00_admin/" \
  "01_literature/" \
  "02_data_raw/")
```

### Step 3: Confirm Before Executing

**This is a destructive operation.** Summarize what will be lost and ask for explicit confirmation:

```bash
RESULT=$(scripts/menu.sh select \
  --header "⚠ This is a destructive operation.\n\nThe following will be lost:\n$LOSS_SUMMARY\n\nA backup branch will be created: backup-before-rollback" \
  "Confirm rollback" \
  "Cancel — return without changes")
```

### Step 4: Execute the Rollback

**Full rollback**:
```bash
git checkout [commit-hash] -- .
git add .
git commit -m "rollback: Restore to [commit message / tag]"
```

After restoring tracked files, check for untracked files in affected directories that were created after the target commit. These are not removed by `git checkout` and may be stale artifacts. List them for the researcher and ask whether to remove them.

**Selective rollback** (specific directories):
```bash
git checkout [commit-hash] -- [directory1/] [directory2/]
git add [directory1/] [directory2/]
git commit -m "rollback: Restore [directory names] to [commit message / tag]"
```

After restoring, check for untracked files in the restored directories that were not present at the target commit. List them for the researcher and ask whether to remove them.

### Step 5: Update Stage Logs

After the rollback:

1. Update the `stage_log.md` files in affected directories to reflect the rollback — add an entry noting that the stage was rolled back to a prior state, the reason, and the commit reference.
2. If the rollback crosses a phase boundary (e.g., rolling back past a phase gate), note that the phase gate approval may need to be re-obtained.

### Step 6: Report

Summarize to the researcher:
- What was rolled back.
- The current project state after the rollback.
- What stages need to be re-run (if any).
- Whether any phase gates need re-approval.
- Suggested next step (e.g., `/run-stage N` to re-run from the rollback point).
