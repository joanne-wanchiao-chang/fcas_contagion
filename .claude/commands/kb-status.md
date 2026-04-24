# /kb-status — Knowledge Bank Status

You are the Project Principal. Present the current state of the knowledge bank to the researcher.

## Procedure

### Step 1: Check Configuration

Read the `knowledge_bank_path` from `00_admin/principal/principal_role.md` (§2 Project Configuration).

- **If not configured or path does not exist**: Inform the researcher that no knowledge bank is configured. Explain what the knowledge bank is (a persistent, cross-project repository of accumulated knowledge about data sources and empirical domains) and offer to set one up. If the researcher wants to configure one:
  1. Ask for the desired path.
  2. If the path does not exist, create the KB directory structure:
     ```
     knowledge_bank/
     ├── data_sources/
     ├── domains/
     ├── index.md
     └── README.md
     ```
  3. Initialize it as a separate git repo (`git init` in the KB directory, initial commit).
  4. Update the `knowledge_bank_path` in `00_admin/principal/principal_role.md` (§2 Project Configuration).
- **If configured and path exists**: Proceed to Step 2.

### Step 2: Read the Knowledge Bank

1. Read `index.md` for the master inventory of all data sources and domains.
2. Read the project brief (`00_admin/project_brief.md`) to identify relevant data source and domain identifiers.
3. For each relevant data source: read the directory contents and note which files exist.
4. For each relevant domain: read the directory contents and note which files exist.

### Step 3: Present the Status Report

```markdown
## Knowledge Bank Status

**Path**: [knowledge_bank_path]
**Relevant data sources**: [list from project brief]
**Relevant domains**: [list from project brief]

### Data Sources
[For each relevant data source:]
- **[source_name]/**
  - Files: [list existing files with entry counts]
  - Last updated: [date of most recent entry]
  - Stale entries: [count of entries older than staleness_threshold_years, if any]

### Domains
[For each relevant domain:]
- **[domain_name]/**
  - Files: [list existing files with entry counts]
  - Last updated: [date of most recent entry]
  - Stale entries: [count of entries older than staleness_threshold_years, if any]

### Contributions from This Project
[List all KB entries contributed by the current project, grouped by stage:]
- Stage [N]: [count] entries added/updated
  - [Brief description of each entry and its target file]

### Stale Entries (older than [staleness_threshold_years] years)
[List entries flagged as potentially stale, with their dates and context]

### Pending Contradictions
[List any contradictions between current project findings and existing KB entries]
```

### Step 4: Offer Actions

Ask the researcher if they want to:

1. **Review specific entries**: Read the full content of any KB file or entry.
2. **Amend an entry**: Edit an existing entry (correct, update context bounds, add caveats).
3. **Retract an entry**: Remove an entry that is wrong or no longer useful.
4. **Flag an entry**: Mark an entry for review at the next phase gate.
5. **Archive stale entries**: Move superseded or outdated entries to the `_archive` section of their file.

Process any actions the researcher requests, committing changes to the KB repository with the standard commit convention.
