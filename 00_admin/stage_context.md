<!-- stage_context_version: 1.0 | last_updated: 2026-02-25 | matches_slim_CLAUDE: v1.0 -->
# Stage 1 — Project Intake & Scoping: Manager Context

## Contents

This directory houses the project brief, persona definitions, researcher inputs, and status reports. It is the Principal's primary workspace for project-level documents and the researcher's primary interface for providing inputs and reviewing outputs.

- `project_brief.md` — The researcher's project specification (all 9 sections). Created from `project_brief_template.md` via the `/brief-interview` command or by the researcher directly. The Principal reads this at startup and distills relevant sections for each stage manager.
- `project_brief_template.md` — Template for the project brief. Reference only; not consumed by agents.
- `personas/` — 18 persona definition files (`01_replication_specialist.md` through `18_ledger_compliance_auditor.md`) plus `PERSONA_INDEX.md`. Read at runtime by stage managers when spawning verifier/criticizer sub-agents.
- `researcher_inputs/` — Mid-project inputs from the researcher (papers, corrections, data documentation, etc.). Descriptive filenames indicate content and relevance. The Principal routes each input to relevant manager(s).
- `status_reports/` — Principal's human-facing summary reports. Generated at phase gates, escalations, or on researcher request. Includes phase gate reports (`phase_[a|b|c|d]_gate_report.md`).

## Deliverables

- Structured research brief in `project_brief.md` (core question, hypotheses, identification challenge, feasibility assessment, target counterfactuals)
- Supporting decision records and scoping documents

## Upstream Dependencies

- Researcher inputs (research idea, theoretical intuition, candidate data sources, policy relevance)

## Downstream Consumers

- Stage 2 (Literature Review & Positioning) — research brief, core question, target counterfactuals
- Stage 3 (Data Source Validation) — identification strategy, data requirements
- All subsequent stages consume the project brief via Principal distillation

## Rich Handoff

Standard distillation. No rich handoff to or from Stage 1.

## KB Contribution Targets

This stage does not typically contribute to the knowledge bank. Project scoping decisions are project-specific and rarely generalize across projects.

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
