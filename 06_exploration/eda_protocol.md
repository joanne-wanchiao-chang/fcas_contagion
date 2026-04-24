<!-- eda_protocol_version: 1.0 | last_updated: 2026-03-04 -->

# EDA Protocol — Stage 7 Baseline Checklist

## A. Preamble

This protocol defines the **baseline** EDA requirements for Stage 7 (Data Exploration). The Stage 7 manager adds project-specific analyses on top of these baseline requirements, tailoring exploration to the particular research design, data sources, and identification strategy of the project.

Stage 7 builds on Stage 5's mechanical data profile and Stage 6's domain rules. The protocol does NOT redo Stage 5's inventory work — it starts from the profile and adds analytical and interpretive layers. Stage 5 produces a mechanical, assumption-free catalog of what the data contains; Stage 7 interprets those findings through the lens of domain knowledge, research design, and identification strategy.

Two failure modes must be avoided:

1. **Premature modeling** — fitting regressions before understanding distributions, missingness, and structure. Modeling choices made without thorough exploration risk building on flawed assumptions about the data-generating process, leading to specifications that are misaligned with the data's actual properties.

2. **Uncritical acceptance** — trusting that data matches what the codebook or provider claims. Documentation describes intended data collection; the actual data may diverge due to implementation errors, coding changes, respondent behavior, or administrative process shifts.

The protocol follows economics EDA traditions: Tukey (visual-first, assumption-light exploration), Angrist & Pischke (identification-aware exploration that connects data features to threats to causal inference), Gelman & Hill (pre-modeling exploration that informs functional form and distributional assumptions), and World Bank DIME standards (structured data quality assurance with reproducible checklists).

## B. Six Phases

### Phase 1 — Profile Verification & Gap Identification

**Purpose:** Confirm Stage 5's profile is complete and correct; identify gaps that require additional investigation.

- [ ] Review the Stage 5 data profile (`04_data_profile/data_profile.md`, versioned per convention) in full. Confirm the reported unit of observation, dataset dimensions, and time coverage.
- [ ] Cross-check the profile's column catalog against the Stage 3 documentation digest and the documentation overlay. Flag discrepancies between what documentation claims and what the profile reports (the overlay may already capture some of these, but verify independently).
- [ ] Verify the profile's duplicate check results on candidate unique keys. If the profile did not test a key combination that the research design requires (e.g., a panel identifier composed of entity + time), run that check.
- [ ] Review the profile's sentinel and boundary value flags (candidate sentinel values, apparent top/bottom-coding). Using domain rules and documentation context, classify each flagged value: true missing, structural zero (a valid zero), sentinel value (a code for missing/special status), top-coded, or bottom-coded. Document the classification and the evidence supporting it. Where the profile did not flag a pattern that domain knowledge suggests should exist, investigate independently.
- [ ] Identify profiling gaps: variables or subpopulations that need additional profiling not covered by Stage 5 (e.g., derived variables, conditional distributions within subsamples relevant to the research design). Note these for the manager — they may become additional subtasks.
- [ ] If the data profile is incomplete or incorrect in ways that affect downstream analysis, flag for escalation (the Principal may trigger a Stage 5 → Stage 7 feedback loop).

**Output:** A brief profile verification memo (can be a section in the exploration report, not a standalone deliverable). Lists confirmations and discrepancies found.

### Phase 2 — Domain-Informed Missingness Analysis

**Purpose:** Interpret Stage 5's missingness map using domain rules and assess implications for the research design.

- [ ] Start from the Stage 5 missingness map. For each variable with substantial missingness (>5%), interpret the pattern using domain rules: is the missingness consistent with known institutional mechanisms? (e.g., a variable is missing for a subgroup that the policy did not cover, or administrative reporting requirements changed in a specific year)
- [ ] Check whether missingness is correlated with key treatment and outcome variables. This is a test for selective attrition — if the probability of being observed is related to treatment status or outcomes, it threatens the identification strategy.
- [ ] Assess whether missingness patterns differ across time periods, geographic units, or subgroups in ways that suggest data collection changes rather than genuine absence.
- [ ] Classify the missingness implications for the research design: ignorable (missing at random conditional on observables), potentially informative (missingness may be related to unobservables), or structurally determined (missingness is a mechanical feature of the data, e.g., a question not asked in certain survey waves).
- [ ] For variables with >30% missingness that are important to the research design, produce a focused missingness investigation: what predicts being missing? Is the missing subpopulation systematically different on observables?

**Output:** A missingness analysis section in the exploration report. Includes a table mapping key variables to missingness interpretation and research design implications.

### Phase 3 — Domain-Informed Distribution Analysis

**Purpose:** Interpret distributions using domain rules and research context, going beyond Stage 5's mechanical flags.

- [ ] For each key variable (outcomes, treatment, controls central to identification): review the Stage 5 distributional flags and interpret them using domain rules. Do the distributional features (skew, heaping, truncation, multimodality) match institutional expectations?
- [ ] Investigate outliers flagged by Stage 5: are they domain-consistent (e.g., a few very high earners in income data) or likely data errors (e.g., negative ages)? Document the determination and the evidence.
- [ ] Analyze temporal patterns in context of known policy or institutional changes. Do structural breaks in the data align with policy regime changes, regulatory shifts, or known data collection changes documented in the domain rules?
- [ ] Assess whether distributional features affect the identification strategy. For example: heavy tails may undermine mean-based estimators; heaping at round numbers may indicate measurement imprecision; truncation may cause selection bias.
- [ ] For continuous variables central to the analysis: produce histograms and box plots. Report mean, median, SD, and key percentiles (p1, p5, p25, p50, p75, p95, p99). Note divergence between mean and median as an indicator of skew.
- [ ] For categorical/binary variables: produce frequency tables. Flag rare categories (<1% of sample) that may cause estimation problems.

**Output:** A distribution analysis section in the exploration report, with figures saved to `figures/` and tables to `tables/`.

### Phase 4 — External Validity & Sanity Checks

**Purpose:** Verify that the data is consistent with external benchmarks and internal logic.

- [ ] Benchmark aggregate statistics against external sources. Do sample means, totals, or counts match published statistics (Census, World Bank, IMF, government reports, published papers using the same data)? If discrepancies exist, explain why.
- [ ] Internal consistency checks: verify that logically related variables cohere. Examples: age and birth year should be consistent; income and expenditure should have a plausible relationship; employment status and hours worked should align; geographic identifiers should nest correctly.
- [ ] Cross-tab validation: compute group-level means for key variables and verify they make domain-informed sense.
- [ ] Temporal consistency (if panel data): check whether individual-level values change in plausible ways over time. Flag implausible jumps.
- [ ] Document every check performed and its result, including checks that pass. This is the audit trail.

**Output:** An external validity section in the exploration report. Includes a sanity check table: check performed, expected result, actual result, pass/fail, notes.

### Phase 5 — Bivariate & Multivariate Relationship Screening

**Prerequisites:** Phases 1–4 must be complete before Phase 5 begins.

**Purpose:** Explore relationships between variables to inform specification design.

- [ ] Correlation matrix for continuous variables of interest. Accompany with scatter plots for key pairs.
- [ ] Group means table (Table 1): produce the standard economics summary statistics table. Report means and SDs of key variables, overall and broken down by the primary grouping variable. This is a required deliverable.
- [ ] Conditional distributions: examine whether distributions of outcome variables shift across subgroups in ways consistent with priors. Use histograms or kernel density plots overlaid by group.
- [ ] Time trends: if panel or time-series data, plot key variables over time, overall and by subgroup. Identify pre-trends relevant to difference-in-differences or event-study designs.
- [ ] Variation inventory: document what variation the data contains that could support identification. Between-unit variation, within-unit over-time variation, policy discontinuities, dosage variation. This directly feeds Stage 8's specification design.

**Output:** A relationship screening section in the exploration report. Table 1 as a standalone table in `tables/`. Key figures in `figures/`.

### Phase 6 — Synthesis & Documentation

**Prerequisites:** Phases 1–5 must be complete before Phase 6 begins.

**Purpose:** Consolidate all findings into structured deliverables.

- [ ] **Anomaly log**: Produce a structured anomaly table documenting every data quality issue found across Phases 1–5. Format:

  | # | Phase | Variable(s) | Finding | Severity (Low/Med/High) | Implication for Research Design | Action Taken or Recommended |
  |---|-------|-------------|---------|------------------------|--------------------------------|---------------------------|

- [ ] **Table 1**: Finalize the summary statistics table from Phase 5. Ensure it follows the standard economics convention: variable names in rows, columns for overall sample and each subgroup, with means (SDs) or means [SEs] as appropriate.
- [ ] **Data narrative**: Write 2–3 paragraphs describing the dataset in plain language. Cover: what the data represents, its time and geographic coverage, the unit of observation, its primary strengths for the research question, and its known limitations.
- [ ] **Threats to identification**: Produce a focused list of data features discovered during exploration that could threaten the identification strategy. For each threat, note the evidence (which phase/check revealed it) and severity.
- [ ] **Specification design recommendations**: List patterns, features, and data properties that Stage 8 should account for when designing specifications.

**Output:** All items above are sections of the exploration report or standalone deliverables in `output/` and `tables/`. The anomaly log is a standalone file (`output/anomaly_log_v01.md`).

## C. Guiding Principles

1. **Unit of observation first** — always confirm this before any computation. Every summary statistic, every distributional analysis, and every relationship test assumes a specific unit of observation. If the unit is misidentified (e.g., treating household-member rows as household rows), all downstream results are wrong.

2. **Missingness is signal** — never treat it as merely a technical inconvenience. In economics data, missingness is rarely random and often reveals institutional mechanisms, selection processes, or data quality issues. A variable that is missing for a particular subgroup may indicate that the subgroup was excluded from a program, that a survey module was not administered to them, or that administrative records were not kept for that category. Understanding the mechanism behind missingness is as important as the observed data itself.

3. **Plot before you summarize** — summary statistics can conceal bimodality, fat tails, heaping, and other features that only visual inspection reveals. Always produce distributional plots alongside summary statistics. A mean and standard deviation describe a normal distribution well but are misleading for skewed, multimodal, or heavy-tailed distributions common in economics data.

4. **Sanity-check against the world** — data that cannot be reconciled with external benchmarks (published statistics, Census data, known institutional facts) is suspect until explained. If the sample mean income is twice the national average, or the population count is half the Census figure, there is either a sampling design feature that explains the discrepancy or a data quality problem that must be addressed.

5. **Document anomalies, don't just fix them** — future analysts (and downstream pipeline stages) need to know what was found. The anomaly log is a first-class deliverable, not an afterthought. Every data quality issue, every unexpected pattern, and every discrepancy must be recorded with enough detail that a reader who was not present during exploration can understand what was found and what was done about it.

6. **No causal language during EDA** — use "associated with," "correlated with," "higher among" — never "causes," "leads to," or "affects." Causal claims belong in Stage 8 and later, after the identification strategy is implemented. EDA describes patterns in the data; causal interpretation requires a research design that addresses confounding, selection, and other threats to internal validity.

7. **Be especially skeptical of tails** — outliers in economics data are often coding errors, top-coding artifacts, winsorization remnants, or sentinel values. Investigate before accepting. A single extreme value can shift a regression coefficient substantially, and tail behavior often reflects data processing decisions rather than genuine economic phenomena.

8. **Treat every variable as potentially mismeasured** — this is the default assumption in empirical economics. The degree of measurement error and its likely direction should be assessed for every key variable. Administrative data may have coding errors; survey data may have recall bias; derived variables may inherit errors from their components. The implications of measurement error differ depending on whether the variable is a dependent variable, an independent variable of interest, or a control.
