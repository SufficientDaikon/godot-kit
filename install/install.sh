#!/bin/bash
set -e

# Godot Kit Installer — macOS/Linux
# Usage: ./install.sh --platform claude-code|vscode|antigravity --godot-path /path/to/godot [--project-root .]

PLATFORM=""
GODOT_PATH=""
PROJECT_ROOT="."
SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

usage() {
  echo "Usage: $0 --platform <claude-code|vscode|antigravity> --godot-path <path> [--project-root <path>]"
  exit 1
}

while [[ $# -gt 0 ]]; do
  case $1 in
    --platform) PLATFORM="$2"; shift 2 ;;
    --godot-path) GODOT_PATH="$2"; shift 2 ;;
    --project-root) PROJECT_ROOT="$2"; shift 2 ;;
    *) usage ;;
  esac
done

[[ -z "$PLATFORM" ]] && usage
[[ -z "$GODOT_PATH" ]] && echo "Error: --godot-path is required" && exit 1

PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"

echo "=== Godot Kit Installer ==="
echo "Platform:     $PLATFORM"
echo "Godot path:   $GODOT_PATH"
echo "Project root: $PROJECT_ROOT"
echo ""

# Determine skill target
case "$PLATFORM" in
  claude-code)
    SKILL_DIR="$HOME/.claude/skills"
    AGENT_DIR="$HOME/.claude/agents"
    MCP_CONFIG_SRC="$SCRIPT_DIR/platforms/claude-code/.mcp.json"
    MCP_CONFIG_DST="$PROJECT_ROOT/.mcp.json"
    PROMPT_DIR="$PROJECT_ROOT/.claude/prompts"
    ;;
  vscode)
    SKILL_DIR="$HOME/.copilot/skills"
    AGENT_DIR="$HOME/.copilot/agents"
    MCP_CONFIG_SRC="$SCRIPT_DIR/platforms/vscode/mcp.json"
    MCP_CONFIG_DST="$PROJECT_ROOT/.vscode/mcp.json"
    PROMPT_DIR="$PROJECT_ROOT/.github/prompts"
    ;;
  antigravity)
    SKILL_DIR="$PROJECT_ROOT/.antigravity/skills"
    AGENT_DIR=""
    MCP_CONFIG_SRC=""
    MCP_CONFIG_DST=""
    PROMPT_DIR="$PROJECT_ROOT/.antigravity/prompts"
    ;;
  *)
    echo "Error: Unknown platform '$PLATFORM'. Use claude-code, vscode, or antigravity."
    exit 1
    ;;
esac

# 1. Install skills
echo "[1/7] Installing skills..."
mkdir -p "$SKILL_DIR"
if [[ "$PLATFORM" == "antigravity" ]]; then
  for skill_dir in "$SCRIPT_DIR"/skills/*/; do
    skill_name=$(basename "$skill_dir")
    cp "$skill_dir/SKILL.md" "$SKILL_DIR/${skill_name}.md"
  done
else
  cp -r "$SCRIPT_DIR"/skills/* "$SKILL_DIR/"
fi
echo "  -> Skills installed to $SKILL_DIR"

# 2. Install agents
echo "[2/7] Installing agents..."
cp "$SCRIPT_DIR/agents/AGENTS.md" "$PROJECT_ROOT/AGENTS.md"
if [[ -n "$AGENT_DIR" ]]; then
  mkdir -p "$AGENT_DIR"
  cp "$SCRIPT_DIR"/agents/*.agent.md "$AGENT_DIR/"
  echo "  -> Agents installed to $AGENT_DIR"
else
  echo "  -> AGENTS.md copied to project root"
fi

# 3. Install MCP servers
echo "[3/7] Installing MCP servers..."
MCP_SERVER_DIR="$PROJECT_ROOT/.vscode/mcp-servers"
mkdir -p "$MCP_SERVER_DIR"
cp "$SCRIPT_DIR"/mcp-servers/*.py "$MCP_SERVER_DIR/"
echo "  -> MCP servers installed to $MCP_SERVER_DIR"

# 4. Create Python venv
echo "[4/7] Setting up Python virtual environment..."
VENV_DIR="$PROJECT_ROOT/.venv"
if [[ ! -d "$VENV_DIR" ]]; then
  python3 -m venv "$VENV_DIR"
fi
"$VENV_DIR/bin/pip" install -q fastmcp httpx
echo "  -> venv ready at $VENV_DIR"

# 5. Install MCP config
echo "[5/7] Installing MCP configuration..."
if [[ -n "$MCP_CONFIG_SRC" ]]; then
  mkdir -p "$(dirname "$MCP_CONFIG_DST")"
  sed "s|/path/to/godot|$GODOT_PATH|g" "$MCP_CONFIG_SRC" > "$MCP_CONFIG_DST"
  echo "  -> MCP config installed to $MCP_CONFIG_DST"
else
  echo "  -> Skipped (configure MCP manually for $PLATFORM — see platforms/$PLATFORM/install-instructions.md)"
fi

# 6. Install prompts and knowledge
echo "[6/7] Installing prompts and knowledge index..."
mkdir -p "$PROMPT_DIR"
cp "$SCRIPT_DIR"/prompts/* "$PROMPT_DIR/" 2>/dev/null || true
cp -r "$SCRIPT_DIR/mcp-knowledge" "$PROJECT_ROOT/" 2>/dev/null || true
if [[ "$PLATFORM" == "vscode" ]]; then
  mkdir -p "$PROJECT_ROOT/.github"
  cp "$SCRIPT_DIR/docs/copilot-instructions.md" "$PROJECT_ROOT/.github/copilot-instructions.md"
fi
echo "  -> Prompts and knowledge installed"

# 7. Verify
echo "[7/7] Verifying installation..."
ERRORS=0
[[ ! -d "$SKILL_DIR" ]] && echo "  FAIL: Skills directory missing" && ERRORS=$((ERRORS+1))
if [[ -n "$MCP_CONFIG_DST" && ! -f "$MCP_CONFIG_DST" ]]; then
  echo "  FAIL: MCP config missing" && ERRORS=$((ERRORS+1))
fi
python3 -c "import fastmcp" 2>/dev/null || { echo "  WARN: fastmcp not importable from system python (ok if using venv)"; }

if [[ $ERRORS -eq 0 ]]; then
  echo ""
  echo "=== Installation Complete ==="
  SKILL_COUNT=$(find "$SKILL_DIR" -maxdepth 1 -type d 2>/dev/null | wc -l)
  echo "  Skills:     $((SKILL_COUNT - 1)) installed"
  echo "  MCP servers: 3 Python + gopeak (via npx)"
  echo "  Godot path:  $GODOT_PATH"
  echo ""
  echo "Next steps:"
  echo "  1. Open your project in your AI coding tool"
  echo "  2. Ask about Godot patterns — the skills will activate automatically"
  echo "  3. MCP servers provide runtime tools (asset search, knowledge lookup, log tailing)"
else
  echo ""
  echo "=== Installation had $ERRORS error(s) — check output above ==="
  exit 1
fi
