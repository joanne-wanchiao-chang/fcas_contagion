# Empirical Economic Research Pipeline

A multi-agent research pipeline for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) that orchestrates AI agents through a 13-stage empirical economics workflow — from project scoping and literature review through structural estimation and paper drafting.

The pipeline uses a hierarchy of specialized agents (Principal → Stage Managers → Task Leads → Workers/Verifiers/Criticizers) with built-in verification loops, cross-stage iteration, and human approval gates at every phase boundary. Sub-agent orchestration is powered by a bundled MCP server (`tools/spawn-agent/`) that spawns isolated `claude -p` processes with mechanical tool restrictions — enabling arbitrary nesting depth and per-agent access control. It is opinionated about methodology: counterfactual-first model justification, literature-grounded structural modeling, and full-dataset reproducibility throughout.

---

## How It Works

The pipeline is organized into four phases, each containing multiple stages. A human researcher approves each phase gate before work advances.

| Phase | Stages | What Happens |
|-------|--------|--------------|
| **A — Foundation** | 1–3 | Project scoping, literature review, data source validation |
| **B — Empirical Analysis** | 4–8 | Data acquisition, profiling, domain knowledge, exploration, reduced-form analysis |
| **C — Counterfactual Analysis** | 9–12 | Counterfactual design, structural model, estimation, policy simulation |
| **D — Writing** | 13 | Paper drafting and revision |

Phase C may be skipped or lightened if the Phase A gate determines a structural model isn't needed.

Within each stage, work follows a three-phase execution loop — **Implementation → Verification → Improvement** — that iterates until convergence. Verification draws from a pool of 17 specialist personas (replication specialists, data auditors, identification critics, etc.) to check correctness, challenge methodology, and catch blind spots.

---

## Prerequisites

Before using this template, ensure you have:

- **[Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code)** installed and authenticated
- **Git** (for version control and pipeline updates)
- **Node.js** with `npx` (for the spawn-agent MCP server, firecrawl, and playwright)
- **Python 3.10+** with `uv` / `uvx` (for fetch, paper-search-mcp, and scholarscope MCP servers)
- A **Firecrawl API key** (obtain one at [firecrawl.dev](https://firecrawl.dev))

Optional but recommended:
- **Gemini CLI** with a Google Pro subscription (used as a controlled escalation tool in Stages 2, 4, and 11 for large-context tasks)
- **[gum](https://github.com/charmbracelet/gum)** (for interactive CLI menus;
  falls back to text menus if not installed)
  ```bash
  brew install gum
  ```

---

## Getting Started

### 1. Clone the template into a new project

Use GitHub's template feature or clone directly. Replace `your-username` and `my-research-project` as appropriate:

```bash
# Option A: If this repo is a GitHub template, use "Use this template" on GitHub,
# then clone your new repo:
git clone git@github.com:your-username/my-research-project.git
cd my-research-project

# Option B: Clone directly and set up a fresh origin:
git clone git@github.com:joanne-wanchiao-chang/empirical-research-pipeline.git my-research-project
cd my-research-project
git remote rename origin pipeline
git remote add origin git@github.com:your-username/my-research-project.git
git push -u origin main
```

### 2. Set the template as the `pipeline` upstream remote

The pipeline remote allows you to pull configuration updates from the template repository. If you used **Option A** above, add it manually:

```bash
git remote add pipeline git@github.com:joanne-wanchiao-chang/empirical-research-pipeline.git
```

Verify the remote is configured:

```bash
git remote -v
# You should see both 'origin' (your project) and 'pipeline' (the template)
```

> **Note:** If you skip this step, `/start-project` will prompt you to configure the pipeline remote during initialization.

### 3. Run the setup script

```bash
./setup.sh
```

This single command handles all MCP server dependencies:

- **Builds and installs the spawn-agent MCP server** — the sub-agent orchestration layer that enables the multi-agent hierarchy (installed globally to `~/.claude/mcp-servers/spawn-agent/` and registered in `~/.claude.json`)
- **Clones research MCP server repos** (paper-search-mcp, ScholarScope-MCP) into `./mcp-servers/`
- **Initializes git submodules** (academic-research-skills)
- **Prompts for your Firecrawl API key** (skippable if not needed yet)
- **Writes environment variables** to your shell profile
- **Generates `.mcp.json`** with correct paths
- **Installs Playwright browser binaries**

After the script completes, reload your shell:

```bash
source ~/.zshrc   # or ~/.bashrc
```

> For manual setup details, see [MCP_SETUP.md](MCP_SETUP.md).

### 4. Launch Claude Code and initialize the project

```bash
cd my-research-project
claude
```

Then run the startup command:

```
/start-project
```

This will:
1. Walk you through filling in the **project brief** (or conduct an interactive interview via `/brief-interview`)
2. Verify all 6 MCP servers are operational (auto-fixing what it can)
3. Initialize git and configure the pipeline remote (if not already done)
4. Optionally connect or create a **knowledge bank** for cross-project learning
5. Report project readiness

### 5. Run the pipeline

Once initialized, you have several options for execution:

```
/run-project          # Run the full pipeline with automatic stage advancement
/run-phase            # Run all stages in the current phase
/run-stage            # Run or resume a specific stage
/run-stage 8          # Run a specific stage by number
```

The pipeline pauses at phase gates for your approval before advancing.

---

## Pulling Pipeline Updates

When the template repository receives updates (new persona definitions, improved stage instructions, bug fixes), pull them into your project:

```
/update-pipeline
```

This command fetches from the `pipeline` remote, previews what changed, and merges with conflict resolution guidance. Pipeline configuration files are read-only during normal execution — this command is the sole mechanism for updating them.

You can also do this manually:

```bash
git fetch pipeline
git merge pipeline/main --allow-unrelated-histories
```

The `/update-pipeline` command is preferred because it handles conflict classification (pipeline-only vs. hybrid vs. project-specific files) and runs integrity checks after merging.

---

## Project Structure

```
├── CLAUDE.md                    # Master project instructions (read by all agents)
├── workflow.md                  # Complete pipeline specification
├── DIRECTORY_STRUCTURE.md       # Canonical subfolder conventions
├── MCP_SETUP.md                 # MCP server installation guide
├── 00_admin/                    # Stage 1 + project administration
│   ├── principal/               # Principal agent instructions (10 files)
│   ├── personas/                # 17 specialist verification/criticism personas
│   └── project_brief_template.md
├── 01_literature/               # Stage 2 — Literature Review
├── 02_data_raw/                 # Stage 3 — Data Source Validation
├── 03_data_clean/               # Stage 4 — Data Acquisition & Codebook
├── 04_data_profile/             # Stage 5 — Data Profiling
├── 05_domain_knowledge/         # Stage 6 — Domain Knowledge Elicitation
├── 06_exploration/              # Stage 7 — Data Exploration
├── 07_reduced_form/             # Stage 8 — Reduced-Form Analysis
├── 08_counterfactual_design/    # Stage 9 — Counterfactual Design
├── 09_model/                    # Stage 10 — Structural Model Design
├── 10_structural/               # Stage 11 — Structural Estimation
├── 11_counterfactual/           # Stage 12 — Counterfactual Execution
├── 12_paper/                    # Stage 13 — Paper Drafting
├── tools/
│   └── spawn-agent/             # Spawn MCP server source (sub-agent orchestration)
├── scripts/                     # Pipeline utility scripts (menu.sh)
├── setup.sh                     # One-command MCP setup for new users
├── logs/                        # Agent interaction logs
└── .claude/
    ├── commands/                # Slash commands (/start-project, /run-stage, etc.)
    └── templates/               # Agent templates (manager, worker, verifier, etc.)
```

Each stage directory follows a standardized layout: `code/`, `output/`, `figures/`, `tables/`, `review/`, and `scratch/` subfolders, with only configuration and state files at the root.

---

## Slash Commands Reference

### Execution

| Command | Description |
|---------|-------------|
| `/start-project` | Initialize a new project (brief, MCP verification, git setup) |
| `/run-project` | Run the full pipeline with automatic advancement |
| `/run-phase` | Run all stages in the current or specified phase |
| `/run-stage [N]` | Run or resume a specific stage |

### Review and Collaboration

| Command | Description |
|---------|-------------|
| `/review` | Conversational exploration of existing results (read-only) |
| `/draft` | Draft presentations or briefing memos from pipeline results |
| `/meeting` | Record, transcribe, and produce project-aware meeting notes |
| `/researcher-input` | Process mid-project input from the researcher |

### Pipeline Management

| Command | Description |
|---------|-------------|
| `/status` | Generate a project status report |
| `/phase-gate` | Present a phase gate for researcher approval |
| `/checkpoint` | Save a session checkpoint for continuity across sessions |
| `/escalation` | View and respond to pending escalations |
| `/kb-status` | Knowledge bank status and configuration |
| `/rollback` | Roll back to a prior project state |
| `/check-mcp` | Verify MCP server configuration |
| `/update-pipeline` | Pull upstream pipeline configuration updates |

---

## The Knowledge Bank

The knowledge bank is an optional cross-project repository that accumulates institutional knowledge about data sources and empirical domains — data quirks, variable definitions, identification strategy lessons, and structural modeling insights. It lives in a separate git repository outside the project directory, so multiple projects can share and contribute to the same bank.

Configure it during `/start-project`, or later with `/kb-status`. Knowledge bank entries are treated as priors to verify, not facts to assume — the pipeline always validates KB information against the current project's data.

---

## Key Design Principles

- **Counterfactual-first**: The structural model is justified by the policy question it answers, not by its own existence. Minimum structure needed.
- **Literature-grounded modeling**: Start from the closest established model; every departure requires individual justification.
- **Full-dataset reproducibility**: No random sampling unless analytically required (bootstrap, Monte Carlo, etc.). Dataset size is never a justification for sampling.
- **Three-phase execution loop**: Each stage iterates Implementation → Verification → Improvement until convergence.
- **Tiered verification**: Full persona squad on first cycle; targeted re-draws on intermediate cycles.
- **Resolve at lowest level**: Workers try first, then managers, then the Principal, then the researcher (last resort).

---

## Session Continuity

The pipeline is designed to handle context limits gracefully through a tiered checkpoint system. If a session runs long, the Principal saves a comprehensive checkpoint capturing both structural state and in-flight reasoning. To resume:

```
/run-project
```

The startup protocol re-establishes ground truth from git, stage logs, and the filesystem, then supplements it with the checkpoint's soft state (hypotheses, verification patterns, researcher preferences). You pick up where you left off.

---

## Troubleshooting

**MCP servers not working:** Run `/check-mcp` — it diagnoses issues and auto-fixes what it can (cloning repos, setting environment variables, installing browser binaries). You may need to restart Claude Code after environment variable changes.

**Pipeline configuration seems wrong:** Pipeline config files are read-only during execution. If you find a bug, report it to the template repository and pull the fix with `/update-pipeline`.

**Stage seems stuck in a loop:** The verification-improvement cycle has convergence rules. If issues persist across cycles, the manager escalates to the Principal, who may escalate to you. Check `/status` for details.

**Resuming after a crash:** Just run `/run-project`. The startup protocol triangulates state from git history, stage logs, and checkpoint files to determine where to resume.

---

## License

See [LICENSE](LICENSE) for details.
