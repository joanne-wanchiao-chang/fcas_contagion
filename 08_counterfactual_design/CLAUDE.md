# 08_counterfactual_design

**Stage 9** — Counterfactual Design & Model Requirements | **Phase C**

## Purpose

Define the target counterfactuals precisely: what policy or structural change is
being evaluated, what outcomes are of interest, and what margins of adjustment
matter. Derive required model mechanisms, determine functional form and
behavioral assumptions, specify moment requirements, and evaluate candidate
model frameworks. Assess whether a sufficient-statistics approach may suffice.

## Constraints

- Work only within this directory (`08_counterfactual_design/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.

## File Conventions

- Version outputs with suffixes (e.g., `counterfactual_design_v01.md`,
  `model_survey_v02.md`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root.

| Content type | Subfolder | Examples |
|---|---|---|
| Primary deliverables | `output/` | `counterfactual_design_v01.md`, `model_requirements_v01.md`, `model_survey_v01.md`, `approach_recommendation_v01.md` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, and handoff details).
Your persona roster is in the template fill-in above.
