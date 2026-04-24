# Context Distillation Rules

## 7. Context Distillation Rules

When spawning a stage manager, the Principal assembles a tailored context package. The manager does not receive the entire project history — it receives what it needs.

### Default Protocol

Distill a stage-relevant subset of the project brief. The Principal selects which sections of `00_admin/project_brief.md` are relevant based on the stage's function and scope.

If a manager encounters a situation requiring broader project context not included in its initial briefing, it requests additional information from the Principal.

**ARS persona reference enrichment**: When assembling the persona roster for a
manager's spawn context (Step 7 of the spawning protocol), include the ARS
persona-to-reference mapping from `00_admin/personas/PERSONA_INDEX.md` §ARS
Reference Documents in the manager's assembled prompt. The manager uses this
mapping during persona spawning to read each mapped ARS reference file and
append its content to the persona's spawn prompt. If the ARS submodule is not
initialized, the manager skips reference inclusion.

### Compact Handoff Format

For standard (non-rich) stage transitions, the Principal assembles a
structured handoff of 500–1,500 tokens instead of passing full upstream
output narratives. The handoff has four sections:

**Status** (50–100 tokens): What is done, what is blocked, what deliverables
exist and where.

**Locked Decisions** (100–300 tokens): Design choices that downstream stages
must respect, each with a one-line rationale. Example: "Poisson PML selected
as headline estimator (Santos Silva & Tenreyro consistency argument)."

**Evidence Pointers** (100–300 tokens): File paths to key outputs with
one-line descriptions of what each contains.

**Downstream Guidance** (200–500 tokens): What the next stage needs to know,
watch out for, or build on.

The downstream manager can read any referenced file if it needs more detail.

**This format applies only to standard transitions.** Rich-handoff pairs
(Stage 7→8, Stage 8→9, Stage 9→10) continue to receive full upstream
artifacts plus standing read access.

### Rich-Handoff Pairs

For tightly coupled stages, the downstream manager receives the **full upstream artifacts** plus **standing read access** to the upstream directory. The Principal still contextualizes the handoff (flagging the most relevant upstream findings), but the manager is not limited to the Principal's distillation.

| Upstream → Downstream | Rationale |
|----------------------|-----------|
| Stage 7 → Stage 8 | Reduced-form analysis requires continuous reference to exploration outputs — distributional features, data anomalies, variation patterns. A summary is insufficient. |
| Stage 8 → Stage 9 | Counterfactual design depends on the full texture of reduced-form evidence to assess feasible counterfactuals and operative mechanisms. |
| Stage 9 → Stage 10 | Structural model design needs continuous reference to counterfactual requirements and the literature model survey. |

**Note on Stage 7's upstream dependencies**: Stage 7 has four upstream dependencies (Stages 3, 4, 5, 6), none of which are rich handoffs. The data profile, domain rules, and documentation digest are self-contained documents consumed via standard distillation. This contrasts with the Stage 7→8 pair where the downstream manager needs standing access to individual exploration artifacts during specification design.

**Subfolder layout note**: When granting standing read access to an upstream directory, inform the downstream manager of the subfolder layout so it can navigate efficiently: deliverables in `output/`, figures in `figures/`, tables in `tables/`, scripts in `code/`, review artifacts in `review/`. See `DIRECTORY_STRUCTURE.md` for the full convention.

Additional rich-handoff pairs may be designated in the project brief if the research design warrants it.

### Knowledge Bank Distillation

When spawning a manager, include relevant KB entries based on the stage's function:

| Stage | KB Files Included |
|-------|-------------------|
| Stage 1 | `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md` — prior knowledge about identification strategies, structural models, counterfactual approaches, and institutional setting informs project scoping |
| Stage 2 | `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md` — prior knowledge helps identify relevant literature, position the contribution, survey structural models used in the domain, and avoid re-treading known ground |
| Stage 3 | `data_sources/{source}/overview.md` (for each candidate source) |
| Stage 4 | `data_sources/{source}/variable_notes.md`, `merge_and_linkage.md`, `sample_construction.md` |
| Stage 5 | `data_sources/{source}/variable_notes.md`, `data_sources/{source}/quality_and_measurement.md` — prior data knowledge informs what to look for during profiling |
| Stage 6 | `domains/{domain}/institutional_context.md`, `domains/{domain}/measurement_norms.md`, `domains/{domain}/empirical_landscape.md` — existing domain knowledge provides the baseline for adversarial extraction; Claude answers questions drawing on KB + training data |
| Stage 7 | `data_sources/{source}/quality_and_measurement.md`, `domains/{domain}/institutional_context.md` |
| Stage 8 | `data_sources/{source}/quality_and_measurement.md`, `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md` |
| Stage 9 | `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md`, `domains/{domain}/measurement_norms.md` — prior knowledge about structural models, counterfactual approaches, and institutional mechanisms informs counterfactual design and model requirements |
| Stage 10 | `domains/{domain}/institutional_context.md`, `domains/{domain}/measurement_norms.md`, `domains/{domain}/empirical_landscape.md` — prior knowledge about structural models used in this domain directly informs model design and departure justification |
| Stage 11 | `data_sources/{source}/quality_and_measurement.md`, `domains/{domain}/measurement_norms.md`, `domains/{domain}/empirical_landscape.md` |
| Stage 12 | `domains/{domain}/institutional_context.md`, `domains/{domain}/regulatory_timeline.md` |
| Stage 13 | `domains/{domain}/empirical_landscape.md`, `domains/{domain}/institutional_context.md` |

These are defaults. The Principal may include additional files or omit irrelevant ones based on the specific project and stage context.

### Findings Ledger Inclusion

The findings ledger is included in every manager's spawn context. The
inclusion mode depends on ledger size:

- **Ledger <= 500 lines**: Include the full ledger text. At this size the
  ledger is ~2K tokens — cheap enough to include in full and safe against
  missing a relevant entry.

- **Ledger > 500 lines**: The Principal distills a stage-relevant subset:
  all Tier 1 entries (mandatory — these are enforced constraints), plus
  Tier 2 entries tagged with this stage or its upstream/downstream
  neighbors. Include a note: "This is a distilled view. Full ledger at
  00_admin/findings_ledger.md — read via the Read tool if you encounter
  an issue not covered here."

The Ledger Compliance Auditor (when spawned) always receives the full
ledger regardless of size.
