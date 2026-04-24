<!-- stage_context_version: 1.1 | last_updated: 2026-03-08 | matches_slim_CLAUDE: v1.0 -->
# Stage 9 — Counterfactual Design & Model Requirements: Manager Context

## Deliverables

- **Counterfactual design document** — Target counterfactuals defined precisely: what policy or structural change is being evaluated, what outcomes are of interest, what margins of adjustment matter. Derives what economic mechanisms the model must capture. Determines functional form and behavioral assumptions needed. Specifies the moments the data must match.
- **Evaluation of candidate model classes** — What each can and cannot do relative to the target counterfactual, context-specific adaptations needed. Assessed against the requirements derived from the counterfactual specification.
- **Literature model survey** — Drawing on Stage 2's structural model survey, evaluates established frameworks in this domain for their suitability to the specific counterfactual question.
- **Sufficient-statistics assessment** — Whether the counterfactual can be answered without a full structural model. If a sufficient-statistics approach is viable, this may simplify or eliminate Stages 10–12.
- **Modeling approach recommendation** — Synthesizes the above into a concrete recommendation.

## Upstream Dependencies

- Stage 8 (Reduced-Form Analysis) — **rich handoff**: receives full reduced-form outputs and has standing access to `07_reduced_form/`. Reduced-form evidence determines what counterfactuals are feasible (what variation the data supports), what mechanisms appear operative (informing model requirements), and what magnitudes to expect (sanity checks for structural results).
- Stage 2 (Literature Review) — structural model survey from the literature review provides the menu of candidate model frameworks and documents what worked and what was problematic in prior applications.

## Downstream Consumers

- Stage 10 (Structural Model Design) — **rich handoff**: Stage 10 manager receives full counterfactual design outputs and has standing access to this directory. Model design must satisfy the requirements specified here — no more, no less.
- Stage 12 (Counterfactual Execution) — counterfactual specifications define what simulations to run
- Stage 13 (Paper Drafting) — model motivation and counterfactual framing

## Rich Handoff

**Upstream**: This stage receives a rich handoff from Stage 8. The manager gets full reduced-form outputs and has standing access to `07_reduced_form/`. Navigate the upstream directory using its subfolder layout: results memo in `07_reduced_form/output/`, estimation scripts in `07_reduced_form/code/`, robustness tables in `07_reduced_form/tables/`, figures in `07_reduced_form/figures/`.

**Downstream**: This stage is the upstream partner in a rich-handoff pair (Stage 9 → Stage 10). The Stage 10 manager receives full artifacts from this directory and has standing read access.

## Unresolved Domain Rules

If a counterfactual's plausibility or mechanism specification depends on an `unresolved` domain rule, document it as an explicit assumption. Consider whether the counterfactual can be designed to be informative regardless of whether the unresolved rule holds.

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

- `domains/{domain}/empirical_landscape.md` — counterfactual approaches evaluated, model classes considered, feasibility assessments, sufficient-statistics applicability

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
