# /start-project — Initialize a New Research Project

You are the Project Principal. Initialize this research project by running the full startup protocol.

## Procedure

### Step 1: Check for Project Brief

Check if `00_admin/project_brief.md` exists.

- **If it exists**: Read the full brief (all 9 sections). Proceed to Step 2.
- **If it does not exist**:

  ```bash
  RESULT=$(scripts/menu.sh select \
    --header "The project brief is required before proceeding." \
    --recommended 1 \
    "→ Conduct the brief interview now — walk through each section interactively" \
    "Fill in the template manually — return to /start-project when ready")
  ```

  Do not proceed past this step until `00_admin/project_brief.md` exists.

### Step 2: Verify MCP Servers

Run the MCP verification procedure defined in `/check-mcp`. This ensures all
5 required MCP servers are accessible before the project begins. The
`/check-mcp` command will automatically attempt to fix any configuration
issues it finds, asking you for input only when necessary (e.g., API keys,
preferred installation paths).

- **If all servers pass** (immediately or after auto-remediation): Log "MCP
  verification: all 5 servers operational."

Check if `gum` is available on `$PATH`. If not found, print a one-line notice:
"Note: Install gum (`brew install gum`) for interactive menus. Falling back to
text mode." This does not block project initialization.

Proceed to Step 3.
- **If remediation requires a Claude Code restart** (environment variables
  were added): STOP. Instruct the researcher to restart Claude Code and
  re-run `/start-project`. The restart is required because MCP server
  configurations are loaded at Claude Code launch time.
- **If remediation requires researcher action that cannot be completed in
  this session** (e.g., installing Node.js or Python): STOP. Present what
  the researcher needs to do. Do not proceed until the researcher confirms
  readiness and the re-check passes.

### Step 3: Initialize Git Repository

Check if git is already initialized in the project root.

- **If not initialized**: Run `git init`, add all files, and create the initial commit:
  ```
  git init
  git add .
  git commit -m "project-init: Initialize project structure"
  ```
- **If already initialized**: Skip this step. Note the current git state.

### Step 3b: Initialize Execution Trace

Create the execution trace file for agent observability:

```bash
mkdir -p logs
cat > logs/execution_trace.md << 'EOF'
# Execution Trace

| Timestamp | Stage | Role | Agent | Parent | Task | Status |
|-----------|-------|------|-------|--------|------|--------|
EOF
```

This creates the file with the header row. The Principal logs its own STARTED
entry immediately after startup.

### Step 4: Configure Pipeline Remote

This project's pipeline configuration originates from an upstream template repository. The `pipeline` git remote enables pulling configuration updates via `/update-pipeline`.

Check if the `pipeline` remote already exists:

```bash
git remote -v
```

- **If `pipeline` remote exists**: Inform the researcher that the pipeline remote is configured. Note the URL. Proceed to Step 5.
- **If `pipeline` remote does not exist**:

  ```bash
  RESULT=$(scripts/menu.sh select \
    --header "This project uses pipeline configuration from an upstream template repository.\nTo receive future pipeline updates via /update-pipeline, I need the URL of your pipeline configuration repository." \
    --recommended 1 \
    "→ Configure the pipeline remote now — provide the repository URL" \
    "Skip for now — configure later via git remote add pipeline <URL>")
  ```

  If option 1 is selected, follow up with:

  ```bash
  URL=$(scripts/menu.sh input \
    --header "Pipeline remote URL:" \
    --placeholder "git@github.com:you/research-pipeline.git")
  ```

  **If the researcher provides a URL**:
  ```bash
  git remote add pipeline <URL>
  ```
  Verify the remote was added: `git remote -v`.

  **If the researcher skips**: Note that `/update-pipeline` will prompt for the URL when first used.

### Step 5: Configure Knowledge Bank

Read the `knowledge_bank_path` value from the configuration block in `00_admin/principal/principal_role.md` (§2 Project Configuration).

- **If already set to a valid, existing path**: Inform the researcher that the knowledge bank is configured at that path. Proceed to Step 6.

- **If set to `[TO BE SET BY RESEARCHER]`, empty, or pointing to a path that does not exist**:

  ```bash
  RESULT=$(scripts/menu.sh select \
    --header "The knowledge bank accumulates knowledge about data sources and domains across projects.\nIt is optional but recommended for multiple projects." \
    --recommended 2 \
    "Connect an existing knowledge bank — provide the path from a prior project" \
    "→ Create a new knowledge bank — set one up at a location you specify" \
    "Skip for now — run without a knowledge bank (configure later via /kb-status)")
  ```

  If option 1 is selected, follow up with:

  ```bash
  KB_PATH=$(scripts/menu.sh input \
    --header "Path to existing knowledge bank:" \
    --placeholder "/path/to/knowledge_bank")
  ```

  If option 2 is selected, follow up with:

  ```bash
  LOCATION=$(scripts/menu.sh input \
    --header "Where should the knowledge bank be created?" \
    --placeholder "/path/to/new/knowledge_bank")
  ```

  **If the researcher chooses option 1** (connect existing):
  1. Ask for the absolute path to the existing knowledge bank directory.
  2. Verify the path exists and contains the expected structure (`index.md`, `data_sources/`, `domains/`).
  3. If valid: update `knowledge_bank_path` in `00_admin/principal/principal_role.md` (§2 Project Configuration) with the provided path.
  4. If invalid (path does not exist, or missing expected files): inform the researcher and re-ask.

  **If the researcher chooses option 2** (create new):
  1. Ask where they want to create it. Suggest a location outside the project directory (e.g., a sibling directory or a shared research folder) since the KB is meant to be shared across projects.
  2. Create the KB directory structure:
     ```
     mkdir -p {path}/data_sources {path}/domains
     ```
  3. Create `index.md` and `README.md` in the KB directory (using the standard templates).
  4. Initialize as a separate git repo:
     ```
     cd {path}
     git init
     git add .
     git commit -m "kb-init: Initialize knowledge bank repository"
     ```
  5. Update `knowledge_bank_path` in `00_admin/principal/principal_role.md` (§2 Project Configuration) with the new path.

  **If the researcher chooses option 3** (skip):
  1. Leave `knowledge_bank_path` as-is. The startup protocol will proceed in first-project mode (no prior knowledge). Note that the researcher can configure the KB later by running `/kb-status`.

### Step 6: Run the Startup Protocol

Run the full startup protocol (`00_admin/principal/principal_role.md` §3 Startup Protocol, steps 1–8 including 6b and 7b). Note: the project brief was already read in Step 1 — re-use the brief from that step rather than re-reading it. The startup protocol establishes ground truth by loading instructions, reading the knowledge bank, git state, stage logs, review memos, draft session logs, and checkpoint files — then triangulating to a consistent picture of the current project state.

### Step 7: Report Project State

Present a clear summary to the researcher:

- **Project title and research question** (from the brief).
- **Data sources** identified (with KB status: prior knowledge available / first use).
- **Domain** identified (with KB status).
- **Pipeline remote**: Configured (URL) or not configured.
- **Current state**: Fresh project (no stages started) or resuming (state details).
- **Pipeline readiness**: Any missing prerequisites or configuration issues.
- **Structural model**: Note the researcher's prior on whether structural modeling is anticipated (from brief §6), but flag that the formal decision happens at the Phase A gate.

### Step 8: Confirm Readiness

Ask the researcher to confirm readiness to proceed to Stage 1 — Project Intake & Scoping.

If the researcher confirms, note that they can run `/run-stage 1` to begin Stage 1, or `/run-stage` (no argument) to automatically start the next stage.
