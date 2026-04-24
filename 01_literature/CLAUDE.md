# 01_literature

**Stage 2** — Literature Review & Positioning | **Phase A**

## Purpose

Survey related empirical and theoretical literature. Identify the gap the
project fills, relevant methodological precedents, and potential identification
strategies used in similar work. Catalog structural model classes, assumptions,
extensions, and the counterfactuals they addressed.

## Constraints

- Work only within this directory (`01_literature/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.
- The `docs/` subfolder holds tool-acquired reference material and is
  read-after-write: tool workers write here; synthesis workers read from here.

## File Conventions

- Version outputs with suffixes (e.g., `bibliography_v01.md`,
  `positioning_memo_v02.md`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
`manager_checkpoint.md`, and `tool_protocol.md` may exist at root.

| Content type | Subfolder | Examples |
|---|---|---|
| Acquired papers | `docs/papers/` | `acemoglu_2001_colonial.pdf`, `card_krueger_1994_abstract.html` |
| Deep Research reports | `docs/deep_research/` | `gemini_literature_query_a.md` |
| Primary deliverables | `output/` | `bibliography_v01.md`, `positioning_memo_v01.md`, `structural_model_survey_v01.md` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, and handoff details).
Your persona roster is in the template fill-in above.
