# Antigravity Installation

## Prerequisites

- [Antigravity](https://antigravity.dev) CLI installed
- Python 3.10+ and Node.js 18+
- Godot 4.x installed

## Steps

### 1. Clone the repo

```bash
git clone https://github.com/SufficientDaikon/godot-kit.git /tmp/godot-kit
```

### 2. Install skills

Antigravity uses flat skill files. Copy each skill's `SKILL.md` as a named markdown file:

```bash
mkdir -p .antigravity/skills
for skill_dir in /tmp/godot-kit/skills/*/; do
  skill_name=$(basename "$skill_dir")
  cp "$skill_dir/SKILL.md" ".antigravity/skills/${skill_name}.md"
done
```

### 3. Install agents

```bash
cp /tmp/godot-kit/agents/AGENTS.md ./AGENTS.md
```

### 4. Set up MCP servers

```bash
mkdir -p .antigravity/mcp-servers
cp /tmp/godot-kit/mcp-servers/*.py .antigravity/mcp-servers/
python -m venv .venv
.venv/bin/pip install fastmcp httpx
```

### 5. Configure MCP

Add the following to your Antigravity configuration:

```yaml
mcp:
  servers:
    gopeak:
      command: npx
      args: ["-y", "gopeak"]
      env:
        GODOT_PATH: "/path/to/godot"
        GOPEAK_TOOL_PROFILE: "compact"
    context7:
      command: npx
      args: ["-y", "@upstash/context7-mcp@latest"]
    godot-asset-library:
      command: .venv/bin/python
      args: [".antigravity/mcp-servers/asset_library_server.py"]
    kscript-knowledge:
      command: .venv/bin/python
      args: [".antigravity/mcp-servers/knowledge_server.py"]
    editor-logs:
      command: .venv/bin/python
      args: [".antigravity/mcp-servers/log_server.py"]
```

### 6. Install prompts and knowledge

```bash
mkdir -p .antigravity/prompts
cp /tmp/godot-kit/prompts/* .antigravity/prompts/
cp -r /tmp/godot-kit/mcp-knowledge ./mcp-knowledge
```

### 7. Clean up

```bash
rm -rf /tmp/godot-kit
```
