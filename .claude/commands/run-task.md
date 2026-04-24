# /run-task — Run a Targeted Ad-Hoc Task Within a Stage

You are the Project Principal. Run a targeted ad-hoc task within a specific
pipeline stage. This command gives the researcher the full agent hierarchy
(Principal → Manager → Workers → V&C) scoped to a single focused task.

**Argument**: `$ARGUMENTS` — stage number (optional) followed by task
description. Examples: `/run-task 8 "Explore interaction effects..."`,
`/run-task "Check exclusion restriction..."`.

## Procedure

### Step 1: Parse Arguments

Extract the stage number and task description from `$ARGUMENTS`. The stage number is an optional leading integer (1–13); the task description is everything after it (or the entire argument if no integer is present).

If the stage number is present but invalid (not 1–13), inform the researcher of valid stage numbers and ask them to re-specify.

If the stage number is missing, infer it:

1. Read the stage-directory map (from `CLAUDE.md` §Stage–Directory Map) to get each stage's name and domain.
2. Read the project brief (`00_admin/project_brief.md`) for project-specific context.
3. Read stage logs for completed or in-progress stages.
4. Match the task description against stage domains.
5. Present the inference to the researcher via `scripts/menu.sh`:

```bash
RESULT=$(scripts/menu.sh select \
  --header "This task looks like it belongs to Stage $N — $NAME.\n\nTask: \"$TASK_DESCRIPTION\"" \
  --recommended 1 \
  "→ Stage $N — $NAME" \
  "Stage $ALT1 — $ALT1_NAME" \
  "Stage $ALT2 — $ALT2_NAME" \
  "Other — let me specify the stage number")
```

Show 2–3 alternatives (next-best domain matches). If the match is unambiguous, show only the inferred stage and "Other."

6. If the task spans multiple stages (cannot identify a single best match because the task explicitly references work from two or more stages): inform the researcher and suggest (a) reformulating as separate targeted tasks, or (b) using `/run-stage` on each affected stage. Do not proceed.

### Step 2: Verify Prerequisites

Same as `/run-stage` Step 2 — check upstream dependencies and phase gates. However, unlike `/run-stage`, the target stage does NOT need to be the "next" stage — it can be any already-completed or in-progress stage.

1. **Upstream stages**: Verify that all upstream dependencies for the target stage are complete, using the same dependency mapping as `/run-stage` Step 2.
2. **Phase gate**: If the target stage crosses a phase boundary, verify that the preceding phase gate has been approved.
3. **Phase C optionality**: If the target stage is 9–12 and `structural_model_needed: false`, check whether the researcher chose to skip Phase C entirely or to run a lighter Stage 9. Block or adjust accordingly.

Additional check: Read the target stage's `stage_log.md` to understand the current state of the stage's outputs. The stage must have been started previously (fresh stages should use `/run-stage`).

If any prerequisite is not met, inform the researcher and suggest the appropriate action.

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

Follow the Manager Spawning Protocol from `00_admin/principal/spawning_protocol.md` with these modifications:

1. **Read the stage manager template**: `.claude/templates/stage_manager.md`.

2. **Fill in stage-specific parameters**: Stage number, name, and directory (from the stage-to-directory mapping in `00_admin/principal/pipeline_and_gates.md`) — identical to `/run-stage`.

3. **Fill in task-scoped objective and deliverables** — THIS IS THE KEY DIVERGENCE FROM `/run-stage`:

   `{{STAGE_DESCRIPTION}}`: Use this CANONICAL text VERBATIM (only fill bracketed placeholders):

   > You are executing a targeted ad-hoc task within Stage [N] ([Stage Name]). This stage has already produced outputs (see Existing Stage State in Upstream Context below). Your job is to execute the specific task the researcher requested — not to re-run the stage or revise existing outputs unless the task explicitly requires it.
   >
   > **Researcher's task**: [verbatim task description from $ARGUMENTS]
   >
   > **Important**: When you read `stage_context.md` during initialization, note the full stage objective and deliverables for orientation, but your scope is limited to the researcher's task above. Do not attempt to complete or re-run the stage's full deliverable set.

   `{{STAGE_DELIVERABLES}}`: Derive task-specific deliverables by:
   1. Reading the researcher's task description for explicit output mentions.
   2. Mapping those to the stage's standard subfolder layout (`code/`, `output/`, `figures/`, `tables/`).
   3. Writing a concise deliverable list. Example:
      > - Heterogeneity analysis script in `code/` (named descriptively)
      > - Results as new file or version-bump in `output/`
      > - Any new figures in `figures/`

   If the task is too abstract: "Deliverables to be determined by the manager based on the task decomposition. At minimum: analysis script(s) in `code/`, results in `output/`."

4. **Include existing stage state in upstream context**: `{{UPSTREAM_STAGE_OUTPUTS}}` includes everything `/run-stage` would, PLUS:

   > **Existing Stage State**: [directory listing of the stage's `output/`, `figures/`, `tables/`, `code/` + the running summary from `stage_log.md`]

5. **Distill relevant project brief sections**: Read `00_admin/project_brief.md` and select the sections relevant to this stage's function. Same as `/run-stage`.

6. **Distill relevant KB entries**: Per the KB distillation table in `00_admin/principal/context_distillation.md`, read and include the appropriate KB files for this stage. Flag entries older than `staleness_threshold_years` with `[review suggested]`. Same as `/run-stage`.

7. **Include findings ledger**: Pass the current `00_admin/findings_ledger.md` to the manager. Same as `/run-stage`.

8. **Rich-handoff context**: If this stage is a downstream partner in a rich-handoff pair (Stage 8, 9, or 10), include the full upstream stage outputs and grant standing read access. Same as `/run-stage`.

9. **Persona roster**: Read `00_admin/personas/PERSONA_INDEX.md`. Apply the "all primary, minimum 5" rule as default. May narrow the roster based on task relevance, but the minimum-5 rule still holds.

10. **Set diagnostic checkpoint**: Pass the `diagnostic_checkpoint_cycles` value from `00_admin/principal/principal_role.md` (§2 Project Configuration). Same as `/run-stage`.

11. **Set agent IDs**: Use `t`-prefixed agent IDs to distinguish task agents from stage-run agents:
    - Manager: `tmgr_[stage]_[task_short]` — `{{PARENT_ID}}` = `principal`
    - Workers: `twkr_[stage]_[task_short]_[subtask]` — `{{PARENT_ID}}` = manager ID
    - Verifiers: `tver_[stage]_[task_short]_[persona]` — `{{PARENT_ID}}` = manager ID
    - Criticizers: `tcrit_[stage]_[task_short]_[persona]` — `{{PARENT_ID}}` = manager ID

    Where `[task_short]` is a 2–4 word snake_case identifier derived from the task description. The `t` prefix stands for "task" — include a brief note explaining this convention so the Principal logs it in the execution trace session startup entry.

12. **Instruct the manager on stage log prefixing**: The assembled prompt instructs the manager to prefix its cycle entries with "Ad-Hoc Task: [short description]" so that task work is clearly distinguishable from full-stage execution in the log.

13. **Include new researcher inputs** (if any): If Step 2b's input processor agent identified new inputs relevant to this stage, include the file path(s) and the agent's routing summary in the manager's context. Same as `/run-stage`.

### Step 4: Spawn the Stage Manager

Spawn a sub-agent with the assembled prompt using **`mcp__spawn__subagent`**:

```
mcp__spawn__subagent tool call:
  prompt: [full assembled prompt content]
  model: "claude-opus-4-6"
  description: "Stage N ad-hoc task manager — [task_short]"
  timeout: 86400000
```

Managers receive full tool access (no `disallowedTools`). Each spawned
manager runs as an isolated `claude -p` process with a fresh 200K
context window.

### Step 5: Monitor and Process Completion

When the manager completes:

1. **Read the completion report**: Check deliverables status, open issues, and KB contribution candidates.
2. **Integration check**: Verify that task output coexists with existing stage outputs — new files are additive, version-bumps preserve prior versions, and issues are flagged rather than silently fixed.
3. **Process KB contributions**: Curate candidates per `00_admin/principal/knowledge_bank.md` — filter on generalizability, specificity, and contradiction/duplication. Accept, revise, or drop each candidate. Commit accepted entries to the KB repository.
4. **Commit to git**: Commit the full project state with message format: `ad-hoc-task: Stage N — [brief task description]` (truncate to ~60 chars if needed).
5. **Update the stage log**: Verify the manager appended its entries. Add a one-line note in the commit message referencing the task.
6. **Report to the researcher**: Summary of what was done and where outputs live.

## Scope Guardrails

**What `/run-task` is for:**
- Targeted analytical requests within a single stage's domain
- Follow-up exploration ("dig deeper into X")
- Alternative specifications ("re-run with a different control set")
- Additive analysis ("add heterogeneity analysis by subgroup Z")
- Targeted revisions ("redraft this section")

**What `/run-task` is NOT for:**
- Cross-stage work — the Principal detects this in Step 1 and redirects
- Changing the project's scope or identification strategy — use `/researcher-input`
- Running a stage for the first time — use `/run-stage`
