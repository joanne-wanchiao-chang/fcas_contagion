# 06_exploration

**Stage 7** — Data Exploration & Descriptive Analysis | **Phase B**

## Purpose

Analyze data along multiple dimensions: summary statistics, distributions,
correlations, time trends, cross-sectional variation. Identify salient patterns,
anomalies, and potential threats to identification. Builds the empirical
foundation that informs reduced-form specification design in Stage 8.

## Constraints

- Work only within this directory (`06_exploration/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.
- This stage operates with rich contextual inputs (data profile, domain rules,
  documentation digest). Use them — do not rediscover basic data properties.

## File Conventions

- Version outputs with suffixes (e.g., `exploration_report_v01.md`).
- Figures use descriptive filenames (e.g., `income_distribution_by_year.png`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root.

| Content type | Subfolder | Examples |
|---|---|---|
| Scripts & code | `code/` | `exploration_main_v01.py`, `figure_generation_v01.R` |
| Primary deliverables | `output/` | `exploration_report_v01.md`, `documentation_overlay_v01.md`, `anomaly_log_v01.md` |
| Figures & plots | `figures/` | `income_distribution_by_year.png`, `trend_chart_v01.pdf`, `correlation_heatmap.png` |
| Tables | `tables/` | `summary_stats_v01.csv`, `cross_tabulations_v01.md`, `reg_preliminary_v01.json` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, two-phase startup
protocol, documentation overlay production, and handoff details). Your persona
roster is in the template fill-in above.
