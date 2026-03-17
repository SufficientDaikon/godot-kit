from __future__ import annotations

from pathlib import Path
from fastmcp import FastMCP

mcp = FastMCP("editor-logs", instructions=(
    "Return lines appended to the project console/editor log file. "
    "Useful for diagnosing errors by tailing the editor/game output."
))

PROJECT_ROOT = Path(__file__).resolve().parents[2]
LOG_PATH = PROJECT_ROOT / "editor.log"


@mcp.tool()
def get_log(offset: int = 0) -> dict:
    """Return text written since ``offset`` and the new offset value."""
    if not LOG_PATH.exists():
        return {"text": "", "offset": 0}
    with open(LOG_PATH, "r", encoding="utf-8", errors="ignore") as f:
        f.seek(offset)
        data = f.read()
        return {"text": data, "offset": f.tell()}


@mcp.tool()
def clear_log() -> dict:
    """Erase the log file (for tests or fresh capture)."""
    try:
        LOG_PATH.write_text("", encoding="utf-8")
        return {"ok": True}
    except Exception as e:
        return {"ok": False, "error": str(e)}


if __name__ == "__main__":
    mcp.run()
