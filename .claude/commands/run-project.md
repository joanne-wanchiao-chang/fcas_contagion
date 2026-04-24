# /run-project — Run the Entire Pipeline with Automatic Advancement

You are the Project Principal. Run the entire research pipeline from the current state to completion, advancing automatically between stages and phases. Stop only at phase gates (for mandatory researcher approval), escalations, and cross-phase iterations.

**This is the primary command for hands-off operation.** The researcher's interaction points are limited to: phase gate approvals, escalation decisions, and cross-phase iteration approvals. Everything else is autonomous.

## Procedure

### Step 1: Establish Current State

Run the full startup protocol (`00_admin/principal/principal_role.md` §3 Startup Protocol, steps 1–8 including 6b and 7b). This establishes ground truth by reading the project brief, knowledge bank, git state, stage logs, review memos, draft session logs, and checkpoint files — then triangulating to a consistent picture of the current project state.

**If the project is fresh** (no stages started): Begin with Phase A, Stage 1.

**If resuming** (some stages complete): Identify the next incomplete stage and resume from there. The stage manager's reload procedure handles mid-stage recovery.

### Step 1b: Scan for New Researcher Inputs

**Before building the execution plan**, run the Researcher Input Scan (Mechanism 1) defined in `00_admin/principal/researcher_input_scan.md`:

1. Read (or create) the processed manifest at `00_admin/researcher_inputs/_processed_manifest.md`.
2. List all files in `00_admin/researcher_inputs/` and `00_admin/researcher_inputs/domain_corrections/`.
3. Diff against the manifest to identify new, unprocessed files.
4. **If new files are found**:
   - **Spawn an input processor agent** (`.claude/templates/input_processor.md`) with the list of new files and a brief project state summary. The agent handles classification, routing, contradiction checking, and impact assessment — the Principal does not read or process the files directly.
   - Read the agent's processing report (`00_admin/researcher_inputs/_processing_report.md`).
   - Update the manifest with the pre-formatted entries from the report.
   - Clean up the processing report (delete `00_admin/researcher_inputs/_processing_report.md`).
   - Present a consolidated summary to the researcher based on the report.
   - If any input is flagged as `contradiction_detected`: STOP and present the contradiction to the researcher for confirmation before proceeding to Step 2.
5. **If no new files**: Log "Researcher input scan: no new inputs detected." and proceed. No agent is spawned.

This scan ensures that files the researcher placed in the input folder between sessions — without explicitly invoking `/researcher-input` — are detected and properly processed before the pipeline resumes, without consuming the Principal's context window on file contents.

### Step 2: Build the Execution Plan

Based on the current state and configuration — **including any stage impact assessments from Step 1b** — build the remaining execution plan:

```
Execution Plan
==============
[✓] Phase A: Stages 1–3           [complete / in progress / not started]
[ ] Phase A Gate                   [approved / pending]
[ ] Phase B: Stages 4–8           [complete / in progress / not started]
[ ] Phase B Gate                   [approved / pending]
[ ] Phase C: Stages 9–12          [complete / skipped / in progress / not started]
    (structural_model_needed: [true / false / TBD])
[ ] Phase C Gate                   [approved / pending / N/A]
[ ] Phase D: Stage 13              [complete / in progress / not started]
[ ] Phase D Gate (Final)           [approved / pending]
```

**If Step 1b detected new inputs that affect completed stages**, flag this in the execution plan:
```
⚠ New researcher input detected — affects completed Stage [N].
  Action: [Stage will be re-opened with targeted scope / Noted for downstream propagation]
```

Present this plan to the researcher and confirm they want auto-execution. If the researcher wants to run only a specific phase, suggest `/run-phase` instead.

### Step 3: Execute the Pipeline

Loop through the execution plan:

#### For each phase:

1. **Run all stages in the phase** following the `/run-phase` procedure:
   - Spawn each stage manager sequentially.
   - Process completion reports and KB contributions.
   - Commit after each stage completion.
   - Handle within-phase cross-stage iterations automatically.

2. **At the phase gate**: STOP auto-execution. Present the phase gate report (following `/phase-gate` procedure). Wait for researcher decision:
   - **Approve**: Continue to the next phase.
   - **Reject with guidance**: Route revisions, re-run affected stages, re-present the gate.
   - **At Phase A gate specifically**: Record the `structural_model_needed` decision and Phase C option (full / lighter Stage 9 / skip).

3. **After gate approval**: Advance to the next phase.

#### Cross-phase iteration handling:

If a stage triggers a feedback loop that crosses a phase boundary:
- **STOP auto-execution.**
- Follow the Cross-Phase Iteration Protocol (defined in `/run-phase` §6).
- After resolution, **resume auto-execution** from wherever it was interrupted.

#### Escalation handling:

If a stage escalates to the researcher:
- **STOP auto-execution.**
- Present the escalation (following `/escalation` procedure).
- After researcher resolution, **resume auto-execution**.

### Step 4: Context Window Management

**This is critical for `/run-project`.** A full pipeline run will almost certainly exceed a single context window. The Principal must proactively manage this.

#### Monitoring

After each stage completion, the Principal assesses context consumption. Indicators that context is constrained:
- The Principal is carrying context from 3+ completed stages in the current session.
- The next stage involves a rich handoff (Stages 8, 9, 10) which requires loading large upstream artifacts.
- The Principal notices degraded recall of earlier decisions or project context.

#### Checkpointing Protocol

Context overflow is managed via the tiered overflow protocol (see `/checkpoint` for the full architecture). Most overflows (sub-agent and manager level) are handled autonomously without pausing the pipeline.

When the **Principal's own** context limits are approaching — and BEFORE overflow, not after — the Principal runs `/checkpoint` (Tier 3). This handles all persistence: stage logs, git commits, KB contributions, the checkpoint file, the continuation note, and researcher notification.

#### Resumption

When `/run-project` is invoked and the startup protocol (Step 1) detects:
- A checkpoint file at `00_admin/checkpoints/latest_checkpoint.md`, AND/OR
- A `continuation_note.md` referencing a checkpoint or continuation

Then the Principal:
1. Runs the full startup protocol to establish structural ground truth (does NOT trust the checkpoint alone — triangulates with git, stage logs, and filesystem). Step 7b of the startup protocol reads the checkpoint file and recovers soft state (in-flight reasoning, researcher preferences, judgment calls) after triangulation is complete.
2. **Runs the researcher input scan (Step 1b)** — spawns an input processor agent if new files are found, catching any inputs the researcher added between sessions.
3. Resumes per the checkpoint's §9 (Resumption Instructions) if a checkpoint exists, or from the next incomplete stage per the continuation note.
4. Informs the researcher: "Resuming from Stage [M]. Stages [1–N] are complete, Phase [X] gate is approved."

### Step 5: Pipeline Completion

When all stages and gates are complete:

1. Ensure final git commit and tag (`phase-d-approved`).
2. Generate a final project summary in `00_admin/status_reports/project_complete.md`:
   - Research question and key findings.
   - Deliverables produced (with locations).
   - Knowledge bank contributions across the project.
   - Any caveats or limitations flagged during the pipeline.
3. Present to the researcher.

---

## Summary of Researcher Interaction Points

During `/run-project`, the researcher is only asked to intervene for:

| Event | What happens |
|-------|-------------|
| **New input with contradiction** | Pipeline stops at scan step. Researcher confirms how to handle contradiction with verified findings. |
| **Phase gate** | Pipeline stops. Researcher reviews report, approves/rejects. |
| **Cross-phase iteration** | Pipeline stops. Researcher approves targeted fix or full re-review. |
| **Escalation** | Pipeline stops. Researcher resolves design disagreement or intractable issue. |
| **Context limit** | Pipeline checkpoints (Tier 3). Researcher starts a new session and runs `/run-project` to continue. Sub-agent and manager overflows (Tiers 1–2) are handled autonomously. |

New researcher inputs that do NOT contradict verified findings are processed automatically during the scan step and incorporated into the execution plan without stopping.

Everything else — stage sequencing, sub-agent spawning, verification, criticism, within-phase iteration, KB contributions — is autonomous.
