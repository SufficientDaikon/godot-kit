from __future__ import annotations

import io
import zipfile
from pathlib import Path
from typing import Optional

import httpx
from fastmcp import FastMCP

mcp = FastMCP("godot-asset-library", instructions=(
    "Search and retrieve assets from Godot Asset Library API. "
    "Prefer featured/community assets compatible with requested Godot version."
))

API_BASE = "https://godotengine.org/asset-library/api"
PROJECT_ROOT = Path(__file__).resolve().parents[2]


@mcp.tool()
async def get_categories(asset_type: str = "any") -> dict:
    """Return Asset Library categories.

    Args:
        asset_type: any|addon|project
    """
    params = {"type": asset_type}
    async with httpx.AsyncClient(timeout=30) as client:
        r = await client.get(f"{API_BASE}/configure", params=params)
        r.raise_for_status()
        data = r.json()
    return {"categories": data.get("categories", [])}


@mcp.tool()
async def search_assets(
    query: str,
    godot_version: str = "4.2",
    support: str = "featured+community",
    asset_type: str = "any",
    category: Optional[int] = None,
    max_results: int = 20,
    sort: str = "updated",
) -> dict:
    """Search assets in Godot Asset Library.

    Args:
        query: Text query.
        godot_version: Godot version filter, e.g. 4.2 or 4.3.
        support: featured|community|testing or joined by +.
        asset_type: any|addon|project.
        category: optional category id.
        max_results: 1..500.
        sort: rating|cost|name|updated.
    """
    params = {
        "filter": query,
        "godot_version": godot_version,
        "support": support,
        "type": asset_type,
        "max_results": max(1, min(max_results, 500)),
        "sort": sort,
    }
    if category is not None:
        params["category"] = int(category)

    async with httpx.AsyncClient(timeout=30) as client:
        r = await client.get(f"{API_BASE}/asset", params=params)
        r.raise_for_status()
        data = r.json()

    return {
        "total_items": data.get("total_items", 0),
        "page": data.get("page", 0),
        "pages": data.get("pages", 0),
        "result": data.get("result", []),
    }


@mcp.tool()
async def get_asset(asset_id: int) -> dict:
    """Get full details for one asset id."""
    async with httpx.AsyncClient(timeout=30) as client:
        r = await client.get(f"{API_BASE}/asset/{int(asset_id)}")
        r.raise_for_status()
        data = r.json()
    return data


@mcp.tool()
async def download_asset_zip(asset_id: int, target_dir: str = "addons") -> dict:
    """Download and extract an asset zip into the project.

    Args:
        asset_id: Asset id from search.
        target_dir: Relative dir under project root to extract to.
    """
    asset = await get_asset(asset_id)
    download_url = asset.get("download_url")
    if not download_url:
        return {"ok": False, "error": "Asset has no download_url"}

    output_dir = (PROJECT_ROOT / target_dir).resolve()
    output_dir.mkdir(parents=True, exist_ok=True)

    async with httpx.AsyncClient(timeout=60, follow_redirects=True) as client:
        r = await client.get(download_url)
        r.raise_for_status()
        content = r.content

    extracted = []
    with zipfile.ZipFile(io.BytesIO(content)) as zf:
        for member in zf.infolist():
            zf.extract(member, output_dir)
            extracted.append(member.filename)

    return {
        "ok": True,
        "asset_id": asset_id,
        "title": asset.get("title"),
        "download_url": download_url,
        "output_dir": str(output_dir),
        "files_extracted": len(extracted),
        "sample_files": extracted[:30],
    }


if __name__ == "__main__":
    mcp.run()
