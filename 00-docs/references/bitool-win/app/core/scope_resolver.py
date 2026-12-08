from __future__ import annotations

import csv
import json
import re
from pathlib import Path
from typing import Any

from .project_paths import resolve_project_path
from .sql_files import index_sql_files


INDICATOR_TOKEN_PATTERN = re.compile(r"(?<![A-Za-z0-9_])([A-Za-z][A-Za-z0-9]+(?:_[A-Za-z0-9]+)?)(?![A-Za-z0-9_])")


def read_csv_rows(path: Path) -> list[dict[str, Any]]:
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle))


def read_json_rows(path: Path) -> list[dict[str, Any]]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if isinstance(data, list):
        return data
    if isinstance(data, dict):
        for key in ("画布指标明细", "原子指标清单", "展开明细", "rows", "data", "records", "indicators"):
            rows = data.get(key)
            if isinstance(rows, list):
                return rows
    return []


def read_rows(path: str | Path | None, project_root: str | Path | None = None) -> list[dict[str, Any]]:
    if not path:
        return []
    actual = resolve_project_path(path, project_root)
    if not actual.exists():
        return []
    if actual.suffix.lower() == ".csv":
        return read_csv_rows(actual)
    if actual.suffix.lower() == ".json":
        return read_json_rows(actual)
    raise ValueError(f"仅支持 CSV/JSON 输入: {actual}")


def first_non_empty(row: dict[str, Any], keys: tuple[str, ...]) -> str:
    for key in keys:
        value = row.get(key)
        if value is not None and str(value).strip():
            return str(value).strip()
    return ""


def extract_formula_refs(formula: str) -> list[str]:
    refs = []
    for match in INDICATOR_TOKEN_PATTERN.finditer(str(formula or "")):
        token = match.group(1)
        if token not in refs:
            refs.append(token)
    return refs


def unique(values) -> list[str]:
    seen = []
    for value in values:
        text = str(value or "").strip()
        if text and text not in seen:
            seen.append(text)
    return seen


def row_to_indicator(row: dict[str, Any]) -> dict[str, str]:
    return {
        "canvas_id": first_non_empty(row, ("画布ID", "canvas_id", "canvasId", "report_id", "screen_id")),
        "canvas_name": first_non_empty(row, ("画布名称", "canvas_name", "canvasName", "report_name", "screen_name")),
        "code": first_non_empty(row, ("指标代码", "配置指标代码", "indicator_code", "indicatorCode", "code")),
        "name": first_non_empty(row, ("指标名称", "配置指标名称", "indicator_name", "indicatorName", "name")),
        "formula": first_non_empty(row, ("指标公式", "配置指标公式", "formula", "expression", "caliber")),
    }


def load_definitions(path: str | Path | None, project_root: str | Path | None = None) -> dict[str, dict[str, str]]:
    definitions = {}
    for row in read_rows(path, project_root=project_root):
        item = row_to_indicator(row)
        if item["code"]:
            definitions[item["code"]] = item
    return definitions


def load_expansion(path: str | Path | None, project_root: str | Path | None = None) -> dict[str, list[dict[str, str]]]:
    expansion: dict[str, list[dict[str, str]]] = {}
    for row in read_rows(path, project_root=project_root):
        config_code = first_non_empty(row, ("配置指标代码", "父指标代码", "indicator_code", "parent_code", "config_code"))
        atomic_code = first_non_empty(row, ("原子指标代码", "来源指标代码", "source_indicator_code", "atomic_code"))
        if not config_code or not atomic_code:
            continue
        expansion.setdefault(config_code, []).append(
            {
                "code": atomic_code,
                "name": first_non_empty(row, ("原子指标名称", "来源指标名称", "source_indicator_name", "atomic_name")),
            }
        )
    return expansion


def expand_atomic_codes(code: str, definitions: dict[str, dict[str, str]], expansion: dict[str, list[dict[str, str]]], visiting=None) -> list[dict[str, str]]:
    visiting = set(visiting or set())
    if code in visiting:
        return []
    visiting.add(code)
    if expansion.get(code):
        return expansion[code]
    formula = definitions.get(code, {}).get("formula", "")
    refs = extract_formula_refs(formula)
    if not refs:
        return [{"code": code, "name": definitions.get(code, {}).get("name", "")}]
    atoms: list[dict[str, str]] = []
    for ref in refs:
        atoms.extend(expand_atomic_codes(ref, definitions, expansion, visiting))
    deduped = []
    seen = set()
    for item in atoms:
        if item["code"] not in seen:
            deduped.append(item)
            seen.add(item["code"])
    return deduped


def resolve_scope(request: dict[str, Any], project_root: str | Path | None = None) -> dict[str, Any]:
    mode = str(request.get("mode") or "canvas")
    canvas_rows = [row_to_indicator(row) for row in read_rows(request.get("canvas_indicators_path"), project_root=project_root)]
    definitions = load_definitions(request.get("indicator_definitions_path"), project_root=project_root)
    expansion = load_expansion(request.get("atomic_expansion_path"), project_root=project_root)
    sql_index = index_sql_files(request.get("sql_dir") or "", project_root=project_root)

    if mode == "canvas":
        canvas_id = str(request.get("canvas_id") or "").strip()
        canvas_name = str(request.get("canvas_name") or "").strip()
        selected = [
            row
            for row in canvas_rows
            if (canvas_id and row["canvas_id"] == canvas_id) or (canvas_name and row["canvas_name"] == canvas_name)
        ]
    elif mode == "single_indicator":
        indicator_code = str(request.get("indicator_code") or "").strip()
        selected = [row for row in canvas_rows if row["code"] == indicator_code]
        if not selected and indicator_code:
            item = definitions.get(indicator_code) or {"code": indicator_code, "name": "", "formula": ""}
            selected = [{"canvas_id": "", "canvas_name": "", **item}]
    elif mode == "selected_indicators":
        requested_codes = set(unique(request.get("indicator_codes") or []))
        selected = [row for row in canvas_rows if row["code"] in requested_codes]
    else:
        raise ValueError(f"不支持的校验范围模式: {mode}")

    configured = []
    atomic_items: list[dict[str, str]] = []
    for row in selected:
        if not row["code"]:
            continue
        definition = definitions.get(row["code"], {})
        item = {**row}
        if not item.get("formula"):
            item["formula"] = definition.get("formula", "")
        if not item.get("name"):
            item["name"] = definition.get("name", "")
        configured.append(item)
        atomic_items.extend(expand_atomic_codes(item["code"], definitions | {item["code"]: item}, expansion))

    deduped_atomic = []
    seen_atomic = set()
    for item in atomic_items:
        if item["code"] and item["code"] not in seen_atomic:
            deduped_atomic.append(item)
            seen_atomic.add(item["code"])

    canvas = {
        "id": selected[0]["canvas_id"] if selected else str(request.get("canvas_id") or ""),
        "name": selected[0]["canvas_name"] if selected else str(request.get("canvas_name") or ""),
    }
    return {
        "mode": mode,
        "canvas": canvas,
        "configured_indicators": configured,
        "atomic_indicators": deduped_atomic,
        "atomic_codes": [item["code"] for item in deduped_atomic],
        "missing_sql_codes": [item["code"] for item in deduped_atomic if item["code"] not in sql_index],
        "sql_count": len(sql_index),
    }
