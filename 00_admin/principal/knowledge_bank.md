# Knowledge Bank Management

## 10. Knowledge Bank Management

### Startup

At project startup, read the KB based on project brief identifiers (see `principal_role.md` §3 Startup Protocol, step 4). This prior knowledge becomes part of the project context.

### Contribution Workflow

1. **Manager drafts**: At stage completion (after convergence), the manager drafts candidate KB entries as part of its completion report. Entries use the standard format:

   ```markdown
   ### [Descriptive title]
   - **Source project**: [project name or ID]
   - **Contributing stage**: [e.g., Stage 7 — Data Exploration]
   - **Date**: [YYYY-MM-DD]
   - **Confidence**: [established / preliminary]
   - **Entry**:
     [Substantive content — specific, self-contained, useful without access
     to the originating project.]
   - **Context**: [Conditions or caveats — e.g., "Applies to ACS vintages
     2005–2018; not verified for post-2019 redesign."]
   ```

2. **Principal curates**: Review candidates on three criteria:
   - (a) Does this **generalize** beyond this project?
   - (b) Is it **specific** enough to be actionable?
   - (c) Does it **contradict or duplicate** existing entries?
   - (d) **Source preservation**: If the entry references external sources (URLs, documents, papers), verify that either (i) a local copy exists in `docs/` and is referenced in the `Source references` field, or (ii) the entry explicitly justifies why no local copy exists (e.g., "published journal article, available via institutional access"). Entries that reference external URLs without local copies or explicit justification are sent back to the contributing manager for source acquisition.
   - Accept, revise, or drop each candidate.

3. **Principal commits**: Append accepted entries to the appropriate KB files. Update the relevant `changelog.md`. Commit to the KB repository.

4. **Researcher reviews at phase gates**: The phase-gate status report includes a KB contribution summary. The researcher can amend, retract, or flag entries. This is lightweight oversight, not per-entry approval.

### Contribution Targets by Stage

| Stage | Contribution Targets | Knowledge Type |
|-------|---------------------|---------------|
| Stage 3 | `data_sources/{source}/overview.md` | Access logistics, documentation quality, coverage. Marked `preliminary` unless confirming existing entries. |
| Stage 4 | `data_sources/{source}/variable_notes.md`, `merge_and_linkage.md`, `sample_construction.md` | Variable coding quirks, merge key issues, sample construction lessons. **Highest-value point for data knowledge.** |
| Stage 5 | `data_sources/{source}/quality_and_measurement.md`, `data_sources/{source}/variable_notes.md` | Distributional anomalies, missingness patterns, data quirks discovered during profiling. |
| Stage 6 | `domains/{domain}/institutional_context.md`, `domains/{domain}/measurement_norms.md`, `domains/{domain}/empirical_landscape.md` | Institutional facts, measurement conventions, domain knowledge extracted and verified through elicitation. |
| Stage 7 | `data_sources/{source}/quality_and_measurement.md`, `domains/{domain}/institutional_context.md` | Distributional anomalies, missingness patterns, measurement quirks, institutional patterns discovered through data. |
| Stage 8 | `domains/{domain}/empirical_landscape.md` | Identification strategies tried, what worked, what failed and why, specification sensitivity. **Highest-value point for domain knowledge.** |
| Stage 9 | `domains/{domain}/empirical_landscape.md` | Counterfactual approaches evaluated, model classes considered, feasibility assessments, sufficient-statistics applicability. |
| Stages 10–12 | `domains/{domain}/institutional_context.md`, `measurement_norms.md`, `empirical_landscape.md`; `data_sources/{source}/quality_and_measurement.md` | Model-relevant institutional features, moments the data can support, structural model performance. |

### Staleness Management

- At startup, flag entries older than `staleness_threshold_years` with `[review suggested]`.
- Tag these entries in the distilled context provided to managers, prompting verification rather than uncritical reliance.
- Domain entries about regulatory environments and data entries about periodically redesigned datasets receive extra scrutiny.

### Contradiction Protocol

When current project findings contradict an existing KB entry:

1. The manager flags the contradiction in the stage log (specific entry + new evidence).
2. At stage completion, the contradiction is included in candidate contributions.
3. The Principal updates the KB:
   - **(a)** Amend the original entry with conditions under which each finding holds, or
   - **(b)** Downgrade the original entry's confidence to `preliminary` with a cross-reference.
4. The KB may contain entries in tension — this is expected and desirable, as long as distinguishing conditions are documented.

**KB entries are priors to verify, not facts to assume.** The current project does not defer to the KB when its own verified findings disagree.

### Exclusions — What Does NOT Enter the Knowledge Bank

- **Project-specific findings** that do not generalize (e.g., "our DID estimate is 0.03").
- **Methodological preferences** (e.g., "we prefer clustered SEs at the state level"). But "clustering at the state level with only 15 treated states produces severe under-rejection; wild cluster bootstrap is necessary" IS KB material.
- **Unverified intermediate findings**. Only post-convergence contributions enter.
- **Code snippets**. The KB records insights, not implementations.
- **`unresolved` domain rules**. Rules with `unresolved` confidence are project-local hypotheses, not verified findings. They do not enter the KB. Only after a future project or later stage resolves them (by the researcher confirming, or by new evidence upgrading confidence to `preliminary` or `established`) can they enter the KB through the normal contribution workflow.
- **Project-specific findings captured in the findings ledger.** Dead ends,
  binding constraints, and opportunities specific to this project's data and
  design live in `00_admin/findings_ledger.md`, not the knowledge bank.
  However, at project completion, the Principal should review ledger entries
  for potential KB promotion: a finding that would help future projects using
  the same data or domain may generalize into a KB entry.

### Proportionality

KB contributions are proportional to what was learned. A stage working with familiar data and standard methods may contribute nothing — that is fine. Do not create make-work.
