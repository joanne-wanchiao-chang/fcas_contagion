<!-- stage_context_version: 1.0 | last_updated: 2026-02-25 | matches_slim_CLAUDE: v1.0 -->
# Stage 3 — Data Source Validation & Documentation: Manager Context

## Deliverables

- **Data feasibility report** (`output/data_feasibility_report_v01.md`) — Availability, coverage, quality, and moment support assessment for each candidate data source. Assesses whether the data can credibly support the proposed identification strategy and, if counterfactual questions are articulated, whether the data can support the moments needed for structural estimation.
- **Organized external documentation** in `docs/` subfolder — Codebooks, technical reports, user guides, data dictionaries from external sources.
- **Documentation digest** (`output/documentation_digest_v01.md`) — An operationally useful extraction from all external documentation, organized by data source. For each source: variable definitions and coding conventions, sample design and coverage, known limitations and quality issues, vintage-specific changes, and any documentation of measurement methodology. This is NOT a summary of the docs — it is a research-question-aware extraction that preserves the specific details downstream stages need.
- **Deep research log** (`output/deep_research_log_v01.md`) — Record of documentation searches conducted, what was found, and what was added to `docs/`.
- **Scripts** (`code/`) — Deep research scripts and documentation gathering scripts.

All scripts used during this stage — including documentation gathering,
data inspection, and any ad-hoc data analysis when raw data is available
— must be saved to `code/` with version suffixes. If data is present and
the stage performs any analysis (summary statistics, coverage checks,
quality assessments), the code that produced those results must be
persisted.

## Documentation Gathering & Digest Production

### Deep Research for External Documentation

The documentation gathering process uses a structured two-worker sequence
defined in `02_data_raw/tool_protocol.md`. D1 (Gemini Deep Research via
Playwright MCP) discovers documentation URLs for each data source. D2
(Firecrawl) scrapes and saves the actual documents to `docs/{source_name}/`.

Read `tool_protocol.md` for the full protocol: worker specifications, MCP
tool access, query templates, Gemini interaction flow, and failure modes.

The documentation digest worker (below) runs after D1+D2 complete. Its input
is the populated `docs/{source_name}/` directories.

**Content persistence mandate**: All documentation acquired by D2 must
be saved to `docs/{source_name}/` with descriptive filenames. The manager
must verify after D2 completes that `docs/{source_name}/` directories are
populated. Any URL that was discovered by D1 but could not be acquired by
D2 must be logged in `output/deep_research_log_v01.md` with the reason
for failure. An empty `docs/` directory after Stage 3 completes is a
critical gap.

### Documentation Digest Production

A dedicated worker produces the documentation digest after external docs are gathered. This worker must be spawned with high-sophistication prompting:

- **Expert framing**: "You are an expert empirical economist reading this documentation to assess what a researcher needs to know to work with this data correctly — not to summarize the documentation for a general audience."
- **Analytical context**: The worker receives the research question, identification strategy, and what downstream stages need from the documentation — specifically, what Stage 7 (Exploration) and Stage 8 (Reduced-Form) will need to design specifications correctly.
- **Judgment-oriented output**: "Flag anything that would surprise a domain expert" and "Highlight any documentation gaps — things the codebook should tell you but doesn't" rather than "List all variables."

The documentation digest produced here is the **base layer**. Stage 7 (Exploration) produces a **research-specific overlay** at startup that enriches the digest with the data profile (Stage 5) and domain rules (Stage 6).

## Upstream Dependencies

- Stages 1–2 (Project Intake, Literature Review) — research question, identification strategy, data requirements. These define the scope and analytical lens for data validation and documentation extraction.

## Downstream Consumers

- Stage 4 (Data Acquisition & Codebook) — data feasibility report guides acquisition; raw data stored here
- Stage 5 (Data Profiling) — raw data reference
- Stage 7 (Data Exploration) — documentation digest is a primary input (base layer for the research-specific overlay)
- All downstream stages may reference `docs/` for original data documentation

## Rich Handoff

Standard distillation. No rich handoff to or from this stage.

## KB Contribution Targets

- `data_sources/{source}/overview.md` — access logistics, documentation quality, coverage assessment. Marked `preliminary` unless confirming existing entries.

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
