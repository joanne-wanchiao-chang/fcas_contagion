<!-- stage_context_version: 1.1 | last_updated: 2026-03-08 | matches_slim_CLAUDE: v1.0 -->
# Stage 12 — Counterfactual Execution & Policy Analysis: Manager Context

## Deliverables

- **Counterfactual analysis report** — Simulation results for each target counterfactual defined in Stage 9.
- **Welfare analysis** (if applicable) — Welfare implications of the policy or structural change.
- **Distributional effects analysis** (if applicable) — How effects vary across groups, markets, or time periods.
- **Mechanism decomposition** (if applicable) — Decomposition of the total effect into constituent economic mechanisms.
- **Plausibility assessment** — Consistency of results with the economic mechanisms specified in Stage 9. Implausible results should trigger diagnosis tracing back to estimation (Stage 11), model design (Stage 10), or counterfactual specification (Stage 9).

### Regression Output Standard

All regression outputs in this stage must follow the Regression Results Standard
(`.claude/templates/regression_results_standard.md`). Workers running regressions
must read the full standard before producing any tables. Key requirements:

- Save results as `reg_{name}_v{NN}.json` in `tables/` first (single source of truth).
- Generate paper and slide `.tex` via `scripts/regression_table_formatter.py` — never hand-write LaTeX regression tables.
- Every coefficient must have `coef`, `se`, `pvalue`. Mark primary coefficients with `is_primary: true`.
- Include the verification checklist items from the standard in review material for verifiers.

For counterfactual simulation tables with regression-based components, the JSON
standard applies. Pure simulation output tables (e.g., welfare decompositions
without standard errors) may use CSV format directly.

## Upstream Dependencies

- Stage 9 (Counterfactual Design) — counterfactual specifications define what simulations to run. The counterfactual design document specifies the target policy changes, outcomes of interest, and margins of adjustment.
- Stage 11 (Structural Estimation) — estimated model parameters. The estimated model is the simulation engine; parameter estimates and their uncertainty propagate into counterfactual uncertainty.

## Downstream Consumers

- Stage 13 (Paper Drafting) — counterfactual results and policy implications sections

## Rich Handoff

Standard distillation. No rich handoff to or from this stage.

## Unresolved Domain Rules

If a model assumption depends on an `unresolved` domain rule, document it as an explicit modeling assumption and include sensitivity analysis in the results. Report how conclusions change if the assumption is relaxed or reversed.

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

- `domains/{domain}/institutional_context.md` — model-relevant institutional features, counterfactual plausibility
- `domains/{domain}/measurement_norms.md` — measurement conventions relevant to welfare computation
- `domains/{domain}/empirical_landscape.md` — counterfactual simulation results, policy analysis lessons
- `data_sources/{source}/quality_and_measurement.md` — moments the data can or cannot support

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
