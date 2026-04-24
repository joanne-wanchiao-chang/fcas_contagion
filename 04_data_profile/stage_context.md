<!-- stage_context_version: 1.1 | last_updated: 2026-03-08 | matches_slim_CLAUDE: v1.0 -->
# Stage 5 — Data Profiling: Manager Context

## Deliverables

- **`data_profile.md`** — The primary artifact. A single structured markdown document with the following standard structure per dataset:

  1. **Dataset-level summary**: rows, columns, time coverage, geographic coverage, apparent unit of observation. Verify uniqueness of the apparent unit-of-observation key(s): report the number of duplicate rows on the candidate unique key. If duplicates exist, report the count and provide example duplicate groups. Also test any additional key combinations that the project codebook or research design implies should be unique (e.g., entity + time period for panel data).
  2. **Column catalog**: for each column — name, inferred type, non-null count, unique values (or cardinality), example values, distribution summary (mean/median/sd/min/max and percentiles at p1, p5, p25, p50, p75, p95, p99 for numeric; top-k frequencies for categorical). For numeric variables, the distribution summary must include: mean, median, SD, min, max, and percentiles at p1, p5, p25, p50, p75, p95, p99. The p1 and p99 values are critical for downstream outlier assessment in Stage 7.

     Codebook alignment check: for each variable, compare the actual variable name, type, and value range in the data against the project codebook (from Stage 4) and external documentation (from Stage 3). Produce a codebook alignment table flagging discrepancies: variables present in codebook but missing from data, variables in data but not in codebook, type mismatches, range violations (actual min/max outside documented range). This is a mechanical comparison, not an interpretation — flag discrepancies without judging their significance.
  3. **Missing data map**: missingness rates by column, co-occurrence patterns, missingness by time period if panel. Sentinel and boundary value detection: for each variable with non-zero missingness, scan for candidate sentinel values using mechanical heuristics — common sentinel patterns (-99, -9, -1, 9999, 999, 999999, 88, 77) and values that appear at suspiciously high frequency at the boundaries of the value range. Also flag apparent top-coding (values clustered at a documented or apparent cap) and bottom-coding (values clustered at a documented or apparent floor). Report each candidate with its frequency count and the heuristic that triggered the flag. This detection is purely mechanical: flag patterns, do not interpret whether a flagged value represents true missingness, a structural zero, or a substantive value — that interpretive classification is Stage 7's job (Phase 1, checklist item on missingness reclassification).
  4. **Join key analysis**: candidate join keys across datasets, uniqueness verification, overlap rates for likely merges
  5. **Distributional flags**: outliers, suspicious spikes/heaping, top/bottom coding, zero-inflation, multimodality
  6. **Temporal patterns**: if panel — coverage by period, entry/exit patterns, variable availability across vintages
  7. **Quick-reference summary**: one-paragraph plain-language overview of each dataset for downstream consumers

- **`tables/`** — Supporting detail: full frequency tables, correlation matrices, extended distribution statistics, stored as CSVs or supplementary markdown in the `tables/` subfolder. Referenced from the main profile document.

- **Profiling scripts** — Reproducible scripts in `code/` that generate all profile outputs from the cleaned datasets.

## Upstream Dependencies

- Stage 4 (Data Acquisition & Codebook) — cleaned datasets in `03_data_clean/`, project codebook. The profile is a mechanical scan of whatever Stage 4 produced — no judgment about research relevance at this stage.

## Downstream Consumers

- Stage 6 (Domain Knowledge Elicitation) — data profile informs the adversarial question generation (Claude can ask better domain questions when it knows what the data contains)
- Stage 7 (Data Exploration) — the data profile is a primary input; the exploration stage builds on the profile rather than rediscovering basic data properties
- Stage 8 (Reduced-Form Analysis) — data profile available for reference
- Stage 13 (Paper Drafting) — data description section

## Rich Handoff

Standard distillation. No rich handoff to or from this stage. The data profile document (`data_profile.md`) is a self-contained artifact that the Principal provides to downstream managers via standard distillation.

## Important Constraints

- **Fully automated**: This stage runs without researcher input. Scripts process all cleaned datasets and generate the profile document.
- **No researcher review gate**: The profile feeds directly into Stages 6 and 7 without requiring researcher sign-off.
- **Pure inventory, not analysis**: The profile describes what the data looks like. It does NOT interpret patterns in terms of the research question, test hypotheses, or make specification recommendations. Those are Stage 7's job.
- **Parallel execution**: This stage has no dependency on Stage 6. However, Stage 6 now depends on Stage 5 — the data profile is a required input for Stage 6's pre-answer enrichment.
- **Full data — no random sampling**: All profiling must run on the complete dataset. Do not sample or subset data to speed up profiling, regardless of dataset size. Use chunked processing, streaming, or efficient algorithms if the data is large. The profile must accurately reflect the full data, not a sample.

## KB Contribution Targets

- `data_sources/{source}/quality_and_measurement.md` — distributional anomalies, missingness patterns, measurement quirks discovered during profiling
- `data_sources/{source}/variable_notes.md` — data quirks, coding conventions discovered during profiling

## Persona Roster

Your persona roster is specified in the template fill-in above. Consult
`00_admin/personas/PERSONA_INDEX.md` if you need the full index.
