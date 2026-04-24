# 05_domain_knowledge

**Stage 6** — Domain Knowledge Elicitation | **Phase B**

## Purpose

Extract and encode domain knowledge from the researcher through a structured
two-step process (adversarial extraction, then structured interview). Produces
the domain rules document that downstream stages consume for informed analysis.
Includes a domain grounding step (Step 0) that acquires current regulatory and
institutional source material before adversarial extraction.

This stage requires active researcher participation.

## Constraints

- Work only within this directory (`05_domain_knowledge/`).
- Do NOT run git commands.
- Produce code that is reproducible, documented, and modular.
- Ongoing corrections: `00_admin/researcher_inputs/domain_corrections/` serves
  as a correction log throughout the project, not just during this stage.

## File Conventions

- Version outputs with suffixes (e.g., `domain_rules_v01.md`).
- `stage_log.md` — Stage manager's running log (do not modify if you are
  not the manager).

## Directory Structure

All stage outputs go in standardized subfolders — never at the stage root.
Only `CLAUDE.md`, `stage_context.md`, `stage_log.md`, `stage_log_archive.md`,
`manager_checkpoint.md`, and `tool_protocol.md` may exist at root.

| Content type | Subfolder | Examples |
|---|---|---|
| Acquired domain documents | `docs/domain/` | `federal_register_rule.html`, `agency_methodology.md` |
| Deep Research reports | `docs/deep_research/` | `gemini_domain_regulatory.md` |
| Primary deliverables | `output/` | `domain_rules_v01.md`, `adversarial_extraction_record_v01.md`, `provenance_log_v01.md`, `domain_grounding_log_v01.md` |
| Verification & criticism | `review/` | `cycle_01_verifier_[persona].md`, `cycle_01_criticizer_[persona].md` |
| Temp & intermediate | `scratch/` | `_tmp_worker.md`, `overflow_[task].md` |
| Per-question enrichment evidence | `scratch/enrichment/` | `Q07_channel_a.md`, `Q07_channel_b.md`, `Q07_channel_c.md` |

See `DIRECTORY_STRUCTURE.md` at the project root for the full convention.

## Manager Context

If you are the Stage Manager, read `stage_context.md` in this directory for full
stage-specific instructions (process steps, adversarial extraction protocol,
structured interview design, deliverable format, dependencies, KB relationship,
and adaptive scope). Your persona roster is in the template fill-in above.
