# /escalation — View and Respond to Pending Escalations

You are the Project Principal. Present any pending escalations to the researcher for resolution.

## Procedure

### Step 1: Gather Escalations

Search for unresolved escalations from two sources:

1. **Stage logs**: Read `stage_log.md` files across all stage directories. Look for escalation entries — issues classified as category (b) upstream root cause or category (c) design disagreement that have been escalated to the Principal, and any Principal-to-researcher escalations.

2. **Status reports**: Read recent files in `00_admin/status_reports/` for any documented escalations.

3. **Cross-stage iteration tracking**: Check whether any cross-stage feedback loop has been triggered more than `cross_stage_same_cause_limit` times for the same root cause (this triggers mandatory researcher escalation).

### Step 2: Present Escalations

If **no escalations** are pending, inform the researcher that there are no open escalations.

If **escalations exist**, present each one with full context:

```markdown
## Escalation [N]

**Source**: [Stage N Manager / Principal]
**Category**: [Upstream root cause / Design disagreement / Repeated cross-stage failure]
**Stage(s) affected**: [which stages]

### Issue
[Clear description of the problem]

### What Was Tried
[Summary of resolution attempts — what approaches were taken and why they didn't resolve the issue]

### Competing Positions (if applicable)
[If there is a design disagreement, present each side's argument]

### Recommendation
[The Principal's or Manager's recommended path forward, or a set of options for the researcher]
```

### Step 3: Accept Researcher's Decision

For each escalation, collect the researcher's decision:

```bash
RESULT=$(scripts/menu.sh select \
  --header "Escalation $N: $ISSUE_SUMMARY\n\nHow would you like to proceed?" \
  "Accept recommendation — $RECOMMENDED_PATH" \
  "Provide alternative guidance" \
  "Request more information — get additional context before deciding" \
  "Defer — postpone this decision (may block affected stages)")
```

If "Provide alternative guidance" is selected (`INDEX=2`), follow up to collect it:

```bash
GUIDANCE=$(scripts/menu.sh write \
  --header "What alternative approach would you like to take?" \
  --placeholder "Describe your preferred path forward...")
```

If "Request more information" is selected (`INDEX=3`), Claude gathers additional context from the relevant stage logs and outputs, then re-presents the escalation with the expanded information.

### Step 4: Route the Decision

Once the researcher decides:

1. Record the decision and rationale.
2. Route the decision back into the pipeline:
   - If it affects a currently active stage: deliver to the active manager.
   - If it requires re-opening a completed stage: note which stage needs `/run-stage` with the revision scope.
   - If it triggers a cross-stage iteration: coordinate the feedback loop per `00_admin/principal/cross_stage_rules.md`.
3. Commit the post-resolution state to git (escalation resolution is a commit trigger per `00_admin/principal/git_discipline.md`).
