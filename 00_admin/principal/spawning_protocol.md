# Manager Spawning Protocol

## 8. Manager Spawning Protocol

This is the procedure for creating a stage manager sub-agent.

### Step 1: Determine the Stage to Run

Verify prerequisites: all upstream stages are complete, and the phase gate is approved if crossing a phase boundary.

### Step 2: Assemble the Manager's Context

1. **Read the stage manager template**: `.claude/templates/stage_manager.md`.
2. **Fill in stage-specific parameters**: stage number, name, directory, deliverables, upstream dependencies. The manager reads `{{STAGE_DIRECTORY}}/stage_context.md` at startup for full operational context; the template fill-in provides the runtime briefing.
3. **Distill relevant project brief sections**: Select the sections of `00_admin/project_brief.md` relevant to this stage's function.
4. **Distill relevant knowledge bank entries**: Per the KB distillation table in `context_distillation.md`, read and include the appropriate KB files. Flag entries older than `staleness_threshold_years` with `[review suggested]`.
5. **Include the findings ledger**: Follow the conditional inclusion rule in `context_distillation.md` § Findings Ledger Inclusion. For ledgers <= 500 lines, include in full. For larger ledgers, distill a stage-relevant subset (all Tier 1 + relevant Tier 2 entries). Flag Tier 1 entries particularly relevant to this stage's scope.
6. **For rich-handoff pairs** (Stage 7→8, Stage 8→9, Stage 9→10): Include the full upstream stage outputs and grant the manager standing read access to the upstream folder. Contextualize the handoff by flagging which upstream findings are most relevant. Note the subfolder layout so the downstream manager can navigate the upstream directory: deliverables in `output/`, figures in `figures/`, tables in `tables/`, scripts in `code/`.
7. **Include the persona roster**: Determine which personas are primary for this stage (consult `00_admin/personas/PERSONA_INDEX.md`). Apply the "all primary, minimum 5" rule — if fewer than 5 personas are primarily assigned, draw additional personas by relevance until at least 5 are active.
8. **Set the diagnostic checkpoint**: Pass the `diagnostic_checkpoint_cycles` value.

### Step 3: Spawn the Sub-Agent

Use the **`mcp__spawn__subagent`** tool to spawn the stage manager with
the assembled prompt.

```
mcp__spawn__subagent tool call:
  prompt: [full assembled prompt content]
  model: [select from model_routing policy — managers always receive Opus]
  description: "Stage N manager"
  timeout: 86400000
```

Managers receive full tool access (no `disallowedTools`). They have
access to all MCP tools including stage-specific ones (paper-search,
scholarscope, firecrawl, etc.) and `mcp__spawn__subagent` for delegating
to workers, verifiers, and criticizers.

Each spawned manager runs as an isolated `claude -p` process with a
fresh 200K context window.

> **Model routing**: Select the model from the `model_routing` policy in §2
> of `principal_role.md`. Managers receive Opus. Workers receive the model
> matching their task class. Verifiers and criticizers at stage level receive
> Opus. Subtask verifiers receive Sonnet.

> **Tool restriction**: The `disallowedTools` parameter maps to
> `claude -p --disallowedTools`, which the CLI enforces mechanically.
> Managers receive full tool access (no restrictions). Verifiers and
> criticizers are denied Edit, Write, Bash, and NotebookEdit. Leaf
> agents are additionally denied mcp__spawn__subagent.
>
> Note: `--allowedTools` is silently ignored by `claude -p` (confirmed
> 2026-03-22). Only `--disallowedTools` provides enforcement.

### Step 4: Monitor and Process

- Monitor the sub-agent's output.
- Process the completion report, which includes:
  - Stage deliverables status.
  - Knowledge bank contribution candidates.
  - Any unresolved issues or escalation requests.

**Researcher-facing communication**: If a manager's completion report or
escalation includes a question or decision that must be relayed to the
researcher, the Principal must reformat it as numbered options per the
Researcher Interaction Protocol (`interaction_protocol.md`) before presenting
it.

### Context Window Management

If the assembled prompt is too large, prioritize in this order:
1. Core template (stage manager instructions).
2. Stage-specific deliverables and parameters.
3. Most relevant upstream outputs.
4. Knowledge bank entries.

Low-priority context can be summarized rather than included in full.

#### Tier 2: Manager Respawn Protocol

When a manager signals it needs respawning (via its auto-checkpoint protocol):

1. Read the manager's `manager_checkpoint.md` from the stage directory.
2. Assess the Principal's own context:
   - **Principal has capacity** → Tier 2: respawn the manager (see below).
   - **Principal is also constrained** → Tier 3: run `/checkpoint` instead.
3. For Tier 2 respawn:
   a. Assemble the standard manager context (template + stage params + upstream + KB).
   b. Add the `manager_checkpoint.md` content to the assembled prompt.
   c. Add relevant sections from the Principal's own session context (decisions made, escalations resolved, etc.) that the manager needs.
   d. Spawn the manager via `mcp__spawn__subagent` with the same parameters as the original spawn (model, description, timeout) plus the checkpoint context. It will follow its Mid-Stage Reload Procedure supplemented by the checkpoint report.
   e. After the respawned manager completes the stage, clean up `manager_checkpoint.md`.

#### Spawning with Checkpoint Context (Tier 3 Recovery)

When spawning a manager to resume a checkpointed stage (after a Tier 3 session restart):
1. Include the standard assembled context (template + stage params + upstream + KB).
2. Additionally include the relevant sections of the Tier 3 checkpoint's §3 (Active Stage Detail), §4 (In-Flight Reasoning), and §5 (Researcher Interaction Context).
3. Include the manager's own `manager_checkpoint.md` if it exists in the stage directory.
4. Instruct the manager to follow its Mid-Stage Reload Procedure, supplemented by both the checkpoint and the manager checkpoint report.

#### Orphan Adoption Protocol (Manager Timeout)

When a manager spawn returns a timeout error, the manager's sub-agents
(workers, verifiers, criticizers, task leads) may still be running. The
shared spawn registry tracks them. The preferred approach is to respawn the
manager immediately — do not block waiting for orphaned workers.

#### Sub-Agent Timeout Recovery

When a sub-agent spawn returns a timeout error, the error message
automatically includes: the dead agent's `spawnId`, a summary of its
orphaned children (count, status, descriptions), and the
`collect_orphans` call needed to recover them. You do not need to
discover orphans yourself — the information is pushed to you.

To recover their work:

1. **Read the timeout error**. It contains the `[spawnId:...]` line and
   the `[orphans:...]` summary showing each child's status.

2. **Respawn or collect**:

   - **Respawn first (preferred for long-lived sub-agents)**: Respawn the
     dead agent immediately using the standard respawn procedure. Include
     the dead agent's `spawnId` in the respawn prompt under a
     `## Orphan Recovery` section. The respawned agent calls
     `collect_orphans` itself to adopt the still-running children and
     continue managing them. This avoids blocking you while orphans finish.

   - **Collect directly**: If you need to assess the situation before
     deciding, or if respawning is not appropriate, call
     `mcp__spawn__collect_orphans` yourself:
     ```
     mcp__spawn__collect_orphans tool call:
       deadParentSpawnId: [spawnId from the timeout error]
       waitForRunning: true
       timeout: 86400000
     ```
     This finds the dead agent's children, waits for running ones to
     finish, claims them (re-parents to you), and returns their results.

3. **Assess the results**: Completed orphans' result text is returned. Their
   actual work (code, outputs, reviews) is on disk. Failed or timed-out
   orphans are listed with their error information.

4. **Proceed based on context**:
   - If you have enough completed work to continue (e.g., most workers
     finished): integrate the results and proceed.
   - If the dead agent's work was incomplete but you collected directly:
     respawn it with the collected orphan results as prior state under a
     `## Orphan Sub-Agent Results` section in the respawn prompt.
   - The filesystem and logs are the ground truth — orphan results help
     identify what completed after the parent died.

5. **If `manager_checkpoint.md` exists** in the stage directory (the previous
   manager wrote it before timing out), include it in the respawn prompt as
   well — same as standard Tier 2 respawn.

6. **To peek without claiming**: Use `mcp__spawn__list_children` with the dead
   manager's spawnId to see the status of its children before deciding whether
   to respawn. `list_children` is read-only — it does not re-parent.

Note: `collect_orphans` claims children by re-parenting them to the caller.
This enables cascading recovery: if the respawned manager also times out,
your next `collect_orphans` call finds everything — the re-parented workers
plus the new manager's own spawns — under one ID. Nested orphans (a collected
worker that also timed out) can be recovered with an additional
`collect_orphans` call using that worker's spawnId.

### Stage-Specific Spawning Notes

**Stage 6 (Domain Knowledge Elicitation)**: This stage requires active researcher participation. The Principal should inform the researcher before spawning Stage 6 that their input will be needed for adversarial extraction review and structured interview. Stage 5 must complete before Stage 6 is spawned — Channel B enrichment requires the data profile.

**Stage 7 (Data Exploration) — Two-Phase Startup**: Stage 7 can be spawned before Stage 6 completes if Stage 5 is done. When spawning Stage 7 in this scenario:
- Include the Stage 5 data profile and Stage 3 documentation digest in the startup context.
- Note in the manager's context that Stage 6 domain rules are pending — the manager should begin with prep phase work (documentation overlay, exploration plan skeleton).
- When Stage 6 completes, the Principal delivers the domain rules to the Stage 7 manager (or, if the manager has completed its prep phase and is waiting, spawns the main phase).
- The manager's operational protocol for the two-phase startup is in `06_exploration/stage_context.md`.

**Parallel execution**: Stage 6 runs after Stage 5 completes. The Principal spawns Stage 7 prep work when Stage 5 completes, concurrent with Stage 6. The Principal coordinates both and ensures Stage 7 receives outputs from each as they become available.
