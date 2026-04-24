# Stage 3 — Data Source Validation: Tool Integration Protocol

This protocol defines the tool-assisted documentation discovery and acquisition
workflow for Stage 3. The Stage 3 manager reads this file at initialization
(after reading `stage_context.md`). It specifies worker sequences, MCP tool
access per worker, input/output contracts, and failure modes.

---

## 1. Worker Sequence

For each data source listed in the project brief:

```
[D1: Documentation Discovery]      [D2: Documentation Acquisition]
Gemini Deep Research              →  Firecrawl
(Playwright MCP)                     Scrapes URLs from D1
Query: find all official docs         Follows links for multi-page docs
for [DATA SOURCE]                     Saves to docs/{source_name}/
→ docs/deep_research/                 Logs provenance in
  gemini_docsearch_{source}.md        output/deep_research_log_v01.md
→ scratch/doc_discovery_{source}.md
  (parsed URL list)
```

D1 runs for all data sources first; then D2 runs for all sources. D2 instances
across sources can be parallelized.

All tool-using workers (D1–D2) **must** be spawned with the latest, best
available Claude model. The model is configured in
`00_admin/principal/principal_role.md` §2. The `--model` value in spawn commands
must match that configuration.

---

## 2. Worker Specifications

### D1 — Documentation Discovery Worker (Gemini Deep Research)

- **Tools**: Playwright MCP
- **Tools available**: `Read,Write,Bash,mcp__playwright__browser_click,mcp__playwright__browser_close,mcp__playwright__browser_console_messages,mcp__playwright__browser_drag,mcp__playwright__browser_evaluate,mcp__playwright__browser_file_upload,mcp__playwright__browser_fill_form,mcp__playwright__browser_handle_dialog,mcp__playwright__browser_hover,mcp__playwright__browser_install,mcp__playwright__browser_navigate,mcp__playwright__browser_navigate_back,mcp__playwright__browser_network_requests,mcp__playwright__browser_press_key,mcp__playwright__browser_resize,mcp__playwright__browser_run_code,mcp__playwright__browser_select_option,mcp__playwright__browser_snapshot,mcp__playwright__browser_tabs,mcp__playwright__browser_take_screenshot,mcp__playwright__browser_type,mcp__playwright__browser_wait_for`
  (all `mcp__playwright__browser_*` tools)
- **Input**: Data source name, agency/organization, research question context.
- **Query template** (one per data source):
  ```
  Find all official documentation for [DATA SOURCE NAME] that would be useful
  for an empirical economist using this data for research. Specifically:
  - Official codebooks and variable dictionaries
  - Technical documentation and user guides
  - Methodological reports explaining data collection
  - Data quality assessments and known limitations
  - Vintage-specific changelogs
  - Sample design documentation
  Provide direct URLs. Focus on official sources from [AGENCY/ORGANIZATION].
  ```
- **Gemini Deep Research interaction flow**:
  1. Use Playwright MCP to navigate to `https://gemini.google.com/app`. The
     browser session is pre-authenticated — no login required.
  2. Type the research query into the input field.
  3. Look for and click the "Deep Research" button/option (use browser snapshot
     to identify the UI element).
  4. Wait for the report to generate. Gemini Deep Research takes 3–5+ minutes.
     Poll periodically (e.g., take a snapshot every 30–60 seconds) to detect
     when the report is complete. The report is complete when the full text
     appears in the conversation area.
  5. Extract the full report text from the page.
  6. Save the raw report as markdown to
     `docs/deep_research/gemini_docsearch_{source}.md`.
  7. Parse the report to extract documentation URLs into the structured list.
- **Output**: `docs/deep_research/gemini_docsearch_{source}.md` (raw report),
  `scratch/doc_discovery_{source}.md` (parsed URL list with descriptions).

### D2 — Documentation Acquisition Worker (Firecrawl)

- **Tools**: Firecrawl
- **Tools available**: `Read,Write,Bash,mcp__firecrawl__firecrawl_scrape,mcp__firecrawl__firecrawl_search,mcp__firecrawl__firecrawl_crawl,mcp__firecrawl__firecrawl_map,mcp__firecrawl__firecrawl_extract,mcp__firecrawl__firecrawl_check_crawl_status`
- **Input**: `scratch/doc_discovery_{source}.md` (URL list from D1).
- **Tasks**:
  1. For each URL: attempt scrape. HTML → save content. PDF → download via Bash
     `curl`.
  2. Use `firecrawl_map` on top-level documentation pages of agency sites to
     discover additional docs not surfaced by D1.
  3. For paginated codebooks: use `firecrawl_crawl` to follow "next page" links.
  4. Save all to `docs/{source_name}/` (existing `docs/` subfolder).
  5. Log every acquisition in `output/deep_research_log_v01.md`: URL, document
     type, filename, date, completeness.
  6. If documentation is behind a login wall: log that it exists but is
     restricted, note the access path. Do not circumvent authentication.
- **Output**: Populated `docs/{source_name}/` directories,
  `output/deep_research_log_v01.md`

---

## 3. KB Contribution — Provenance URLs

D2 provenance URLs for primary documentation (codebooks, methodology reports,
quality assessments) should be included in KB
`data_sources/{source}/overview.md` entries' Context field. This lets future
projects go directly to authoritative sources.

---

## 4. MCP Server Unavailability

MCP servers are required infrastructure, not optional enhancements. If a worker
cannot reach a required MCP server (tool call fails with connection error,
"tool not found", or server launch failure):

1. **The worker stops immediately.** It does not attempt alternative approaches
   or degraded-mode operation.
2. **The worker reports the failure to its manager**, identifying which server
   is unavailable and which worker step failed.
3. **The manager stops the stage** and reports to the Principal:
   - Which MCP server is unavailable.
   - Which worker and step were affected.
   - Instruction: "The researcher should run `/check-mcp`, which will diagnose
     the issue and attempt to fix it automatically. Resume this stage after
     the configuration is working."
4. **The Principal escalates to the researcher** with the manager's report.
   The pipeline does not continue past this stage until the MCP issue is
   resolved.

This protocol applies to all MCP servers used in this stage: Playwright
(playwright), Firecrawl (firecrawl).

---

## 5. Directory Initialization

```bash
mkdir -p 02_data_raw/{docs/deep_research,code,output,review,scratch}
```

Note: `docs/` already exists for Stage 3. Only `docs/deep_research/` is new.
Source-specific subdirectories (`docs/{source_name}/`) are created by D2 as
needed.
