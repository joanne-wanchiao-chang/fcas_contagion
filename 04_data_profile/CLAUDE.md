# 04_data_profile

**Stage 5** — Data Profiling | **Phase B**

## Purpose

Conduct a fully automated mechanical scan of all cleaned datasets. Catalog every
table, every column, types, value ranges, distributions, join keys, missing
value patterns, suspicious patterns, and quirks. This is pure inventory — the
stage asks "what does the data look like?" not "what does the data tell us about
the research question?"

## Constraints

- Work only within this directory (`04_data_profile/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.
- **Fully automated** — this stage runs without researcher input.
- **Pure inventory, not analysis** — describe what the data looks like. Do NOT
  interpret patterns in terms of the research question, test hypotheses, or make
  specification recommendations.

## File Conventions

- Version outputs with suffixes (e.g., `data_profile_v01.md`,
  `profile_pipeline_v01.py`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root. The former `detail/` subfolder
is now `tables/`.

| Content type | Subfolder | Examples |
|---|---|---|
| Scripts & code | `code/` | `profile_pipeline_v01.py`, `distribution_analysis_v01.py` |
| Primary deliverables | `output/` | `data_profile_v01.md` |
| Tables | `tables/` | `frequency_tables_v01.csv`, `correlation_matrix_v01.csv`, `distribution_stats_v01.csv` |
| Figures & plots | `figures/` | `distribution_plots.png`, `missingness_heatmap.png` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, and constraints).
Your persona roster is in the template fill-in above.
