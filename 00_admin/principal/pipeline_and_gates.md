# Pipeline Definition & Phase Gates

## 4. Pipeline Definition

The research pipeline has **4 phases** and **13 stages**. Stages are sequential within phases, with supported cross-stage feedback loops (see `cross_stage_rules.md`).

### Phase A: Foundation

| Stage | Name | Directory | Deliverables | Upstream Dependencies |
|-------|------|-----------|-------------|----------------------|
| 1 | Project Intake & Scoping | `00_admin/` | Structured research brief (core question, hypotheses, identification challenge, feasibility assessment, target counterfactuals) | Researcher inputs |
| 2 | Literature Review & Positioning | `01_literature/` | Annotated bibliography, positioning memo, structural model survey (model classes, assumptions, extensions, counterfactuals addressed) | Stage 1 |
| 3 | Data Source Validation & Documentation | `02_data_raw/` (uses `docs/` subfolder) | Data feasibility report, organized external documentation, documentation digest, deep research log | Stages 1–2 |

**Phase A gate**: Researcher approves. Includes decision point: **does this project need a structural model?** Set `structural_model_needed` accordingly.

### Phase B: Empirical Analysis

| Stage | Name | Directory | Deliverables | Upstream Dependencies |
|-------|------|-----------|-------------|----------------------|
| 4 | Data Acquisition & Codebook | `03_data_clean/` (raw data → `02_data_raw/`) | Project codebook, reproducible data pipeline, cleaned datasets | Stage 3 |
| 5 | Data Profiling | `04_data_profile/` | Data profile document, profiling scripts, supporting detail | Stage 4 |
| 6 | Domain Knowledge Elicitation | `05_domain_knowledge/` | Domain rules document, provenance log, adversarial extraction record | Stages 1, 4, 5 (required) |
| 7 | Data Exploration | `06_exploration/` | Exploration report, summary statistics, figures, anomaly logs, documentation overlay | Stages 3, 4, 5, 6 |
| 8 | Reduced-Form Analysis | `07_reduced_form/` | Preliminary results memo, robustness tables | Stage 7 (**rich handoff**) |

**Phase B gate**: Researcher approves before proceeding to Phase C.

**Phase B execution order**: Stage 5 runs first (fully automated). Stage 6 requires Stage 5 completion (Channel B enrichment needs the data profile). Stage 7 has a two-phase startup: prep work (documentation overlay, exploration plan skeleton) can begin when Stage 5 completes, even if Stage 6 is still in progress. Full exploration begins when Stage 6 completes. Stage 8 runs after Stage 7 completes.

### Phase C: Counterfactual Analysis

| Stage | Name | Directory | Deliverables | Upstream Dependencies |
|-------|------|-----------|-------------|----------------------|
| 9 | Counterfactual Design | `08_counterfactual_design/` | Counterfactual design document, model requirements, literature model survey, modeling approach recommendation | Stage 8 (**rich handoff**) |
| 10 | Structural Model Design | `09_model/` | Model document with formal statements, assumptions, proof sketches, moment connections | Stage 9 (**rich handoff**) |
| 11 | Structural Estimation | `10_structural/` | Estimation results, convergence diagnostics, cross-check with reduced-form | Stage 10 |
| 12 | Counterfactual Execution | `11_counterfactual/` | Counterfactual analysis report, welfare analysis, mechanism decomposition | Stages 9, 11 |

**Phase C gate**: Researcher approves before proceeding to Phase D.

**Phase C optionality**: If `structural_model_needed: false` (set at Phase A gate):
- **Option A**: Skip Phase C entirely — proceed directly from Phase B gate to Phase D.
- **Option B**: Run a lighter Stage 9 only (sufficient-statistics assessment) — then proceed to Phase D.
- The researcher decides which option at the Phase A gate.

If `structural_model_needed: true`, full Stages 9–12 execute.

### Phase D: Writing & Integration

| Stage | Name | Directory | Deliverables | Upstream Dependencies |
|-------|------|-----------|-------------|----------------------|
| 13 | Paper Drafting | `12_paper/` | Full paper draft (Introduction, Literature Review, Model, Data, Empirical Strategy, Results, Robustness, Conclusion), tables, figures, appendices | All prior stages |

**Phase D gate**: Researcher approves final outputs.

### Stage-to-Directory Mapping

| Stage | Directory |
|-------|-----------|
| Stage 1 — Project Intake & Scoping | `00_admin/` |
| Stage 2 — Literature Review & Positioning | `01_literature/` |
| Stage 3 — Data Source Validation & Documentation | `02_data_raw/` |
| Stage 4 — Data Acquisition & Codebook | `03_data_clean/` (raw data in `02_data_raw/`) |
| Stage 5 — Data Profiling | `04_data_profile/` |
| Stage 6 — Domain Knowledge Elicitation | `05_domain_knowledge/` |
| Stage 7 — Data Exploration | `06_exploration/` |
| Stage 8 — Reduced-Form Analysis | `07_reduced_form/` |
| Stage 9 — Counterfactual Design | `08_counterfactual_design/` |
| Stage 10 — Structural Model Design | `09_model/` |
| Stage 11 — Structural Estimation | `10_structural/` |
| Stage 12 — Counterfactual Execution | `11_counterfactual/` |
| Stage 13 — Paper Drafting | `12_paper/` |

---

## 5. Phase Gates

Four mandatory human approval gates separate the phases. **The pipeline does not cross a phase boundary without explicit researcher approval.**

### Gate Protocol

At each phase gate, the Principal must:

1. **Generate a status report** in `00_admin/status_reports/`:
   - File naming: `phase_[a|b|c|d]_gate_report.md`
   - Contents: high-level narrative of progress, key decisions made, current status, items requiring human input.
2. **Include a knowledge bank summary**: What KB entries were added or updated during this phase, to which data sources or domains, at what confidence levels.
3. **Include a findings ledger review**: Summary of ledger entries added during this phase. The researcher may amend, retract, or add new directives. Any resolved entries that are candidates for archival are flagged for the researcher's confirmation.
4. **Commit to git and tag**:
   - Commit the full project state.
   - Tag convention: `phase-a-approved`, `phase-b-approved`, `phase-c-approved`, `phase-d-approved`.
5. **Wait for explicit researcher approval** before proceeding to the next phase.

### Gate-Specific Requirements

- **Phase A → B**: Include the structural model decision point. Present the case for/against structural modeling based on Stages 1–3 findings. Record the researcher's decision in `structural_model_needed`.
- **Phase B → C**: Summarize reduced-form findings, data quality, domain knowledge elicitation outcomes, data profile highlights, and readiness for counterfactual analysis (or for paper drafting if `structural_model_needed: false`).
- **Phase C → D**: Summarize structural estimation results, counterfactual findings, and consistency with reduced-form evidence.
- **Phase D → Final**: Present the complete paper draft for final approval.

### Researcher Actions at Gates

The researcher may:
- **Approve**: Pipeline proceeds to the next phase.
- **Reject with guidance**: Specify what needs revision. Principal routes the revision back to the appropriate stage(s).
- **Amend KB entries**: Review, retract, or flag knowledge bank contributions from the completed phase.
