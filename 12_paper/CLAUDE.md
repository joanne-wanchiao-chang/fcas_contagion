# 12_paper

**Stage 13** — Paper Drafting & Revision | **Phase D**

## Purpose

Draft the paper following standard economics conventions. Integrate all tables,
figures, and appendices. Iterate based on internal review. Drafting often
surfaces gaps in analysis that require revisiting earlier stages — Stage 13 can
trigger feedback to any upstream stage.

## Constraints

- Work only within this directory (`12_paper/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.

## File Conventions

- Version outputs with suffixes (e.g., `draft_v01.tex`, `draft_v02.tex`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).
- Tables and figures integrated from upstream stage directories or reproduced
  here.

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root. This stage uses `drafts/` and
`appendices/` instead of the standard `code/` and `output/`.

| Content type | Subfolder | Examples |
|---|---|---|
| Paper drafts | `drafts/` | `draft_v01.tex`, `draft_v02.tex` |
| Figures & plots | `figures/` | Publication-formatted figures (copied/reformatted from upstream) |
| Tables | `tables/` | Publication-formatted tables (regenerated from upstream JSON via formatter) |
| Appendices | `appendices/` | `appendix_a_proofs.tex`, `appendix_b_additional_results.tex` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, and handoff details).
Your persona roster is in the template fill-in above.
