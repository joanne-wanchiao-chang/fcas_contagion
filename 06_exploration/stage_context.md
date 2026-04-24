<!-- stage_context_version: 1.1 | last_updated: 2026-03-08 | matches_slim_CLAUDE: v1.0 -->
# Stage 7 — Data Exploration & Descriptive Analysis: Manager Context

The Principal coordinates the two-phase startup per `00_admin/principal/spawning_protocol.md` (Stage-Specific Spawning Notes). This file describes your operational protocol for executing it.

## EDA Protocol

This stage has a structured EDA protocol defined in `06_exploration/eda_protocol.md`.
Read this file at startup alongside this stage context.

The protocol defines a six-phase baseline checklist that all exploration work
must satisfy:
1. Profile Verification & Gap Identification
2. Domain-Informed Missingness Analysis
3. Domain-Informed Distribution Analysis
4. External Validity & Sanity Checks
5. Bivariate & Multivariate Relationship Screening
6. Synthesis & Documentation

**The protocol is the baseline, not the ceiling.** After ensuring all protocol
phases are complete, design and execute additional project-specific analyses
based on the research question, identification strategy, and patterns discovered
during protocol execution. The protocol ensures minimum coverage; your
judgment determines the depth and direction of additional exploration.

## Deliverables

- **Exploration report** (`output/exploration_report_v01.md`) — Comprehensive analysis of data patterns and features, informed by domain rules and data profile. Covers summary statistics, distributions, correlations, time trends, cross-sectional variation. Identifies salient patterns, anomalies, and potential threats to identification.
- **Summary statistics tables** (`tables/`) — Cross-tabulations, summary statistics, and other tabular outputs.
- **Figures** (`figures/`) — Distributions, trends, correlations, variation patterns. Use descriptive filenames.
- **Anomaly logs** (`output/anomaly_log_v01.md`) — Structured table of all data quality issues found during exploration. Required by Phase 6 of the EDA protocol. Format: #, Phase, Variable(s), Finding, Severity (Low/Med/High), Implication for Research Design, Action Taken or Recommended.
- **Table 1** (`tables/table1_v01.md` or `.csv`) — Standard economics summary statistics table. Means and SDs of key variables, overall and by primary grouping. Required by Phase 5 of the EDA protocol.
- **Data narrative** — 2–3 paragraph plain-language description of the dataset, included as a section in the exploration report. Required by Phase 6.
- **Research-specific documentation overlay** (`output/documentation_overlay_v01.md`) — Produced at stage startup by a dedicated worker. Enriches the Stage 3 documentation digest with cross-references to the data profile (Stage 5) and domain rules (Stage 6). This is Stage 7's own deliverable, not inherited from upstream.
- **Scripts** (`code/`) — All exploration and figure-generation scripts.

### Regression Output Standard

All regression outputs in this stage must follow the Regression Results Standard
(`.claude/templates/regression_results_standard.md`). Workers running regressions
must read the full standard before producing any tables. Key requirements:

- Save results as `reg_{name}_v{NN}.json` in `tables/` first (single source of truth).
- Generate paper and slide `.tex` via `scripts/regression_table_formatter.py` — never hand-write LaTeX regression tables.
- Every coefficient must have `coef`, `se`, `pvalue`. Mark primary coefficients with `is_primary: true`.
- Include the verification checklist items from the standard in review material for verifiers.

## Upstream Dependencies

This stage has four upstream dependencies — the most of any stage in the pipeline:

- **Stage 4** (Data Acquisition & Codebook) — cleaned datasets, project codebook.
- **Stage 5** (Data Profiling) — data profile document (`04_data_profile/data_profile.md`). Provides the mechanical inventory of data properties so exploration can focus on analytical questions rather than rediscovering basic schema features.
- **Stage 6** (Domain Knowledge Elicitation) — domain rules document (`05_domain_knowledge/domain_rules.md`). Provides the institutional, regulatory, and measurement context that guides interpretation of data patterns and design of exploration priorities.
- **Stage 3** (Data Source Validation) — documentation digest (`02_data_raw/documentation_digest.md`) and original external documentation in `02_data_raw/docs/`. Provides the base documentation layer that the overlay enriches.

**Dependency note**: Stages 5 and 6 are the critical new dependencies. The data profile tells the exploration stage what's in the data; the domain rules tell it what to expect and what to worry about.

## Downstream Consumers

- **Stage 8** (Reduced-Form Analysis) — **rich handoff**: Stage 8 manager receives the full exploration report and has standing access to all outputs in this directory (figures, tables, anomaly logs, intermediate analyses).
- **Stage 9** (Counterfactual Design) — exploration patterns inform counterfactual feasibility.
- **Stage 13** (Paper Drafting) — descriptive statistics and figures.

## Rich Handoff

**Downstream**: This stage is the upstream partner in a rich-handoff pair (Stage 7 → Stage 8). The Stage 8 manager receives full artifacts from this directory at startup and has standing read access throughout execution. Reduced-form specification design depends on the full texture of exploration findings — distributional features, data anomalies, variation patterns — not just a Principal-distilled summary. The Stage 8 manager should navigate outputs using the subfolder layout: exploration report and anomaly logs in `output/`, figures in `figures/`, tables in `tables/`, scripts in `code/`.

**Upstream**: No rich handoff FROM upstream stages to this stage. All four upstream dependencies (Stages 3, 4, 5, 6) are consumed via standard distillation — the Principal provides the documentation digest, codebook summary, data profile, and domain rules as self-contained documents in the manager's startup context.

**Design rationale**: The data profile and domain rules are self-contained documents designed to be consumed in full — they do not require standing access to their source directories. The documentation digest is similarly self-contained. This is different from the Stage 7→8 handoff, where the Stage 8 manager needs to repeatedly reference individual exploration figures, anomaly logs, and intermediate analyses during specification design.

## Two-Phase Startup

Stage 7 has a novel dependency pattern: Stage 5 (automated) may complete before Stage 6 (researcher-dependent), and early prep work can begin without the domain rules.

**The Stage 7 manager handles this internally** (not the Principal):

### Prep Phase (can begin before Stage 6 completes)

If the Principal spawns Stage 7 before Stage 6 completes (because Stage 5 is done and prep work is productive), the manager begins with:

1. **Documentation overlay production**: A dedicated worker reads the full external docs (`02_data_raw/docs/`), the Stage 3 documentation digest, and the Stage 5 data profile, and produces a research-specific documentation overlay:
   - Cross-references between documentation claims and data profile findings (e.g., "codebook says variable X is top-coded at $99,999; profile confirms max value is $99,999 with 2.3% of observations at the cap")
   - Flags documentation gaps revealed by the profile (e.g., "variable Y has 15% missingness in 2008–2010 but documentation does not mention this")
   - Data-profile-informed reinterpretation of documentation details

   **Worker prompt preamble** (high-sophistication prompting): The overlay worker must be spawned with:
   - **Expert framing**: "You are an expert empirical economist preparing a research team's documentation briefing — connecting what the codebook says with what the data actually shows."
   - **Analytical context**: The worker receives the research question, identification strategy, and data profile, so it can prioritize documentation details that matter for this specific analysis.
   - **Judgment-oriented output**: "Flag discrepancies between documentation and data reality" and "Identify documentation details that are load-bearing for the identification strategy."

2. **Exploration plan skeleton**: Based on the data profile and research context, draft an initial exploration plan — what patterns to investigate, what comparisons to make, what potential identification threats to probe.

### Main Phase (requires Stage 6 completion)

When Stage 6 domain rules become available (either because Stage 6 was already complete at spawn time, or because the Principal delivers them mid-stage):

1. **Enrich the documentation overlay**: If the overlay was produced during prep, augment it with domain-rule-informed annotations (e.g., "DR-07 says enrollment spikes in Q4 due to open enrollment; profile shows a consistent Q4 volume increase of 30–40%, confirming this pattern").
2. **Enrich the exploration plan**: Integrate domain rules into exploration priorities — what patterns to expect, what anomalies would violate domain expectations, what institutional features create data signatures.
3. **Execute the full exploration**: Run the exploration analyses with the integrated context.

### Worker Spawning for Protocol Phases

When spawning workers for EDA protocol phases, use the specialized template
`.claude/templates/eda_worker.md` instead of the generic worker template.
Fill in:
- `{{PROTOCOL_PHASES}}` — the phase name(s) and description from the protocol.
- `{{PROTOCOL_CHECKLIST}}` — the specific checklist items, copied from the protocol.
- `{{RESEARCH_CONTEXT}}` — research question, identification strategy, key variables.
- `{{DATA_PROFILE_EXCERPTS}}` — relevant sections of the data profile for this phase.
- `{{DOMAIN_RULES_EXCERPTS}}` — relevant domain rules for this phase.
- `{{DOCUMENTATION_OVERLAY_EXCERPTS}}` — relevant overlay sections for this phase.
- Standard placeholders: `{{TASK_NAME}}`, `{{TASK_DESCRIPTION}}`, `{{TASK_INPUTS}}`,
  `{{EXPECTED_OUTPUT}}`.

**Phase-to-subtask mapping**: You may assign one phase per worker or group
related phases (e.g., Phases 1–3 for a single worker if the data is small, or
split Phase 5 into multiple workers if many variable pairs need investigation).
Use your judgment about task granularity — the protocol phases are logical units,
not mandatory 1:1 worker assignments.

**Phase sequencing**: Phases 1–4 must be complete before Phase 5 begins, and
Phases 1–5 must be complete before Phase 6 begins. Before assigning Phase 5
or Phase 6 work, verify that all workers for the prerequisite phases have
completed and their outputs have been integrated. Phase 5 (relationship
screening) depends on understanding data quality, missingness, and distributions
established in earlier phases; Phase 6 (synthesis) consolidates all findings.

**For non-protocol subtasks** (documentation overlay, project-specific analyses
beyond the protocol baseline): use the standard `.claude/templates/worker.md`.

**If Stage 6 is already complete at spawn time**: Both phases merge — the manager has all inputs from the start and proceeds directly with integrated exploration.

**Manager startup check**: On spawn, the manager checks whether `05_domain_knowledge/domain_rules.md` exists and is complete (by reading Stage 6's stage log or checking for the file). If it exists, proceed with integrated execution. If not, proceed with the prep phase and note that domain rules are pending.

### Protocol Compliance Verification

When assembling review material for verifiers, include a **Protocol Compliance
Matrix** that maps each protocol phase to the subtask(s) that executed it and
the deliverables produced. Verifiers should check:

1. **Completeness**: Were all six protocol phases executed? Were all checklist
   items within each phase addressed?
2. **Quality**: Does each checklist item's output meet the protocol's
   requirements (e.g., Phase 4 requires documenting every sanity check
   performed and its result, including passing checks)?
3. **Principles adherence**: Does the exploration work follow the eight guiding
   principles? In particular: no causal language, anomalies documented (not
   silently fixed), plots accompany summary statistics, external benchmarks
   consulted.

Protocol non-compliance is a **major** verification issue (not critical, unless
it conceals a data quality problem that would otherwise be caught).

## Unresolved Domain Rules

If an exploration finding would be interpreted differently depending on whether an `unresolved` domain rule is true or false, note both interpretations explicitly in the exploration report. Do not silently assume the unresolved rule is correct.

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

- `data_sources/{source}/quality_and_measurement.md` — distributional anomalies, missingness patterns, measurement quirks discovered through exploration
- `domains/{domain}/institutional_context.md` — institutional patterns discovered through data (e.g., seasonal volume spikes due to policy cycles)

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
