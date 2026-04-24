# 10_structural

**Stage 11** — Structural Estimation | **Phase C**

## Purpose

Implement the estimation procedure (e.g., GMM, MLE, simulated methods). Validate
convergence, check identification, and run sensitivity analysis. Compare
structural estimates to reduced-form evidence for internal consistency.
Discrepancies trigger cross-stage re-examination.

## Constraints

- Work only within this directory (`10_structural/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.

## File Conventions

- Version outputs with suffixes (e.g., `estimation_results_v01.md`,
  `convergence_diagnostics_v02.md`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).
- Estimation code should be modular and reproducible.

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root.

| Content type | Subfolder | Examples |
|---|---|---|
| Scripts & code | `code/` | `estimation_gmm_v01.py`, `diagnostic_checks_v01.R` |
| Primary deliverables | `output/` | `estimation_results_v01.md`, `convergence_diagnostics_v01.md`, `cross_check_report_v01.md` |
| Figures & plots | `figures/` | `convergence_diagnostic_v01.png`, `parameter_distribution_v01.pdf` |
| Tables | `tables/` | `reg_structural_estimates_v01.json`, `reg_sensitivity_v01.json`, `reg_structural_estimates_v01_paper.tex` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, and handoff details).
Your persona roster is in the template fill-in above.
