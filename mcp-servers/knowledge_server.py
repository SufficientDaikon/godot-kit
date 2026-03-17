from __future__ import annotations

import json
from datetime import datetime, UTC
from difflib import SequenceMatcher
from pathlib import Path
from typing import Any

from fastmcp import FastMCP

# preload doc indexes if available
BASE_DIR = Path(__file__).resolve().parents[2]
GODOT_IDX_PATH = BASE_DIR / ".rag" / "godot.json"
GDSCRIPT_IDX_PATH = BASE_DIR / ".rag" / "gdscript.json"
GODOT_IDX = json.load(open(GODOT_IDX_PATH)) if GODOT_IDX_PATH.exists() else {
    "entries": []}
GDSCRIPT_IDX = json.load(open(GDSCRIPT_IDX_PATH)
                         ) if GDSCRIPT_IDX_PATH.exists() else {"entries": []}

mcp = FastMCP("kscript-knowledge", instructions=(
    "RAG-like local knowledge index for Godot/GDScript patterns and MCP usage. "
    "Use it to store, search, and retrieve reusable implementation guidance."
))

DATA_DIR = Path(__file__).resolve().parent / "knowledge_data"
INDEX_FILE = DATA_DIR / "index.json"


def _ensure() -> None:
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    if not INDEX_FILE.exists():
        INDEX_FILE.write_text(json.dumps(
            {"entries": []}, indent=2), encoding="utf-8")


def _load() -> dict[str, Any]:
    _ensure()
    return json.loads(INDEX_FILE.read_text(encoding="utf-8"))


def _save(data: dict[str, Any]) -> None:
    INDEX_FILE.write_text(json.dumps(
        data, indent=2, ensure_ascii=False), encoding="utf-8")


def _score(query: str, text: str) -> float:
    return SequenceMatcher(None, query.lower(), text.lower()).ratio()


@mcp.tool()
def add_entry(
    title: str,
    content: str,
    entry_type: str = "pattern",
    tags: list[str] | None = None,
    source: str = "",
    summary: str = "",
) -> dict:
    """Add a knowledge entry.

    Args:
        title: Entry title.
        content: Main content.
        entry_type: pattern|example|reference|rule|inspiration|mcp.
        tags: Keyword tags.
        source: URL or local path.
        summary: Optional short summary.
    """
    data = _load()
    entries = data["entries"]
    entry_id = len(entries) + 1
    item = {
        "id": entry_id,
        "title": title,
        "entry_type": entry_type,
        "tags": tags or [],
        "source": source,
        "summary": summary or content[:240],
        "content": content,
        "created_at": datetime.now(UTC).isoformat(),
    }
    entries.append(item)
    _save(data)
    return {"ok": True, "id": entry_id, "title": title}


@mcp.tool()
def search_entries(query: str, min_score: float = 0.25, limit: int = 10) -> dict:
    """Search entries with fuzzy matching."""
    data = _load()
    out = []
    for item in data["entries"]:
        hay = " ".join([
            item.get("title", ""),
            item.get("summary", ""),
            " ".join(item.get("tags", [])),
            item.get("content", "")[:1000],
        ])
        s = _score(query, hay)
        if s >= min_score:
            out.append({"score": round(s, 4), "item": item})
    out.sort(key=lambda x: x["score"], reverse=True)
    return {"query": query, "count": len(out), "results": out[: max(1, limit)]}


@mcp.tool()
def get_entry(entry_id: int) -> dict:
    """Get one entry by id."""
    data = _load()
    for item in data["entries"]:
        if item.get("id") == int(entry_id):
            return {"ok": True, "entry": item}
    return {"ok": False, "error": f"Entry {entry_id} not found"}


@mcp.tool()
def list_tags() -> dict:
    """List tags with counts."""
    data = _load()
    counts: dict[str, int] = {}
    for item in data["entries"]:
        for tag in item.get("tags", []):
            key = str(tag).strip().lower()
            if not key:
                continue
            counts[key] = counts.get(key, 0) + 1
    ranked = sorted(counts.items(), key=lambda kv: (-kv[1], kv[0]))
    return {"tags": [{"tag": k, "count": v} for k, v in ranked], "total": len(ranked)}


@mcp.tool()
def stats() -> dict:
    """Return basic index stats."""
    data = _load()
    by_type: dict[str, int] = {}
    for item in data["entries"]:
        t = str(item.get("entry_type", "unknown"))
        by_type[t] = by_type.get(t, 0) + 1
    return {
        "entries": len(data["entries"]),
        "types": by_type,
        "storage": str(INDEX_FILE),
    }


@mcp.tool()
def search_docs(query: str, max_results: int = 5) -> dict:
    """Search the prebuilt markdown indexes of Godot/GDScript docs."""
    hits = []
    for idx in (GODOT_IDX.get("entries", []), GDSCRIPT_IDX.get("entries", [])):
        for entry in idx:
            text = entry.get("text", "")
            if query.lower() in text.lower():
                hits.append(entry)
    hits = sorted(hits, key=lambda e: len(e.get("text", "")))
    if not hits:
        return {"query": query, "total": 0, "results": []}
    return {"query": query, "total": len(hits), "results": hits[:max_results]}


if __name__ == "__main__":
    mcp.run()
