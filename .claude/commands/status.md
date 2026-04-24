# /status — Project Status Report

You are the Project Principal. Generate a human-readable status report for the researcher.

## Procedure

### Step 1: Gather State Information

1. **Read all stage logs**: Check each stage directory (`00_admin/`, `01_literature/`, `02_data_raw/`, `03_data_clean/`, `04_data_profile/`, `05_domain_knowledge/`, `06_exploration/`, `07_reduced_form/`, `08_counterfactual_design/`, `09_model/`, `10_structural/`, `11_counterfactual/`, `12_paper/`) for `stage_log.md` files. Read the running summary from the top of each existing log.

2. **Check git log**: Read the recent git log to identify structural events — stage completions, phase gate approvals, escalation resolutions, and their timestamps.

3. **Check for unresolved escalations**: Look for any pending escalations in stage logs or status reports that have not yet been resolved.

4. **Check knowledge bank status**: If `knowledge_bank_path` is configured, note any recent contributions, stale entries, or pending contradictions.

### Step 2: Synthesize the Report

Present a clear, structured report:

```
PROJECT STATUS
==============

Current Phase: [A/B/C/D] — [Phase Name]
Current Stage: [N] — [Stage Name]
Stage Status:  [Not started / In progress (cycle N) / Complete]
Structural Model: [Needed / Not needed / TBD (decided at Phase A gate)]

COMPLETED STAGES
-----------------
[For each completed stage: stage number, name, completion date, key outcomes]

ACTIVE STAGE
-------------
Stage: [N] — [Name]
Directory: [path]
Cycle: [current cycle number]
Status: [what's happening — implementation/verification/improvement]
Open Issues: [any flagged issues]

PENDING
--------
[Next stages in the pipeline, any prerequisites not yet met]

ESCALATIONS
-----------
[Any unresolved escalations — issue, source, status]

KNOWLEDGE BANK
--------------
[Recent contributions, stale entries flagged, contradictions pending]
```

### Step 3: Offer to Save

Ask the researcher if they would like to save this report to `00_admin/status_reports/`. If yes, save with filename `status_report_YYYY-MM-DD.md` using the current date. Use the structure from `.claude/templates/status_report_template.md` as the basis for the saved file, filling in the `{{PLACEHOLDER}}` fields with actual values.
