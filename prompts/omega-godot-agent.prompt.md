---
mode: agent
description: Use the Omega Godot expert stack with MCP routing and runtime-first validation.
---

Use `omega-gdscript-expert` + `mcp-server-index` for this task.

Requirements:

- Discover tools/MCP routes and open team requests first.
- Build a short wireframe first (affected scenes/nodes/signals/contracts).
- Translate task into intent -> context -> pain points -> solution before coding.
- Enforce backward compatibility and smallest-safe-patch strategy.
- Route tools via MCP dispatch rules:
  - `gopeak` for runtime/scene/debug/LSP/DAP
  - `context7` for docs certainty
  - `godot-asset-library` before custom addon implementation
  - `kscript-knowledge` to store reusable fixes
- Use a RAG index tool for repo context lookup when task scope is broad.
- Run a self-evaluation loop and revise if any category is below 4/5.
- Provide runtime verification steps/results.

Task:
{{input}}
