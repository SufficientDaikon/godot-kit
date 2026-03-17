# Open Claw Installation

## Prerequisites

- [Open Claw](https://github.com/AidenYangX/open-claw) CLI installed
- Python 3.10+ and Node.js 18+
- Godot 4.x installed

## Steps

### 1. Clone the repo

```bash
git clone https://github.com/SufficientDaikon/godot-kit.git /tmp/godot-kit
```

### 2. Install skills

Copy skill directories to Open Claw's skills location:

```bash
cp -r /tmp/godot-kit/skills/* ~/.open-claw/skills/
```

> **Note**: If Open Claw uses a different skills path, adjust accordingly. Check Open Claw's documentation for the correct directory.

### 3. Install agents

```bash
cp /tmp/godot-kit/agents/AGENTS.md ./AGENTS.md
```

### 4. Set up MCP servers

```bash
mkdir -p .vscode/mcp-servers
cp /tmp/godot-kit/mcp-servers/*.py .vscode/mcp-servers/
python -m venv .venv
.venv/bin/pip install fastmcp httpx
```

### 5. Configure MCP

Create or update your MCP configuration (`.mcp.json` in project root):

```json
{
  "mcpServers": {
    "gopeak": {
      "command": "npx",
      "args": ["-y", "gopeak"],
      "env": {
        "GODOT_PATH": "/path/to/godot",
        "GOPEAK_TOOL_PROFILE": "compact"
      }
    },
    "context7": {
      "command": "npx",
      "args": ["-y", "@upstash/context7-mcp@latest"]
    },
    "godot-asset-library": {
      "command": ".venv/bin/python",
      "args": [".vscode/mcp-servers/asset_library_server.py"]
    },
    "kscript-knowledge": {
      "command": ".venv/bin/python",
      "args": [".vscode/mcp-servers/knowledge_server.py"]
    },
    "editor-logs": {
      "command": ".venv/bin/python",
      "args": [".vscode/mcp-servers/log_server.py"]
    }
  }
}
```

### 6. Install prompts and knowledge

```bash
cp -r /tmp/godot-kit/prompts ./prompts
cp -r /tmp/godot-kit/mcp-knowledge ./mcp-knowledge
```

### 7. Clean up

```bash
rm -rf /tmp/godot-kit
```

## Adapting for Other AI CLI Tools

The Godot Kit bundle follows standard conventions. For any AI coding assistant:

1. **Skills** — Each `skills/*/SKILL.md` file is a standalone knowledge document. Copy them wherever your tool reads instructions/rules.
2. **MCP Servers** — The Python servers use FastMCP. Configure your tool to launch them. The Gopeak server runs via `npx -y gopeak`.
3. **Agents** — The `.agent.md` files define agent personas. Adapt to your tool's agent format.
4. **Prompts** — Markdown prompt templates. Copy to your tool's prompts directory.
