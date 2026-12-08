"""Locate a DataFactory source_sql markdown file for an HDW table."""

from __future__ import annotations

from functools import lru_cache
from pathlib import Path


@lru_cache(maxsize=256)
def _find_cached(root: str, hdw_table: str) -> str:
    base = Path(root) / "datafactory_old_job"
    if not base.exists():
        return ""
    table = hdw_table.upper()
    direct = sorted(base.glob(f"*{table}*.md")) + sorted(base.glob(f"*{table.lower()}*.md"))
    for path in direct:
        if path.is_file():
            return path.read_text(encoding="utf-8", errors="ignore")
    for path in sorted(base.rglob("*.md")):
        try:
            text = path.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        if table in text.upper():
            return text
    return ""


def find_source_sql_text(source_sql_dir: str, hdw_table: str) -> str:
    if not source_sql_dir or not hdw_table:
        return ""
    return _find_cached(str(Path(source_sql_dir).resolve()), hdw_table.upper())
