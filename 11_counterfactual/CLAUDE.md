# 11_counterfactual

**Stage 12** — Counterfactual Execution & Policy Analysis | **Phase C**

## Purpose

Run the counterfactuals designed in Stage 9 using the estimated model from
Stage 11. Assess welfare implications, distributional effects, or mechanism
decomposition as appropriate. Evaluate whether counterfactual results are
consistent with specified economic mechanisms — implausible results trigger
diagnosis tracing back to estimation, model design, or counterfactual
specification.

## Constraints

- Work only within this directory (`11_counterfactual/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.

## File Conventions

- Version outputs with suffixes (e.g., `counterfactual_report_v01.md`,
  `welfare_analysis_v02.md`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).
- Simulation scripts should be modular and reproducible.

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root.

| Content type | Subfolder | Examples |
|---|---|---|
| Scripts & code | `code/` | `simulation_main_v01.py`, `welfare_computation_v01.R` |
| Primary deliverables | `output/` | `counterfactual_report_v01.md`, `welfare_analysis_v01.md`, `mechanism_decomposition_v01.md` |
| Figures & plots | `figures/` | `policy_effect_v01.png`, `distributional_impact_v01.pdf` |
| Tables | `tables/` | `reg_counterfactual_v01.json`, `welfare_table_v01.csv`, `reg_counterfactual_v01_paper.tex` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, and handoff details).
Your persona roster is in the template fill-in above.
