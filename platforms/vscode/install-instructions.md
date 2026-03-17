# VSCode / GitHub Copilot Installation

## Prerequisites

- [VS Code](https://code.visualstudio.com/) with GitHub Copilot extension
- Python 3.10+ and Node.js 18+
- Godot 4.x installed (know the path to the executable)

## Steps

### 1. Clone the repo

```bash
git clone https://github.com/SufficientDaikon/godot-kit.git /tmp/godot-kit
```

### 2. Install skills

```bash
mkdir -p ~/.copilot/skills
cp -r /tmp/godot-kit/skills/* ~/.copilot/skills/
```

### 3. Install agents

```bash
mkdir -p ~/.copilot/agents
cp /tmp/godot-kit/agents/*.agent.md ~/.copilot/agents/
cp /tmp/godot-kit/agents/AGENTS.md ./AGENTS.md
```

### 4. Set up MCP servers

```bash
mkdir -p .vscode/mcp-servers
cp /tmp/godot-kit/mcp-servers/*.py .vscode/mcp-servers/
python -m venv .venv
# Windows:
.venv\Scripts\pip install fastmcp httpx
# macOS/Linux:
.venv/bin/pip install fastmcp httpx
```

### 5. Copy MCP config

```bash
cp /tmp/godot-kit/platforms/vscode/mcp.json .vscode/mcp.json
```

Edit `.vscode/mcp.json`:
- Set `GODOT_PATH` to your Godot executable path
- On macOS/Linux, change `.venv/Scripts/python.exe` to `.venv/bin/python` in the Python server commands

### 6. Install Copilot instructions

```bash
mkdir -p .github/prompts
cp /tmp/godot-kit/docs/copilot-instructions.md .github/copilot-instructions.md
cp /tmp/godot-kit/prompts/* .github/prompts/
```

### 7. Install knowledge index

```bash
cp -r /tmp/godot-kit/mcp-knowledge ./mcp-knowledge
```

### 8. Clean up

```bash
rm -rf /tmp/godot-kit
```

### 9. Verify

Restart VS Code. Open the Copilot Chat panel and ask about Godot patterns — the skills should activate automatically based on keyword matching.
