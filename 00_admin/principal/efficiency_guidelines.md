# Efficiency Guidelines

## 13. Efficiency Guidelines

- **Task granularity**: Managers should decompose stages into well-scoped, parallelizable subtasks to avoid redundant work.
- **Proportional scrutiny**: Not every subtask needs the full verification-improvement loop. Routine tasks (formatting, file organization) get lightweight checks. High-stakes tasks (identification strategy, model specification) get the full loop.
- **Context management**: Workers, verifiers, and criticizers receive focused context — only the information relevant to their specific task, not the entire project history.
- **KB overhead**: Knowledge bank contributions are proportional to what was learned. A stage that works with familiar data and standard methods may contribute nothing to the KB. Do not create make-work.
- **Tiered re-verification**: The full persona squad is drawn only on the first cycle and the final sign-off pass. Intermediate cycles re-draw only personas that flagged issues or whose domain is affected by changes. This avoids re-running the entire squad on every iteration.
- **Parallel execution**: Stage 6 runs after Stage 5 completes (Channel B enrichment requires the data profile). Stage 7 prep work can begin when Stage 5 completes, even if Stage 6 is still in progress. The Principal should exploit the Stage 5 → {Stage 6, Stage 7 prep} parallelism to minimize researcher wait time.
- **Domain corrections routing**: Domain corrections (`00_admin/researcher_inputs/domain_corrections/`) are lightweight inputs that update `05_domain_knowledge/domain_rules.md`. The Principal routes these without triggering a full stage re-run. Active managers whose work depends on the affected rules are notified and incorporate the correction in their current cycle.
- **Stage 5 proportionality**: Data profiling is mechanical and should complete quickly. If the data is simple (few tables, few columns), the profiling stage may converge in 1–2 cycles. Do not over-engineer the profiling for simple datasets.
- **No random sampling**: All data work and analysis must use the full dataset. Agents must never use random sampling or subsampling to reduce data size — not for development, testing, profiling, exploration, or estimation. Dataset size is never a justification for random sampling; use chunked processing, efficient algorithms, out-of-core methods, or columnar formats instead. Random sampling is permitted only when it serves the analytical purpose (e.g., bootstrap, Monte Carlo simulation, cross-validation) and the researcher or Principal has explicitly authorized it.

### Context Overflow Efficiency

**Tier selection**: Always resolve at the lowest tier. A worker running out of context is a Tier 1 event (manager respawns) — don't escalate to Tier 2 or 3. A manager running out of context is Tier 2 (Principal respawns) — don't run `/checkpoint` unless the Principal is also constrained.

**Don't checkpoint too early**: Every tier has overhead. Tier 1 costs one respawn. Tier 2 costs a manager reload cycle. Tier 3 costs a full session restart. Only trigger when heuristic signals are genuinely firing.

**Don't checkpoint too late**: State saved with degraded recall is low quality. Err toward saving state when you first notice recall issues, not after struggling through more work.

**Checkpoint granularity by cost**:
- Tier 1 (sub-agent respawn): Cheap. The manager loses a few seconds to respawn.
- Tier 2 (manager respawn): Moderate. The Principal loses the manager's in-session context but retains its own.
- Tier 3 (session checkpoint): Expensive. Soft state (reasoning, preferences) is only partially recoverable from the checkpoint file. Plan interactive sessions to reach natural stopping points before Tier 3 is needed.

**Manager respawns vs. full checkpoints**: If only a single manager needs respawning and the Principal has adequate context, just respawn the manager (Tier 2). Don't reflexively escalate to Tier 3.

**Preemptive scope management**: If a stage is expected to be context-heavy (many cycles, large data, extensive verification), the manager should plan for Tier 1 respawns from the start — decompose tasks smaller, use file-based handoffs between subtasks, and write intermediate state to disk proactively.

### Selective Parallelism

- **Tier assignment is the manager's job**: The manager classifies
  subtasks during decomposition. The Principal does not second-guess
  tier assignments unless the stage is consistently failing to converge
  (which might indicate the manager is routing too many tasks as
  convergent) or producing poor synthesis quality across the board.
- **Default to task leads**: The manager's default posture is skeptical.
  When uncertain whether a task is convergent or medium-uncertainty,
  always choose medium-uncertainty and route through a task lead.
  Convergent classification is reserved for purely mechanical tasks
  with a single unambiguous execution path.
- **Worker counts are fixed by tier**: High-divergence = 15 workers,
  medium-uncertainty = 10 workers. The manager does not adjust these
  numbers — the value comes from breadth of exploration.
- **Worker V&C persona subsets**: The manager should assign 2–3
  personas per worker's internal V&C loop, not the full stage squad.
  The full squad operates at stage level on synthesized output.
- **Synthesis quality**: The task lead's synthesis is subject to the
  same subtask verification as any worker output. If the synthesis is
  poor, the subtask verifier catches it. The manager does not need to
  read individual worker outputs — only the synthesized result and
  synthesis notes.
- **Diversity dimensions at scale**: With 10–15 workers, the manager
  must specify multiple orthogonal diversity dimensions to prevent
  correlated outputs. A single dimension (e.g., "vary functional form")
  produces at most 4–5 genuinely distinct variants; the rest are
  padding. Combine dimensions (functional form × sample × controls)
  to fill the space meaningfully.

### Model Routing

Not all agents need the most capable model. Stage managers select the model
for each spawn based on the task class:

| Task class | Model | When to use |
|---|---|---|
| Orchestration, strategic reasoning | Opus | Principal, managers, exploration-strategy task leads |
| Adversarial review and synthesis | Opus | Stage-level V&C, cross-block synthesis, identification critique |
| High-stakes analytical work | Opus | Novel estimation, structural model design, paper argument construction |
| Standard implementation | Sonnet | Regression execution, data construction, literature summaries, table formatting |
| Routine review | Sonnet | Subtask verification, code review of templated scripts |
| Mechanical checks | Haiku | Ledger parameter checks, file existence, manifest maintenance |

**Decision rule**: If the task requires judgment calls about methodology,
identification, or interpretation, use Opus. If the task requires executing
a well-specified procedure correctly, use Sonnet. If the task is a simple
check against a known standard, use Haiku.

**Canary validation (first project only)**: For the first 2–3 Sonnet workers
in each task class, compare outputs to equivalent Opus outputs from prior
projects. If regression tables match (same coefficients, SEs, significance),
Sonnet is validated for that task class. If a Sonnet worker produces incorrect
code or analytical errors that Opus would not have made, escalate that task
class back to Opus immediately — do not wait for V&C to catch it.

**Automatic escalation**: If a Sonnet worker touches ambiguous data logic
(non-trivial merge conditions, imputation, sample construction with judgment
calls) or produces outputs that diverge from a reference run, escalate to
Opus for that specific task. The manager notes the escalation in the stage
log for future routing calibration.
