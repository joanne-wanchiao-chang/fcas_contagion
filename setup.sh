#!/usr/bin/env bash
# setup.sh — One-command setup for the research pipeline's MCP dependencies.
#
# Usage:
#   cd project/
#   ./setup.sh
#
# What it does:
#   1. Checks prerequisites (Node.js, Python 3.10+, uv, git, Claude Code CLI)
#   2. Builds and installs the spawn-agent MCP server (sub-agent orchestration)
#   3. Clones MCP server repos into ./mcp-servers/ (paper-search-mcp, ScholarScope-MCP)
#   4. Initializes the academic-research-skills git submodule
#   5. Prompts for FIRECRAWL_API_KEY (optional — only needed for Stages 2/3/6)
#   6. Writes environment variables to your shell profile
#   7. Generates .mcp.json with correct absolute paths
#   8. Installs Playwright browser binaries
#
# After running, restart Claude Code (or source your shell profile) to activate.

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
MCP_DIR="$PROJECT_ROOT/mcp-servers"
SPAWN_SRC="$PROJECT_ROOT/tools/spawn-agent"
SPAWN_INSTALL="$HOME/.claude/mcp-servers/spawn-agent"

# Colors (degrade gracefully if not a terminal)
if [ -t 1 ]; then
    RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
    BLUE='\033[0;34m'; BOLD='\033[1m'; NC='\033[0m'
else
    RED=''; GREEN=''; YELLOW=''; BLUE=''; BOLD=''; NC=''
fi

info()  { echo -e "${BLUE}[info]${NC} $*"; }
ok()    { echo -e "${GREEN}[ok]${NC} $*"; }
warn()  { echo -e "${YELLOW}[warn]${NC} $*"; }
err()   { echo -e "${RED}[error]${NC} $*"; }

# ── 1. Prerequisites ────────────────────────────────────────────────────────

echo -e "\n${BOLD}=== Pipeline MCP Setup ===${NC}\n"

MISSING=()

if ! command -v node &>/dev/null; then
    MISSING+=("Node.js (install: brew install node)")
else
    ok "Node.js $(node --version)"
fi

if ! command -v npx &>/dev/null; then
    MISSING+=("npx (comes with Node.js)")
else
    ok "npx available"
fi

if ! command -v python3 &>/dev/null; then
    MISSING+=("Python 3.10+ (install: brew install python)")
else
    PY_VER=$(python3 --version 2>&1 | awk '{print $2}')
    ok "Python $PY_VER"
fi

if ! command -v uv &>/dev/null; then
    MISSING+=("uv (install: curl -LsSf https://astral.sh/uv/install.sh | sh)")
else
    ok "uv $(uv --version 2>&1 | awk '{print $2}')"
fi

if ! command -v git &>/dev/null; then
    MISSING+=("git")
else
    ok "git $(git --version | awk '{print $3}')"
fi

if ! command -v claude &>/dev/null; then
    MISSING+=("Claude Code CLI (install: npm install -g @anthropic-ai/claude-code)")
else
    ok "claude $(claude --version 2>&1 | head -1)"
fi

if [ ${#MISSING[@]} -gt 0 ]; then
    err "Missing prerequisites:"
    for m in "${MISSING[@]}"; do
        echo "  - $m"
    done
    echo ""
    err "Install the above and re-run this script."
    exit 1
fi

# ── 2. Build & install spawn-agent MCP server ──────────────────────────────

echo -e "\n${BOLD}--- Spawn Agent MCP Server ---${NC}\n"

info "The spawn-agent server enables multi-level sub-agent orchestration."
info "It will be installed to: $SPAWN_INSTALL"

mkdir -p "$SPAWN_INSTALL"

# Copy source files
cp -r "$SPAWN_SRC/package.json" "$SPAWN_SRC/tsconfig.json" "$SPAWN_SRC/src" "$SPAWN_INSTALL/"

# Build
info "Installing dependencies and building..."
(cd "$SPAWN_INSTALL" && npm install --silent 2>&1 | tail -1 && npm run build --silent 2>&1 | tail -1)
ok "spawn-agent built at $SPAWN_INSTALL"

# Configure in ~/.claude.json
info "Configuring spawn server in ~/.claude.json..."
CLAUDE_JSON="$HOME/.claude.json"
SPAWN_DIST="$SPAWN_INSTALL/dist/index.js"

if [ -f "$CLAUDE_JSON" ]; then
    # Check if spawn is already configured
    if python3 -c "
import json, sys
with open('$CLAUDE_JSON') as f:
    data = json.load(f)
servers = data.get('mcpServers', {})
if 'spawn' in servers:
    sys.exit(0)
sys.exit(1)
" 2>/dev/null; then
        ok "spawn server already configured in ~/.claude.json"
    else
        # Add spawn to existing mcpServers (or create mcpServers key)
        python3 -c "
import json
with open('$CLAUDE_JSON') as f:
    data = json.load(f)
if 'mcpServers' not in data:
    data['mcpServers'] = {}
data['mcpServers']['spawn'] = {
    'type': 'stdio',
    'command': 'node',
    'args': ['$SPAWN_DIST'],
    'env': {}
}
with open('$CLAUDE_JSON', 'w') as f:
    json.dump(data, f, indent=2)
"
        ok "Added spawn server to ~/.claude.json"
    fi
else
    # Create ~/.claude.json with spawn config
    python3 -c "
import json
data = {
    'mcpServers': {
        'spawn': {
            'type': 'stdio',
            'command': 'node',
            'args': ['$SPAWN_DIST'],
            'env': {}
        }
    }
}
with open('$CLAUDE_JSON', 'w') as f:
    json.dump(data, f, indent=2)
"
    ok "Created ~/.claude.json with spawn server"
fi

# ── 3. Clone MCP server repos ─────────────────────────────────────────────

echo -e "\n${BOLD}--- Research MCP Server Repositories ---${NC}\n"

mkdir -p "$MCP_DIR"

clone_if_missing() {
    local name="$1" url="$2" dest="$MCP_DIR/$name"
    if [ -d "$dest/.git" ]; then
        ok "$name already cloned at $dest"
    else
        info "Cloning $name..."
        git clone "$url" "$dest"
        ok "$name cloned to $dest"
    fi
}

clone_if_missing "paper-search-mcp" "https://github.com/openags/paper-search-mcp.git"
clone_if_missing "ScholarScope-MCP" "https://github.com/ErikNguyen20/ScholarScope-MCP.git"

# ── 4. Git submodule (academic-research-skills) ───────────────────────────

echo -e "\n${BOLD}--- Git Submodule ---${NC}\n"

if [ -f "$PROJECT_ROOT/.gitmodules" ]; then
    if [ -d "$PROJECT_ROOT/.claude/skills/academic-research-skills/.git" ] || \
       [ -f "$PROJECT_ROOT/.claude/skills/academic-research-skills/.git" ]; then
        ok "academic-research-skills submodule already initialized"
    else
        info "Initializing git submodules..."
        (cd "$PROJECT_ROOT" && git submodule update --init --recursive)
        ok "Submodules initialized"
    fi
else
    warn "No .gitmodules found — skipping submodule setup"
fi

# ── 5. FIRECRAWL API key ──────────────────────────────────────────────────

echo -e "\n${BOLD}--- API Keys ---${NC}\n"

FIRECRAWL_KEY="${FIRECRAWL_API_KEY:-}"
if [ -n "$FIRECRAWL_KEY" ]; then
    ok "FIRECRAWL_API_KEY already set"
else
    echo "Firecrawl is used for web scraping in Stages 2, 3, and 6."
    echo "Get a free API key at: https://firecrawl.dev"
    echo ""
    read -rp "Enter FIRECRAWL_API_KEY (or press Enter to skip): " FIRECRAWL_KEY
    if [ -z "$FIRECRAWL_KEY" ]; then
        warn "Skipped — firecrawl will not work until you set FIRECRAWL_API_KEY"
    else
        ok "FIRECRAWL_API_KEY received"
    fi
fi

# ── 6. Write environment variables to shell profile ───────────────────────

echo -e "\n${BOLD}--- Environment Variables ---${NC}\n"

# Detect shell profile
SHELL_NAME="$(basename "$SHELL")"
case "$SHELL_NAME" in
    zsh)  PROFILE="$HOME/.zshrc" ;;
    bash) [ -f "$HOME/.bashrc" ] && PROFILE="$HOME/.bashrc" || PROFILE="$HOME/.bash_profile" ;;
    *)    PROFILE="$HOME/.profile" ;;
esac

MARKER="# Pipeline MCP configuration (added by setup.sh)"
ENVBLOCK=""
ENVBLOCK+="$MARKER"$'\n'
ENVBLOCK+="export PAPER_SEARCH_MCP_DIR=\"$MCP_DIR/paper-search-mcp\""$'\n'
ENVBLOCK+="export SCHOLARSCOPE_MCP_DIR=\"$MCP_DIR/ScholarScope-MCP\""$'\n'
if [ -n "$FIRECRAWL_KEY" ]; then
    ENVBLOCK+="export FIRECRAWL_API_KEY=\"$FIRECRAWL_KEY\""$'\n'
fi

# Check if the block already exists
if grep -qF "$MARKER" "$PROFILE" 2>/dev/null; then
    warn "Environment block already exists in $PROFILE"
    echo "  Existing paths may point to a different location."
    read -rp "  Overwrite? [y/N] " OVERWRITE
    if [[ "$OVERWRITE" =~ ^[Yy] ]]; then
        TMPFILE=$(mktemp)
        awk -v marker="$MARKER" '
            $0 == marker { skip=1; next }
            skip && /^export / { next }
            skip && !/^export / { skip=0 }
            !skip { print }
        ' "$PROFILE" > "$TMPFILE"
        mv "$TMPFILE" "$PROFILE"
        echo "$ENVBLOCK" >> "$PROFILE"
        ok "Updated environment block in $PROFILE"
    else
        info "Keeping existing configuration"
    fi
else
    echo "" >> "$PROFILE"
    echo "$ENVBLOCK" >> "$PROFILE"
    ok "Added environment variables to $PROFILE"
fi

echo ""
info "Variables set:"
echo "  PAPER_SEARCH_MCP_DIR=$MCP_DIR/paper-search-mcp"
echo "  SCHOLARSCOPE_MCP_DIR=$MCP_DIR/ScholarScope-MCP"
[ -n "$FIRECRAWL_KEY" ] && echo "  FIRECRAWL_API_KEY=<set>"

# ── 7. Generate .mcp.json ─────────────────────────────────────────────────

echo -e "\n${BOLD}--- Project MCP Configuration ---${NC}\n"

cat > "$PROJECT_ROOT/.mcp.json" <<MCPJSON
{
  "mcpServers": {
    "fetch": {
      "command": "uvx",
      "args": ["mcp-server-fetch"]
    },
    "firecrawl": {
      "command": "npx",
      "args": ["-y", "firecrawl-mcp"],
      "env": {
        "FIRECRAWL_API_KEY": "\${FIRECRAWL_API_KEY}"
      }
    },
    "playwright": {
      "command": "npx",
      "args": ["@playwright/mcp@latest"]
    },
    "paper-search-mcp": {
      "command": "uv",
      "args": [
        "--directory", "\${PAPER_SEARCH_MCP_DIR}",
        "run", "python", "-m", "paper_search_mcp.server"
      ]
    },
    "scholarscope": {
      "command": "uv",
      "args": [
        "run",
        "--directory", "\${SCHOLARSCOPE_MCP_DIR}",
        "fastmcp", "run", "src/server.py"
      ]
    }
  }
}
MCPJSON

ok "Generated .mcp.json"

# ── 8. Playwright browser binaries ────────────────────────────────────────

echo -e "\n${BOLD}--- Playwright Browsers ---${NC}\n"

info "Installing Playwright browser binaries..."
npx playwright install 2>&1 | tail -3
ok "Playwright browsers installed"

# ── Done ─────────────────────────────────────────────────────────────────────

echo -e "\n${BOLD}=== Setup Complete ===${NC}\n"
echo "All 6 MCP servers configured:"
echo "  spawn            → ~/.claude/mcp-servers/spawn-agent/ (global, in ~/.claude.json)"
echo "  fetch             → auto-installs via uvx"
echo "  firecrawl         → auto-installs via npx"
echo "  playwright        → auto-installs via npx"
echo "  paper-search-mcp  → $MCP_DIR/paper-search-mcp"
echo "  scholarscope      → $MCP_DIR/ScholarScope-MCP"
echo ""
echo "Next steps:"
echo "  1. Source your profile:  source $PROFILE"
echo "  2. Launch Claude Code in this directory"
echo "  3. Run /check-mcp to verify all 6 servers are operational"
echo ""
if [ -z "$FIRECRAWL_KEY" ]; then
    echo "Note: Firecrawl API key was skipped. Set it later:"
    echo "  export FIRECRAWL_API_KEY=\"your-key-here\"  # add to $PROFILE"
    echo ""
fi
