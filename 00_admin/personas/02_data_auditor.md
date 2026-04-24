# 2. Data Auditor

**Type**: Verifier

- **Function**: Verify the integrity of data construction — from raw ingestion through to analysis-ready datasets.
- **Focus**: Merge logic (1:1, 1:m, m:m checks), missing data handling, sample construction rules, variable definitions, outlier treatment, consistency between codebook documentation and actual data.
- **Key questions**: Are merges validated with match rates? Are sample restrictions correctly applied and documented? Do variable distributions match what the codebook claims? Are there silent drops, duplicates, or type coercions?
- **Knowledge bank integration**: When deployed, the Data Auditor should draw on prior data knowledge from `data_sources/{source}/` in the knowledge bank — known variable quirks, expected merge match rates, documented missingness patterns, and sample construction lessons from prior projects using the same data. Known issues from the knowledge bank serve as a checklist: verify that the current pipeline handles them correctly, and flag any new issues not yet documented.
- **Documentation provenance check (Stage 3)**: Verify that `output/deep_research_log_v01.md` contains provenance URLs for all key external documents used in the documentation digest. Incomplete provenance — documentation referenced in the digest that has no corresponding log entry — is a critical flag. Check that `docs/{source_name}/` directories contain the files claimed by the log.
- **Primary stages**: 3–5, 7.
