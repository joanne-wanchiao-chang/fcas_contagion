# Stage 6 — Domain Knowledge Elicitation: Tool Integration Protocol

This protocol defines the domain grounding workflow (Step 0) for Stage 6. The
Stage 6 manager reads this file at initialization (after reading
`stage_context.md`). It specifies worker sequences, MCP tool access per worker,
integration with the adversarial extraction step, and failure modes.

---

## 1. Step 0 — Domain Grounding

```
[G1: Domain Research]                [G2: Grounding Acquisition]
Gemini Deep Research               →  Firecrawl
(Playwright MCP)                      Scrapes URLs from G1
Queries: regulatory timelines,        Federal Register entries
market structure, measurement         Agency rule pages
conventions, institutional features   Policy/methodology docs
→ docs/deep_research/                 → docs/domain/
  gemini_domain_{category}.md         → output/domain_grounding_log_v01.md
→ scratch/domain_research_leads.md
  (parsed URL list)
```

**Timing — parallel with question generation, not blocking it**: G1 and G2 are
dispatched immediately at Stage 6 startup, in parallel with the manager's
adversarial question generation. Question generation draws solely on the project
brief and KB entries, so it does not require the scraped documents. The scraped
documents must be ready before per-question enrichment (Step 1 Task 2), since
Channel A searches the grounding documents. They need not block question
generation (Step 1 Task 1). The manager structures Stage 6 startup:

1. Spawn G1 (begin Gemini Deep Research queries immediately)
2. Concurrently: generate and present candidate questions to researcher;
   researcher curates the list
3. When G1 completes, spawn G2 (Firecrawl acquisition)
4. Wait for G2 to complete (typically finishes before the researcher finishes
   question curation)
5. Proceed to Step 1 Task 2: per-question enrichment (Channels A/B/C) with
   scraped documents available for Channel A
6. Proceed to Step 1 Task 3: Claude answers curated questions with all
   enrichment evidence in context

All tool-using workers (G1–G2) **must** be spawned with the latest, best
available Claude model. The model is configured in
`00_admin/principal/principal_role.md` §2. The `--model` value in spawn commands
must match that configuration.

---

## 2. Worker Specifications

### G1 — Domain Research Worker (Gemini Deep Research)

- **Tools**: Playwright MCP
- **Tools available**: `Read,Write,Bash,mcp__playwright__browser_click,mcp__playwright__browser_close,mcp__playwright__browser_console_messages,mcp__playwright__browser_drag,mcp__playwright__browser_evaluate,mcp__playwright__browser_file_upload,mcp__playwright__browser_fill_form,mcp__playwright__browser_handle_dialog,mcp__playwright__browser_hover,mcp__playwright__browser_install,mcp__playwright__browser_navigate,mcp__playwright__browser_navigate_back,mcp__playwright__browser_network_requests,mcp__playwright__browser_press_key,mcp__playwright__browser_resize,mcp__playwright__browser_run_code,mcp__playwright__browser_select_option,mcp__playwright__browser_snapshot,mcp__playwright__browser_tabs,mcp__playwright__browser_take_screenshot,mcp__playwright__browser_type,mcp__playwright__browser_wait_for`
  (all `mcp__playwright__browser_*` tools)
- **Input**: Domain identifiers, research question, relevant period, key
  institutional features from project brief.
- **Queries** (3–4, one per knowledge category):
  - **Regulatory timeline**: "What are the key regulatory changes affecting
    [DOMAIN] between [START YEAR] and [END YEAR]? Include specific effective
    dates, phase-in schedules, and affected entities. Focus on official
    government sources."
  - **Market/institutional structure**: "Describe the structure of
    [MARKET/SYSTEM] as it operated in [RELEVANT PERIOD]. Focus on: key actors,
    price/quantity determination, data collection, measurement challenges."
  - **Data collection methodology**: "How does [AGENCY] collect [RELEVANT DATA]?
    Known quality issues, coverage gaps, methodological changes over [RELEVANT
    PERIOD]?"
  - **Identification strategy precedents**: "What natural experiments or policy
    changes have been used to study [CAUSAL QUESTION] in [DOMAIN]? What
    institutional details affect validity?"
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
     `docs/deep_research/gemini_domain_{category}.md`.
  7. Parse the report to extract source URLs into the structured list.
- **Output**: `docs/deep_research/gemini_domain_{category}.md` (raw reports),
  `scratch/domain_research_leads.md` (parsed URL list with descriptions).

### G2 — Grounding Acquisition Worker (Firecrawl)

- **Tools**: Firecrawl
- **Tools available**: `Read,Write,Bash,mcp__firecrawl__firecrawl_scrape,mcp__firecrawl__firecrawl_search,mcp__firecrawl__firecrawl_crawl,mcp__firecrawl__firecrawl_map,mcp__firecrawl__firecrawl_extract,mcp__firecrawl__firecrawl_check_crawl_status`
- **Input**: `scratch/domain_research_leads.md` from G1.
- **Tasks**:
  1. For each URL: scrape the page. For Federal Register entries: scrape full
     rule text or summary/effective date section. For multi-page documents: use
     `firecrawl_crawl`.
  2. Save to `docs/domain/` with descriptive filenames.
  3. Log provenance in `output/domain_grounding_log_v01.md`: source URL, document
     type, filename, date, completeness.
  4. All acquired documents are tagged `CANDIDATE-EVIDENCE` in the grounding
     log. They are grounding material — not confirmed domain rules.
- **Output**: Populated `docs/domain/`, `output/domain_grounding_log_v01.md`

### Channel B — Data Query Helper

- **Tools**: Read, Write, Bash
- **Tools available**: `Read,Write,Bash`
- **Input**: One question text, path to cleaned data directory (`03_data_clean/`),
  path to data profile (`04_data_profile/data_profile.md`)
- **Task**: Run targeted queries on the cleaned data to gather evidence bearing
  on the question. Summary statistics, frequency tables, value distributions,
  cross-tabulations. Report what the data shows factually.
- **Scope**: Answer only the specific question. No exploratory analysis.
- **Output**: `scratch/enrichment/Q{NN}_channel_b.md` — factual data report, or
  "Not applicable: [reason]" for non-data-checkable questions.
- **Read access**: `03_data_clean/` (cleaned data), `04_data_profile/` (data
  profile). No write access outside `05_domain_knowledge/scratch/enrichment/`.

### Channel C — Web Research Helper

- **Tools**: Firecrawl (same tool set as G2)
- **Tools available**: `Read,Write,Bash,mcp__firecrawl__firecrawl_scrape,mcp__firecrawl__firecrawl_search,mcp__firecrawl__firecrawl_crawl,mcp__firecrawl__firecrawl_map,mcp__firecrawl__firecrawl_extract,mcp__firecrawl__firecrawl_check_crawl_status`
- **Input**: One question text, domain context from the project brief
- **Task**: Search for authoritative sources (official documentation, regulatory
  filings, agency methodology papers, industry reference materials) bearing on
  the question. Download everything found to `docs/domain/` and log provenance.
- **Output**: `scratch/enrichment/Q{NN}_channel_c.md` — summary of what was found
  with local file paths, or "Not applicable: [reason]" for questions that don't
  warrant web research. Sources saved to `docs/domain/` and logged in
  `output/domain_grounding_log_v01.md` following the same provenance format as G2.

---

## 3. Integration with Step 1 (Adversarial Extraction)

Step 1 uses a five-task enrichment workflow (see `stage_context.md` for full
details). The scraped grounding documents from G1+G2 feed into the workflow at
two points:

- **Task 2 — Channel A**: Per-question search of `docs/domain/` for passages
  bearing on each specific question. This is the primary integration point.
- **Task 3 — Answer synthesis**: Claude answers with the combined evidence from
  all three channels (A: grounding docs, B: data queries, C: web research) plus
  KB entries and training data.

**Critical epistemic rule**: Scraped content does NOT automatically become a
domain rule. The workflow:
1. Scrape → candidate evidence (G1+G2)
2. Per-question enrichment — Channel A searches grounding docs, Channel B
   queries project data, Channel C does targeted web research (Step 1 Task 2)
3. Claude synthesizes answers with all evidence (Step 1 Task 3)
4. Researcher reviews: corrects, validates, marks partial, or says "I don't
   know" (Step 1 Task 4)
5. Corrections and validated answers → domain rules; "I don't know" →
   unresolved rules
6. Scraped content cited in `domain_grounding_log_v01.md` for each rule it
   informed

A domain rule's provenance entry in `output/provenance_log_v01.md` should note:
"Grounded by [scraped source URL in domain_grounding_log], confirmed by
researcher in adversarial extraction."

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
mkdir -p 05_domain_knowledge/{docs/domain,docs/deep_research,output,review,scratch,scratch/enrichment}
```
