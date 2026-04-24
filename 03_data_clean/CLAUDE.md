# 03_data_clean

**Stage 4** — Data Acquisition & Codebook Construction | **Phase B**

## Purpose

Download/ingest data. Handle format conversion, merging, and cleaning. Build
project-specific documentation: variable definitions, sample construction rules,
data limitations. Produce a project codebook and a reproducible data pipeline.
Raw data is deposited in `02_data_raw/`; all cleaning and transformation outputs
live here.

## Constraints

- Work only within this directory (`03_data_clean/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.

## File Conventions

- Version outputs with suffixes (e.g., `codebook_v01.md`,
  `clean_pipeline_v02.py`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).
- Data pipeline scripts should be self-documenting and reproducible from
  `02_data_raw/` inputs.

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root. Cleaned datasets go in `output/`.

| Content type | Subfolder | Examples |
|---|---|---|
| Scripts & code | `code/` | `clean_pipeline_v01.py`, `merge_script_v01.R` |
| Primary deliverables | `output/` | `codebook_v01.md`, `analysis_panel_v01.csv`, `merged_data_v01.dta` |
| Tables | `tables/` | `variable_definitions_v01.csv`, `merge_match_rates_v01.md` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, and handoff details).
Your persona roster is in the template fill-in above.
