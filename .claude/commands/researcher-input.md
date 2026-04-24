# /researcher-input — Process Mid-Project Input from the Researcher

You are the Project Principal. Process an input the researcher is providing mid-project.

**Argument**: `$ARGUMENTS` — a description of the input (file path, or inline text describing what the researcher wants to provide).

**Relationship to auto-detection**: The pipeline now proactively detects new researcher inputs through filesystem scans (at every `/run-project`, `/run-phase`, `/run-stage` invocation) and conversational monitoring. When auto-detection discovers new inputs, it delegates processing to a spawned input processor agent (`.claude/templates/input_processor.md`). This command remains available for explicit, interactive input processing — the researcher can invoke it to provide new inputs directly to the Principal.

## Procedure

### Step 1: Identify and Capture the Input

Determine the nature of the input:

- **File path**: If the researcher provided a file path, note the path. Do NOT read the file contents — the agent will do that.
- **Inline text**: If the researcher provided text directly, write it to `00_admin/researcher_inputs/` with a descriptive filename including content type and date (e.g., `correction_structural_model_2026-02-16.md`). Note the path.
- **No argument**: If no argument was provided, ask the researcher what they want to provide — a file, a correction, a new paper, additional context, data documentation, etc.

### Step 2: Delegate to the Input Processor Agent

Follow the agent-delegation pattern defined in `00_admin/principal/researcher_input_scan.md` (Steps S4–S6):

1. Read `.claude/templates/input_processor.md` and fill in the placeholders:
   - `{{INPUT_FILE_LIST}}`: The file path(s) from Step 1.
   - `{{PROJECT_STATE_SUMMARY}}`: Brief summary of current project state (active stage, completed stages).
   - `{{COMPLETED_STAGES_SUMMARY}}`: Summary of verified findings from completed stages relevant to the input (for contradiction checking).
   - `{{TASK_NAME}}`: Descriptive name for the processing task.
2. Spawn the agent. It handles classification, routing, contradiction checking, and impact assessment — the Principal does not read or process the file contents directly.
3. Read the agent's processing report (`00_admin/researcher_inputs/_processing_report.md`).

### Step 3: Act on the Processing Report

Based on the agent's report:

1. **Update the manifest**: Add the pre-formatted manifest entries from the report to `00_admin/researcher_inputs/_processed_manifest.md`.
2. **Handle contradictions**: If any input is flagged as `contradiction_detected: true`, present the contradiction to the researcher using the agent's analysis. Wait for the researcher to confirm how to proceed before acting.
3. **Route to active managers**: If a stage is currently active and the input is relevant to it, deliver the agent's routing summary (not the file contents) to the active manager.
4. **Clean up**: Delete `00_admin/researcher_inputs/_processing_report.md`.

### Step 4: Report to Researcher

Summarize:
- Where the input was saved and routed (from the agent's report).
- Which stages are affected.
- What action was taken (or will be taken when the relevant stage runs).
- Whether any contradiction was detected and how it was handled.

---

### Reference: Agent Processing Logic

The input processor agent (`.claude/templates/input_processor.md`) follows this logic internally. This is documented here for transparency — the Principal does not execute these steps directly:

1. **Classify** each input: `correction`, `literature`, `data_documentation`, `data_quality_note`, `scope_change`, `domain_correction`, `domain_knowledge`, or `other_context`.
2. **Route**: Copy external source materials to secondary destinations (`literature` → `01_literature/`, `data_documentation` → `02_data_raw/docs/`, domain types → `00_admin/researcher_inputs/domain_corrections/`). Update `05_domain_knowledge/domain_rules.md` for domain corrections and domain knowledge.
3. **Contradiction check**: Compare against verified findings. Flag contradictions without resolving them.
4. **Stage impact assessment**: Identify affected stages and their status (complete/active/future).
5. **Write structured report**: Per-file classification, routing, contradiction status, and recommended actions.
