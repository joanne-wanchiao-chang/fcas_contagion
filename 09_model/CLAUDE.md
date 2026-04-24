# 09_model

**Stage 10** — Structural Model Design | **Phase C**

## Purpose

Build the model to satisfy the requirements from Stage 9 — no more, no less.
Start from the closest established model in the literature (identified in
Stage 9's literature model survey). Make the minimum departures necessary for
the context and counterfactual. Formalize the theoretical framework, state
assumptions, derive propositions, and connect theoretical predictions to
empirical moments.

## Constraints

- Work only within this directory (`09_model/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.

## File Conventions

- Version outputs with suffixes (e.g., `model_document_v01.md`,
  `proofs_v02.md`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root.

| Content type | Subfolder | Examples |
|---|---|---|
| Primary deliverables | `output/` | `model_document_v01.md`, `proofs_v01.md`, `derivations_v01.md` |
| Figures & plots | `figures/` | `model_diagram_v01.png`, `timing_diagram_v01.pdf` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, literature-grounding
protocol, and handoff details). Your persona roster is in the template fill-in
above.
