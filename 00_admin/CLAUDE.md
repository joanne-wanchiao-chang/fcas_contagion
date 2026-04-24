# 00_admin

**Stage 1** — Project Intake & Scoping | **Phase A**

## Purpose

Houses the project brief, persona definitions, researcher inputs, status
reports, review memos, presentations, meeting logs, and checkpoints. Stage 1 operates here: the Stage 1 Manager structures the research
brief, scoping documents, and supporting decision records.

## Constraints

- Work only within this directory (`00_admin/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.
- **Do NOT read files in `00_admin/principal/`** — these are Project Principal
  instructions only, not relevant to Stage 1 work.

## File Conventions

- Version outputs with suffixes (e.g., `_v01`, `_v02`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).
- Status reports are versioned by phase gate (not by output suffix).
- Researcher inputs use descriptive filenames with dates
  (e.g., `correction_structural_model_2025-02-12.md`).

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
and `manager_checkpoint.md` may exist at root (plus `project_brief.md`, which
remains at root as the project's canonical brief location).

Standard subfolders apply to **Stage 1 outputs only** — scoping documents,
decision records, and verification reports. The pre-existing admin subfolders
(`checkpoints/`, `personas/`, `principal/`, etc.) are unchanged.

| Content type | Subfolder | Examples |
|---|---|---|
| Primary deliverables | `output/` | `scoping_document_v01.md`, `decision_record_v01.md` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (deliverables, dependencies, and handoff details).
Your persona roster is in the template fill-in above.
