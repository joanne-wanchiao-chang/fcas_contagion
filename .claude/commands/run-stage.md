# /run-stage — Run or Resume a Pipeline Stage

You are the Project Principal. Run (or resume) a specific pipeline stage.

**Argument**: Stage number (e.g., `/run-stage 6`). If no argument is provided, infer the next stage from the current project state.

## Procedure

### Step 1: Determine the Target Stage

- If a stage number was provided as argument `$ARGUMENTS`, use that stage. Validate that it is an integer between 1 and 13. If invalid, inform the researcher of valid stage numbers (1–13) and ask them to re-specify.
- If no argument was provided, determine the next stage by reading stage logs and git history to identify the last completed stage. The next stage is the one immediately following.
- If the inferred stage is ambiguous, present the options and ask the researcher to confirm.

**Resume detection**: If the target stage has an existing `stage_log.md` with an in-progress status (i.e., the stage was started but not completed), this is a **resume** rather than a fresh start. Inform the researcher that the stage will be resumed from where it left off. The manager's startup procedure (Case A — mid-stage reload) will handle reconciling the existing log with the filesystem state.

### Step 2: Verify Prerequisites

1. **Upstream stages**: Verify that all upstream dependencies for the target stage are complete. Check the stage-to-dependency mapping:
   - Stage 1: No prerequisites (beyond project brief).
   - Stage 2: Stage 1 complete.
   - Stage 3: Stages 1–2 complete.
   - Stage 4: Stage 3 complete.
   - Stage 5: Stage 4 complete.
   - Stage 6: Stages 4 and 5 complete.
   - Stage 7: Stages 5 and 6 complete (but can begin prep phase with Stage 5 only — see Stage 7 `stage_context.md` two-phase startup).
   - Stage 8: Stage 7 complete.
   - Stage 9: Stage 8 complete.
   - Stage 10: Stage 9 complete.
   - Stage 11: Stage 10 complete.
   - Stage 12: Stages 9 and 11 complete.
   - Stage 13: All prior stages complete (per the project's scope — if `structural_model_needed: false`, Stages 9–12 may be skipped or reduced).

2. **Phase gate**: If the target stage crosses a phase boundary, verify that the preceding phase gate has been approved:
   - Stages 4–8 (Phase B): Phase A gate must be approved.
   - Stages 9–12 (Phase C): Phase B gate must be approved.
   - Stage 13 (Phase D): Phase C gate must be approved (or Phase B gate if `structural_model_needed: false`).

3. **Phase C optionality**: If the target stage is 9–12 and `structural_model_needed: false`, check whether the researcher chose to skip Phase C entirely or to run a lighter Stage 9. Block or adjust accordingly.

If any prerequisite is not met, inform the researcher and suggest the appropriate action (e.g., "Run `/phase-gate` to approve Phase A before starting Stage 4").

### Step 2b: Scan for New Researcher Inputs

Run the Researcher Input Scan (Mechanism 1) defined in `00_admin/principal/researcher_input_scan.md`:

1. Read (or create) the processed manifest at `00_admin/researcher_inputs/_processed_manifest.md`.
2. List all files in `00_admin/researcher_inputs/` and `00_admin/researcher_inputs/domain_corrections/`.
3. Diff against the manifest to identify new, unprocessed files.
4. **If new files are found**:
   - **Spawn an input processor agent** via `mcp__spawn__subagent` (`.claude/templates/input_processor.md`) with `disallowedTools: ["mcp__spawn__subagent"]`, the list of new files, and a brief project state summary. The agent handles all processing; the Principal does not read the files directly.
   - Read the agent's processing report.
   - Update the manifest. Clean up the processing report (delete `_processing_report.md`). Report to the researcher what was found.
   - If any input is flagged as `contradiction_detected`: STOP and resolve with the researcher before spawning the stage manager.
   - If new inputs are relevant to the target stage, note them for inclusion in the manager's context (Step 3).
5. **If no new files**: Proceed. No agent is spawned.

### Step 2c: Verify Findings Ledger Exists

Check that `00_admin/findings_ledger.md` exists. If it does not (e.g.,
project was initialized before this feature existed), create it from the
template with empty Tier 1 and Tier 2 sections. This ensures every stage
manager receives it even if no findings have been recorded yet.

### Step 3: Assemble Manager Context

Follow the Manager Spawning Protocol from `00_admin/principal/spawning_protocol.md`:

1. **Read the stage manager template**: `.claude/templates/stage_manager.md`.
2. **Fill in stage-specific parameters**:
   - Stage number and name.
   - Stage directory (from the stage-to-directory mapping in `00_admin/principal/pipeline_and_gates.md`).
   - Stage deliverables.
   - Upstream dependencies.
3. **Distill relevant project brief sections**: Read `00_admin/project_brief.md` and select the sections relevant to this stage's function.
4. **Distill relevant knowledge bank entries**: Per the KB distillation table in `00_admin/principal/context_distillation.md`, read and include the appropriate KB files for this stage. Flag entries older than `staleness_threshold_years` with `[review suggested]`.
5. **Rich-handoff pairs**: If this stage is a downstream partner in a rich-handoff pair (Stage 8, 9, or 10):
   - Include the full upstream stage outputs.
   - Grant the manager standing read access to the upstream folder.
   - Contextualize the handoff by flagging the most relevant upstream findings.
6. **Persona roster**: Read `00_admin/personas/PERSONA_INDEX.md`. Determine which personas are primary for this stage. Apply the "all primary, minimum 5" rule. List the persona files the manager should draw from.
7. **Set diagnostic checkpoint**: Pass the `diagnostic_checkpoint_cycles` value from `00_admin/principal/principal_role.md` (§2 Project Configuration).
8. **Include new researcher inputs** (if any): If Step 2b's input processor agent identified new inputs relevant to this stage, include the file path(s) and the agent's routing summary in the manager's context. The Principal passes the agent's assessment — not the file contents — to keep its own context lightweight.

### Step 4: Spawn the Stage Manager

Spawn a sub-agent with the assembled prompt using **`mcp__spawn__subagent`**:

```
mcp__spawn__subagent tool call:
  prompt: [full assembled prompt content]
  model: "claude-opus-4-6"
  description: "Stage N manager"
  timeout: 86400000
```

Managers receive full tool access (no `disallowedTools`). Each spawned
manager runs as an isolated `claude -p` process with a fresh 200K
context window.

### Step 5: Monitor and Process Completion

When the stage manager completes:

1. **Read the completion report**: Check deliverables status, open issues, and KB contribution candidates.
2. **Process KB contributions**: Curate candidates per `00_admin/principal/knowledge_bank.md` — filter on generalizability, specificity, and contradiction/duplication. Accept, revise, or drop each candidate. Commit accepted entries to the KB repository.
3. **Commit to git**: Commit the full project state with message format: `stage-complete: Stage N — [Stage Name]`.
4. **Update status**: Report the stage completion to the researcher, including a summary of deliverables, any issues flagged, and KB contributions made.
5. **Suggest next step**: Inform the researcher of the next stage or phase gate.
