# 07_reduced_form

**Stage 8** — Reduced-Form Analysis | **Phase B**

## Purpose

Based on the research question and patterns from exploration, design and run
reduced-form specifications (e.g., OLS, IV, DID, RDD, event studies). Test
robustness: alternative samples, specifications, controls, fixed effects,
clustering, and bandwidth choices. Produce a preliminary results memo with
robustness tables.

## Constraints

- Work only within this directory (`07_reduced_form/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.

## File Conventions

- Version outputs with suffixes (e.g., `results_memo_v01.md`,
  `robustness_tables_v02.tex`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root.

| Content type | Subfolder | Examples |
|---|---|---|
| Scripts & code | `code/` | `estimation_main_v01.py`, `robustness_checks_v01.R` |
| Primary deliverables | `output/` | `results_memo_v01.md` |
| Figures & plots | `figures/` | `coefficient_plot_v01.png`, `event_study_figure_v01.pdf`, `binned_scatter_v01.png` |
| Tables | `tables/` | `reg_main_results_v01.json`, `reg_robustness_v01.json`, `reg_main_results_v01_paper.tex` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, and handoff details).
Your persona roster is in the template fill-in above.
