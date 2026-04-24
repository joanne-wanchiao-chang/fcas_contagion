# /update-pipeline — Sync Pipeline Configuration from Upstream

You are the Project Principal. Fetch and merge pipeline configuration updates from the upstream template repository.

**This command should be run between sessions, not while a stage is actively executing.** Pipeline configuration files are read-only during project sessions (see root `CLAUDE.md`, "Pipeline Configuration Immutability"). This command is the sole mechanism for updating them.

## Procedure

### Step 1: Verify Git State

Check that the git repository is initialized and clean:

```bash
git status
```

- **If there are uncommitted changes**: Inform the researcher and ask whether to commit or stash before proceeding. Do not continue with a dirty working tree.
- **If git is not initialized**: Inform the researcher that `/start-project` must be run first.

### Step 2: Verify the Pipeline Remote

Check that the `pipeline` remote exists:

```bash
git remote -v
```

- **If `pipeline` remote exists**: Note the URL and proceed to Step 3.
- **If `pipeline` remote does not exist**: Ask the researcher for the URL of their pipeline configuration repository (the upstream template this project was created from). Then add it:
  ```bash
  git remote add pipeline <URL>
  ```
  Confirm the remote was added successfully before proceeding.

### Step 3: Fetch Upstream Changes

```bash
git fetch pipeline
```

If the fetch fails (network error, authentication issue), report the error to the researcher and stop.

### Step 4: Preview Changes

Before merging, show the researcher what will change:

```bash
git log HEAD..pipeline/main --oneline
```

If there are no new commits, inform the researcher that the pipeline configuration is already up to date and stop.

If there are new commits, summarize:

1. Number of new commits.
2. Files that will be affected:
   ```bash
   git diff --stat HEAD..pipeline/main
   ```
3. Flag any files that touch hybrid content (root `CLAUDE.md`, `.gitignore`, `.claude/settings.json`) — these may have project-specific local modifications that will need conflict resolution.

Ask the researcher to confirm before merging.

### Step 5: Merge

```bash
git merge pipeline/main --allow-unrelated-histories -m "pipeline-update: Merge upstream pipeline configuration"
```

**If the merge succeeds cleanly**: Proceed to Step 6.

**If there are merge conflicts**:

1. List the conflicted files:
   ```bash
   git diff --name-only --diff-filter=U
   ```

2. For each conflicted file, assess the conflict type:

   - **Pipeline-only files** (stage `CLAUDE.md`, `stage_context.md`, persona files, templates, commands, principal instructions, `workflow.md`, `00_admin/project_brief_template.md`, `logs/CLAUDE.md`): Accept the upstream version — these should not have been locally modified.
     ```bash
     git checkout --theirs <file>
     git add <file>
     ```

   - **Hybrid files** (root `CLAUDE.md`, `.gitignore`, `.claude/settings.json`): These may have legitimate local additions (e.g., project-specific entries in `.gitignore`, the "Pipeline Configuration Immutability" section or project-specific sections in `CLAUDE.md`). Present the conflict to the researcher for manual resolution. Show both sides of the conflict and help the researcher merge them.

   - **Project-specific files** (stage logs, outputs, project brief, researcher inputs, data files): These should not exist in the upstream template. If they conflict, something is misconfigured — flag to the researcher.

3. After all conflicts are resolved:
   ```bash
   git add -A
   git commit -m "pipeline-update: Merge upstream pipeline configuration (conflicts resolved)"
   ```

### Step 6: Verify Integrity

After merging, run a quick integrity check:

1. Confirm all 13 stage directories still have their `CLAUDE.md` and `stage_context.md`:
   ```bash
   for dir in 00_admin 01_literature 02_data_raw 03_data_clean 04_data_profile 05_domain_knowledge 06_exploration 07_reduced_form 08_counterfactual_design 09_model 10_structural 11_counterfactual 12_paper; do
     [ -f "$dir/CLAUDE.md" ] && [ -f "$dir/stage_context.md" ] || echo "MISSING: $dir"
   done
   ```
2. Confirm `.claude/templates/` and `.claude/commands/` are intact (list contents, check key files exist).
3. Confirm `00_admin/principal/` and `00_admin/personas/` are intact.
4. Check that `workflow.md` is present and readable.

If anything is missing or broken, report to the researcher and suggest `/rollback` to restore the pre-merge state.

### Step 7: Report

Summarize to the researcher:

- What was updated (list of changed files, grouped by category: stage definitions, personas, templates, commands, principal instructions, other).
- Any conflicts that were resolved and how.
- Current pipeline configuration version (latest upstream commit hash, short form).
- **Impact assessment**: If any `stage_context.md` was updated for a stage that has already completed or is in progress, note that the stage's outputs were produced under the prior version. The researcher should decide whether to re-run affected stages.

### Step 8: Tag the Update (Optional)

Ask the researcher if they want to tag this configuration version for easy reference:

```bash
git tag pipeline-update-YYYY-MM-DD
```

---

## Notes

- The `pipeline` remote's default branch is assumed to be `main`. If the researcher uses a different branch, they should specify it when asked, and the commands above should be adjusted accordingly.
- If the upstream changes are substantial (e.g., new stages added, stage numbering changed, major workflow revisions), the researcher should review the upstream changelog or diff carefully before resuming pipeline execution.
- This command does not modify the upstream repository. Changes flow one way: upstream → project.
