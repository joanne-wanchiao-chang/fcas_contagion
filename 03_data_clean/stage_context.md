<!-- stage_context_version: 1.0 | last_updated: 2026-02-25 | matches_slim_CLAUDE: v1.0 -->
# Stage 4 — Data Acquisition & Codebook Construction: Manager Context

## Deliverables

- **Project codebook** — Variable definitions, sample construction rules, data limitations. This is the project-specific documentation layer built on top of the external documentation in `02_data_raw/docs/`.
- **Reproducible data pipeline** — Scripts that transform raw data to analysis-ready datasets. Must be self-documenting and reproducible from `02_data_raw/` inputs.
- **Cleaned datasets** — Analysis-ready datasets produced by the pipeline.

## Upstream Dependencies

- Stage 3 (Data Source Validation) — data feasibility report, external documentation in `02_data_raw/docs/`. The feasibility report guides acquisition priorities and the external documentation informs cleaning decisions.

## Downstream Consumers

- Stage 5 (Data Profiling) — cleaned datasets feed automated profiling
- Stage 6 (Domain Knowledge Elicitation) — project codebook (variable names, definitions) informs adversarial question generation
- Stage 7 (Data Exploration) — cleaned datasets and codebook are primary inputs
- Stage 8 (Reduced-Form Analysis) — analysis-ready datasets
- Stage 11 (Structural Estimation) — datasets for moment matching
- Stage 13 (Paper Drafting) — data description section

## Rich Handoff

Standard distillation. No rich handoff to or from this stage.

## KB Contribution Targets

- `data_sources/{source}/variable_notes.md` — variable coding quirks, known issues
- `data_sources/{source}/merge_and_linkage.md` — merge key issues, join gotchas
- `data_sources/{source}/sample_construction.md` — sample construction lessons

**Highest-value contribution point for data knowledge.**

## Gemini Escalation Protocol (Optional)

Gemini CLI may be invoked when the raw data documentation (codebooks, technical
reports, user guides) across data sources or vintages is too large for
Claude-based helper decomposition to capture cross-document patterns. This is
an escalation tool, not a default step.

### Trigger Conditions

Invoke Gemini only when **all** of the following hold:

- The combined token count of all documentation in `02_data_raw/docs/` exceeds
  **~400,000 tokens**. To estimate: `find 02_data_raw/docs -type f | xargs
  wc -w 2>/dev/null | tail -1` — divide total word count by 0.75 for
  approximate tokens. Proceed only if above the threshold.
- The codebook construction task requires **cross-vintage or cross-source
  comparison** — comparing variable definitions, coding schemes, sample
  construction rules, or universe definitions across data vintages or linked
  data sources.
- The standard decomposed worker approach has either (a) produced a codebook
  that verifiers flagged as missing cross-vintage inconsistencies, or (b) would
  clearly require 5+ helper passes with complex reconciliation across documents.

It is **not** a trigger just because the documentation is voluminous. If the
codebook construction is well-decomposable (e.g., documenting each dataset
independently), helpers remain the right tool regardless of documentation size.

### Invocation Procedure

The manager spawns a worker with `--allowedTools Read,Write,Bash`. The worker:

1. Reads all documentation files from `02_data_raw/docs/`.
2. Estimates documentation token count. Proceeds only if above the 400,000
   token threshold.
3. Resolves the best available Gemini model:
   ```bash
   GEMINI_MODEL=$(gemini models list 2>/dev/null | grep -i "pro" | head -1 | awk '{print $1}')
   ```
   If `$GEMINI_MODEL` is empty, log the failure and report back to the
   manager — do not proceed. The manager falls back to standard Claude helper
   decomposition.
4. Constructs the prompt (see template below), writes it to
   `03_data_clean/scratch/_tmp_gemini_codebook_prompt.txt`. **Important**: The
   documentation corpus exceeds the worker's own context capacity — assemble the
   prompt file entirely via Bash file operations (write the template header via
   heredoc, concatenate source files with `cat`, append the template footer). Do
   not attempt to load the full corpus into the worker's context via the Read
   tool.
5. Invokes Gemini via stdin redirect (not `-p`, which would hit shell
   `ARG_MAX` limits for large prompts):
   ```bash
   gemini -m "$GEMINI_MODEL" --yolo \
     < 03_data_clean/scratch/_tmp_gemini_codebook_prompt.txt \
     > 03_data_clean/scratch/gemini_raw_codebook_analysis.md \
     2> 03_data_clean/scratch/gemini_stderr.log
   ```
6. Checks the exit code and stderr log. If the invocation failed, reports the
   error to the manager. The manager logs the failure and falls back to standard
   Claude helper decomposition.
7. Reports back to the manager with the output file path and the resolved model
   name.

### Prompt Template

```
You are a senior data analyst constructing a unified project codebook for an
empirical economics research project. Below is the complete documentation for
the project's data sources across all vintages.

RESEARCH PROJECT: {{RESEARCH_QUESTION}}
DATA SOURCES: {{DATA_SOURCE_LIST_WITH_VINTAGES}}

[ALL DOCUMENTATION FILES — embedded in full, with file paths as section headers]

Produce a structured analysis covering:

1. VARIABLE CATALOG: For each variable across all data sources and vintages,
   document: variable name, definition, type, value range, coding scheme,
   and which data source/vintage it appears in.

2. CROSS-VINTAGE CHANGES: Flag any variable whose definition, coding scheme,
   value range, or availability changed across data vintages. Document the
   exact nature of the change, the vintages affected, and whether the change
   requires harmonization for a pooled analysis.

3. CROSS-SOURCE CONSISTENCY: For variables that appear in multiple data
   sources, compare definitions and coding schemes. Flag discrepancies that
   would affect merging or joint analysis.

4. SAMPLE CONSTRUCTION: Document sample construction rules, inclusion/exclusion
   criteria, and universe definitions across vintages. Flag changes that
   affect comparability.

5. DOCUMENTATION GAPS: Variables mentioned in the data but not documented,
   documented variables not found in the data, and unclear or contradictory
   documentation.

6. MERGE KEY ANALYSIS: Identify candidate join keys across datasets. Document
   key formats, uniqueness properties, and any vintage-specific issues that
   affect linkage.

Be specific. Reference exact document names and sections for every claim.
Do not generalize across vintages when vintages differ — document the
difference explicitly.
```

### Output Handling

Gemini's output is **draft input**, not a stage deliverable:

- Raw output is saved to `scratch/gemini_raw_codebook_analysis.md` (scratch,
  not output).
- The worker integrates Gemini's cross-vintage analysis into the project
  codebook drafts, using it to flag variables that need harmonization and
  documentation that needs reconciliation.
- These integrated drafts proceed through normal verifier/criticizer cycles.
- Verifiers should check Gemini's cross-vintage claims against the source
  documentation — Gemini can misread technical codebook conventions or confuse
  vintages.
- The Data Auditor (Persona 2) is specifically relevant for checking whether
  the codebook accurately reflects the raw documentation.

### Fallback

If Gemini invocation fails (CLI not installed, authentication expired, model
unavailable, runtime error), the manager:
1. Logs the failure in the stage log (including the error from
   `scratch/gemini_stderr.log` if available).
2. Falls back to standard Claude helper decomposition with per-vintage or
   per-source passes.
3. Notes in the stage log that Gemini was attempted but failed, and the
   decomposed approach was used instead.

### Stage Log Entry

When Gemini is invoked, the manager logs:

```
[GEMINI INVOCATION — Stage 4, Cycle N]
Model: {{RESOLVED_MODEL_NAME}} (resolved via `gemini models list`)
Trigger: Documentation token estimate = ~X tokens (≥ 400K threshold);
cross-vintage codebook construction across {{N}} vintages/sources requires
simultaneous full-documentation context.
Task: Full-documentation analysis (variable catalog, cross-vintage changes,
merge key analysis)
Raw output: 03_data_clean/scratch/gemini_raw_codebook_analysis.md
Integration: Incorporated into codebook_vNN.md
Verification note: Verifiers instructed to cross-check against source docs
```

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
