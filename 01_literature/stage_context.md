<!-- stage_context_version: 1.0 | last_updated: 2026-02-25 | matches_slim_CLAUDE: v1.0 -->
# Stage 2 — Literature Review & Positioning: Manager Context

## Deliverables

- **Annotated bibliography** — Comprehensive survey of related empirical and theoretical literature.
- **Positioning memo** — Identifies the project's contribution, the gap it fills, and relevant methodological precedents.
- **Structural model survey** — Model classes used in the domain, assumptions, extensions, counterfactuals addressed, what worked and what was problematic. This survey feeds directly into Stage 9 (Counterfactual Design) for model class evaluation.

## Upstream Dependencies

- Stage 1 (Project Intake & Scoping) — research brief, core question, target counterfactuals. The research question and target counterfactuals define the scope of the literature search and the framing of the contribution.

## Downstream Consumers

- Stage 3 (Data Source Validation) — methodological precedents inform data requirements
- Stage 8 (Reduced-Form Analysis) — identification strategies from literature inform specification design
- Stage 9 (Counterfactual Design) — structural model survey feeds directly into model class evaluation and counterfactual feasibility assessment
- Stage 10 (Structural Model Design) — literature grounding for model choice; the departure justification protocol requires connection to established frameworks identified here
- Stage 13 (Paper Drafting) — literature review section

## Rich Handoff

Standard distillation. No rich handoff to or from this stage.

## KB Contribution Targets

This stage does not typically contribute to the knowledge bank. Literature findings are project-specific positioning; however, if the literature review uncovers generalizable empirical lessons (e.g., identification strategies that failed in this domain), those may be contributed to `domains/{domain}/empirical_landscape.md` at the Principal's discretion.

## Gemini Escalation Protocol (Optional)

Gemini CLI may be invoked when the literature corpus is too large for
Claude-based helper decomposition to capture cross-paper patterns. This is
an escalation tool, not a default step.

### Trigger Conditions

Invoke Gemini only when **all** of the following hold:

- The combined token count of the literature corpus exceeds **~400,000 tokens**.
  To estimate: `find 01_literature/docs -type f | xargs wc -w 2>/dev/null |
  tail -1` — divide total word count by 0.75 for approximate tokens. Proceed
  only if above the threshold.
- The synthesis task requires **cross-paper comparison** — contradictions,
  methodology evolution, instrument validity disputes, or structural model
  class convergence/divergence.
- The standard decomposed worker approach has either (a) produced a synthesis
  that verifiers flagged as missing cross-paper patterns, or (b) would clearly
  require 5+ helper passes with complex reconciliation.

It is **not** a trigger just because the corpus is large. If the synthesis task
is well-decomposable (e.g., "summarize each paper's data source"), helpers
remain the right tool regardless of corpus size.

### Invocation Procedure

The manager spawns a worker with `--allowedTools Read,Write,Bash`. The worker:

1. Reads all paper files from `01_literature/` and any documents in
   `01_literature/docs/`.
2. Estimates corpus token count. Proceeds only if above the 400,000 token
   threshold.
3. Resolves the best available Gemini model:
   ```bash
   GEMINI_MODEL=$(gemini models list 2>/dev/null | grep -i "pro" | head -1 | awk '{print $1}')
   ```
   If `$GEMINI_MODEL` is empty, the Gemini CLI is not available or not
   authenticated. Log the failure and report back to the manager — do not
   proceed. The manager falls back to standard Claude helper decomposition.
4. Constructs the prompt (see template below), writes it to
   `01_literature/scratch/_tmp_gemini_lit_prompt.txt`. **Important**: The corpus
   exceeds the worker's own context capacity — assemble the prompt file entirely
   via Bash file operations (write the template header via heredoc, concatenate
   source files with `cat`, append the template footer). Do not attempt to load
   the full corpus into the worker's context via the Read tool.
5. Invokes Gemini via stdin redirect (not `-p`, which would hit shell
   `ARG_MAX` limits for large prompts):
   ```bash
   gemini -m "$GEMINI_MODEL" --yolo \
     < 01_literature/scratch/_tmp_gemini_lit_prompt.txt \
     > 01_literature/scratch/gemini_raw_synthesis.md \
     2> 01_literature/scratch/gemini_stderr.log
   ```
6. Checks the exit code and stderr log. If the invocation failed, reports the
   error to the manager. The manager logs the failure and falls back to standard
   Claude helper decomposition.
7. Reports back to the manager with the output file path and the resolved model
   name.

### Prompt Template

```
You are an expert empirical economist conducting a literature review for the
following research project:

RESEARCH QUESTION: {{RESEARCH_QUESTION}}
IDENTIFICATION STRATEGY UNDER CONSIDERATION: {{IDENTIFICATION_STRATEGY}}
TARGET COUNTERFACTUAL (if applicable): {{COUNTERFACTUAL_DESCRIPTION}}

Below are the full texts of {{N}} papers in the relevant literature.
[PAPER TEXTS — embedded in full]

Produce a structured synthesis covering:

1. IDENTIFICATION STRATEGIES: What strategies have been used? Which have been
   validated, invalidated, or contested? Cite specific papers and findings.

2. DATA SOURCES: What datasets appear repeatedly? What are documented quality
   issues, coverage limitations, or vintage-specific problems noted across
   papers?

3. STRUCTURAL MODEL CLASSES: What model classes have been applied to this
   setting? What assumptions are common? What extensions exist? Which models
   produced the counterfactuals most relevant to our question?

4. EMPIRICAL CONTRADICTIONS: Where do papers disagree on findings? What explains
   the disagreement (different data, different specifications, different time
   periods)?

5. GAPS AND POSITIONING: What has not been done? Where does the proposed
   research question sit relative to this literature?

Be specific. Cite paper authors and years for every claim. Do not generalize
across papers when papers disagree — document the disagreement explicitly.
```

### Output Handling

Gemini's output is **draft input**, not a stage deliverable:

- Raw output is saved to `scratch/gemini_raw_synthesis.md` (scratch, not output).
- The worker integrates Gemini's synthesis with any prior worker outputs into
  the main annotated bibliography and positioning memo drafts.
- These integrated drafts proceed through normal verifier/criticizer cycles.
- Verifiers should check Gemini's cross-paper claims against the source papers —
  Gemini can hallucinate citations or misattribute findings.
- The Literature Positioning Critic (Persona 10) is specifically tasked with
  scrutinizing whether the positioning memo's literature framing is accurate.

### Fallback

If Gemini invocation fails (CLI not installed, authentication expired, model
unavailable, runtime error), the manager:
1. Logs the failure in the stage log (including the error from
   `scratch/gemini_stderr.log` if available).
2. Falls back to standard Claude helper decomposition with as many passes as
   needed.
3. Notes in the stage log that Gemini was attempted but failed, and the
   decomposed approach was used instead.

### Stage Log Entry

When Gemini is invoked, the manager logs:

```
[GEMINI INVOCATION — Stage 2, Cycle N]
Model: {{RESOLVED_MODEL_NAME}} (resolved via `gemini models list`)
Trigger: Corpus token estimate = ~X tokens (≥ 400K threshold); cross-paper
synthesis of [SPECIFIC TOPIC] requires simultaneous full-corpus context.
Task: Full-corpus synthesis (identification strategies, model classes,
contradictions, positioning)
Raw output: 01_literature/scratch/gemini_raw_synthesis.md
Integration: Incorporated into bibliography_vNN.md and positioning_memo_vNN.md
Verification note: Verifiers instructed to cross-check citation accuracy
```

## Tool Integration Protocol

This stage uses a tool-assisted five-worker orchestration for literature
discovery, verification, and acquisition. Read `01_literature/tool_protocol.md`
for the full protocol: worker sequence, MCP tool access per worker, Gemini
Deep Research interaction flow, verification tiers, and failure modes.

**Summary**: W1 (paper-search-mcp + ScholarScope) seeds the corpus with
verified metadata. W2 (Gemini Deep Research via Playwright) discovers recent
and grey literature. W3 (paper-search-mcp) chases citations. W4 (Firecrawl)
acquires content and verifies Gemini candidates. W5 synthesizes the verified
corpus (unchanged synthesis logic; Gemini CLI escalation remains as specified
above).

**Key constraint**: Only `METADATA-VERIFIED` and `CONTENT-ACQUIRED` papers
enter the bibliography. Gemini candidates that cannot be verified are
quarantined in `scratch/unverified_candidates.md`.

**Content persistence mandate**: All tool-acquired content must be saved
to its designated local directory before synthesis. Deep Research reports
→ `docs/deep_research/`. Verified papers → `docs/papers/`. Unverified
candidates → `scratch/unverified_candidates.md`. The manager must verify
after W2 and W4 complete that the expected files exist in `docs/`.

## ARS Deep-Research Integration

When the ARS submodule is initialized, the manager may use ARS `deep-research`
as an alternative to the W1–W5 tool protocol for initial literature discovery
and synthesis (cycle 1 worker step).

### When to Use

ARS deep-research is preferred when: (a) the ARS submodule is present and
initialized (`.claude/skills/academic-research-skills/deep-research/SKILL.md`
exists), and (b) the research question is well-scoped enough to formulate clear
search parameters. If the submodule is absent or uninitialized, fall back to the
standard tool protocol.

### Mode Selection

Use `lit-review` mode by default. Use `systematic-review` (PRISMA) mode if the
project brief specifies a structured or systematic review. Consult
`.claude/skills/academic-research-skills/deep-research/references/mode_selection_guide.md`
for mode selection guidance.

### Invocation Procedure

The manager spawns a **bridge worker** via `mcp__spawn__subagent`. The bridge
worker's prompt includes:
- The research question and target counterfactuals from the project brief
- Inclusion/exclusion criteria (from the project brief or manager's judgment)
- The selected mode (`lit-review` or `systematic-review`)
- The ARS skill path: `.claude/skills/academic-research-skills/deep-research/SKILL.md`
- Instructions to spawn an ARS sub-agent and collect its artifacts

The bridge worker spawns an **ARS sub-agent** via `mcp__spawn__subagent`. The
ARS sub-agent's prompt instructs it to:
- Read `.claude/skills/academic-research-skills/deep-research/SKILL.md` and
  follow its protocol for the specified mode
- Work within `01_literature/scratch/ars/` (the bridge worker creates this
  directory)
- Produce output files in that directory

The ARS sub-agent receives full tool access (Read, Write, Bash,
`mcp__spawn__subagent`, WebSearch, WebFetch, and any MCP tools available in the
session). It may use ARS's internal multi-agent orchestration.

The bridge worker collects the ARS sub-agent's artifacts from
`01_literature/scratch/ars/` and moves them to the appropriate directories:
- Bibliography and synthesis outputs → `01_literature/scratch/` (as draft inputs
  to be integrated into deliverables)
- Source verification logs → `01_literature/scratch/`
- Any acquired papers → `01_literature/docs/papers/`
- Any deep research reports → `01_literature/docs/deep_research/`

The bridge worker reports back to the manager with: output file paths, mode
used, number of sources found, and any issues encountered.

### Output Handling

ARS deep-research output is **draft input**, not a stage deliverable — identical
in status to Gemini's raw synthesis output. The manager integrates ARS output
into the standard deliverables (annotated bibliography, positioning memo,
structural model survey) via subsequent worker passes. These integrated drafts
proceed through the normal V&C loop.

### Fallback

If the ARS sub-agent fails (submodule not initialized, skill protocol error, or
empty output), the bridge worker reports the failure. The manager logs it in the
stage log and falls back to the standard W1–W5 tool protocol. Note in the stage
log that ARS was attempted but failed.

### Stage Log Entry

When ARS deep-research is invoked, the manager logs:

```
[ARS INVOCATION — Stage 2, Cycle N]
Skill: deep-research (mode: {MODE})
ARS commit: {SUBMODULE_COMMIT_HASH}
Task: Initial literature discovery and synthesis
Output: 01_literature/scratch/ars/{files}
Integration: Incorporated into bibliography_vNN.md and positioning_memo_vNN.md
Verification note: Standard V&C loop applies to integrated deliverables
```

### Relationship to Existing Protocols

ARS deep-research and the W1–W5 tool protocol are alternative approaches to the
same task (initial literature discovery). They are not run simultaneously. The
Gemini escalation protocol addresses a different task (large-corpus cross-paper
synthesis) and may be invoked after ARS discovery if the corpus exceeds the
synthesis threshold.

### Prohibition

Only the `deep-research` skill is authorized for Stage 2. The
`academic-pipeline` skill must never be invoked during Stage 2 execution — it
contains its own orchestrator that conflicts with the Principal's role. Verifiers
should flag any invocation of `academic-pipeline` as a **critical** issue.

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
