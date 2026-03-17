# Claude Code Installation

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed
- Python 3.10+ and Node.js 18+
- Godot 4.x installed (know the path to the executable)

## Steps

### 1. Clone the repo

```bash
git clone https://github.com/SufficientDaikon/godot-kit.git /tmp/godot-kit
```

### 2. Install skills

```bash
cp -r /tmp/godot-kit/skills/* ~/.claude/skills/
```

### 3. Install agents

```bash
mkdir -p ~/.claude/agents
cp /tmp/godot-kit/agents/*.agent.md ~/.claude/agents/
cp /tmp/godot-kit/agents/AGENTS.md ./AGENTS.md
```

### 4. Set up MCP servers

```bash
mkdir -p .vscode/mcp-servers
cp /tmp/godot-kit/mcp-servers/*.py .vscode/mcp-servers/
python -m venv .venv
# Windows: .venv\Scripts\pip install fastmcp httpx
# macOS/Linux: .venv/bin/pip install fastmcp httpx
```

### 5. Copy MCP config

```bash
cp /tmp/godot-kit/platforms/claude-code/.mcp.json .mcp.json
```

Edit `.mcp.json`:
- Set `GODOT_PATH` to your Godot executable path
- On Windows, change `.venv/bin/python` to `.venv/Scripts/python.exe`

### 6. Install prompts and knowledge

```bash
mkdir -p .claude/prompts
cp /tmp/godot-kit/prompts/* .claude/prompts/
cp -r /tmp/godot-kit/mcp-knowledge ./mcp-knowledge
```

### 7. Clean up

```bash
rm -rf /tmp/godot-kit
```

### 8. Verify

Open Claude Code in your project directory. You should see the MCP servers available. Try asking about Godot patterns to confirm skills are loaded.
