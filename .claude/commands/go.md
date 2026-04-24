# /go — Project Startup Menu

Display the session startup menu. This is the recommended entry point when
opening a new Claude Code session.

Can also be invoked mid-session to return to the top-level menu. If currently in
a mode (Review, Draft, Meeting) or mid-execution, confirm that the researcher
wants to exit the current mode before displaying the menu.

**Argument**: `$ARGUMENTS` — ignored (this command takes no arguments).

## Procedure

### Step 0: Mid-Session Check

If this is not the first interaction in the session (i.e., prior conversation
exists):

- If currently in Review, Draft, or Meeting mode: ask the researcher if they
  want to exit the current mode. If they decline, return to the current mode
  without displaying the menu.
- If mid-execution (Principal running a stage): suggest checkpointing before
  switching. If the researcher wants to continue execution instead, return to
  it without displaying the menu.

If this is the first interaction (or the researcher confirms they want the
menu), proceed.

### Step 1: Background Data Collection

Run the upstream check and state detection **in parallel** (two bash tool calls
in a single message) to minimize startup latency:

**Upstream check:**

```bash
scripts/check_upstream.sh
```

Parse the output. Set `update_available` based on `UPDATE_AVAILABLE`:
- `true` → update option will appear in the menu
- `false` → no update option
- `inconclusive` → show a subtle note in the menu header:
  "(Could not check for pipeline updates — network may be unavailable)"

**State detection:**

```bash
scripts/detect_state.sh
```

Parse the output to extract: `STATE`, `PROJECT_TITLE`, `LAST_COMPLETED_STAGE`,
`LAST_COMPLETED_NAME`, `CURRENT_PHASE`, `NEXT_STAGE`, `NEXT_STAGE_NAME`,
`PENDING_PHASE_GATE`, `PENDING_PHASE_GATE_PHASE`, `PENDING_ESCALATION`,
`PENDING_ESCALATION_COUNT`, `PENDING_RESEARCHER_INPUT`, `HAS_CHECKPOINT`.

Construct `$PENDING_LINE` from the detection output:
- If `PENDING_PHASE_GATE=true`: append `"⚠ Phase $PENDING_PHASE_GATE_PHASE gate pending"`
- If `PENDING_ESCALATION=true`: append `"⚠ $PENDING_ESCALATION_COUNT pending escalation(s)"`
- If `PENDING_RESEARCHER_INPUT=true`: append `"📋 New researcher input detected — will be processed at execution startup"`
- If `HAS_CHECKPOINT=true`: append `"💾 Session checkpoint available"`
- Separate multiple items with ` | `. If none apply, `$PENDING_LINE` is empty.

### Step 2: (Merged into Step 1)

State detection is performed by `scripts/detect_state.sh` in Step 1. The
`STATE` value determines which menu to display in Step 3.

### Step 3: Present Menu

Present the menu appropriate to the detected state. Follow the Researcher
Interaction Protocol (`00_admin/principal/interaction_protocol.md`) for all
option presentations.

**Dynamic update option**: When `update_available = true`, prepend the update
option as the first option with a `⚠` marker. All other options shift up by one
number. When `update_available = false` (or the check was skipped/failed), no
update option appears and options start from 1.

---

#### State = UNINITIALIZED

*The upstream update check is always skipped for this state (pre-flight: no
project brief), so the update option never appears here.*

```bash
RESULT=$(scripts/menu.sh select \
  --header "Welcome to the Empirical Economic Research Pipeline.\n\nNo project has been initialized yet." \
  --recommended 1 \
  "→ Start a new project — run the full project initialization (brief interview, MCP verification, git setup)" \
  "I've already prepared a project brief — skip the interview and initialize from an existing brief file" \
  "Just exploring — show me a summary of how this pipeline works")
```

| Choice | Action |
|--------|--------|
| 1 | Run `/start-project` |
| 2 | Ask the researcher for the brief file path. Copy to `00_admin/project_brief.md`. Then run `/start-project` (which detects the existing brief at its Step 1 and skips the interview). |
| 3 | Present a concise pipeline overview: 4 phases, 13 stages, 4 operational modes (Execute, Review, Draft, Meeting), phase gates, and the role hierarchy. Then re-display this menu. |

---

#### State = BRIEF_EXISTS_NO_STAGES

```bash
# Build option list dynamically
OPTIONS=()
if [ "$update_available" = "true" ]; then
  OPTIONS+=("⚠ Update pipeline — review and apply $N upstream changes")
fi
OPTIONS+=(
  "Start the pipeline — begin with Stage 1 (Project Intake & Scoping)"
  "Review/edit the project brief first"
  "Check project status"
)

RESULT=$(scripts/menu.sh select \
  --header "Welcome back. Your project brief exists but no stages have been started yet.\n\nProject: $PROJECT_TITLE" \
  "${OPTIONS[@]}")
```

| Base Option | Action |
|-------------|--------|
| Update pipeline | Run `/update-pipeline`. On completion, re-display this menu. |
| Start the pipeline | Run `/run-project` |
| Review/edit the brief | Display the project brief content. Enter a conversational edit mode where the researcher can request modifications to specific sections. Save changes to `00_admin/project_brief.md`. Then re-display this menu. |
| Check project status | Run `/status`. Then re-display this menu. |

---

#### State = IN_PROGRESS

```bash
# Build option list dynamically
OPTIONS=()
if [ "$update_available" = "true" ]; then
  OPTIONS+=("⚠ Update pipeline — review and apply $N upstream changes before continuing")
fi
OPTIONS+=(
  "Continue execution — resume the pipeline"
  "Review results — explore and interpret existing outputs (read-only)"
  "Draft materials — create slides or briefing documents from results"
  "Meeting notes — record or process a meeting"
  "Check detailed status"
)

RESULT=$(scripts/menu.sh select \
  --header "Welcome back.\n\nProject: $PROJECT_TITLE\nLast completed: Stage $LAST_STAGE — $LAST_NAME  |  Current phase: $PHASE\n${PENDING_LINE}" \
  "${OPTIONS[@]}")
```

**Routing for each option:**

| Base Option | Action |
|-------------|--------|
| Update pipeline | Run `/update-pipeline`. On completion, re-display this menu. |
| Continue execution | Present the execution sub-menu (below). |
| Review results | Run `/review` |
| Draft materials | Run `/draft` |
| Meeting notes | Run `/meeting` |
| Check detailed status | Run `/status`. Then re-display this menu. |

**Execution sub-menu** (displayed when the researcher picks "Continue execution"):

```bash
# Build execution options dynamically
EXEC_OPTIONS=(
  "Run full pipeline — auto-advance from Stage $NEXT onward, stopping at phase gates and escalations"
  "Run current phase — complete all remaining stages in Phase $PHASE, then stop at the phase gate"
  "Run a specific stage — choose which stage to run or resume"
  "Run a targeted task — execute a focused task within a completed or in-progress stage"
)
if [ "$pending_phase_gate" = "true" ]; then
  EXEC_OPTIONS+=("Phase gate — review and approve the pending Phase $PREV → $CURRENT gate")
fi
if [ "$pending_escalation" = "true" ]; then
  EXEC_OPTIONS+=("Escalation — view and respond to $ESCALATION_COUNT pending escalation(s)")
fi

RESULT=$(scripts/menu.sh select \
  --header "Execution mode. How would you like to proceed?" \
  "${EXEC_OPTIONS[@]}")
```

| Choice | Action |
|--------|--------|
| Run full pipeline | Run `/run-project` |
| Run current phase | Run `/run-phase` |
| Run a specific stage | Present the stage selection sub-menu (below). |
| Run a targeted task | Ask the researcher to describe the task (and optionally specify a stage number). Then run `/run-task` with the provided arguments. |
| Phase gate | Run `/phase-gate` |
| Escalation | Run `/escalation` |

**Stage selection sub-menu** (displayed when the researcher picks "Run a
specific stage"):

```bash
RESULT=$(scripts/menu.sh select \
  --header "Which stage would you like to run?\n\nCompleted:\n  ✓ Stage 1 — ...\n  ✓ Stage 2 — ...\n\nNot yet eligible:\n  · Stage M — ... (needs Stage N)\n\nReady to run:" \
  --recommended 1 \
  "→ Stage N — Name" \
  "Stage N+1 — Name")
```

The `→` marker indicates the recommended next stage. Completed stages are shown
for context but are not numbered options. Only "Ready to run" stages are
selectable. If the researcher explicitly asks to re-run a completed stage,
confirm before proceeding. After selection, run `/run-stage N`.

Use `LAST_COMPLETED_STAGE` and the phase gate approval flags from
`detect_state.sh` to determine stage eligibility. Stages up to and including
`LAST_COMPLETED_STAGE` are complete. The next eligible stage is `NEXT_STAGE`.
Stages beyond `NEXT_STAGE` that have unmet dependencies are not yet eligible.
Refer to the stage dependency chain in `workflow.md` if the researcher wants
to run a non-sequential stage.

---

#### State = COMPLETE

```bash
# Build option list dynamically
OPTIONS=()
if [ "$update_available" = "true" ]; then
  OPTIONS+=("⚠ Update pipeline — review and apply $N upstream changes")
fi
OPTIONS+=(
  "Review results — explore any pipeline outputs"
  "Draft materials — create presentation materials"
  "Meeting notes — record or process a meeting"
  "Revise the paper — re-enter Stage 13 for another drafting pass"
  "Run a targeted task — execute a focused task within any completed stage"
  "Re-run a specific stage — go back to an earlier stage"
  "Check detailed status"
)

RESULT=$(scripts/menu.sh select \
  --header "Welcome back.\n\nProject: $PROJECT_TITLE\nStatus: All stages complete. Paper draft available." \
  "${OPTIONS[@]}")
```

| Base Option | Action |
|-------------|--------|
| Update pipeline | Run `/update-pipeline`. On completion, re-display this menu. |
| Review results | Run `/review` |
| Draft materials | Run `/draft` |
| Meeting notes | Run `/meeting` |
| Revise the paper | Run `/run-stage 13` |
| Run a targeted task | Ask the researcher to describe the task (and optionally specify a stage number). Then run `/run-task` with the provided arguments. |
| Re-run a specific stage | Present all stages as completed. The researcher picks which to re-run. Confirm, then run `/run-stage N`. |
| Check detailed status | Run `/status`. Then re-display this menu. |

### Step 4: Process Choice

Parse the structured output from `scripts/menu.sh`:

- **`FALLBACK=true`**: The interactive menu could not be presented. Follow the
  Graceful Degradation protocol in `interaction_protocol.md` — present the
  options conversationally in the chat and wait for the researcher's response.
- **`INDEX=N`**: Route to the corresponding action per the table above.
- **`CUSTOM=...`** (researcher selected "Other"): Interpret the custom text,
  map to the closest option if possible, and confirm before proceeding.
- **Request to re-display**: If the researcher asks to see the menu again,
  re-run from Step 1.
