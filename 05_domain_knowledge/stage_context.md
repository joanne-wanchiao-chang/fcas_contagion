<!-- stage_context_version: 1.1 | last_updated: 2026-03-08 | matches_slim_CLAUDE: v1.0 -->
# Stage 6 — Domain Knowledge Elicitation: Manager Context

## Process

### Step 0: Domain Grounding

Before adversarial extraction begins, the manager runs a grounding step that
acquires current regulatory, institutional, and methodological source material.
This material enriches Claude's context when answering adversarial questions,
improving baseline accuracy.

Read `05_domain_knowledge/tool_protocol.md` for the full protocol: G1 (Gemini
Deep Research via Playwright MCP) discovers authoritative source URLs, G2
(Firecrawl) scrapes and saves the documents to `docs/domain/`.

**Timing**: G1 and G2 run in parallel with question generation (Step 1 Task
1). The scraped documents must be available before per-question enrichment
begins (Step 1 Task 2), since Channel A searches the grounding documents.

**Epistemic status**: Scraped content is `CANDIDATE-EVIDENCE` — grounding
material, not domain rules. Rules emerge only through researcher correction
and validation in Step 1.

### Step 1: Adversarial Extraction

The manager generates approximately 20 domain-relevant questions from the project brief, knowledge bank context, data profile (from Stage 5), and grounding documents (from Step 0). These questions target areas where Claude's training data is most likely to be wrong or incomplete for the specific research context. Step 1 follows a five-task sequence:

**Task 1 — Question generation.** The manager generates candidate questions and presents them to the researcher. The researcher curates the list: adds, removes, or edits questions.

**Task 2 — Per-question enrichment.** For each curated question, the manager gathers evidence from three channels:

- **Channel A — Grounding document search.** The manager (or a reader worker with no special tool access) searches the already-scraped documents in `docs/domain/` for information bearing on the specific question. This is a targeted read — the search looks for passages relevant to this question. No helper spawn required.

- **Channel B — Data query.** The manager spawns a helper with read access to the cleaned data (`03_data_clean/`) and the data profile (`04_data_profile/`). The helper runs targeted queries: summary statistics, frequency tables, time-series patterns, or cross-tabulations that bear on the question. The helper produces a brief factual report (what the data shows), not an interpretation. **Scope constraint**: The helper answers the specific question only — no exploratory analysis (that is Stage 7's job). For purely institutional or regulatory questions not checkable against data, the helper returns "not applicable." See `tool_protocol.md` for the Channel B worker specification.

- **Channel C — Targeted web research.** The manager spawns a helper with Firecrawl access to search for authoritative sources on the specific question: official documentation, regulatory filings, agency methodology papers, industry reference materials. Everything found is downloaded to `docs/domain/` and logged in `output/domain_grounding_log_v01.md` following the same provenance format as G2. For questions that don't warrant web research (e.g., project-specific data features), the helper returns "not applicable." See `tool_protocol.md` for the Channel C worker specification.

The manager determines which channels are applicable for each question. Channel A applies to all questions. Channels B and C are spawned per-question — one helper per question per channel — when the manager judges the question is data-checkable (B) or may have authoritative external sources (C).

Enrichment evidence is saved to `scratch/enrichment/` with one file per question per channel (e.g., `Q07_channel_a.md`, `Q07_channel_b.md`, `Q07_channel_c.md`).

**Per-question enrichment failure handling**: Per-question enrichment is a supplementary evidence-gathering step. If a Channel B or Channel C helper fails for a specific question (MCP unavailability, timeout, or other error):
- The enrichment proceeds without that channel's evidence for that question.
- The manager writes `Q{NN}_channel_{b|c}.md` with: "Channel unavailable: [error]. Enrichment for this question proceeds without this channel's evidence."
- The answer synthesis (Task 3) notes the missing channel in the evidence section.
- If ALL Channel C helpers fail (systematic MCP outage), the manager follows the existing MCP unavailability protocol (stop the stage, escalate to Principal). Sporadic per-question failures degrade gracefully; systematic outage halts.

**Task 3 — Answer synthesis.** Claude answers each question using the combined evidence from all applicable channels plus KB entries and training data. Each answer includes explicit provenance:

```
Q: [Question text]

A: [Answer text]

Evidence:
- Channel A (grounding docs): [what was found, or "no relevant docs found"]
- Channel B (data): [what the data showed, or "not data-checkable"]
- Channel C (web): [what web research found, or "no authoritative source found"]
- KB: [relevant prior entries, or "no prior entry"]
- Training data: [consistency assessment]

Confidence assessment: [High/Medium/Low — based on channel convergence]
```

When channels conflict, the answer flags the disagreement explicitly rather than silently picking one.

**Task 4 — Researcher review.** The researcher reviews each answer and responds with one of four options:

| Response | Meaning | Result |
|----------|---------|--------|
| **Correct** | Claude's answer is wrong; researcher provides the right answer | Correction → domain rule, confidence: `established` |
| **Validate** | Claude's answer is right | Confirmed answer → domain rule, confidence: `established` |
| **Partially correct** | Parts are right, parts are wrong or incomplete | Researcher marks which parts; corrections and validated parts → rules separately |
| **I don't know** | Researcher cannot confirm or deny, even with Claude's evidence | Tagged `unresolved` — see Unresolved Domain Rules below |

**Task 5 — Rule compilation.** The manager compiles domain rules from researcher responses. Corrections and validated answers become rules as before. "I don't know" answers are documented with the `unresolved` protocol (see Unresolved Domain Rules below).

**Rationale**: Enriching each question with multi-channel evidence before the researcher sees it means Claude presents its best-informed position, the researcher gets evidence summaries to evaluate, and unresolvable questions are explicitly tracked rather than dropped.

### Step 2: Structured Interview

The manager interviews the researcher with targeted, research-context-specific questions. The interview is informed by the gaps revealed in Step 1 — questions target areas where the adversarial extraction exposed weak or missing knowledge.

**Worker prompt preamble** (high-sophistication prompting): The structured interviewer worker must be spawned with these instructions:
- **Expert framing**: "You are an expert empirical economist interviewing a domain specialist to elicit the institutional, regulatory, and measurement knowledge that will determine whether the downstream analysis reasons correctly about this specific setting."
- **Analytical context**: The worker receives the research question, identification strategy, data profile findings, and what downstream stages need from domain knowledge — the "why" alongside the "what."
- **Judgment-oriented questions**: "What institutional features of this market would cause a naïve analyst to misinterpret the data?" rather than "Describe the market structure."
- **Adaptive questioning**: Follow up on surprising or ambiguous answers. If the researcher reveals something unexpected, probe deeper rather than moving to the next scripted question.

**Researcher-driven completion**: The researcher signals when they feel the elicitation is sufficient. There is no fixed time budget or question count target.

## Deliverables

- **`domain_rules.md`** — The primary artifact. Categorized, atomic domain rules with unique identifiers for downstream reference:

  ```
  ### Category: Variable Interpretation
  - DR-01: [Rule text — e.g., "In CMS claims data, 'discharge date' for outpatient
    claims is the service date, not the date the patient left the facility."]
    - Source: adversarial extraction / structured interview / researcher correction
    - Confidence: established / preliminary / unresolved

  ### Category: Institutional Context
  - DR-05: [Rule text]

  ### Category: Measurement Conventions
  ### Category: Regulatory Regimes & Temporal Boundaries
  ### Category: Expected Relationships & Magnitudes
  ### Category: Known Data-Domain Interactions
  ```

  Categories are a starting framework — the actual categories emerge from the domain. The numbering (DR-01, DR-02, ...) gives downstream stages a way to reference specific rules.

- **`domain_rules_log.md`** — Provenance log: which step produced each rule, whether the researcher confirmed or corrected it, the original Claude answer (if adversarial), and the correction text.

- **`adversarial_questions.md`** — The curated question list, Claude's answers, and researcher corrections. Preserved for transparency and as input to the interview step.

- **`domain_grounding_log_v01.md`** — Provenance log for scraped grounding material: source URLs, document types, filenames, completeness.

### Confidence Levels

| Level | Meaning | Downstream treatment |
|-------|---------|---------------------|
| `established` | Survived full verification; researcher confirmed | Strong prior. Use directly. |
| `preliminary` | Supported by one project/pass, not yet corroborated | Verify before relying on it. |
| `unresolved` | Exhaustive pre-answer enrichment + researcher review could not confirm or deny | Treat as hypothesis. Flag if results depend critically on it. |

### Unresolved Domain Rules

When the researcher responds "I don't know" in Task 4, document the answer in `domain_rules.md` with:

```
- DR-XX: [Claude's synthesized answer text]
  - Source: adversarial extraction — unresolved
  - Confidence: unresolved
  - Evidence gathered:
    - Channel A: [what grounding docs showed, or "no relevant docs found"]
    - Channel B: [what the data showed, or "not data-checkable"]
    - Channel C: [what web research found, or "no authoritative source found"]
  - Downstream sensitivity: [which stages/analyses might depend on this]
  - Note: Treat as hypothesis, not rule. Flag if analytical results
    depend critically on this being true or false.
```

Unresolved rules are excluded from the Knowledge Bank (see KB exclusion rules). A downstream resolution upgrade mechanism allows evidence discovered in later stages to upgrade an unresolved rule's confidence (see `cross_stage_rules.md`).

## Upstream Dependencies

- Stage 1 (Project Intake & Scoping) — project brief (via Principal distillation)
- Stage 4 (Data Acquisition & Codebook) — project codebook (variable names, definitions)
- Stage 5 (Data Profiling) — data profile (required; Channel B enrichment queries need the cleaned data and data profile)

## Downstream Consumers

- Stage 7 (Data Exploration) — domain rules are a primary input; exploration uses them to interpret data patterns, flag domain-anomalous observations, and design investigation priorities
- Stage 8 (Reduced-Form Analysis) — domain rules inform specification choices, control variable selection, and results interpretation
- Stage 9 (Counterfactual Design) — domain rules inform counterfactual plausibility and mechanism specification
- Stage 10 (Structural Model Design) — domain rules inform model assumptions and institutional features
- Stage 13 (Paper Drafting) — institutional context sections
- Ongoing: corrections via `00_admin/researcher_inputs/domain_corrections/` update this document throughout the project

## Rich Handoff

Standard distillation. No rich handoff to or from this stage. The domain rules document (`domain_rules.md`) is a self-contained artifact that the Principal provides to downstream managers via standard distillation.

## Important Constraints

- **Requires active researcher participation**: This is a blocking stage in the sense that it cannot complete without researcher engagement. However, the pipeline does not block entirely:
  - **Stage 6 requires Stage 5 completion.** The data profile is a required input for Channel B enrichment queries. Stage 5 (automated) completes first, then Stage 6 begins.
  - **Early Stage 7 prep** can proceed in parallel with Stage 6 — specifically, the documentation overlay worker in Stage 7 can begin work with the data profile from Stage 5 before Stage 6 domain rules are available (see Stage 7 two-phase startup).
- **Adaptive scope for repeat domains**: If the knowledge bank already has established `domains/{domain}/` entries for this domain, the Principal adjusts the scope of Stage 6 at spawn time. The adversarial extraction can focus on project-specific gaps rather than re-establishing baseline domain knowledge. The manager receives the KB entries and uses them to generate more targeted questions.
- **Ongoing correction mechanism**: `00_admin/researcher_inputs/domain_corrections/` serves as an ongoing correction log throughout the entire project. The researcher can append corrections at any time, not just during Stage 6. The Principal routes corrections per the protocol in `00_admin/principal/efficiency_guidelines.md` (Domain corrections routing).
- **Checkpoint awareness during interviews**: The researcher interview in Step 2 can be lengthy. Both the researcher and the interview worker should be aware of the overflow protocol:
  - The interview **worker** can trigger Tier 1 overflow — saving the full Q&A so far and requesting respawn from the manager. The manager respawns the interview worker with the saved conversation, and the interview resumes seamlessly.
  - The **researcher** can invoke `/checkpoint` at any natural stopping point, which triggers the full Tier 3 ceremony.
  - The **manager** should plan for potential Tier 1 respawns during long interviews: instruct the interview worker to write Q&A summaries to disk periodically (not just at overflow), so partial state is always recoverable.
  - The Principal should mention to the researcher before the interview begins that `/checkpoint` is available if the session runs long.

## Domain Rules → Knowledge Bank Relationship

- Domain rules from this stage get promoted into KB `domains/{domain}/` entries at stage completion, following the standard KB contribution protocol (manager drafts, Principal curates, researcher reviews at phase gates).
- The domain rules document (`domain_rules.md`) and KB entries are parallel artifacts: the domain rules doc lives in the project while KB entries are the cross-project version.
- A second project in the same domain pulls from KB entries only — the first project's domain rules doc does not persist outside its own project.

## KB Contribution Targets

- `domains/{domain}/institutional_context.md` — institutional facts extracted and verified through elicitation
- `domains/{domain}/measurement_norms.md` — measurement conventions confirmed or discovered
- `domains/{domain}/empirical_landscape.md` — domain knowledge about empirical approaches and mechanisms

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
