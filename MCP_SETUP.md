# MCP Server Setup

## Quick Start

Run the automated setup script from the project root:

```bash
cd project/
./setup.sh
```

This handles everything below: spawn-agent server build and installation,
repo cloning, environment variable configuration, `.mcp.json` generation,
and Playwright browser installation. After running, source your shell profile
and launch Claude Code.

The rest of this document describes the manual setup for reference.

## 1. Overview

The pipeline uses 6 MCP servers. All must be configured before running the
pipeline.

| Server | Purpose | Scope |
|--------|---------|-------|
| **spawn** | Sub-agent orchestration — spawns isolated `claude -p` processes with tool restrictions | All stages (global) |
| **fetch** | General-purpose HTTP fetching for web content retrieval | Stages 2, 3, 6 |
| **firecrawl** | Web scraping and content acquisition for papers and documentation | Stages 2, 3, 6 |
| **playwright** | Browser automation for Gemini Deep Research interactions | Stages 2, 3, 6 |
| **paper-search-mcp** | Structured academic database queries (Crossref, Semantic Scholar, arXiv, PubMed, Google Scholar) | Stage 2 |
| **scholarscope** | Citation network analysis, author search, and full-text retrieval via OpenAlex | Stage 2 |

The spawn server is **global infrastructure** — it is installed once per machine
at `~/.claude/mcp-servers/spawn-agent/` and configured in `~/.claude.json`. It
enables the multi-agent hierarchy (Principal → Manager → Worker → Helper) by
providing `mcp__spawn__subagent`, `mcp__spawn__list_children`, and
`mcp__spawn__collect_orphans` tools. The other 5 servers are project-level
(configured in `.mcp.json`).

## 2. Prerequisites

- **Node.js** (for `npx` and spawn-agent build) — required by spawn, firecrawl,
  and playwright servers
- **Python 3.10+** with **uv** (for `uvx` and local Python servers) — required
  by fetch, paper-search-mcp, and scholarscope servers
- **git** — for cloning server repositories
- **Claude Code CLI** (`claude`) — required by the spawn-agent server to create
  sub-agent processes

## 3. Environment Variables

| Variable | Description |
|----------|-------------|
| `FIRECRAWL_API_KEY` | API key from Firecrawl (get one at firecrawl.dev) |
| `PAPER_SEARCH_MCP_DIR` | Absolute path to local paper-search-mcp repository clone |
| `SCHOLARSCOPE_MCP_DIR` | Absolute path to local ScholarScope-MCP repository clone |

Add these to your shell profile (e.g., `~/.zshrc` or `~/.bashrc`):

```bash
export FIRECRAWL_API_KEY="your-api-key-here"
export PAPER_SEARCH_MCP_DIR="$HOME/mcp-servers/paper-search-mcp"
export SCHOLARSCOPE_MCP_DIR="$HOME/mcp-servers/ScholarScope-MCP"
```

After editing, reload your shell profile or open a new terminal before launching
Claude Code.

## 4. Server Installation

### spawn (global — installed once per machine)

The spawn-agent server source is bundled at `tools/spawn-agent/`. It must be
built and installed to `~/.claude/mcp-servers/spawn-agent/` and registered in
`~/.claude.json`. The setup script handles this automatically.

Manual installation:

```bash
# Copy, build, and install
mkdir -p ~/.claude/mcp-servers/spawn-agent
cp -r tools/spawn-agent/{package.json,tsconfig.json,src} ~/.claude/mcp-servers/spawn-agent/
cd ~/.claude/mcp-servers/spawn-agent && npm install && npm run build

# Add to ~/.claude.json (add "spawn" to the "mcpServers" key):
# "spawn": { "command": "node", "args": ["<HOME>/.claude/mcp-servers/spawn-agent/dist/index.js"] }
```

No API keys needed. The server uses the local `claude` CLI to spawn processes.

### fetch

No installation needed. `uvx mcp-server-fetch` auto-installs on first run.

### firecrawl

No installation needed. `npx -y firecrawl-mcp` auto-installs on first run.
Requires `FIRECRAWL_API_KEY` — obtain one from Firecrawl's website.

### playwright

No installation needed. `npx @playwright/mcp@latest` auto-installs on first
run. On first use, you may need to download browser binaries:

```bash
npx playwright install
```

### paper-search-mcp

Clone the repository and set the environment variable:

```bash
git clone https://github.com/openags/paper-search-mcp.git ~/mcp-servers/paper-search-mcp
export PAPER_SEARCH_MCP_DIR="$HOME/mcp-servers/paper-search-mcp"
```

No API keys needed. The server queries open academic databases.

### scholarscope

Clone the repository and set the environment variable:

```bash
git clone https://github.com/ErikNguyen20/ScholarScope-MCP.git ~/mcp-servers/ScholarScope-MCP
export SCHOLARSCOPE_MCP_DIR="$HOME/mcp-servers/ScholarScope-MCP"
```

No API keys needed. The server queries the OpenAlex API.

## 5. Stage-to-Server Map

| Server | Stage 2 (Literature) | Stage 3 (Data Validation) | Stage 6 (Domain Knowledge) |
|--------|---------------------|--------------------------|---------------------------|
| paper-search-mcp | W1, W3, W4 | | |
| scholarscope | W1 | | |
| playwright | W2 | D1 | G1 |
| firecrawl | W4 | D2 | G2 |
| fetch | (general utility) | (general utility) | (general utility) |

## 6. Verification

Run `/check-mcp` to verify all servers are properly configured. This command
tests each server with a lightweight probe and reports pass/fail status with
actionable diagnostics.

`/check-mcp` is also run automatically during `/start-project` — the pipeline
will not proceed until all servers are confirmed operational.
