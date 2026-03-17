# AGENTS.md — Instructions for AI Coding Agents

This file provides guidance for AI agents (GitHub Copilot, Codex, Claude, etc.) working in this repository.

## Project Summary

This is a **Godot 4.x** game project. Game logic is written entirely in **GDScript**. Python is used for developer tooling only.

## Repository Layout

| Path | Purpose |
|---|---|
| `Scenes/` | All game scenes and their attached GDScript files |
| `Singletons/` | Autoloaded global state (`GameData`, `TurretData`, `EnemyData`, `SaveManager`) |
| `addons/kore/` | Kore framework plugin (event bus, reactive store, object pool, taps) |
| `Content/` | Data-driven `.tres` resource files |
| `Assets/` | Art, audio, fonts, and UI resources |
| `tests/` | Headless GDScript test scripts |
| `tools/` | Developer utility scripts (pre-commit, QA gates) |
| `skills/` | Reusable agent skill packs |
| `scripts/` | Helper scripts (log redirect, etc.) |

## GDScript Conventions

1. **Static typing everywhere** — every variable and function parameter must carry an explicit type annotation.
2. **Return types required** — all functions must declare `-> ReturnType`.
3. **`snake_case`** for variables, functions, signals, and file names.
4. **`@onready`** for node references declared at class level.
5. **`get_node_or_null()`** instead of bare `get_node()` for optional nodes; never call either inside `_process` / `_physics_process`.
6. **`##` docblocks** for every public method and exported variable.
7. **Diagnostic guards** — use `_diag_guard(condition, &"ERROR_CODE", metadata)` for runtime safety (see `Scenes/MainScenes/GameScene.gd` for examples).

## Kore Event Bus

- Emit: `Kore.emit(&"event_name", {payload_dict})`
- Listen: `Kore.listen("event_name", func(payload): ...)`
- State: `Kore.store.set_state(&"key", value)` / `Kore.store.get_state(&"key")`
- Use the bus for **cross-system** communication; use Godot signals only for **parent-child** relationships.

## How to Build & Test

```bash
# Headless tests (requires Godot on PATH)
godot --headless --script tests/run_tests.gd

# Full QA gate (PowerShell)
pwsh tests/run_headless_gate.ps1

# Static checks
pwsh tools/qa/gate_static_checks.ps1
```

## Python Tooling

```bash
pip install -r requirements.txt
pip install -e .
python kscript.py list          # show knowledge entries
python kscript.py search --query "..." # search entries
```

Lint: `flake8` (config in `.flake8`).

## Making Changes

1. Follow the GDScript conventions above.
2. Register any new headless tests in `tests/run_tests.gd`.
3. Run `pwsh tests/run_headless_gate.ps1` before committing.
4. The pre-commit hook (`.git/hooks/pre-commit`) handles UID sync and GDScript formatting automatically.
5. Document new public APIs with `##` comments or in `/docs`.

## GitHub Authentication

Configure your repository URL and authentication as needed for your project. Agents operating via GitHub Actions or the GitHub Copilot Coding Agent environment are authenticated automatically through the `GITHUB_TOKEN` provided by the Actions runner.
