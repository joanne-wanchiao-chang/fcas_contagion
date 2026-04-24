# Standardized Stage Directory Structure

This document is the canonical reference for the directory convention used across
all pipeline stage directories. Every agent — managers, workers, verifiers,
criticizers, helpers — should follow these conventions when creating or locating
files.

---

## 1. Standard Subfolder Layout

Every pipeline stage directory adopts the following structure:

```
XX_stage_name/
│
│  ── Root-level files (configuration and state only) ──
├── CLAUDE.md                    # Stage identity card (read-only, pre-existing)
├── stage_context.md             # Manager operational instructions (read-only, pre-existing)
├── stage_log.md                 # Manager's running log (manager-written)
├── stage_log_archive.md         # Archived log entries (manager-written, if needed)
├── manager_checkpoint.md        # Respawn state file (manager-written, transient)
│
│  ── Subfolders ──
├── code/                        # All scripts and executable code
├── output/                      # Primary deliverables: reports, memos, documents
├── figures/                     # Visualizations, plots, diagrams
├── tables/                      # Tabular outputs: summary stats, robustness, CSV exports
├── review/                      # Verifier reports, criticizer reports, subtask verification logs
└── scratch/                     # Temp prompt files, overflow files, intermediate/working artifacts
```

### Root-Level File Policy

Only the following files may exist at the stage root:

| File | Owner | Purpose |
|------|-------|---------|
| `CLAUDE.md` | Pre-existing (read-only) | Stage identity card |
| `stage_context.md` | Pre-existing (read-only) | Manager operational instructions |
| `stage_log.md` | Stage manager | Running log with summary + cycle entries |
| `stage_log_archive.md` | Stage manager | Archived log overflow (if needed) |
| `manager_checkpoint.md` | Stage manager | Transient respawn state (deleted after successful resume) |
| `tool_protocol.md` | Pre-existing (read-only) | Stage-specific tool integration protocol |
| `eda_protocol.md` | Pre-existing (read-only) | Stage-specific EDA baseline checklist |

Stage-specific protocol files (`tool_protocol.md`, `eda_protocol.md`) are
pipeline configuration files that some stages include at root. Like `CLAUDE.md`
and `stage_context.md`, they are read-only during project execution.

**No other files may be placed at the stage root.** Every output — code,
deliverable, figure, table, review, or temp file — goes into the appropriate
subfolder.

---

## 2. Subfolder Definitions

**`code/`** — All scripts produced by this stage. Estimation scripts, cleaning
pipelines, profiling scripts, simulation code, figure-generation scripts.
Versioned with suffixes (e.g., `estimation_main_v01.py`,
`clean_pipeline_v02.R`). This is the authoritative location for reproducible
code; downstream stages or the paper stage reference scripts here.

**`output/`** — Primary stage deliverables that are *not* figures or tables.
Reports, memos, codebooks, design documents, proofs, domain rules,
documentation overlays, exploration reports. These are the artifacts the stage
manager integrates and the Principal reads at stage completion. Versioned with
suffixes (e.g., `results_memo_v01.md`, `codebook_v03.md`,
`model_document_v01.md`).

**`figures/`** — All visual outputs. Plots, distributions, event study graphs,
trend charts, diagnostic visualizations. Use descriptive filenames reflecting
content (e.g., `income_distribution_by_year.png`,
`event_study_treatment_effect.pdf`, `convergence_diagnostic_v01.png`). No
version suffixes required on figures unless multiple iterations of the same
figure are retained.

**`tables/`** — All tabular outputs. Summary statistics, regression tables,
robustness tables, correlation matrices, frequency tables, profile detail
tables. Versioned where appropriate (e.g., `summary_stats_v01.csv`,
`robustness_main_v02.tex`). Includes both human-readable formats (`.tex`,
`.md`) and machine-readable formats (`.csv`, `.json`).

**Regression outputs** follow the Regression Results Standard
(`.claude/templates/regression_results_standard.md`): every regression is saved
as `reg_{name}_v{NN}.json` first, then formatted into `_paper.tex`,
`_slide.tex`, and `.csv` by the shared formatter
(`scripts/regression_table_formatter.py`). No hand-written LaTeX regression
tables.

**`review/`** — All verification and criticism artifacts. Verifier reports,
criticizer reports, the subtask verification log, final sign-off reports.
Naming convention: `cycle_XX_verifier_PERSONA_NAME.md`,
`cycle_XX_criticizer_PERSONA_NAME.md`, `subtask_verification_log.md`,
`final_signoff.md`. This is the audit trail of the stage's quality assurance
process.

**`scratch/`** — All temporary and intermediate files. Worker prompt files
(`_tmp_worker.md`), verifier/criticizer prompt files (`_tmp_sv.md`,
`_tmp_verifier.md`, `_tmp_criticizer.md`), helper prompt files
(`_tmp_helper.md`, `_tmp_vhelper.md`, `_tmp_chelper.md`), respawn prompt files
(`_tmp_respawn.md`), overflow files (`overflow_*.md`), and any intermediate
working artifacts that are not deliverables. Files in `scratch/` are expected
to be cleaned up by the agent that created them, but survival after agent
failure is tolerable because they are isolated from deliverables.

---

## 3. File Placement Rules

This table is the authoritative routing rule for all file types generated by
any agent in the pipeline.

| File type | Subfolder | Examples | Notes |
|-----------|-----------|----------|-------|
| Scripts, executable code | `code/` | `estimation_main_v01.py`, `clean_pipeline_v02.R`, `profile_pipeline.py` | All languages. Version with suffixes. |
| Primary deliverables (non-figure, non-table) | `output/` | `results_memo_v01.md`, `codebook_v03.md`, `exploration_report_v01.md`, `domain_rules_v02.md` | Reports, memos, documents, codebooks, design docs. Version with suffixes. |
| Paper drafts | `drafts/` | `draft_v01.tex`, `draft_v02.tex` | Stage 13 only. Replaces `output/` for this stage. |
| Visualizations, plots | `figures/` | `income_distribution_by_year.png`, `event_study_plot.pdf` | Descriptive filenames. Version suffix optional. |
| Tabular outputs | `tables/` | `summary_stats_v01.csv`, `robustness_v02.tex`, `reg_main_results_v01.json` | Both human-readable and machine-readable formats. Regression outputs require JSON source files per the Regression Results Standard. |
| Appendices | `appendices/` | `appendix_a_proofs.tex`, `appendix_b_additional_results.tex` | Stage 13 only. |
| Cleaned datasets | `output/` | `analysis_panel_v01.csv`, `merged_data_v02.dta` | In `03_data_clean/` only. Downstream stages reference via `03_data_clean/output/`. |
| Verifier reports | `review/` | `cycle_01_verifier_replication_specialist.md` | Naming: `cycle_XX_verifier_PERSONA.md` |
| Criticizer reports | `review/` | `cycle_01_criticizer_skeptical_referee.md` | Naming: `cycle_XX_criticizer_PERSONA.md` |
| Subtask verification log | `review/` | `subtask_verification_log.md` | Single file, appended per subtask. |
| Final sign-off report | `review/` | `final_signoff.md` | Consolidated final cycle review. |
| Worker prompt files | `scratch/` | `_tmp_worker.md`, `_tmp_worker_estimation.md` | Deleted after use. |
| Verifier/criticizer prompt files | `scratch/` | `_tmp_sv.md`, `_tmp_verifier.md`, `_tmp_criticizer.md` | Deleted after use. |
| Helper prompt files | `scratch/` | `_tmp_helper.md`, `_tmp_vhelper.md`, `_tmp_chelper.md` | Deleted after use. |
| Respawn prompt files | `scratch/` | `_tmp_respawn.md` | Deleted after use. |
| Overflow files | `scratch/` | `overflow_estimation.md`, `overflow_helper_verify_merge.md` | Transient; deleted after respawn completes. |
| Intermediate working artifacts | `scratch/` | `merge_debug_output.csv`, `partial_profile.md` | Working files not intended as deliverables. |
| External documentation | `docs/` | Codebooks, user guides, data dictionaries | `02_data_raw/docs/` only. |
| Acquired papers & abstracts | `docs/papers/` | `acemoglu_2001_colonial.pdf`, `card_krueger_1994_abstract.html` | `01_literature/` only. Tool-acquired content. |
| Acquired domain documents | `docs/domain/` | `federal_register_2018_rule.html`, `cms_methodology_report.md` | `05_domain_knowledge/` only. Tool-acquired grounding material. |
| Deep Research reports | `docs/deep_research/` | `gemini_literature_query_a.md`, `gemini_domain_regulatory.md` | `01_literature/`, `02_data_raw/`, `05_domain_knowledge/`. Preserved discovery provenance. |
| Raw data files | *(root)* | `survey_2020.csv`, `admin_records.dta` | `02_data_raw/` only. Externally sourced, read-only. |
| Cross-stage reference acquisitions | `docs/references/` (project root) | `regulatory/federal_register_2020.md`, `methodology/card_2001.md` | Project-level directory — not within any stage. Source Acquisition Helper writes here with explicit cross-directory grant. |
| Source acquisition logs | `output/` | `source_acquisition_log_v01.md` | Per-stage log of acquired sources. Stages 7–13 only. |
| Source manifest | `docs/` (project root) | `source_manifest.md` | Principal-maintained index of all acquired sources. |

### Data File Policy

Cleaned datasets (`.csv`, `.dta`, `.parquet`) produced by the data pipeline in
`03_data_clean/` are placed in `03_data_clean/output/`, not at the stage root.
Downstream stages referencing cleaned data use `03_data_clean/output/`.

Raw data files in `02_data_raw/` remain at root (they are externally sourced,
not agent-generated, and the directory becomes read-only after Stage 4). The
`docs/` subfolder in `02_data_raw/` is preserved as-is.

---

## 4. Review Subfolder Naming Convention

The `review/` subfolder accumulates files across multiple verification–improvement
cycles. Use the following naming scheme:

### File naming pattern

```
review/
├── cycle_01_verifier_replication_specialist.md
├── cycle_01_verifier_data_auditor.md
├── cycle_01_verifier_code_reviewer.md
├── cycle_01_verifier_statistical_inference_checker.md
├── cycle_01_verifier_methodologist.md
├── cycle_01_criticizer_skeptical_referee.md
├── cycle_01_criticizer_identification_critic.md
├── cycle_01_criticizer_robustness_advocate.md
├── cycle_01_criticizer_methodologist.md         # Same persona, different role
├── cycle_02_verifier_code_reviewer.md            # Targeted re-draw
├── cycle_02_criticizer_robustness_advocate.md
├── subtask_verification_log.md                   # Running log of subtask pass/fail
└── final_signoff.md                              # Consolidated final review
```

### Rules

1. **Cycle-indexed**: Every verifier/criticizer report filename includes the
   cycle number.
2. **Role-prefixed**: `verifier_` or `criticizer_` distinguishes the role. For
   dual-role personas deployed in both capacities across different cycles, the
   filename reflects the role in that specific deployment.
3. **Persona-named**: The persona name in the filename uses the snake_case form
   of the persona's display name (e.g., "Replication Specialist" →
   `replication_specialist`, "Statistical Inference Checker" →
   `statistical_inference_checker`).
4. **Subtask verification log**: A single running file
   (`subtask_verification_log.md`) records the pass/fail status, date, and
   brief notes for each subtask verification.
5. **Final sign-off**: When the stage reaches convergence, the final cycle's
   combined verification is written as `final_signoff.md`.

### Subtask verification log format

```markdown
# Subtask Verification Log

| Subtask | Verifier result | Date | Notes |
|---------|----------------|------|-------|
| Data merge implementation | PASS | 2026-02-15 | Minor: variable naming inconsistency noted |
| Sample restriction logic | PASS | 2026-02-15 | — |
| Variable construction | FAIL → PASS (re-verified) | 2026-02-15 | Initial: off-by-one in age calculation. Fixed and re-verified. |
```

---

## 5. Stage-Specific Adaptations

While the standard layout applies to all stages, several stages have specific
adaptations based on their function and existing conventions.

### Project-Level Directories

```
./project/
├── docs/                              # Project-level cross-stage directory
│   ├── references/                    # Cross-stage reference acquisitions
│   │   ├── regulatory/                # Government docs, agency rules
│   │   ├── methodology/              # Methods papers, econometric references
│   │   ├── institutional/            # Industry reports, market documentation
│   │   └── other/                    # Anything else
│   └── source_manifest.md            # Project-level source index
```

The project-root `docs/` directory is distinct from stage-scoped `docs/`
subdirectories (e.g., `01_literature/docs/papers/`, `05_domain_knowledge/docs/domain/`).
It holds cross-stage reference acquisitions and the source manifest. Source
Acquisition Helpers spawned by Stages 7–13 write to `docs/references/` with an
explicit cross-directory write grant.

### Pipeline Utility Scripts

```
./project/
├── scripts/                           # Pipeline utility scripts (read-only)
│   ├── menu.sh                        # Interactive menu wrapper (gum + text fallback)
│   ├── detect_state.sh                # Project state classifier for /go startup
│   ├── check_upstream.sh              # Upstream pipeline update checker
│   └── regression_table_formatter.py  # Regression JSON → LaTeX/CSV formatter
```

The `scripts/` directory is read-only pipeline infrastructure — listed in the
immutability section of `CLAUDE.md`. Agents invoke `menu.sh` via bash but do not
modify it.

### `00_admin/` — Stage 1 (Project Intake & Scoping)

```
00_admin/
├── CLAUDE.md
├── stage_context.md
├── stage_log.md
├── manager_checkpoint.md
├── project_brief.md                  # Special: lives at root (canonical location)
├── findings_ledger.md                # Project findings ledger (created by run-stage if absent)
├── meeting_config.md                 # Created by /meeting first-time setup (project-specific)
│
│  ── Standard subfolders (for Stage 1 outputs) ──
├── output/                           # Scoping documents, decision records
├── review/                           # Stage 1 verification/criticism reports
├── scratch/                          # Stage 1 temp files
│
│  ── Pre-existing admin subfolders (unchanged) ──
├── checkpoints/
├── meeting_logs/
│   └── raw/
├── personas/
├── presentations/
├── principal/
├── researcher_inputs/
│   └── domain_corrections/
├── review_memos/
└── status_reports/
```

`project_brief.md` stays at root because it is the single most-referenced file
in the project. Stage 1 does not typically produce `code/`, `figures/`, or
`tables/`, so these subfolders are not created unless needed.

### `01_literature/` — Stage 2 (Literature Review & Positioning)

```
01_literature/
├── CLAUDE.md, stage_context.md, stage_log.md, tool_protocol.md
├── docs/
│   ├── papers/              # Acquired full texts and abstract pages (W4)
│   └── deep_research/       # Preserved Gemini Deep Research reports (W2)
├── output/        # Bibliography, positioning memo, structural model survey
├── review/        # Verification/criticism reports
└── scratch/       # Temp and intermediate files
```

`docs/papers/` is the canonical deposit for all tool-acquired paper content.
`docs/deep_research/` preserves the raw Gemini Deep Research reports as
discovery provenance.

No `code/`, `figures/`, or `tables/` (this stage produces text documents, not
analysis).

### `02_data_raw/` — Stage 3 (Data Source Validation & Documentation)

```
02_data_raw/
├── CLAUDE.md, stage_context.md, stage_log.md, tool_protocol.md
├── *.csv, *.dta, *.parquet, ...      # Raw data files at root (read-only after Stage 4)
├── docs/                              # Pre-existing: external documentation (preserved)
│   └── deep_research/                 # Preserved Gemini Deep Research reports (D1)
├── code/          # Deep research scripts, documentation gathering scripts
├── output/        # Feasibility report, documentation digest, deep research log
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

Raw data files remain at root. The `docs/` subfolder is preserved. No `figures/`
or `tables/`.

### `03_data_clean/` — Stage 4 (Data Acquisition & Codebook)

```
03_data_clean/
├── CLAUDE.md, stage_context.md, stage_log.md
├── code/          # Cleaning pipeline scripts, merge scripts, format conversion
├── output/        # Codebook, cleaned datasets (.csv, .dta, .parquet)
├── tables/        # Variable definition tables, merge match rate tables
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

Cleaned datasets are placed in `output/` because they are primary deliverables
of this stage. Downstream stages referencing cleaned data use
`03_data_clean/output/`. No `figures/`.

### `04_data_profile/` — Stage 5 (Data Profiling)

```
04_data_profile/
├── CLAUDE.md, stage_context.md, stage_log.md
├── code/          # Profiling pipeline scripts
├── output/        # data_profile.md (primary artifact)
├── tables/        # Frequency tables, correlation matrices, extended distribution stats
├── figures/       # Distribution plots, missingness heatmaps (if generated)
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

The former `detail/` subfolder is renamed to `tables/`.

### `05_domain_knowledge/` — Stage 6 (Domain Knowledge Elicitation)

```
05_domain_knowledge/
├── CLAUDE.md, stage_context.md, stage_log.md, tool_protocol.md
├── docs/
│   ├── domain/              # Acquired regulatory and institutional documents (G2)
│   └── deep_research/       # Preserved Gemini Deep Research reports (G1)
├── output/        # Domain rules, adversarial extraction record, provenance log, domain grounding log
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
    └── enrichment/          # Per-question enrichment evidence (Step 1 Channels A/B/C)
```

Per-question enrichment evidence from Step 1 Channel A/B/C goes in `scratch/enrichment/`.

No `code/`, `figures/`, or `tables/` (this stage produces text documents from
researcher interview, plus tool-acquired grounding material).

### `06_exploration/` — Stage 7 (Data Exploration & Descriptive Analysis)

```
06_exploration/
├── CLAUDE.md, stage_context.md, stage_log.md
├── code/          # Exploration scripts, figure-generation scripts
├── output/        # Exploration report, documentation overlay, anomaly logs
├── figures/       # Distribution plots, trend charts, correlation plots, variation patterns
├── tables/        # Summary statistics tables, cross-tabulations
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

**Rich-handoff implication**: Stage 8's standing read access to this directory
means it navigates the subfolder layout: figures in `figures/`, tables in
`tables/`, the exploration report in `output/`, and scripts in `code/`.

### `07_reduced_form/` — Stage 8 (Reduced-Form Analysis)

```
07_reduced_form/
├── CLAUDE.md, stage_context.md, stage_log.md
├── code/          # Estimation scripts, robustness check scripts
├── output/        # Preliminary results memo
├── figures/       # Coefficient plots, event study figures, binned scatters
├── tables/        # Robustness tables, regression output tables
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

**Rich-handoff implication**: Stage 9's standing read access to this directory
follows the same subfolder convention.

### `08_counterfactual_design/` — Stage 9 (Counterfactual Design)

```
08_counterfactual_design/
├── CLAUDE.md, stage_context.md, stage_log.md
├── output/        # Counterfactual design document, model requirements, literature model survey, approach recommendation
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

No `code/`, `figures/`, or `tables/` (this stage produces design documents, not
analysis). **Rich-handoff implication**: Stage 10's standing read access follows
the same convention.

### `09_model/` — Stage 10 (Structural Model Design)

```
09_model/
├── CLAUDE.md, stage_context.md, stage_log.md
├── output/        # Model document, proofs, derivations, assumption statements
├── figures/       # Model diagrams, timing diagrams (if any)
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

No `code/` or `tables/`.

### `10_structural/` — Stage 11 (Structural Estimation)

```
10_structural/
├── CLAUDE.md, stage_context.md, stage_log.md
├── code/          # Estimation code (GMM, MLE, simulated methods), diagnostic scripts
├── output/        # Estimation results document, convergence diagnostics report, cross-check report
├── figures/       # Convergence diagnostics plots, parameter distribution plots
├── tables/        # Parameter estimates tables, sensitivity analysis tables
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

### `11_counterfactual/` — Stage 12 (Counterfactual Execution)

```
11_counterfactual/
├── CLAUDE.md, stage_context.md, stage_log.md
├── code/          # Simulation scripts, welfare computation scripts
├── output/        # Counterfactual report, welfare analysis, mechanism decomposition
├── figures/       # Policy effect plots, distributional impact charts
├── tables/        # Counterfactual results tables, welfare tables
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

### `12_paper/` — Stage 13 (Paper Drafting & Revision)

```
12_paper/
├── CLAUDE.md, stage_context.md, stage_log.md
├── drafts/        # Versioned paper drafts (draft_v01.tex, draft_v02.tex)
├── figures/       # Publication-formatted figures
├── tables/        # Publication-formatted tables
├── appendices/    # Technical appendices, additional results, proofs
├── review/        # Verification/criticism reports
└── scratch/       # Temp prompt files
```

Uses `drafts/` instead of `output/` and adds `appendices/`. No `code/`.
