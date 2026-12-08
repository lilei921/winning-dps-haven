from __future__ import annotations

import re
from dataclasses import dataclass, field
from pathlib import Path

from .project_paths import resolve_project_path


LAYER_NAMES = ("ADS", "DWS", "HDW", "ODS")
INDICATOR_CODE_PATTERN = re.compile(r"([A-Z]{2,}\d{6,}(?:_[A-Za-z0-9]+)?)")
LAYER_PATTERN = re.compile(
    r"^--\s*=+\s*(ADS|DWS|HDW|ODS)(?:/源端)?\s*层计算 SQL\s*=+\s*$",
    re.IGNORECASE | re.MULTILINE,
)


@dataclass(frozen=True)
class LayerSql:
    indicator_code: str
    path: Path
    layers: dict[str, str] = field(default_factory=dict)


def strip_markdown_fences(text: str) -> str:
    text = re.sub(r"^```(?:sql)?\s*$", "", text, flags=re.IGNORECASE | re.MULTILINE)
    return re.sub(r"^```\s*$", "", text, flags=re.MULTILINE)


def cleanup_sql_chunk(chunk: str) -> str:
    lines = []
    for line in chunk.splitlines():
        stripped = line.strip()
        if not stripped:
            lines.append(line)
            continue
        if stripped.startswith("--"):
            continue
        if stripped.startswith("#"):
            continue
        lines.append(line)
    sql = "\n".join(lines).strip()
    if not sql:
        return ""
    return sql.rstrip(";").strip() + ";"


def split_layer_sql(text: str) -> dict[str, str]:
    text = strip_markdown_fences(text)
    matches = list(LAYER_PATTERN.finditer(text))
    layers: dict[str, str] = {}
    for idx, match in enumerate(matches):
        layer = match.group(1).upper()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(text)
        sql = cleanup_sql_chunk(text[match.start() : end])
        if sql:
            layers[layer] = sql
    return layers


def indicator_code_from_path(path: Path, text: str = "") -> str:
    stem = re.sub(r"_(?:four_end_sql|layer_sql|sql)$", "", path.stem, flags=re.IGNORECASE)
    match = INDICATOR_CODE_PATTERN.search(stem)
    if match:
        return match.group(1)
    match = INDICATOR_CODE_PATTERN.search(text[:500])
    return match.group(1) if match else ""


def index_sql_files(sql_dir: str | Path, project_root: str | Path | None = None) -> dict[str, LayerSql]:
    root = resolve_project_path(sql_dir, project_root)
    if not root.exists():
        return {}
    result: dict[str, LayerSql] = {}
    for path in sorted(root.rglob("*")):
        if not path.is_file() or path.suffix.lower() not in {".md", ".sql", ".txt"}:
            continue
        text = path.read_text(encoding="utf-8", errors="ignore")
        code = indicator_code_from_path(path, text)
        if not code:
            continue
        layers = split_layer_sql(text)
        if not layers:
            continue
        result[code] = LayerSql(indicator_code=code, path=path, layers=layers)
    return result
