# Handoff Template

<!--
  This is a session handoff template for Godot projects.
  Fill in the placeholders below when creating a handoff document
  for a new session or worktree.
-->

# Session: <SESSION_ID>
# Branch: <BRANCH_NAME>
# Repo: <GITHUB_USER>/<REPO_NAME>
# CWD: <PROJECT_ROOT>

---

## What Was Done This Session

### Skills Installed
<!-- List any skills installed during this session -->
- `skill-name` (source) — description

### Files Changed
<!-- List files changed with brief explanation -->
1. `path/to/file.gd`
   - Description of change and reason

---

## Remaining Work

### Priority Order for Next Agent

**Phase 1: <DESCRIPTION>**
```
<commands or steps>
```

**Phase 2: <DESCRIPTION>**
```
<commands or steps>
```

---

## Key Architecture Notes

<!-- Project-specific architecture notes -->
- Target Godot version: <GODOT_VERSION>
- Project features: <FEATURES>
- Main scene: <MAIN_SCENE>

---

## How to Resume

From the project root:
```
cd "<PROJECT_ROOT>"
gh copilot suggest --target shell "<task description>"
```

Or with agent mode:
```
@agent "Godot helper" Read handoff.md and continue from Phase 1
```

---

## Acceptance Criteria

- [ ] Editor opens with zero resource format/version errors
- [ ] Zero GDScript parse errors in console
- [ ] All autoloads created successfully
- [ ] CI headless verify run passes
