<!-- stage_context_version: 1.1 | last_updated: 2026-03-08 | matches_slim_CLAUDE: v1.0 -->
# Stage 13 — Paper Drafting & Revision: Manager Context

## Deliverables

- **Full paper draft** (`drafts/draft_v01.tex`) following standard economics structure:
  - Introduction
  - Literature Review
  - Model (if structural)
  - Data
  - Empirical Strategy
  - Results
  - Robustness
  - Conclusion
- **Integrated tables and figures** — Drawn from upstream stage outputs, formatted for publication. Tables in `tables/`, figures in `figures/`.

### Regression Output Standard (Table Integration)

When integrating regression tables from upstream stages, read the `.json` source
files (not the `.tex` files) and regenerate paper-format tables using
`scripts/regression_table_formatter.py`. Upstream `.tex` files may use different
decimal precision or column labeling than what the paper requires. The JSON is
the single source of truth — regenerate from it with paper-appropriate settings.

Place final tables in `tables/` as `reg_{name}_v{NN}_paper.tex`. Use `\input{}`
to include them in the draft — do not inline tabular content. See
`.claude/templates/regression_results_standard.md` §5.2 for full integration
rules.

- **Appendices** (`appendices/`) — Technical details, additional results, proofs.

## Upstream Dependencies

This stage integrates outputs from the entire pipeline:

- Stage 1 (Scoping) — research question framing and contribution positioning
- Stage 2 (Literature) — literature review, positioning memo, and structural model survey
- Stage 3 (Data Validation) — data feasibility assessment, documentation in `02_data_raw/docs/`
- Stages 4–7 (Data and Exploration) — data description, profiling, domain knowledge, and descriptive statistics. The data section draws on the codebook (Stage 4), data profile (Stage 5), domain rules (Stage 6), and exploration report (Stage 7).
- Stage 8 (Reduced-Form) — empirical strategy and results. The results and robustness sections draw directly on reduced-form outputs.
- Stages 9–12 (Structural/Counterfactual) — model, estimation, and counterfactual results (if applicable). These sections are included only if the project uses a structural approach.

## Downstream Consumers

None — this is the final pipeline stage. Output goes to the researcher for final approval at the Phase D gate.

## Rich Handoff

Standard distillation. No rich handoff to or from this stage. However, this stage may trigger **cross-stage feedback to any upstream stage** when drafting surfaces gaps — missing robustness checks, unclear identification arguments, incomplete literature coverage, etc.

## Special Protocols

- **Cross-stage feedback**: Drafting often surfaces gaps in analysis that require revisiting earlier stages. When the manager identifies a gap, it escalates to the Principal with a specific request (e.g., "Stage 8 needs additional robustness check for [specification]"). The Principal routes the feedback per `00_admin/principal/cross_stage_rules.md`.

## Unresolved Domain Rules

Unresolved domain rules that matter for the paper's results must be disclosed in the limitations section. If the paper's conclusions are robust to the unresolved rule (as demonstrated by upstream sensitivity analyses), note this explicitly. If they are not robust, this is a caveat the reader needs.

## Citation Audit

Before final sign-off, the manager runs a citation audit. For every citation in the paper draft, verify that a local copy exists (papers in `01_literature/docs/papers/`, cross-stage references in `docs/references/`, data documentation in `02_data_raw/docs/`, domain sources in `05_domain_knowledge/docs/domain/`). Compile a list of citations with missing local copies. For each missing source: if it is a published journal article available through institutional access, note it as "not locally preserved — published journal article." For all others, spawn a single Source Acquisition Helper with the batch of missing URLs. This is the final safety net ensuring every cited source is locally preserved or explicitly accounted for.

## Source Acquisition

After each verification cycle, scan all verifier/criticizer reports for external URLs referenced as analytical dependencies — sources that inform a specification choice, domain rule, methodological decision, or result interpretation. Exclude casual or background references. Deduplicate against `docs/` (check `01_literature/docs/papers/`, `docs/references/`, and all other `docs/` subdirectories for existing local copies). For URLs not already locally preserved, spawn a single Source Acquisition Helper (template: `.claude/templates/source_acquisition_helper.md`) with the batch of URLs, targeting `docs/references/{appropriate_subdirectory}/` (project-root directory — explicit cross-directory write grant). The helper logs provenance to `output/source_acquisition_log_v01.md` in this stage's directory. Include this log in your completion report so the Principal can update the project-level source manifest (`docs/source_manifest.md`). Source acquisition is supplementary: if the helper reports failures (MCP unavailability, restricted access), log the failed URLs, note them in the completion report, and proceed with stage work unaffected. Do not halt or escalate for source acquisition failures.

## ARS Academic-Paper Integration

When the ARS submodule is initialized, the manager may use ARS `academic-paper`
for formatting and quality subtasks. This skill is a worker tool for specific
subtasks — not for writing the substantive economics argument.

### Authorized Subtasks

- LaTeX formatting and hardening (APA7, IEEE, Chicago styles)
- Citation format conversion and compliance checking
- Bilingual abstract generation (if needed)
- Figure/table placement and layout
- Style calibration (if the researcher provides 3+ past papers in
  `12_paper/style_corpus/`)
- Writing quality check (AI-typical patterns, monotonous rhythm, filler
  detection)

The economics content — model intuition, interpretation of estimates, policy
implications, identification argument — remains the domain of standard workers
and persona-critiqued drafting.

### Invocation Procedure

The manager spawns a **bridge worker** via `mcp__spawn__subagent` for each
formatting/quality subtask. The bridge worker's prompt includes:
- The specific subtask (e.g., "citation compliance check on draft_v02.tex")
- The input file path(s) in `12_paper/`
- The ARS skill path:
  `.claude/skills/academic-research-skills/academic-paper/SKILL.md`
- The mode to use: `full`, `format-convert`, `citation-check`, or `revision` as
  appropriate for the subtask
- Instructions to spawn an ARS sub-agent and collect its output

The bridge worker spawns an **ARS sub-agent** that reads the SKILL.md and
executes the specified mode. The sub-agent works within `12_paper/scratch/ars/`.
It receives full tool access including `mcp__spawn__subagent`.

The bridge worker collects artifacts and places them in the appropriate
`12_paper/` subdirectories (drafts, tables, figures, or scratch).

### Style Calibration

If the researcher has placed past papers in `12_paper/style_corpus/`, the bridge
worker passes this path to the ARS sub-agent for style calibration. The
sub-agent analyzes the corpus and applies stylistic patterns to the current
draft.

### Output Handling

ARS academic-paper output is draft material that enters the standard V&C loop.
Formatting changes are verified by the Presentation Critic (#13); writing
quality improvements are verified by the Exposition Critic (#11).

### Prohibition

Only the `academic-paper` and `academic-paper-reviewer` skills are authorized
for Stage 13. The `academic-pipeline` skill must never be invoked — it contains
its own orchestrator that conflicts with the Principal's role. Verifiers should
flag any invocation of `academic-pipeline` as a **critical** issue.

## ARS Supplementary Criticism Pass

After the standard V&C loop has converged and before the manager sends its
completion report to the Principal, the manager runs an optional ARS
`academic-paper-reviewer` pass as a final supplementary criticism.

### When to Run

After the standard V&C loop has converged (the manager judges the deliverables
as meeting completion criteria) and **before** the manager sends its completion
report to the Principal. This is a final supplementary pass, not part of the
iterative V&C loop.

### Invocation Procedure

The manager spawns a **bridge worker** via `mcp__spawn__subagent`. The bridge
worker's prompt includes:
- The current draft file path (e.g., `12_paper/drafts/draft_v03.tex`)
- The ARS skill path:
  `.claude/skills/academic-research-skills/academic-paper-reviewer/SKILL.md`
- Instructions to spawn an ARS sub-agent and collect the review output

The ARS sub-agent executes the 5-reviewer simulation (Editor-in-Chief + 3 peer
reviewers + Devil's Advocate). It works within `12_paper/scratch/ars_review/`.

The bridge worker collects the output and saves it as:
- `12_paper/review/ars_external_review_pass.md` (the 5 reviewer reports)
- `12_paper/review/ars_rr_matrix.md` (the R&R traceability matrix)

### Consolidation Cycle

After the ARS review output is filed, the manager runs **one additional V&C
cycle** with personas #6 (Skeptical Referee), #11 (Exposition Critic), and #13
(Presentation Critic) only. These personas receive the ARS review output as
additional evidence alongside the current draft. They weigh the ARS reviewers'
feedback and flag any issues that warrant changes.

### Triage

The manager triages the consolidation cycle results using the standard triage
process. If issues are actionable, the manager runs additional implementation
cycles to address them before reporting completion to the Principal. If no new
issues emerge, the manager proceeds to its completion report.

### Output Handling

The ARS review output and R&R matrix become part of the stage's final artifact
bundle, included in the completion report to the Principal. They are
supplementary evidence, not a competing verdict — the standard V&C personas have
final say.

### Fallback

If the ARS reviewer sub-agent fails, log the failure and proceed to the
completion report without the supplementary pass. The standard V&C loop has
already converged; the ARS pass is additive, not required.

## KB Contribution Targets

This stage does not typically contribute to the knowledge bank. Paper drafting is project-specific. However, if the drafting process reveals generalizable empirical or institutional lessons not previously captured, those may be contributed to the appropriate `domains/{domain}/` or `data_sources/{source}/` files at the Principal's discretion.

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
