# Researcher Input Scan Protocol

## Purpose

This document defines the Principal's protocol for detecting and processing new researcher inputs. It covers the filesystem scan mechanism, the processed manifest, agent spawning, report handling, and recovery procedures.

For conversational detection of researcher inputs during interactive sessions, see `principal_role.md` §4 Conversational Detection of Researcher Inputs, which follows the same agent-spawning pattern (Steps S4–S6) described here.

---

## Mechanism 1: Filesystem Scan

This mechanism runs at every pipeline entry point (`/run-project`, `/run-phase`, `/run-stage`) before execution begins.

### S1. Read the Processed Manifest

Read `00_admin/researcher_inputs/_processed_manifest.md`. If the file does not exist, create it with the header row:

```
| filename | detected_timestamp | processed_timestamp | routing_summary |
|----------|--------------------|---------------------|-----------------|
```

The manifest is the source of truth for which files have been processed.

### S2. List Files in Input Directories

List all files in:
- `00_admin/researcher_inputs/` (top level, excluding subdirectories, the manifest, and `_processing_report.md`)
- `00_admin/researcher_inputs/domain_corrections/`

### S3. Diff Against the Manifest

Compare the file list (S2) against the manifest (S1). Any file present on disk but absent from the manifest is **new and unprocessed**.

- **If no new files**: Log "Researcher input scan: no new inputs detected." Stop here. No agent is spawned.
- **If new files exist**: Proceed to S4.

### S4. Spawn the Input Processor Agent

1. Read `.claude/templates/input_processor.md`.
2. Fill in the template placeholders:
   - `{{TASK_NAME}}`: `"Filesystem scan: [N] new file(s) detected [date]"`
   - `{{INPUT_FILE_LIST}}`: The list of new file paths from S3.
   - `{{PROJECT_STATE_SUMMARY}}`: Brief summary of current project state — active stage, completed stages, pending items.
   - `{{COMPLETED_STAGES_SUMMARY}}`: Summary of verified findings from completed stages that are relevant to the types of inputs detected. For a first pass, include findings from all completed stages; the agent uses what it needs.
3. Spawn the input processor agent:
   ```
   mcp__spawn__subagent tool call:
     prompt: [assembled input processor prompt]
     disallowedTools: ["mcp__spawn__subagent"]
     model: [Opus from model_routing policy — classification and contradiction detection require judgment]
     description: "Input processor — [N] new file(s)"
     timeout: 86400000
   ```
   Input processors cannot spawn sub-agents (`mcp__spawn__subagent`
   is denied). They have full read/write access to classify inputs,
   write routing reports, and check for contradictions.

### S5. Read the Processing Report

When the agent completes, read `00_admin/researcher_inputs/_processing_report.md`. This report contains per-file classification, routing actions taken, contradiction status, affected stages, recommended actions, and pre-formatted manifest entries.

### S6. Act on the Report

1. **Update the manifest**: Append the pre-formatted manifest entries from the report to `00_admin/researcher_inputs/_processed_manifest.md`.
2. **Handle contradictions**: If any file is marked `contradiction_detected: true`:
   - Present the contradiction to the researcher using the agent's analysis (the Principal relays — it does not re-analyze).
   - Wait for researcher confirmation before proceeding. If the researcher confirms, note the resolution and proceed. If the researcher rejects, note the rejection and skip the contradicted input.
   - A contradiction-flagged input **stops pipeline execution** until resolved.
3. **Route to managers**: If any inputs affect an active stage, include the agent's routing summary in the manager's context (the Principal passes the summary, not the file contents).
4. **Flag for execution plan**: If any inputs affect completed stages or future stages, note this for the execution plan.
5. **Clean up**: Delete `00_admin/researcher_inputs/_processing_report.md`.
6. **Report to the researcher**: Present a consolidated summary of what was found and how it was routed.

---

## Processed Manifest Format

The manifest at `00_admin/researcher_inputs/_processed_manifest.md` uses a 4-column table:

```
| filename | detected_timestamp | processed_timestamp | routing_summary |
|----------|--------------------|---------------------|-----------------|
| new_paper_jones2025.pdf | 2026-03-12T10:00:00 | 2026-03-12T10:05:00 | literature → 01_literature/ |
| correction_discount_rate.md | 2026-03-12T10:00:00 | 2026-03-12T10:05:00 | correction, contradiction with Stage 9 (resolved) |
```

- `filename`: Name of the file (not full path — all files are relative to `00_admin/researcher_inputs/` or its subdirectories).
- `detected_timestamp`: When the file was first detected by the scan.
- `processed_timestamp`: When the input processor agent completed processing.
- `routing_summary`: Brief description of classification and routing action.

---

## Recovery Procedures

### Manifest Missing or Corrupted

If `_processed_manifest.md` does not exist, is empty, or appears corrupted:

1. Create a fresh manifest with the header row.
2. List all current files in `00_admin/researcher_inputs/` and `domain_corrections/`.
3. Cross-reference with git history and stage logs to determine which files were previously processed (look for evidence: files copied to routing destinations, domain rules updated, stage logs mentioning the input).
4. Mark recovered items in the manifest as processed with a note: `routing_summary: "(recovered — previously processed)"`.
5. Treat remaining files as unprocessed and proceed with S4.

### Orphaned Processing Report

If `_processing_report.md` exists when the scan begins (indicating a prior crash or interruption):

1. Read the orphaned report.
2. Check whether the manifest was updated with the report's entries:
   - **If yes**: The report's content was already processed. Delete the report and proceed with the normal scan.
   - **If no**: The report's entries may need to be re-applied. Update the manifest from the report, then delete the report and proceed.

---

## Context Window Budget (Principal)

| Step | Cost |
|------|------|
| Read manifest (S1) | Small (table of filenames) |
| List directory (S2) | Trivial |
| Diff (S3) | Trivial |
| Assemble agent prompt (S4) | Moderate one-time, then released |
| Read processing report (S5) | Small (structured summary) |
| Act on report (S6) | Small (relay decisions) |

The heavy work — reading file contents, classifying, checking contradictions against verified findings, copying files, updating domain rules — happens entirely in the agent's context window.
