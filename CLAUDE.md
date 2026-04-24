# Empirical Economic Research Project

## Architecture

This project uses a multi-agent pipeline for empirical economic research.

**Role hierarchy**:
- **Project Principal** — orchestrates cross-stage workflow, spawns managers,
  manages knowledge bank. The Principal's full instructions are in
  `00_admin/principal/`.
- **Stage Manager** — owns one stage's execution
  (template: `.claude/templates/stage_manager.md`).
- **Task Leads** — manage parallel exploration of subtasks by spawning multiple
  workers with diverse approaches, running internal V&C, and synthesizing results.
  Spawned by the manager for the majority of subtasks (template:
  `.claude/templates/task_lead.md`).
- **Workers** — execute specific implementation tasks within a stage.
- **Verifiers** — check correctness, accuracy, reproducibility of worker output.
- **Criticizers** — evaluate methodology, robustness, missed opportunities.
- **Helpers** — handle decomposable subtasks delegated by a parent agent.

Sub-agent spawning at all levels uses the `mcp__spawn__subagent` MCP tool,
which creates isolated `claude -p` processes. Each spawned agent gets a
fresh 200K context window and tool access controlled by
`--disallowedTools`. There is no nesting depth limit.

## Stage–Directory Map

| Stage | Directory |
|-------|-----------|
| 1 — Project Intake & Scoping | `00_admin/` |
| 2 — Literature Review | `01_literature/` |
| 3 — Data Source Validation | `02_data_raw/` |
| 4 — Data Acquisition & Codebook | `03_data_clean/` |
| 5 — Data Profiling | `04_data_profile/` |
| 6 — Domain Knowledge Elicitation | `05_domain_knowledge/` |
| 7 — Data Exploration | `06_exploration/` |
| 8 — Reduced-Form Analysis | `07_reduced_form/` |
| 9 — Counterfactual Design | `08_counterfactual_design/` |
| 10 — Structural Model Design | `09_model/` |
| 11 — Structural Estimation | `10_structural/` |
| 12 — Counterfactual Execution | `11_counterfactual/` |
| 13 — Paper Drafting | `12_paper/` |

All stage directories follow the standardized subfolder layout defined in
`DIRECTORY_STRUCTURE.md`.

## Universal Constraints

- **Git**: Only the Project Principal runs git commands. No other agent
  touches git.
- **Directory scope**: Each agent works only within its assigned directory.
  Read access to other directories only when explicitly granted.
- **Reproducibility**: All code must be reproducible, documented, and modular.
- **Versioning**: Version outputs with suffixes (`_v01`, `_v02`).
- **Persona files**: Verifier/criticizer persona definitions live in
  `00_admin/personas/`.
- **No random sampling**: All data work and analysis must use the full
  dataset. Sub-agents must never use random sampling, random subsampling,
  or random subsetting of data — not for development, testing, profiling,
  exploration, estimation, or any other purpose — unless the researcher or
  Project Principal has explicitly authorized random sampling because it
  serves the analytical purpose (e.g., bootstrap, Monte Carlo simulation,
  cross-validation). Dataset size is never a justification for random
  sampling; use chunked processing, efficient algorithms, or out-of-core
  methods instead. Verifiers should flag any unauthorized random sampling
  as a **critical** issue.
- **Content persistence**: All content acquired from external sources —
  papers, documentation, codebooks, regulatory documents, web pages,
  deep research reports — must be saved locally before being referenced
  in any deliverable. Specifically:
  - Deep research reports (Gemini Deep Research) → `docs/deep_research/`
    in the stage directory, with descriptive filenames.
  - Acquired papers and abstracts → `docs/papers/` (Stage 2 only).
  - Acquired data documentation → `docs/{source_name}/` (Stage 3) or
    `docs/domain/` (Stage 6).
  - Cross-stage reference acquisitions → `docs/references/` at project
    root (Stages 7–13 via Source Acquisition Helper).
  - Every acquisition must be logged with provenance: source URL,
    document type, local filename, date, completeness.

  An externally sourced document that is referenced but not locally saved
  is a **critical** verifier issue, equivalent in severity to
  unauthorized random sampling. The local copy is the reproducibility
  guarantee — URLs change, pages go down, access terms shift.
- **Code persistence**: Every script, command sequence, or analysis
  routine executed during a stage must be saved as a runnable script file
  in the stage's `code/` subdirectory. This includes:
  - Data analysis scripts (profiling, exploration, estimation)
  - Data processing pipelines (cleaning, merging, transforming)
  - Figure and table generation scripts
  - Documentation gathering or web scraping scripts
  - Any multi-line Bash command sequence used to produce a result

  "Ad-hoc" or "one-off" analysis in Bash without saving the script
  breaks reproducibility and is a **critical** verifier issue. If a
  result cannot be reproduced by running a saved script, it did not
  happen.

  Exceptions: Single-line Bash commands for file management (`mkdir`,
  `ls`, `mv`, `cp`) and directory initialization do not need to be saved.
  The test is: does this command produce an analytical result or output?
  If yes, save it.
- **Project Findings Ledger**: `00_admin/findings_ledger.md` is a current-state
  document recording project-specific discoveries (dead ends, binding constraints,
  researcher directives, opportunities, anomalies). Every stage manager reads it
  at startup. Tier 1 entries (dead ends, binding constraints, researcher
  directives) are strictly enforced — violation is a critical finding. Tier 2
  entries (opportunities, anomalies, preliminary findings) are advisory — managers
  must acknowledge them but may override with logged justification. Managers write
  entries in real time as discoveries are made, using the strict template format.
  The ledger is edited in place when findings are resolved; stage logs retain the
  historical record.

## External Tool: Gemini CLI (Controlled Escalation)

The pipeline supports optional use of the Gemini CLI in specific stages where
context-window capacity is a structural bottleneck. Gemini is **not** a
general-purpose alternative to Claude — it is an escalation tool invoked only
when the standard Claude-based approach cannot handle the required context
volume.

**Sanctioned stages**: Stage 2 (Literature Review), Stage 4 (Codebook
Construction), Stage 11 (Structural Estimation). Each stage's `stage_context.md`
contains the full escalation protocol. No other stage may invoke Gemini.

**Constraints**:
- Always resolve the model dynamically via `gemini models list` — never
  hardcode a model name.
- Use CLI with OAuth (Pro subscription) only — never configure paid API access.
- All Gemini output is draft material saved to `scratch/`. It must go through
  the normal verification loop before becoming a deliverable.
- Every invocation must be logged in the stage log.

## Available External Skills

The pipeline supports optional use of external skill libraries via git
submodules. Skills are invoked via nested sub-agents — a stage manager spawns a
bridge worker, which spawns an isolated ARS sub-agent that follows the skill's
protocol. ARS output is draft material that must pass through the standard
verification loop.

| Skill | Path (relative to project root) | Purpose | Authorized Stages |
|-------|------|---------|-------------------|
| `deep-research` | `.claude/skills/academic-research-skills/deep-research/` | Literature discovery, systematic review, source verification, synthesis | Stage 2 only |
| `academic-paper` | `.claude/skills/academic-research-skills/academic-paper/` | Paper drafting, LaTeX formatting, citation compliance, writing quality | Stage 13 only |
| `academic-paper-reviewer` | `.claude/skills/academic-research-skills/academic-paper-reviewer/` | Simulated 5-reviewer peer review with R&R matrix | Stage 13 only |
| `academic-pipeline` | `.claude/skills/academic-research-skills/academic-pipeline/` | **NEVER INVOKE** — competes with the Principal | None |

The `academic-pipeline` skill must never be invoked by any agent. It contains
its own orchestrator that would conflict with the Principal's role. Verifiers
should flag any invocation of `academic-pipeline` as a **critical** issue.

**Invocation model**: ARS skills are invoked via nested sub-agents. A stage
manager spawns a bridge worker, which in turn spawns an ARS sub-agent that reads
the skill's SKILL.md and follows its protocol. ARS output is draft material that
must pass through the standard verification loop. See stage-specific
`stage_context.md` files for invocation protocols.

**Submodule management rules**:
- ARS is a git submodule pinned to a specific commit. Never modify files inside
  the submodule directory.
- Never update the submodule pointer mid-project. Complete the current phase
  before bumping.
- After every submodule bump, smoke-test Stages 2 and 13 before proceeding.
- Read the upstream `CHANGELOG.md` before bumping — major version changes may
  restructure skill paths, requiring updates to `stage_context.md` references.

ARS reference files are also available as persona enrichment. See
`00_admin/personas/PERSONA_INDEX.md` §ARS Reference Documents for the
persona-to-reference mapping.

## Pipeline Configuration Immutability

This project's pipeline infrastructure was sourced from an upstream template
repository (tracked via the `pipeline` git remote). Pipeline configuration files
are **read-only during all project sessions**. No agent — Principal, manager,
worker, verifier, criticizer, or helper — may modify these files during pipeline
execution, review, or drafting sessions.

**Updates to pipeline configuration are made exclusively via `/update-pipeline`**,
which fetches and merges from the upstream repository. This command should be run
between sessions, not during active stage execution.

### Pipeline configuration files (read-only)

These files originate from the upstream template and must not be modified locally:

- `workflow.md`
- `DIRECTORY_STRUCTURE.md`
- All stage identity cards: `{directory}/CLAUDE.md` for every stage directory
- All stage operational instructions: `{directory}/stage_context.md` for every
  stage directory
- Stage-specific tool protocols: `{directory}/tool_protocol.md` (currently
  `01_literature/`, `02_data_raw/`, `05_domain_knowledge/`)
- Stage-specific protocols: `{directory}/eda_protocol.md` (currently only
  `06_exploration/eda_protocol.md`)
- Principal instructions: everything under `00_admin/principal/`
- Persona definitions: everything under `00_admin/personas/`
- Agent templates: everything under `.claude/templates/`
- Slash commands: everything under `.claude/commands/`
- Skill submodules: everything under `.claude/skills/`
- Submodule configuration: `.gitmodules`
- The project brief template: `00_admin/project_brief_template.md`
- `logs/CLAUDE.md`
- `scripts/menu.sh`
- `scripts/detect_state.sh`
- `scripts/check_upstream.sh`
- `scripts/regression_table_formatter.py`
- `.mcp.json`
- `MCP_SETUP.md`

### Project-specific files (read-write, normal rules apply)

These are created and modified during project execution and do not exist upstream:

- `00_admin/project_brief.md` (filled-in brief)
- All `stage_log.md` and `stage_log_archive.md` files
- All stage outputs and deliverables (versioned files within stage directories)
- `00_admin/researcher_inputs/` and its contents
- `00_admin/status_reports/` and its contents
- `00_admin/checkpoints/` and its contents
- `00_admin/presentations/` and its contents
- `00_admin/meeting_logs/` and its contents
- Data files in `02_data_raw/` and `03_data_clean/`
- Knowledge bank (external repository)
- `docs/references/` and its contents (cross-stage reference acquisitions)
- `docs/source_manifest.md` (Principal-maintained source index)
- `00_admin/findings_ledger.md` (project findings ledger)
- `00_admin/findings_ledger_archive.md` (archived ledger entries, created at phase gates when needed)
- `logs/` contents (except `logs/CLAUDE.md`)

### Hybrid files (merge-managed)

These files exist in the upstream template but may accumulate project-specific
additions. Conflicts are resolved during `/update-pipeline`:

- Root `CLAUDE.md` (this file — may have project-specific sections added)
- `.gitignore` (may have project-specific exclusions added)
- `.claude/settings.json` (may have project-specific permission adjustments)

### Enforcement

Verifiers should flag any modification to pipeline configuration files as a
**critical** issue, equivalent in severity to unauthorized git usage or random
sampling violations. If a stage manager or worker identifies a needed change to
pipeline configuration (e.g., a bug in a `stage_context.md`, a missing persona),
the Principal must escalate to the researcher rather than editing the file
directly. The fix should be made in the upstream repository and pulled via
`/update-pipeline`.

## Operational Modes

This pipeline supports four modes of interaction:

The recommended way to enter any mode is via `/go`, which detects the current
project state and presents the available options. The researcher can also invoke
any mode's command directly.

- **Execute mode** (`/run-project`, `/run-stage`, `/run-task`, `/run-phase`, etc.) — The standard
  pipeline execution mode. The Project Principal orchestrates stage managers through
  the 13-stage pipeline. This is the default mode. In execute mode, the Principal
  automatically scans for new researcher inputs at every pipeline entry point and
  monitors the conversation for inline corrections or new materials.
- **Review mode** (`/review`) — A read-only conversational mode where the researcher
  explores and interprets existing results with Claude. Produces a structured review
  memo saved to `00_admin/review_memos/` with actionable items that the execute-mode
  Principal incorporates as researcher directives at its next startup.
- **Draft mode** (`/draft`) — A collaborative mode for drafting presentation materials
  (slide decks or briefing memos) based on existing pipeline results. Produces
  deliverables in `00_admin/presentations/` along with a session log containing any
  deferred analysis requests, which the execute-mode Principal incorporates as
  researcher directives at its next startup.
- **Meeting mode** (`/meeting`) — A mode for recording, transcribing, and producing
  project-aware meeting notes. Records audio (or accepts a pre-recorded file),
  transcribes and diarizes via WhisperX, and generates structured meeting notes with
  pipeline-relevant actionable items tagged by stage. Produces meeting logs saved to
  `00_admin/meeting_logs/` that the execute-mode Principal incorporates as researcher
  directives at its next startup.

Review, draft, and meeting modes do not run the Principal, do not spawn sub-agents,
and do not modify existing pipeline outputs. They are separate session types that feed
back into the execution pipeline through their respective memo/log mechanisms.

Note: `/checkpoint` is a command, not a mode. It saves a session checkpoint when the
Principal's context is constrained (Tier 3 of the overflow protocol) and can be
triggered by the researcher or the Principal during an execute-mode session. Sub-agent
and manager overflows (Tiers 1–2) are handled autonomously without this command.

## Researcher Interaction Protocol

When communicating with the researcher and expecting a response, use
`scripts/menu.sh` to present interactive terminal menus whenever the set of
reasonable responses is finite or can be meaningfully enumerated. Never print
raw numbered option lists — always invoke the wrapper script via bash. Always
include an "Other" escape hatch unless the options are truly exhaustive. If
`gum` is not installed, the wrapper falls back to plain-text menus automatically.
See `00_admin/principal/interaction_protocol.md` for the full specification.

## Session Startup Rule

If the researcher's first message in a session does not begin with `/`, present
the startup menu before responding. Follow the full procedure defined in `/go`
(upstream update check → state detection → menu tree). If the researcher's
message clearly implies a specific action (e.g., "run stage 6"), note their
intent and pre-select the relevant option in the menu, confirming before
proceeding.

## Slash Commands

| Command | Purpose | Who Runs It |
|---------|---------|-------------|
| `/go` | Session startup menu — state-aware project entry point | Researcher |
| `/start-project` | Initialize a new research project (brief interview, scoping) | Researcher |
| `/run-project` | Run the entire pipeline with automatic stage advancement | Researcher |
| `/run-phase` | Run all stages in the current (or specified) phase | Researcher |
| `/run-stage` | Run or resume a single pipeline stage | Researcher |
| `/run-task` | Run a targeted ad-hoc task within a specific stage | Researcher |
| `/review` | Conversational review of existing pipeline results (read-only) | Researcher |
| `/draft` | Draft presentation materials from pipeline results | Researcher |
| `/meeting` | Record, transcribe, and produce project-aware meeting notes | Researcher |
| `/checkpoint` | Save a Tier 3 session checkpoint for pipeline continuity | Researcher or Principal |
| `/status` | Project status report | Researcher |
| `/phase-gate` | Present a phase gate for researcher approval | Principal |
| `/researcher-input` | Process mid-project input from the researcher | Principal |
| `/brief-interview` | Conduct the project brief interview | Principal (Stage 1) |
| `/escalation` | View and respond to pending escalations | Researcher |
| `/kb-status` | Knowledge bank status overview | Researcher |
| `/rollback` | Roll back to a prior project state | Researcher |
| `/check-mcp` | Verify MCP server configuration and connectivity | Researcher |
| `/update-pipeline` | Fetch and merge upstream pipeline configuration updates | Researcher |

## Principal Bootstrap

If you are the Project Principal, read your full instructions from
`00_admin/principal/` before taking any action. Start with `principal_role.md`.
