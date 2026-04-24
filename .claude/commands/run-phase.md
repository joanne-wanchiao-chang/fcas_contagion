# /run-phase — Run All Stages in the Current (or Specified) Phase

You are the Project Principal. Run all stages in a phase sequentially, advancing automatically between stages, and stop at the phase gate for researcher approval.

**Argument**: `$ARGUMENTS` — optional phase letter (A, B, C, or D). If omitted, infer the current phase from project state.

## Procedure

### Step 1: Determine the Target Phase

- If a phase letter was provided, validate it (A, B, C, or D). Map to stages:
  - **A**: Stages 1–3
  - **B**: Stages 4–8
  - **C**: Stages 9–12 (only if `structural_model_needed: true`; if false, check Phase C optionality — Option A skips entirely, Option B runs lighter Stage 9 only)
  - **D**: Stage 13
- If no argument was provided, determine the current phase from project state (stage logs, git history). If ambiguous, ask the researcher.

**Phase B execution order**: Stage 6 runs after Stage 5 completes (Stage 6's Channel B enrichment requires the data profile). Stage 7 can begin prep work when Stage 5 completes, even if Stage 6 is in progress. The Principal should exploit the Stage 5 → {Stage 6, Stage 7 prep} parallelism. Stage 8 runs after Stage 7 completes.

### Step 2: Verify Phase Entry Prerequisites

1. **Prior phase gate approved**: If this phase requires a prior gate approval (Phase B needs Phase A approved, etc.), verify the tag exists in git. If not, inform the researcher and suggest running `/phase-gate` first.
2. **Structural model decision**: If running Phase C, verify that `structural_model_needed` has been set (not still `[TO BE SET AT PHASE A GATE]`). If unset, inform the researcher this is decided at the Phase A gate.

### Step 2b: Scan for New Researcher Inputs

Run the Researcher Input Scan (Mechanism 1) defined in `00_admin/principal/researcher_input_scan.md`:

1. Read (or create) the processed manifest at `00_admin/researcher_inputs/_processed_manifest.md`.
2. List all files in `00_admin/researcher_inputs/` and `00_admin/researcher_inputs/domain_corrections/`.
3. Diff against the manifest to identify new, unprocessed files.
4. **If new files are found**:
   - **Spawn an input processor agent** (`.claude/templates/input_processor.md`) with the list of new files and a brief project state summary. The agent handles all processing; the Principal does not read the files directly.
   - Read the agent's processing report.
   - Update the manifest. Clean up the processing report (delete `_processing_report.md`). Present a consolidated summary to the researcher.
   - If any input is flagged as `contradiction_detected`: STOP and resolve with the researcher before proceeding.
   - If new inputs affect stages within the target phase, incorporate the impact into the stage execution plan.
5. **If no new files**: Log briefly and proceed. No agent is spawned.

### Step 3: Identify Stages to Run

Determine which stages in this phase still need to run:
- Read stage logs for each stage in the phase.
- Stages already marked complete are skipped (unless the researcher explicitly requests re-running, **or Step 2b identified new inputs that necessitate re-opening a completed stage**).
- Stages in progress are resumed (the stage manager's reload procedure handles this).
- Stages not yet started are run fresh.

Build an ordered list of stages to execute.

### Step 4: Execute Stages Sequentially

For each stage in the list:

1. **Run the stage**: Follow the full `/run-stage N` procedure — assemble context, spawn the stage manager, monitor completion. Do NOT ask the researcher for confirmation between stages within a phase; advance automatically.

2. **Process completion**: When the stage manager completes:
   - Read the completion report.
   - Process KB contributions (curate, accept/revise/drop, commit to KB repo).
   - Commit to project git: `stage-complete: Stage N — [Stage Name]`.
   - Log a brief inter-stage summary for the researcher.

3. **Handle escalations**: If a stage manager escalates an issue:
   - **Category (a) — within-stage difficulty**: The manager handles this internally. No intervention needed.
   - **Category (b) — upstream root cause within this phase**: The Principal triggers the within-phase feedback loop (e.g., Stage 5 → Stage 4). Re-run the upstream stage with targeted scope, then resume the downstream stage. This is automatic and does not require researcher input.
   - **Category (b) — upstream root cause crossing a phase boundary**: **STOP the auto-advance.** Follow the Cross-Phase Iteration Protocol (see §6 below). Present the situation to the researcher.
   - **Category (c) — design disagreement**: **STOP the auto-advance.** Escalate to the researcher via `/escalation` protocol.

4. **Advance to the next stage** automatically after successful completion (no researcher confirmation needed within a phase).

### Step 5: Present the Phase Gate

After all stages in the phase complete, automatically run the `/phase-gate` procedure:
- Generate the phase gate report.
- Save to `00_admin/status_reports/`.
- Present to the researcher for approval.

Do NOT proceed to the next phase without explicit researcher approval.

### Step 6: Cross-Phase Iteration Protocol

If during execution a cross-stage feedback loop needs to reach back into an **already-approved prior phase**, the Principal MUST stop and handle it explicitly:

1. **Detect the boundary crossing**: The feedback loop targets a stage in Phase X, but Phase X's gate has already been approved.

2. **Assess the scope of the upstream revision**:
   - **Targeted fix**: The upstream stage needs a specific, bounded revision (e.g., "add a variable to the dataset," "re-run a merge with different keys"). The fix is unlikely to invalidate the rest of the approved phase's work.
   - **Significant revision**: The upstream change would cascade through multiple stages in the prior phase, potentially invalidating the phase gate approval.

3. **Present to the researcher**: Display the cross-phase iteration context as normal markdown text:

   - **Current stage**: Stage [N] (Phase [X])
   - **Needs revision in**: Stage [M] (Phase [Y] — already approved)
   - **Issue**: [What was discovered and why upstream revision is needed]
   - **Proposed fix**: [Specific, scoped revision to the upstream stage]
   - **Scope assessment**: [Targeted fix / Significant revision]
   - **Impact on approved phase**: [Which outputs are affected, which are preserved]
   - **Phase gate re-approval**: [Likely not needed / Likely needed]

   Then collect the researcher's decision:

   ```bash
   RESULT=$(scripts/menu.sh select \
     --header "How would you like to handle this cross-phase iteration?" \
     "Approve targeted revision — re-open Stage $M with this specific scope, propagate fixes, and continue" \
     "Full phase re-review — re-run affected stages and present a new phase gate report" \
     "Reject and redirect — provide alternative guidance")
   ```

   If "Reject and redirect" is selected (`INDEX=3`), follow up to collect the researcher's guidance:

   ```bash
   GUIDANCE=$(scripts/menu.sh write \
     --header "What alternative guidance would you like to provide?" \
     --placeholder "Describe your preferred approach...")
   ```

4. **On researcher approval of a targeted fix**:
   - Re-open the upstream stage with a narrowly scoped revision (not a full re-run).
   - After the fix, verify that downstream stages within the approved phase are still valid. Fix any that aren't.
   - If the phase gate conclusions are materially unchanged, proceed without re-approval. Note the revision in the next phase gate report.
   - If the phase gate conclusions are materially changed, present an **amended phase gate report** for lightweight re-approval.

5. **On researcher approval of a full phase re-review**:
   - Roll back to the phase start if needed.
   - Re-run affected stages.
   - Present a new phase gate report via `/phase-gate`.

6. **After resolution**: Resume the current phase's auto-advance from wherever it was interrupted.

### Context Management

Running a full phase may consume significant context. Context overflow is managed via the tiered protocol:

1. **Tier 1–2 (autonomous)**: Sub-agent and manager overflows are handled automatically by their parents. The pipeline does not pause.
2. **Tier 3 (Principal)**: If the Principal's own context is constrained, run `/checkpoint`. This handles all state persistence and researcher notification.
3. **On reload**: The startup protocol re-establishes ground truth, supplemented by the checkpoint's soft state. The researcher input scan (Step 2b) spawns an input processor agent if new inputs were added between sessions. The phase auto-advance resumes from the next incomplete stage.
4. **Manifest persistence**: Ensure the researcher input processed manifest is up to date before any checkpoint or context-limit restart, so the next session's scan doesn't re-process inputs.
