# Personal Note
**I made this for me, it was all scatred around mutlile differnt projects, i tried to bundle it as best i can, take it, use it, change it, do whatever, it's yours, if you want me to add soemthing or have a cool idea, reach out or soemthing, do a PR, have fun and go make your games a reality!**
# Godot Kit

**AI-powered Godot 4.x development toolkit**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Godot 4.x](https://img.shields.io/badge/Godot-4.x-blue.svg)](https://godotengine.org/)
[![Skills: 9](https://img.shields.io/badge/Skills-9-green.svg)](#skills-reference)
[![MCP Servers: 4](https://img.shields.io/badge/MCP_Servers-4-orange.svg)](#mcp-servers)
[![Docs](https://img.shields.io/badge/Docs-GitHub_Pages-blue.svg)](https://sufficientdaikon.github.io/godot-kit/)

Godot Kit is a comprehensive AI skill bundle for Godot 4.x game development. It is built for game developers who use AI coding assistants -- Claude Code, GitHub Copilot, Antigravity, or any MCP-compatible tool. You get expert GDScript patterns, debugging knowledge, UI systems, roguelike blueprints, particle guides, and 4 MCP servers that give your AI assistant runtime access to the Godot editor, the asset library, a local knowledge index, and editor logs.

---

## One-Prompt Install

Copy the prompt for your platform into your AI assistant and it will handle everything. No manual steps, no configuration files to edit by hand. Your AI reads the instructions, clones the repo, copies every file to the right location, creates a Python environment, and verifies the result.

### Claude Code

```
Install the Godot Kit bundle from https://github.com/SufficientDaikon/godot-kit into my project:

1. Clone the repo to a temp directory
2. Copy each subdirectory from skills/ to ~/.claude/skills/{name}/
3. Copy agents/AGENTS.md to my project root
4. Create ~/.claude/agents/ if needed, copy agents/*.agent.md there
5. Create .vscode/mcp-servers/ in my project, copy mcp-servers/*.py there
6. Create a Python venv at .venv/ and pip install fastmcp httpx
7. Copy platforms/claude-code/.mcp.json to my project root as .mcp.json
8. In .mcp.json, set GODOT_PATH to my Godot executable (ask me if you can't find it)
9. Update Python server paths in .mcp.json to use .venv/Scripts/python.exe (Windows) or .venv/bin/python (macOS/Linux)
10. Create .claude/prompts/ if needed, copy prompts/ contents there
11. Copy mcp-knowledge/ to my project root
12. Delete the temp clone
13. Verify: skills exist in ~/.claude/skills/, .mcp.json is valid JSON, and the venv can import fastmcp
```

### VSCode / GitHub Copilot

```
Install the Godot Kit bundle from https://github.com/SufficientDaikon/godot-kit into my workspace:

1. Clone the repo to a temp directory
2. Copy each subdirectory from skills/ to ~/.copilot/skills/{name}/
3. Copy agents/AGENTS.md to my project root
4. Create ~/.copilot/agents/ if needed, copy agents/*.agent.md there
5. Create .vscode/mcp-servers/ in my project, copy mcp-servers/*.py there
6. Create a Python venv at .venv/ and pip install fastmcp httpx
7. Copy platforms/vscode/mcp.json to .vscode/mcp.json
8. In .vscode/mcp.json, set GODOT_PATH to my Godot executable (ask me if unsure)
9. On macOS/Linux, change .venv/Scripts/python.exe to .venv/bin/python in the Python server commands
10. Copy docs/copilot-instructions.md to .github/copilot-instructions.md
11. Create .github/prompts/ if needed, copy prompts/ contents there
12. Copy mcp-knowledge/ to my project root
13. Delete the temp clone
14. Verify: ~/.copilot/skills/ has 9 subdirectories, .vscode/mcp.json is valid JSON, .venv has fastmcp
```

### Antigravity

```
Install the Godot Kit bundle from https://github.com/SufficientDaikon/godot-kit into this project:

1. Clone the repo to a temp directory
2. Create .antigravity/skills/ if needed
3. For each subdirectory in skills/, copy its SKILL.md to .antigravity/skills/{name}.md
4. Copy agents/AGENTS.md to project root
5. Create .antigravity/mcp-servers/, copy mcp-servers/*.py there
6. Create a Python venv at .venv/ and pip install fastmcp httpx
7. Add MCP server entries to my Antigravity config (gopeak via npx -y gopeak with GODOT_PATH, plus the 3 Python servers)
8. Create .antigravity/prompts/ if needed, copy prompts/ contents there
9. Copy mcp-knowledge/ to project root
10. Delete the temp clone
```

### Open Claw / Other AI CLIs

```
Install the Godot Kit bundle from https://github.com/SufficientDaikon/godot-kit:

1. Clone the repo to a temp directory
2. Copy skills/ directory contents to wherever your tool stores skill/instruction files
3. Copy agents/AGENTS.md to project root as agent instructions
4. Copy mcp-servers/*.py to your project, create a Python venv, pip install fastmcp httpx
5. Configure your tool's MCP settings to run the Python servers and use npx -y gopeak with GODOT_PATH set to your Godot executable and GOPEAK_TOOL_PROFILE set to "compact"
6. Copy prompts/ and mcp-knowledge/ to appropriate locations
7. Delete the temp clone
```

---

## What You Get

```
                         +---------------------------+
                         |   omega-gdscript-expert   |
                         |      (meta-coordinator)   |
                         +---------------------------+
                                     |
              +----------+-----------+-----------+----------+
              |          |           |           |          |
         best-     gdscript-   gdscript-   debugging  particles
        practices   mastery    patterns
              |          |           |           |          |
         genre-     ui-system   mcp-server-
        roguelike               index
                                    |
              +----------+----------+----------+----------+
              |          |          |          |          |
           Gopeak   Context7   Asset Lib  Knowledge  Editor
          (110+     (live       (search/   (local     Logs
           tools)    docs)      download)  patterns)  (tail)
```

The Omega meta-skill sits at the top. When your AI assistant encounters a Godot question, Omega activates the right specialized skill. The MCP server layer gives your assistant runtime tools to interact with the Godot editor, look up documentation, search the asset library, query a local knowledge index, and read editor logs.

---

## Skills Reference

| Skill | Priority | Description |
|-------|----------|-------------|
| `omega-gdscript-expert` | P1 | Meta-coordinator that routes queries to specialized skills. Enforces MCP tool usage and runs a self-evaluation loop on generated code. |
| `godot-best-practices` | P2 | Scene organization, signal patterns, resources, state machines, object pooling, save/load systems. Includes templates and reference docs. |
| `godot-gdscript-mastery` | P2 | Expert GDScript: static typing, signal architecture, unique node references (`%`), performance patterns. Includes `.gd` tool scripts. |
| `godot-gdscript-patterns` | P2 | Production architecture patterns: state machines, inventory systems, component systems, scene management. |
| `godot-debugging` | P2 | Error interpretation, common bug patterns, step-by-step troubleshooting, Godot 3-to-4 migration issues. |
| `godot-particles` | P2 | GPU particle systems: explosions, trails, weather effects, sub-emitters, custom shaders. Includes `.gd` scripts. |
| `godot-genre-roguelike` | P2 | Roguelike genre blueprint: procedural generation, permadeath, meta-progression, seeded RNG, loot tables. Includes sample GDScript. |
| `godot-ui-system` | P2 | UI design system: theme setup, color palettes, shaders, HUD layouts, tween animations, button styling. |
| `mcp-server-index` | P3 | Registry of available MCP servers with dispatch rules. Tells Omega which MCP tool to call for which task. |

---

## MCP Servers

| Server | Runtime | Description |
|--------|---------|-------------|
| **Gopeak** | `npx -y gopeak` | 110+ tools for Godot interaction: LSP operations, DAP debugging, screenshots, runtime node inspection, scene manipulation. Compact profile exposes 33 core tools + 22 dynamic tool groups. |
| **Context7** | `npx -y @upstash/context7-mcp@latest` | Live documentation lookup. Retrieves up-to-date library docs so your AI assistant never works from stale references. |
| **Asset Library** | Python (FastMCP) | Search and download assets from the official Godot Asset Library. Returns metadata, download links, and descriptions. |
| **Knowledge Server** | Python (FastMCP) | RAG-like local knowledge index of GDScript patterns, architecture decisions, and project-specific conventions. |
| **Editor Logs** | Python (FastMCP) | Tail and search the Godot editor log file. Useful for debugging editor errors and tracking runtime warnings. |

---

## Agents

Godot Kit ships with 3 agent definitions:

| Agent | Purpose |
|-------|---------|
| `AGENTS.md` | Root agent instructions placed at your project root. Sets GDScript conventions, naming rules, and project-wide AI behavior. |
| `Godot helper.agent.md` | Full Godot helper agent that uses the Omega workflow, routes MCP tools, and handles team request intake. |
| `Plan.agent.md` | Multi-phase planning agent that breaks large tasks into steps and delegates Godot work to the Godot helper. |

---

## Prerequisites

| Requirement | Version | Notes |
|-------------|---------|-------|
| **Godot** | 4.x | Know the full path to your executable |
| **Node.js** | 18+ | Required for Gopeak and Context7 (npx) |
| **Python** | 3.10+ | Required for the 3 FastMCP-based servers |
| **Git** | Any | Required to clone this repo |
| **AI Assistant** | -- | Claude Code, VS Code + Copilot, Antigravity, or any MCP-compatible CLI |

---

## Install Scripts

If you prefer a scripted install over the one-prompt approach, use the platform-aware install scripts included in the `install/` directory.

### Windows (PowerShell)

```powershell
git clone https://github.com/SufficientDaikon/godot-kit.git C:\temp\godot-kit
C:\temp\godot-kit\install\install.ps1 -Platform vscode -GodotPath "C:\Godot\Godot_v4.3-stable_win64.exe"
```

Supported `-Platform` values: `claude-code`, `vscode`, `antigravity`

### macOS / Linux (Bash)

```bash
git clone https://github.com/SufficientDaikon/godot-kit.git /tmp/godot-kit
bash /tmp/godot-kit/install/install.sh --platform claude-code --godot-path /usr/local/bin/godot
```

Supported `--platform` values: `claude-code`, `vscode`, `antigravity`

Both scripts perform the same 7 steps: install skills, install agents, copy MCP server scripts, create a Python venv with dependencies, write the MCP config with your Godot path, copy prompts and knowledge files, and verify the result.

---

## Configuration

### Setting GODOT_PATH

Every MCP config needs to know where your Godot executable lives. The install scripts and one-prompt instructions handle this automatically, but if you need to change it later:

| Platform | Config file | Field to edit |
|----------|-------------|---------------|
| Claude Code | `.mcp.json` (project root) | `servers.gopeak.env.GODOT_PATH` |
| VSCode / Copilot | `.vscode/mcp.json` | `servers.gopeak.env.GODOT_PATH` |
| Antigravity | Your Antigravity config | `GODOT_PATH` environment variable for the gopeak server |

### Gopeak Tool Profiles

Gopeak supports two profiles via the `GOPEAK_TOOL_PROFILE` environment variable:

| Profile | Tools | Use case |
|---------|-------|----------|
| `compact` (default) | 33 core + 22 dynamic groups | Recommended. Keeps the tool list manageable for AI assistants. |
| `full` | 110+ individual tools | For advanced users who want direct access to every Gopeak tool. |

### Optional Servers

All MCP servers are optional. If you do not need a particular server, remove its entry from your MCP config file. The skills will still work -- they just will not be able to call tools from that server.

---

## Project Structure

```
godot-kit/
  skills/
    omega-gdscript-expert/     # P1 meta-coordinator
    godot-best-practices/      # P2 scene organization, signals, resources
    godot-gdscript-mastery/    # P2 static typing, signal architecture
    godot-gdscript-patterns/   # P2 state machines, components, scenes
    godot-debugging/           # P2 error interpretation, troubleshooting
    godot-particles/           # P2 GPU particles, shaders
    godot-genre-roguelike/     # P2 procedural generation, permadeath
    godot-ui-system/           # P2 themes, HUD, tweens
    mcp-server-index/          # P3 MCP server registry
  agents/
    AGENTS.md                  # Root agent instructions
    Godot helper.agent.md      # Full Godot helper agent
    Plan.agent.md              # Multi-phase planning agent
  mcp-servers/
    asset_library_server.py    # Godot Asset Library search/download
    knowledge_server.py        # Local knowledge index
    log_server.py              # Editor log tailing
    requirements.txt           # Python dependencies (fastmcp, httpx)
  platforms/
    claude-code/
      install-instructions.md
    vscode/
      mcp.json                 # VSCode MCP server config template
      install-instructions.md
    antigravity/
      install-instructions.md
    open-claw/
      install-instructions.md
  prompts/
    omega-godot-agent.prompt.md
    project-first-reference-only.prompt.xml
  mcp-knowledge/
    knowledge_data/            # Local knowledge index entries
  omniskill-bundle/
    bundle.yaml                # Bundle definition for all skills
    meta-skill/                # Omega meta-skill coordinator
  install/
    install.ps1                # Windows installer
    install.sh                 # macOS/Linux installer
  workflows/
    ci.yml                     # GitHub Actions: Godot build + test
    mcp_verify.yml             # GitHub Actions: MCP verification
    verify_mcp_setup.ps1       # PowerShell MCP verification script
  docs/
    copilot-instructions.md    # GitHub Copilot workspace instructions
    code_examples.md           # Before/after GDScript refactoring
    handoff.md                 # Agent session handoff example
  LICENSE                      # MIT
  README.md
```

---

## Troubleshooting

| Problem | Cause | Fix |
|---------|-------|-----|
| `npx gopeak` fails with "not found" | Node.js or npm not installed, or npx not on PATH | Install Node.js 18+ and verify with `npx --version` |
| Python MCP servers fail to start | Missing venv or dependencies | Run `python -m venv .venv` then `.venv/Scripts/pip install fastmcp httpx` (Windows) or `.venv/bin/pip install fastmcp httpx` (macOS/Linux) |
| `GODOT_PATH` error or "executable not found" | Incorrect path in MCP config | Open your MCP config file, find the `GODOT_PATH` value, and set it to the full absolute path of your Godot executable |
| Skills not activating | Skills not in the correct directory for your platform | Verify: Claude Code uses `~/.claude/skills/`, Copilot uses `~/.copilot/skills/`, Antigravity uses `.antigravity/skills/` |
| `.mcp.json` parse error | Trailing comma or invalid JSON | Run your MCP config through a JSON validator. Common issue: trailing comma after the last server entry. |
| Gopeak returns empty results | Godot editor not running or not in the expected state | Start the Godot editor with your project open before using Gopeak tools. Gopeak connects to the running editor instance. |

---

## Contributing

Contributions are welcome. See the [platforms/](https://github.com/SufficientDaikon/godot-kit/tree/main/platforms) directory for platform-specific install instructions that may need updates as AI tools evolve.

To add a new skill:

1. Create a new directory under `skills/` with a `SKILL.md` file
2. Add the skill to `omniskill-bundle/bundle.yaml`
3. Update the `mcp-server-index` skill if your skill introduces new MCP tool routing rules
4. Test with at least one AI platform before submitting a PR

---

## License

MIT -- see [LICENSE](LICENSE) for details.
