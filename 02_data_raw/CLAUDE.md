# 02_data_raw

**Stage 3** — Data Source Validation & Documentation | **Phase A**

## Purpose

Validate candidate data sources — availability, access terms, coverage, and
quality. Study existing data documentation and assess whether the data can
credibly support the proposed identification strategy. Produce a documentation
digest and gather additional external documentation through deep research.

## Constraints

- Work only within this directory (`02_data_raw/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.
- `02_data_raw/` is **READ-ONLY after Stage 4 acquisition completes**. All
  cleaning and transformation happens in `03_data_clean/`.
- The `docs/` subfolder is the canonical location for external data
  documentation routed by the Principal or researcher.

## File Conventions

- Version outputs with suffixes (e.g., `data_feasibility_report_v01.md`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).
- Raw data files retain their original filenames.

## Directory Structure

All agent-generated outputs go in standardized subfolders — never at the
stage root. Raw data files (externally sourced) remain at root. The `docs/`
subfolder is preserved for external documentation.

| Content type | Subfolder | Examples |
|---|---|---|
| Scripts & code | `code/` | `deep_research_script_v01.py`, `doc_gathering_v01.py` |
| Deep Research reports | `docs/deep_research/` | `gemini_data_source_query.md` |
| Primary deliverables | `output/` | `data_feasibility_report_v01.md`, `documentation_digest_v01.md`, `deep_research_log_v01.md` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

`docs/deep_research/` preserves Gemini Deep Research reports used for
documentation discovery.

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, documentation digest production,
deep research protocol, and handoff details). Your persona roster is in the
template fill-in above.
