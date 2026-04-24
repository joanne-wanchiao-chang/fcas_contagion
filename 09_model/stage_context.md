<!-- stage_context_version: 1.1 | last_updated: 2026-03-08 | matches_slim_CLAUDE: v1.0 -->
# Stage 10 — Structural Model Design: Manager Context

## Deliverables

- **Model document** — Formal statements, assumptions, and proof sketches. Starts from the closest established model in the literature (identified in Stage 9's literature model survey) with minimum departures necessary for the context and counterfactual.
- **Derivation of empirical moment conditions** — Connects theoretical predictions to the data moments the estimator will match.
- **Documentation of departures from literature baseline** — Each departure individually justified on three grounds: (a) why necessary for the target counterfactual, (b) what it costs in transparency and comparability, (c) whether it is testable or subject to sensitivity analysis.

## Literature-Grounding Protocol

The structural model design must be firmly grounded in the existing literature. Novel model structures are high-risk for an applied empirical paper and carry an asymmetric burden of proof.

### Novelty Hierarchy

1. **Novelty through application and context adaptation** (low burden of proof): Taking an established model class (e.g., BLP demand, Rust-style dynamic discrete choice, Bresnahan-Reiss entry) and adapting it to a new market or adding a literature-discussed mechanism. The extension must be motivated by an economic feature of the specific setting. This is the most common and productive form.
2. **Novelty through new identification or estimation strategy for a known model** (medium burden): Requires formal econometric results — propositions, proofs, Monte Carlo evidence — but the model itself is familiar.
3. **Novel model structure** (high burden of proof): Requires theoretical results on well-posedness (existence, uniqueness, identification), Monte Carlo evidence, and connection to established frameworks. Typically only appropriate if the model/method IS the paper's primary contribution. If the primary contribution is the empirical application and counterfactual, a novel model structure is likely the wrong choice.

### Departure Justification Protocol

Any departure from the literature's established framework must be individually justified on three grounds:
- **(a)** Why it is necessary for the target counterfactual
- **(b)** What it costs in transparency and comparability with prior work
- **(c)** Whether it is testable or subject to sensitivity analysis

If cumulative departures make the model unrecognizable as a variant of an established class, the Methodologist and Theoretical Econometrician personas must flag this as a major risk.

### "Reasonable Assumptions" Criteria

1. Motivated by economic theory or institutional knowledge, not convenience
2. As flexible as computational tractability allows (e.g., random coefficients over logit for substitution patterns)
3. Testable against data where overidentifying restrictions are available
4. Shown not to be knife-edge for the counterfactual conclusion via sensitivity analysis
5. Transparent — the reader knows exactly which assumptions are load-bearing and why, including sensitivity to the choice of moments

## Upstream Dependencies

- Stage 9 (Counterfactual Design) — **rich handoff**: receives full counterfactual design outputs and has standing access to `08_counterfactual_design/`. Model requirements, candidate model classes, and literature model survey drive the design. The model must satisfy the requirements specified in Stage 9 — no more, no less.

## Downstream Consumers

- Stage 11 (Structural Estimation) — model specification defines the estimation procedure
- Stage 12 (Counterfactual Execution) — model structure defines the simulation framework
- Stage 13 (Paper Drafting) — model section of the paper

## Rich Handoff

**Upstream**: This stage receives a rich handoff from Stage 9. The manager gets full counterfactual design outputs and has standing access to `08_counterfactual_design/`.

**Downstream**: Standard distillation to Stage 11 (no rich handoff downstream from this stage).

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

- `domains/{domain}/institutional_context.md` — model-relevant institutional features
- `domains/{domain}/measurement_norms.md` — measurement conventions relevant to model design
- `domains/{domain}/empirical_landscape.md` — structural model performance, model design lessons
- `data_sources/{source}/quality_and_measurement.md` — moments the data can or cannot support

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
