<!-- stage_context_version: 1.1 | last_updated: 2026-03-08 | matches_slim_CLAUDE: v1.0 -->
# Stage 8 — Reduced-Form Analysis: Manager Context

## Deliverables

- **Preliminary results memo** (`output/results_memo_v01.md`) — Summary of reduced-form findings, organized by specification and research question.
- **Robustness tables** (`tables/`) — Alternative samples, specifications, controls, fixed effects, clustering, bandwidth choices. Comprehensive assessment of result sensitivity.
- **Estimation scripts** (`code/`) — Reproducible code for all specifications.

### Regression Output Standard

All regression outputs in this stage must follow the Regression Results Standard
(`.claude/templates/regression_results_standard.md`). Workers running regressions
must read the full standard before producing any tables. Key requirements:

- Save results as `reg_{name}_v{NN}.json` in `tables/` first (single source of truth).
- Generate paper and slide `.tex` via `scripts/regression_table_formatter.py` — never hand-write LaTeX regression tables.
- Every coefficient must have `coef`, `se`, `pvalue`. Mark primary coefficients with `is_primary: true`.
- Include the verification checklist items from the standard in review material for verifiers.

This is the primary reduced-form regression stage — the standard applies to all
specifications including robustness tables.

## Upstream Dependencies

- Stage 7 (Data Exploration) — **rich handoff**: receives full exploration report and has standing read access to all outputs in `06_exploration/` (figures, tables, anomaly logs, intermediate analyses). Exploration findings directly inform specification design — distributional features suggest functional form, anomalies inform sample restrictions, variation patterns guide identification strategy.

## Downstream Consumers

- Stage 9 (Counterfactual Design) — **rich handoff**: Stage 9 manager receives full reduced-form outputs and has standing access to this directory. Reduced-form evidence shapes what counterfactuals are feasible, what variation the data supports, and what mechanisms appear operative.
- Stage 11 (Structural Estimation) — structural estimates are cross-checked against reduced-form evidence for internal consistency
- Stage 13 (Paper Drafting) — results and robustness sections

## Rich Handoff

**Upstream**: This stage receives a rich handoff from Stage 7. The manager gets the full Stage 7 exploration report at startup and has standing access to all outputs in `06_exploration/`. Navigate the upstream directory using its subfolder layout: exploration report and anomaly logs in `06_exploration/output/`, figures in `06_exploration/figures/`, tables in `06_exploration/tables/`, scripts in `06_exploration/code/`. The Principal contextualizes the handoff by flagging which exploration findings are most relevant to the identification strategy, but the manager is not limited to the Principal's distillation.

**Downstream**: This stage is the upstream partner in a rich-handoff pair (Stage 8 → Stage 9). The Stage 9 manager receives full artifacts from this directory and has standing read access.

## Unresolved Domain Rules

If a specification choice depends on an `unresolved` domain rule (e.g., a control variable inclusion, a sample restriction, a functional form choice), run the analysis both ways (with and without the assumption) and report the sensitivity. Document which results are robust to the unresolved rule and which are not.

### Source Acquisition (Mandatory)

At the end of each verification cycle, the manager scans ALL outputs
from that cycle — worker outputs, verifier reports, and criticizer
reports — for external URLs or source references.

**Classification** (per workflow.md source classification table):
- **Analytical dependency** (mandatory acquisition): Any source
  informing a domain rule, specification choice, identification
  strategy, or finding.
- **Methodological reference** (mandatory if not in `docs/papers/`):
  Paper or technical document justifying an approach.
- **Regulatory/institutional source** (mandatory): Government
  documents, agency rules, industry standards.
- **Background context** (optional): General framing, common
  knowledge. URL reference sufficient.

For all mandatory sources not already locally preserved, spawn a
single Source Acquisition Helper (template:
`.claude/templates/source_acquisition_helper.md`) with the batch of
URLs, targeting `docs/references/{appropriate_subdirectory}/`
(project-root directory — explicit cross-directory write grant).

The helper logs provenance to
`output/source_acquisition_log_v01.md`.

**Failure handling**: If the helper cannot acquire a mandatory source
(paywall, broken link, restricted access), log the failure with the
URL and reason. Include unacquired mandatory sources in the stage
completion report so the Principal can escalate to the researcher.
Do not silently ignore acquisition failures for mandatory sources.
Stage work proceeds — acquisition failures do not halt the stage —
but they must be reported.

## KB Contribution Targets

- `domains/{domain}/empirical_landscape.md` — identification strategies tried, what worked, what failed and why, specification sensitivity patterns

**Highest-value contribution point for domain knowledge.**

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
