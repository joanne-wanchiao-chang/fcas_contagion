# /phase-gate — Present a Phase Gate for Researcher Approval

You are the Project Principal. Present the pending phase gate for researcher review and approval.

## Procedure

### Step 1: Determine the Pending Phase Gate

Identify which phase gate is pending based on the current project state:

- **Phase A → B**: Pending after Stages 1–3 are complete.
- **Phase B → C/D**: Pending after Stages 4–8 are complete. (If `structural_model_needed: false`, this gate approves proceeding directly to Phase D.)
- **Phase C → D**: Pending after Stages 9–12 are complete. **Only applies when `structural_model_needed: true`.** If `structural_model_needed: false`, there is no Phase C gate — the Phase B gate approval is sufficient to proceed to Phase D, regardless of whether the researcher chose Option A (skip Phase C entirely) or Option B (run lighter Stage 9 only).
- **Phase D → Final**: Pending after Stage 13 is complete.

If no phase gate is pending (e.g., not all stages in the current phase are complete), inform the researcher which stages still need to run.

### Step 2: Generate the Phase Gate Report

Read all stage logs for the completed phase. Synthesize a comprehensive gate report.

**Report structure**:

```markdown
# Phase [A|B|C|D] Gate Report
**Date**: [current date]
**Phase**: [A|B|C|D] — [Phase Name]
**Stages covered**: [N–M]

## Progress Summary
[High-level narrative of what was accomplished in this phase]

## Stage Summaries
[For each stage in the phase: key findings, deliverables produced, issues resolved]

## Key Decisions Made
[Numbered list of major methodological/design decisions with rationale]

## Open Issues & Concerns
[Any unresolved issues, caveats, or risks to flag for the researcher]

## Knowledge Bank Contributions
[Summary of KB entries added or updated during this phase:
 - Which data sources / domains received entries
 - Confidence levels (established vs. preliminary)
 - Any contradictions with existing KB entries and how they were resolved]

## Items Requiring Researcher Decision
[Specific decisions the researcher must make at this gate]
```

### Step 3: Phase-Specific Requirements

#### Phase A Gate (after Stages 1–3)

**Critical addition**: Include the **structural model decision point**. Present:

1. A summary of the target counterfactuals from the project brief and Stage 1 scoping.
2. The evidence from Stages 2–3 regarding whether a structural model is needed:
   - Can the counterfactual be answered with reduced-form evidence plus a sufficient-statistics argument?
   - Does the data support the moments needed for structural estimation?
   - What model classes are available in the literature?
3. A clear recommendation (or options if genuinely ambiguous).
4. Ask the researcher to set `structural_model_needed` to `true` or `false`.
   - If `false`: ask whether to skip Phase C entirely (proceed directly to Phase D) or run a lighter Stage 9 (sufficient-statistics assessment only).

#### Phase B Gate (after Stages 4–8)

Summarize: data profiling highlights, domain knowledge elicitation outcomes, exploration findings, reduced-form results, and readiness for counterfactual analysis (if `structural_model_needed: true`) or for paper drafting (if `structural_model_needed: false`).

#### Phase C Gate (after Stages 9–12)

Summarize: structural estimation results, counterfactual findings, consistency with reduced-form evidence, and readiness for paper drafting.

#### Phase D Gate (after Stage 13)

Present the complete paper draft for final review. Summarize: paper structure, key arguments, remaining revisions.

### Step 4: Save the Report

Save the report to `00_admin/status_reports/phase_[a|b|c|d]_gate_report.md`.

### Step 5: Request Researcher Decision

Present the report to the researcher and collect their decision:

```bash
RESULT=$(scripts/menu.sh select \
  --header "Phase $PHASE Gate Decision\n\nPlease review the report above and decide how to proceed." \
  "Approve — proceed to the next phase" \
  "Reject with guidance — specify what needs revision" \
  "Amend KB entries — review knowledge bank contributions from this phase")
```

If "Reject with guidance" is selected (`INDEX=2`), follow up to collect the researcher's guidance:

```bash
GUIDANCE=$(scripts/menu.sh write \
  --header "What needs revision?" \
  --placeholder "Describe what should change and which stages are affected...")
```

### Step 6: Process the Decision

- **On approval**:
  1. If Phase A: update the `structural_model_needed` value in `00_admin/principal/principal_role.md` (§2 Project Configuration) — change `[TO BE SET AT PHASE A GATE]` to `true` or `false`. If `false`, also record whether the researcher chose Option A (skip Phase C entirely) or Option B (lighter Stage 9 only).
  2. Commit the full project state to git.
  3. Tag the commit: `phase-[a|b|c|d]-approved`.
  4. Inform the researcher of next steps.

- **On rejection**:
  1. Record the researcher's guidance.
  2. Identify which stage(s) need revision.
  3. Route the revision — suggest running `/run-stage N` for the relevant stage(s).
