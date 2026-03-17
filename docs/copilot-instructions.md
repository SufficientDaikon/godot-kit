# GitHub Copilot Instructions for Godot Projects

## Project Overview

This is a **Godot 4.x** game project built with **GDScript**.

## Language & Engine

- All game logic is written in **GDScript** (Godot 4.x-stable).
- Use `snake_case` for variables, functions, and file names.
- All functions must declare **explicit return types** (e.g., `func get_health() -> int:`).
- All variables must use **static types** (e.g., `var speed: float = 200.0`).
- Use `@onready` for node references; never call `get_node()` inside `_process` or `_physics_process`.
- Prefer `get_node_or_null()` or `%UniqueNode` syntax over hardcoded paths.
- Add `##` docblock comments to all public APIs.

## Architecture

- **Singletons/** — Autoloaded global state nodes (`GameData`, `TurretData`, `EnemyData`, `SaveManager`).
- **addons/kore/** — Kore plugin: event bus (`Kore.emit`, `Kore.listen`), reactive store (`Kore.store`), object pool, taps.
- **Scenes/** — All game scenes organised by type (MainScenes, UIScenes, etc.).
- **Content/** — Data-driven `.tres` resource files.
- **tests/** — Headless GDScript test scripts (each exports `func run() -> bool:`).

## Kore Framework

- Use `Kore.emit(&"event_name", payload)` to fire events across systems.
- Use `Kore.listen("event_name", callback)` to subscribe.
- Use `Kore.store.set_state(&"key", value)` / `Kore.store.get_state(&"key")` for reactive state.
- Cross-system communication must use the Kore event bus; only use direct signals for parent-child relationships.

## Diagnostic Pattern

Use `_diag_guard` for runtime safety checks:

```gdscript
if not _diag_guard(node != null, &"MISSING_NODE", {"source": DIAG_SOURCE, "path": "MyNode"}):
    return
```

## Testing

- Run the headless suite: `godot --headless --script tests/run_tests.gd`
- Run the full gate: `pwsh tests/run_headless_gate.ps1`
- Register new tests in `tests/run_tests.gd`.

## Python Tooling

- Install deps: `pip install -r requirements.txt && pip install -e .`
- Use `python kscript.py` (or `kscript` if on PATH) for knowledge management.
- Lint Python with flake8 (configured in `.flake8`).
