# /checkpoint — Save Session Checkpoint for Pipeline Continuity

You are the Project Principal. Save a comprehensive session checkpoint to enable seamless continuity when the pipeline resumes in a new session. This command implements Tier 3 of the context overflow protocol — the only tier that requires researcher intervention.

## Three-Tier Architecture Overview

Context overflow is handled at three tiers, resolving at the **lowest possible level**:

| Tier | Agent | Handler | Researcher? | Mechanism |
|------|-------|---------|-------------|-----------|
| 1 | Worker / Task Lead / Verifier / Criticizer / Helper | Manager respawns | No | `overflow_*.md` file, manager respawns agent with saved state |
| 2 | Manager | Principal respawns | No | `manager_checkpoint.md`, Principal respawns manager with checkpoint report |
| 3 | Principal | Researcher restarts session | Yes | `/checkpoint` command, full checkpoint file saved |

Most overflows are Tier 1 or Tier 2 and resolve autonomously. The researcher only intervenes for Tier 3 (the Principal itself is constrained).

### Tier 1: Sub-Agent Respawn (Manager Handles)

When a worker, task lead, verifier, criticizer, or helper reaches context limits:
1. The sub-agent writes its partial state to an overflow file (`overflow_*.md`) in the stage directory.
2. The sub-agent reports to its manager.
3. The manager reads the overflow file, decides whether to respawn (remaining work is clear) or restructure (task was too broad), and spawns a fresh agent with the saved state.
4. No escalation to the Principal unless the manager itself is also constrained.

### Tier 2: Manager Respawn (Principal Handles)

When a stage manager reaches context limits:
1. The manager writes a `manager_checkpoint.md` report in the stage directory.
2. The manager reports to the Principal.
3. The Principal reads the checkpoint report, assembles a fresh manager context including the checkpoint, and respawns the manager.
4. The respawned manager follows its Mid-Stage Reload Procedure supplemented by the checkpoint report.
5. No researcher involvement unless the Principal is also constrained — in which case, escalate to Tier 3.

### Tier 3: Session Checkpoint (This Command)

When the Principal's own context is constrained, it runs `/checkpoint`. This saves comprehensive soft state, persists all structural state, and instructs the researcher to start a new session.

## Procedure

### Step 1: Signal Active Sub-Agents to Complete or Report

Allow current atomic work to finish. If any managers are actively running stages:
- If the manager is close to completing its current action (e.g., finishing a verification cycle), let it finish.
- If the manager has significant work remaining, instruct it to write its own checkpoint (`manager_checkpoint.md`) and report back.
- Collect any in-flight state from each active agent.

### Step 2: Persist All Structured State

Ensure all structural state is current:
- All stage logs are up to date with the latest cycle results, decisions, and status.
- All git commits are current — every completed stage should already be committed.
- Any pending knowledge bank contributions are processed and committed.
- All decision records are written for decisions made this session.
- Any researcher inputs captured this session are processed and manifested.
- The researcher input processed manifest is up to date (so the next session's scan doesn't re-process inputs).

### Step 3: Determine Checkpoint Scope

Assess what soft state needs to be captured. The scope ranges from lightweight to maximum:

- **Lightweight** (between stages, clean handoff): Primarily execution plan position and any cross-stage reasoning. Most state is already in stage logs and decision records.
- **Moderate** (mid-stage, between cycles): Add in-flight verification/criticism patterns, emerging hypotheses, and the manager's current reasoning trajectory.
- **Maximum** (mid-interview with researcher, or mid-escalation): Add full researcher interaction context — communication preferences, domain expertise demonstrated, reactions, interview state with complete Q&A reconstruction, planned next questions.

### Step 4: Write the Checkpoint File

Write the checkpoint using the template at `.claude/templates/checkpoint_template.md`. The template has 9 sections:

1. **Pipeline Position** — Active stage, phase, overall progress, per-stage status table, and phase gate history.
2. **Key Decisions & Rationale** — Every significant decision with reasoning, including rejected alternatives. References decision record files within stage directories.
3. **Structured State — Active Stage Detail** — Precise active stage position: cycle number, execution loop phase, last/next action, and active sub-agents at checkpoint time.
4. **In-Flight Reasoning & Soft State** — Hypotheses, verification/criticism patterns, active judgment calls, mental model of remaining work, concerns and risks. *This section is what distinguishes a checkpoint from a status report.*
5. **Researcher Interaction Context** — Communication preferences, explicit instructions, domain expertise profile, reactions and priorities, interview state if applicable.
6. **Technical & Configuration State** — Model, KB path, runtime parameters, naming conventions.
7. **Files & Artifacts Inventory** — Files created/modified this session with state and priority for resuming agent.
8. **Open Questions & Known Issues** — Unresolved issues, pending escalations, ambiguities, accepted limitations.
9. **Resumption Instructions** — Prioritized task list, things NOT to redo, pitfalls to watch for. Written as imperative commands.

**Write every section with extreme care.** Section 4 (Soft State) is the highest-value section — structural state can be recovered from the filesystem; soft state (reasoning, intuitions, emerging patterns) cannot. Section 9 (Resumption Instructions) is written as imperative commands: "When you resume, do these things in this order."

Save to **two locations**:
- `00_admin/checkpoints/checkpoint_YYYY-MM-DD_HHMMSS.md` — timestamped archive copy.
- `00_admin/checkpoints/latest_checkpoint.md` — overwritten each time for easy access by the resuming Principal.

### Step 5: Update the Continuation Note

Write (or update) the continuation note at `00_admin/status_reports/continuation_note.md`:

```markdown
# Continuation Note
**Date**: [timestamp]
**Last completed stage**: Stage [N] — [Name]
**Next stage to run**: Stage [M] — [Name]
**Current phase**: [X]
**Phase gate status**: [approved/pending]
**Pending actions**: [any unresolved items]
**Unprocessed researcher inputs**: [any inputs detected but not yet fully routed]
**Checkpoint file**: 00_admin/checkpoints/checkpoint_YYYY-MM-DD_HHMMSS.md
**Context note**: Principal session ended due to context limits.
  Resume with /run-project — the startup protocol will re-establish state
  and the checkpoint will restore soft state.
```

This provides backward compatibility with the existing continuation mechanism and points to the full checkpoint.

### Step 6: Git Commit All State

Commit all persisted state:

```bash
git add -A && git commit -m "checkpoint: Tier 3 session checkpoint at Stage [N], [brief description of state]"
```

This ensures the resuming session sees all state in version control.

### Step 7: Inform the Researcher

Present clear resumption instructions:

```
Session checkpoint saved.

All pipeline state has been committed. To continue, start a new session and run:

  /run-project

The startup protocol will:
1. Re-establish structural ground truth from git, stage logs, and filesystem.
2. Read the checkpoint file to recover reasoning context, preferences, and soft state.
3. Resume from Stage [M] per the checkpoint's resumption instructions.

Checkpoint file: 00_admin/checkpoints/checkpoint_YYYY-MM-DD_HHMMSS.md
```

---

## Auto-Checkpoint Triggers

Each tier has heuristic triggers. These are qualitative signals, not hard token counts, because agents don't have reliable access to token counts.

### Tier 1 Triggers (Sub-Agent -- Manager Respawns)

Initiate Tier 1 overflow protocol when any of these fire:
- Task scope growth beyond initial specification.
- Cross-referencing many files with degrading coherence.
- Degraded recall of earlier analysis or reasoning.
- Extended researcher interview (15+ exchanges) with substantial domain content.

### Tier 2 Triggers (Manager -- Principal Respawns)

Initiate Tier 2 checkpoint when any of these fire:
- Completed 3+ full verification-criticism cycles in this session.
- Spawned 8+ sub-agents (workers + verifiers + criticizers) in this session.
- Loaded and processed large artifacts across the session.
- Degraded recall of earlier cycle results or own reasoning.

### Tier 3 Triggers (Principal -- `/checkpoint`)

Initiate `/checkpoint` when any of these fire:
- Processed completion reports from 3+ stages in this session.
- Next stage is a rich-handoff stage (7 to 8, 8 to 9, 9 to 10) and significant context already loaded.
- Losing precision about earlier decisions or needing to re-read artifacts already processed.
- 10+ back-and-forth exchanges with the researcher on a complex topic.
- Processed 2+ escalations or cross-stage feedback loops.
- A manager requests respawn AND the Principal is itself near capacity.

---

## Resumption Protocol

When the next session starts and runs `/run-project` (or `/run-phase`), the startup protocol:

1. **Establishes structural ground truth** from git, stage logs, and filesystem (the standard triangulation — steps 1-7 of the startup protocol).
2. **Reads the checkpoint** at `00_admin/checkpoints/latest_checkpoint.md` (step 7b of the startup protocol). This provides soft state: in-flight reasoning, researcher preferences, judgment calls.
3. **Reconciles**: If the checkpoint and triangulated state disagree on structural facts (stage status, cycle number, file existence), the triangulated state wins. The checkpoint is trusted only for soft state.
4. **Resumes per the checkpoint's Section 9** (Resumption Instructions) — the prioritized task list, things not to redo, and pitfalls to watch for.

The checkpoint **supplements** structural state recovery — it never **replaces** it. Ground truth always comes from the filesystem and git.
