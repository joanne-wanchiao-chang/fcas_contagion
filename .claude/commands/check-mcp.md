# /check-mcp — Verify and Fix MCP Server Configuration

You are a setup agent. You diagnose MCP server configuration issues and fix them,
asking the researcher only for inputs you cannot determine yourself (API keys,
preferred installation paths).

## Procedure

### Phase 1: Diagnosis

Test each of the 6 required MCP servers with a lightweight probe call. Run all
6 tests, even if early ones fail.

| Server | Test call | Success indicator |
|--------|----------|-------------------|
| fetch | `mcp__fetch__fetch` with URL `https://httpbin.org/get` | Returns HTTP response content |
| firecrawl | `mcp__firecrawl__firecrawl_scrape` with URL `https://httpbin.org/get` | Returns scraped content |
| playwright | `mcp__playwright__browser_navigate` to `about:blank`, then `mcp__playwright__browser_close` | Navigation succeeds |
| paper-search-mcp | `mcp__paper-search-mcp__search_crossref` with query `"test"`, max_results=1 | Returns at least one result |
| scholarscope | `mcp__scholarscope__search_papers` with query `"economics"`, limit 1 | Returns at least one result |
| spawn  | `mcp__spawn__list_children` (no args) | Returns JSON array (empty is fine) |

Present results as a status table:

```
MCP Server Verification
========================
fetch            [PASS] / [FAIL: reason]
firecrawl        [PASS] / [FAIL: reason]
playwright       [PASS] / [FAIL: reason]
paper-search-mcp [PASS] / [FAIL: reason]
scholarscope     [PASS] / [FAIL: reason]
spawn            [PASS] / [FAIL: reason]
```

- **If all pass**: Report "All MCP servers operational." Stop here.
- **If any fail**: Proceed to Phase 2.

---

### Phase 2: Remediation

For each failed server, read `MCP_SETUP.md` to determine the required setup
steps, then diagnose the root cause and apply the appropriate fix.

#### Category A — Missing Prerequisite Tools

If a failure is traced to a missing system-level prerequisite (e.g., `npx:
command not found`, `uvx: command not found`, Node.js or Python not installed):

- **Do not attempt to install these.** System-level package management is
  high-risk and varies across environments.
- Inform the researcher what needs to be installed and how (e.g., "Node.js is
  required for the firecrawl and playwright servers. Install it via Homebrew:
  `brew install node`").
- Block until the researcher confirms the prerequisite is available.

#### Category B — Missing Repository Clone

Applies to: **paper-search-mcp**, **scholarscope**.

1. Check whether the required env var (`PAPER_SEARCH_MCP_DIR` or
   `SCHOLARSCOPE_MCP_DIR`) is set and points to a valid directory.
2. If the env var is set and the directory exists: the problem is elsewhere —
   skip to other diagnostics.
3. If the env var is not set or points to a non-existent directory:
   a. Search common locations (`~/mcp-servers/`, `~/`) to check if the repo
      is already cloned somewhere. Use `find` or similar to look for the
      repo's characteristic files.
   b. If found: confirm the location with the researcher. Use that path.
   c. If not found: offer the researcher a choice of clone location, suggesting
      `~/mcp-servers/{repo-name}` as default. Clone the repo to the confirmed
      location:
      - paper-search-mcp: `git clone https://github.com/openags/paper-search-mcp.git {path}`
      - scholarscope: `git clone https://github.com/ErikNguyen20/ScholarScope-MCP.git {path}`
4. Add the appropriate `export` line to the researcher's shell profile (see
   "Shell profile handling" below).
5. Note that a Claude Code restart will be needed for the env var to take effect.

#### Category C — Missing API Key

Applies to: **firecrawl** (requires `FIRECRAWL_API_KEY`).

1. Check whether `FIRECRAWL_API_KEY` is set in the current environment.
2. If not set: ask the researcher for their Firecrawl API key. Briefly explain
   where to get one (firecrawl.dev). Do not proceed without it.
3. Add the `export FIRECRAWL_API_KEY="..."` line to the researcher's shell
   profile (see "Shell profile handling" below).
4. Note that a Claude Code restart will be needed for the env var to take effect.

#### Category D — Missing Browser Binaries

Applies to: **playwright**.

1. If playwright fails with an error indicating missing browsers, run
   `npx playwright install` to download them.
2. Re-test playwright after installation.

#### Category E — Network Errors

If all servers fail with connection errors, the issue is likely network
connectivity rather than configuration. Do not attempt remediation — inform the
researcher and suggest retrying when network is available.

#### Shell Profile Handling

Before writing any environment variable exports, follow these rules:

1. **Detect the shell**: Check `$SHELL` to identify the researcher's shell
   (zsh, bash, etc.).
2. **Choose the profile file**: For zsh: use `~/.zshrc`. For bash: use
   `~/.bashrc` (or `~/.bash_profile` if that is what exists).
3. **Confirm before modifying**: Ask the researcher: "I'll add the following
   environment variable(s) to `[profile path]` — is that okay?"
4. **Use a marked block**: When adding exports, append them in a clearly
   marked block:
   ```bash
   # MCP server configuration (added by /check-mcp)
   export VAR_NAME="value"
   ```
5. **Check for duplicates**: Check for existing exports of the same variable
   to avoid duplicates. If an existing export is found, ask the researcher
   whether to update it or leave it.

---

### Phase 3: Summary & Next Steps

After remediation, present a summary:

- **If all fixes were applied and no restart needed**: Re-run the probe tests
  from Phase 1 and present the updated status table. Report "All MCP servers
  operational."

- **If fixes require a Claude Code restart** (any env var was added/changed):
  Present a clear instruction:
  > Environment variables were added to `[profile path]`. To activate them:
  > 1. Close this Claude Code session.
  > 2. Open a new terminal (or run `source [profile path]`).
  > 3. Re-launch Claude Code and run `/check-mcp` to verify.

- **If fixes require researcher action** (missing prerequisites, missing API
  key not yet provided): List exactly what the researcher needs to do.

## Constraint

This command may modify the researcher's shell profile to add environment
variables, clone repositories to the researcher's file system, and install
package dependencies. It always confirms with the researcher before making
changes. It does NOT modify any pipeline configuration files.
