# Stage 2 — Literature Review: Tool Integration Protocol

This protocol defines the tool-assisted literature search workflow for Stage 2.
The Stage 2 manager reads this file at initialization (after reading
`stage_context.md`). It specifies worker sequences, MCP tool access per worker,
input/output contracts, and failure modes.

---

## 1. Tool Roles & Correctness Architecture

### Tool Capabilities

- **paper-search-mcp**: Structured academic database queries. Returns verified
  metadata (DOI, authors, year, citation count, abstract). Deterministic.
  Strengths: precision, established literature. Weakness: misses grey
  literature, recent preprints.
- **ScholarScope**: Citation network topology — co-citation clusters, influence
  ranking, field structure. Strengths: shows structure of a field. Weakness:
  lags new work.
- **Gemini Deep Research** (via Playwright MCP): Broad web sweep. Finds recent
  preprints, working papers, grey literature, policy documents. Strengths:
  recall. Weakness: slow (3–5+ minutes per query), outputs are UNVERIFIED
  candidates, can hallucinate.
- **Firecrawl**: Scrapes specific URLs to acquire content. Strengths: converts
  candidates into saved artifacts. Weakness: no discovery capability, paywalled
  content inaccessible.

### Two-Tier Correctness Model

- **Tier 1 — Discovery** (cast wide): paper-search-mcp, ScholarScope, and
  Gemini Deep Research all contribute candidates. No quality filter. Goal is
  recall.
- **Tier 2 — Verification** (filter hard): A paper enters the bibliography
  only if:
  - **(A) Metadata-verified**: paper-search-mcp or ScholarScope confirms a
    matching record. Status: `METADATA-VERIFIED`.
  - **(B) Content-acquired**: Firecrawl successfully retrieves and saves the
    content. Status: `CONTENT-ACQUIRED`.
- Papers from Gemini Deep Research that fail both (A) and (B) are tagged
  `UNVERIFIED-CANDIDATE` and quarantined in `scratch/unverified_candidates.md`.
  They do NOT enter the bibliography.

---

## 2. Model Requirement

All tool-using workers (W1–W4) **must** be spawned with the latest, best
available Claude model. The model is configured in
`00_admin/principal/principal_role.md` §2. The `--model` value in spawn commands
must match that configuration.

**Rationale**: Tool-using workers perform complex multi-step interactions —
navigating browser UIs, interpreting search results, making verification
judgments, chasing citation networks. These tasks require the strongest available
reasoning and tool-use capabilities.

**Spawn command pattern**:
```
mcp__spawn__subagent tool call:
  prompt: [assembled worker prompt]
  model: [Opus from model_routing policy — tool workers require full-capability model]
  description: "Stage 2 [W1|W2|W3|W4|W5] worker"
  timeout: 86400000
```

Workers receive full tool access (no `disallowedTools`). Stage-specific
MCP tools (paper-search-mcp, scholarscope, firecrawl, playwright) are
available by default. The tool lists per worker type in §4 below are
for reference, not enforcement.

---

## 3. Worker Sequence

```
[W1: Seed] ──────────────────────────────────────────────┐
  paper-search-mcp + ScholarScope                         │
  → verified metadata for seed papers                     ▼
  → citation network map, canonical papers          [W4: Verification
  → scratch/seed_corpus_metadata.json                & Acquisition]
                                                     Firecrawl +
[W2: Discovery] ─────────────────────────────────►   paper-search-mcp
  Gemini Deep Research (parallel with W3)            (cross-check)
  → broad-sweep queries                              For all candidates
  → docs/deep_research/*.md (raw reports)            from W1+W2+W3:
  → scratch/gemini_discovery.md (parsed)              → verify & scrape
  → ALL entries marked UNVERIFIED-CANDIDATE           → docs/papers/
                                                      → verification log
[W3: Citation Chase] ────────────────────────────►
  paper-search-mcp backward+forward chase                 │
  from W1 canonical papers                                ▼
  → appends to seed_corpus_metadata.json            [W5: Synthesis]
                                                    Decomposed workers
                                                    (Gemini CLI: escalation only)
                                                    Input: VERIFIED corpus only
```

W2 and W3 run after W1 completes. W2 and W3 are independent — the manager
should attempt parallel execution (spawn W2 first since Gemini Deep Research has
high latency, then spawn W3; or use background execution). If true parallelism
is not feasible, sequential execution is acceptable (W2 before W3, to start the
Gemini queries early).

W4 runs after both W2 and W3 complete.

W5 runs after W4 completes. W5 is the existing synthesis step, unchanged except
that its input is the verified corpus from W4.

---

## 4. Worker Specifications

### W1 — Seed Worker

- **Tools**: paper-search-mcp (all tools), ScholarScope (all tools)
- **Tools available**: `Read,Write,Bash,mcp__paper-search-mcp__search_semantic,mcp__paper-search-mcp__search_crossref,mcp__paper-search-mcp__search_google_scholar,mcp__paper-search-mcp__search_arxiv,mcp__paper-search-mcp__read_semantic_paper,mcp__paper-search-mcp__read_crossref_paper,mcp__paper-search-mcp__read_arxiv_paper,mcp__paper-search-mcp__get_crossref_paper_by_doi,mcp__paper-search-mcp__download_semantic,mcp__paper-search-mcp__download_crossref,mcp__paper-search-mcp__download_arxiv,mcp__scholarscope__search_papers,mcp__scholarscope__papers_by_author,mcp__scholarscope__search_authors,mcp__scholarscope__referenced_works_in_paper,mcp__scholarscope__related_works_of_paper,mcp__scholarscope__works_citing_paper,mcp__scholarscope__fetch_fulltext`
- **Input**: Research question, identification strategy, Section 7 key
  literature from project brief (provided by manager).
- **Tasks**:
  1. Query paper-search-mcp with 3–5 keyword combinations from the research
     question and identification strategy. Collect results, deduplicate by DOI.
  2. Query paper-search-mcp for each paper in project brief Section 7 directly
     by title/author to confirm existence and get canonical metadata.
  3. Use ScholarScope to map the citation network around the 5–10 most-cited
     seed papers. Extract: canonical papers (high in-degree), methodological
     clusters, co-citation groups.
  4. Compile `scratch/seed_corpus_metadata.json`: objects with `{title, authors,
     year, doi, abstract, citation_count, canonical_ref_count, source, status}`.
     Set `canonical_ref_count: 0`, `source: "paper-search-mcp"` or
     `"scholarscope"`, `status: "METADATA-VERIFIED"`.
  5. Write `scratch/field_map.md`: ScholarScope cluster summary.
- **Output**: `scratch/seed_corpus_metadata.json`, `scratch/field_map.md`

### W2 — Discovery Worker (Gemini Deep Research)

- **Tools**: Playwright MCP (for Gemini Deep Research browser interaction)
- **Tools available**: `Read,Write,Bash,mcp__playwright__browser_click,mcp__playwright__browser_close,mcp__playwright__browser_console_messages,mcp__playwright__browser_drag,mcp__playwright__browser_evaluate,mcp__playwright__browser_file_upload,mcp__playwright__browser_fill_form,mcp__playwright__browser_handle_dialog,mcp__playwright__browser_hover,mcp__playwright__browser_install,mcp__playwright__browser_navigate,mcp__playwright__browser_navigate_back,mcp__playwright__browser_network_requests,mcp__playwright__browser_press_key,mcp__playwright__browser_resize,mcp__playwright__browser_run_code,mcp__playwright__browser_select_option,mcp__playwright__browser_snapshot,mcp__playwright__browser_tabs,mcp__playwright__browser_take_screenshot,mcp__playwright__browser_type,mcp__playwright__browser_wait_for`
  (all `mcp__playwright__browser_*` tools — browser automation is inherently
  unpredictable; the worker selects which tools to use based on the UI
  interaction)
- **Input**: Research question, identification strategy, gap description from
  project brief Section 2, year range.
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
     `docs/deep_research/gemini_literature_query_{a|b|c}.md`.
  7. Parse the report to extract paper mentions into the structured candidate
     list.
- **Tasks**:
  1. Submit three targeted Deep Research queries (sequentially — each requires a
     fresh interaction):
     - Query A: "What are the key empirical papers studying [TOPIC] using
       [IDENTIFICATION STRATEGY]? Focus on work published since [YEAR]."
     - Query B: "What NBER and SSRN working papers have been circulated in the
       last 3 years on [TOPIC]? Include papers not yet published in journals."
     - Query C: "What papers have used [STRUCTURAL MODEL CLASS or COUNTERFACTUAL
       APPROACH] to study [DOMAIN]? Include papers from adjacent literatures."
  2. Log start and end timestamps for each query.
  3. Parse results into `scratch/gemini_discovery.md`. For each paper: title,
     authors, year, source URL (if provided), DOI (if provided). Mark every
     entry `UNVERIFIED-CANDIDATE`.
  4. Do NOT filter or assess. The mandate is recall; W4 handles verification.
- **Output**: `docs/deep_research/gemini_literature_query_{a,b,c}.md` (preserved
  raw reports), `scratch/gemini_discovery.md` (parsed candidate list)
- **Critical constraint**: W2 does NOT add any paper to `docs/papers/` or to the
  bibliography. Candidates only.

### W3 — Citation Chase Worker

- **Tools**: paper-search-mcp
- **Tools available**: `Read,Write,Bash,mcp__paper-search-mcp__search_semantic,mcp__paper-search-mcp__search_crossref,mcp__paper-search-mcp__search_google_scholar,mcp__paper-search-mcp__search_arxiv,mcp__paper-search-mcp__read_semantic_paper,mcp__paper-search-mcp__read_crossref_paper,mcp__paper-search-mcp__read_arxiv_paper,mcp__paper-search-mcp__get_crossref_paper_by_doi,mcp__paper-search-mcp__download_semantic,mcp__paper-search-mcp__download_crossref,mcp__paper-search-mcp__download_arxiv`
- **Input**: `scratch/seed_corpus_metadata.json` from W1. Take top 10–20 papers
  by citation count as the canonical set.
- **Tasks**:
  1. For each canonical paper: use paper-search-mcp to fetch its reference list
     (backward citation chase). Collect cited papers relevant to the research
     question.
  2. For the top 5–10 canonical papers: fetch papers that cite them (forward
     citation chase).
  3. Deduplicate against existing seed corpus by DOI. Add new papers to
     `scratch/seed_corpus_metadata.json` with `status: "METADATA-VERIFIED"`,
     `source: "citation-chase"`.
  4. For every paper (new or existing): count how many canonical papers'
     reference lists it appears in. Update `canonical_ref_count`. Papers with
     `canonical_ref_count >= 3` are high-priority targets for W4.
- **Output**: Updated `scratch/seed_corpus_metadata.json`

### W4 — Verification & Acquisition Worker

- **Tools**: Firecrawl (acquisition), paper-search-mcp (cross-check for Gemini
  candidates)
- **Tools available**: `Read,Write,Bash,mcp__firecrawl__firecrawl_scrape,mcp__firecrawl__firecrawl_search,mcp__firecrawl__firecrawl_crawl,mcp__firecrawl__firecrawl_map,mcp__firecrawl__firecrawl_extract,mcp__firecrawl__firecrawl_check_crawl_status,mcp__paper-search-mcp__search_semantic,mcp__paper-search-mcp__search_crossref,mcp__paper-search-mcp__get_crossref_paper_by_doi,mcp__paper-search-mcp__read_semantic_paper,mcp__paper-search-mcp__read_crossref_paper`
- **Input**: `scratch/seed_corpus_metadata.json` (from W1+W3),
  `scratch/gemini_discovery.md` (from W2).
- **Tasks — Phase A (Content Acquisition for Metadata-Verified Papers)**:
  For each paper in `seed_corpus_metadata.json`:
  1. Attempt Firecrawl scrape in preference order: NBER page → SSRN page →
     journal article page.
  2. If full text accessible: save to `docs/papers/{author_year_slug}.md` (or
     `.pdf` via Bash `curl` for direct PDF links). Update status to
     `CONTENT-ACQUIRED`.
  3. If only abstract accessible: save abstract page to
     `docs/papers/{author_year_slug}_abstract.md`. Status remains
     `METADATA-VERIFIED`.
  4. If scrape fails: status remains `METADATA-VERIFIED`. Paper still enters
     bibliography. Log failure.
- **Tasks — Phase B (Verification for Gemini Candidates)**:
  For each paper in `scratch/gemini_discovery.md`:
  1. Check if already in `seed_corpus_metadata.json` (match on DOI or
     title+author). If found: skip to Phase A for that entry.
  2. If not found: attempt paper-search-mcp lookup by title+author. If found:
     set `METADATA-VERIFIED`, add to corpus, proceed to Phase A.
  3. If paper-search-mcp fails: attempt Firecrawl scrape of any URL provided by
     Gemini. If successful: set `CONTENT-ACQUIRED`, add to corpus.
  4. If both fail: set `UNVERIFIED-CANDIDATE`. Move to
     `scratch/unverified_candidates.md`. Does NOT enter bibliography.
- **Tasks — Phase C (Targeted Citation Crawl — conditional on
  canonical_ref_count)**:
  For papers with `canonical_ref_count >= 3`: attempt deeper scrape of their
  NBER/SSRN page to extract their reference list (third-ring citation network).
- **Output**: `docs/papers/` (saved content),
  `scratch/corpus_verification_log.md` (complete log),
  `scratch/unverified_candidates.md` (quarantined candidates)

### W5 — Synthesis

Unchanged from existing pipeline, except:
- Input is now the verified corpus from W4: load only `CONTENT-ACQUIRED` and
  `METADATA-VERIFIED` papers.
- Full text available → include in synthesis. `METADATA-VERIFIED` only →
  include abstract.
- As final step: append `scratch/unverified_candidates.md` as a brief appendix
  to the positioning memo — "candidate papers flagged by web discovery but not
  found in academic databases; researcher may wish to verify manually."
- Gemini CLI escalation protocol in `stage_context.md` remains unchanged
  (triggered only when all three escalation conditions hold).

---

## 5. Stage Log Entry Template

```
[LITERATURE SEARCH — Stage 2, Cycle N]
W1 Seed: paper-search-mcp returned N papers; ScholarScope mapped M clusters.
W2 Discovery: Gemini Deep Research submitted 3 queries; returned K candidates.
  Deep Research elapsed: query A [start → end = T1 min], query B [T2 min], query C [T3 min].
  Raw reports: docs/deep_research/gemini_literature_query_{a,b,c}.md
W3 Citation Chase: Forward+backward chase yielded J additional papers.
  canonical_ref_count >= 3: P papers flagged for W4 Phase C.
W4 Verification:
  - CONTENT-ACQUIRED: X papers (saved to docs/papers/)
  - METADATA-VERIFIED: Y papers (abstract only)
  - UNVERIFIED-CANDIDATE: Z papers (quarantined to scratch/unverified_candidates.md)
  Total verified corpus: X+Y papers
W5 Synthesis: [decomposed workers / Gemini CLI escalation], ~T tokens in verified corpus.
```

---

## 6. MCP Server Unavailability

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

This protocol applies to all MCP servers used in this stage: paper-search-mcp,
ScholarScope (scholarscope), Playwright (playwright), Firecrawl (firecrawl).

---

## 7. Directory Initialization

The manager's directory initialization step (first cycle) must create:
```bash
mkdir -p 01_literature/{docs/papers,docs/deep_research,output,review,scratch}
```
