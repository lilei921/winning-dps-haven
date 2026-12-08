"""已抽数指标清单：解析导入文件，并按环境/系统保存指标名称。"""

from __future__ import annotations

import csv
import io
import json
import os
import re
import tempfile
from datetime import datetime
from pathlib import Path
from typing import Any

IMPORTED_INDICATOR_FILENAME = "imported_indicators.json"
MAX_IMPORTED_NAMES = 5000
NAME_HEADERS = (
    "指标名称",
    "原子指标名称",
    "配置指标名称",
    "指标名",
    "名称",
    "indicator_name",
    "indicatorname",
    "name",
)


def _now() -> str:
    return datetime.now().strftime("%Y-%m-%d %H:%M:%S")


def _normalize_name(value: Any) -> str:
    text = str(value or "").replace("\ufeff", "")
    return re.sub(r"\s+", " ", text).strip()


def _normalize_header(value: Any) -> str:
    return re.sub(r"\s+", "", str(value or "")).lower()


def imported_list_path(space_root: str | Path) -> Path:
    return Path(space_root) / IMPORTED_INDICATOR_FILENAME


def _empty_payload() -> dict[str, Any]:
    return {"version": 1, "systems": {}}


def load_imported_payload(space_root: str | Path) -> dict[str, Any]:
    path = imported_list_path(space_root)
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return _empty_payload()
    if not isinstance(payload, dict):
        return _empty_payload()
    systems = payload.get("systems")
    if not isinstance(systems, dict):
        payload["systems"] = {}
    return payload


def _write_payload(space_root: str | Path, payload: dict[str, Any]) -> None:
    path = imported_list_path(space_root)
    path.parent.mkdir(parents=True, exist_ok=True)
    handle, temp_name = tempfile.mkstemp(prefix=path.name, suffix=".tmp", dir=str(path.parent))
    try:
        with os.fdopen(handle, "w", encoding="utf-8") as file:
            json.dump(payload, file, ensure_ascii=False, indent=2)
        os.replace(temp_name, path)
    except Exception:
        try:
            os.unlink(temp_name)
        except OSError:
            pass
        raise


def get_imported_list(space_root: str | Path, system: str) -> dict[str, Any]:
    payload = load_imported_payload(space_root)
    entry = (payload.get("systems") or {}).get(system) or {}
    items = [item for item in entry.get("items") or [] if isinstance(item, dict) and _normalize_name(item.get("name"))]
    return {
        "system": system,
        "items": items,
        "count": len(items),
        "filename": entry.get("filename", ""),
        "updated_at": entry.get("updated_at", ""),
    }


def _parse_csv_rows(data: bytes) -> list[list[str]]:
    for encoding in ("utf-8-sig", "gb18030"):
        try:
            text = data.decode(encoding)
            break
        except UnicodeDecodeError:
            continue
    else:
        raise ValueError("CSV 编码无法识别，请另存为 UTF-8 或 GBK")
    sample = text[:4096]
    try:
        dialect = csv.Sniffer().sniff(sample, delimiters=",\t;")
    except csv.Error:
        dialect = csv.excel
    return [list(row) for row in csv.reader(io.StringIO(text), dialect)]


def _parse_xlsx_rows(data: bytes) -> list[list[str]]:
    try:
        from openpyxl import load_workbook
    except ImportError as exc:  # pragma: no cover - 依赖缺失时给出明确提示
        raise ValueError("当前环境缺少 openpyxl，无法读取 Excel") from exc
    try:
        workbook = load_workbook(io.BytesIO(data), read_only=True, data_only=True)
    except Exception as exc:
        raise ValueError("Excel 文件无法解析，请确认文件未损坏并另存为 .xlsx") from exc
    try:
        sheet = workbook.active
        rows = []
        for row in sheet.iter_rows(values_only=True):
            rows.append(["" if value is None else str(value) for value in row])
        return rows
    finally:
        workbook.close()


def _rows_from_file(filename: str, data: bytes) -> list[list[str]]:
    suffix = Path(filename).suffix.lower()
    if suffix in {".xlsx", ".xlsm"}:
        return _parse_xlsx_rows(data)
    if suffix in {".xls"}:
        raise ValueError("暂不支持旧版 .xls，请另存为 .xlsx 后导入")
    return _parse_csv_rows(data)


def annotate_imported_items(
    items: list[dict[str, Any]],
    available_names: list[str],
    aliases: dict[str, str] | None = None,
    menu_names: dict[str, str] | None = None,
    menu_counts: dict[str, int] | None = None,
) -> dict[str, Any]:
    """给已保存的导入指标补充匹配到的原子指标名称。

    aliases 用于同一原子指标代码在不同画布重名的情况，优先展示已生成 ADS 的名称。
    """
    available: dict[str, str] = {}
    for name in available_names:
        normalized = _normalize_name(name)
        if normalized and normalized not in available:
            available[normalized] = normalized
    alias_map = {_normalize_name(key): value for key, value in (aliases or {}).items() if _normalize_name(key)}
    menu_map = {_normalize_name(key): value for key, value in (menu_names or {}).items() if _normalize_name(key)}
    menu_count_map = {_normalize_name(key): int(value) for key, value in (menu_counts or {}).items() if _normalize_name(key)}
    matched_count = 0
    annotated = []
    for item in items:
        normalized = _normalize_name(item.get("name"))
        matched_name = alias_map.get(normalized) or available.get(normalized, "")
        if matched_name:
            matched_count += 1
        annotated.append({
            **item,
            "matched_name": matched_name,
            "menu_name": menu_map.get(normalized, "") if matched_name else "",
            "menu_count": menu_count_map.get(normalized, 0) if matched_name else 0,
        })
    return {
        "items": annotated,
        "matched_count": matched_count,
        "unmatched_count": len(annotated) - matched_count,
    }


def parse_indicator_names(filename: str, data: bytes) -> dict[str, Any]:
    rows = _rows_from_file(filename, data)
    if not rows:
        raise ValueError("文件中没有数据")
    if len(rows) > 20000:
        raise ValueError("单次最多导入 20000 行")
    header_index = -1
    name_index = -1
    for candidate_index, row in enumerate(rows[:20]):
        normalized = [_normalize_header(cell) for cell in row]
        for candidate in NAME_HEADERS:
            target = _normalize_header(candidate)
            if target in normalized:
                header_index = candidate_index
                name_index = normalized.index(target)
                break
        if header_index >= 0:
            break
        for index, header in enumerate(normalized):
            if "指标名称" in header or header.endswith("名称"):
                header_index = candidate_index
                name_index = index
                break
        if header_index >= 0:
            break
    if header_index < 0:
        # 单列文件允许无表头，直接按指标名称读取。
        nonempty_counts = [sum(1 for cell in row if _normalize_name(cell)) for row in rows]
        if all(count <= 1 for count in nonempty_counts):
            header_index = -1
            name_index = 0
        else:
            raise ValueError("未找到“指标名称”列，请确认表头包含指标名称")
    data_rows = rows[header_index + 1 :] if header_index >= 0 else rows
    names: list[str] = []
    seen: set[str] = set()
    duplicates = 0
    for row in data_rows:
        if name_index >= len(row):
            continue
        name = _normalize_name(row[name_index])
        if not name:
            continue
        if name in seen:
            duplicates += 1
            continue
        seen.add(name)
        names.append(name)
    if not names:
        raise ValueError("未读取到指标名称，请检查名称列是否为空")
    if len(names) > MAX_IMPORTED_NAMES:
        raise ValueError(f"单次最多保存 {MAX_IMPORTED_NAMES} 个指标名称")
    return {
        "names": names,
        "unique_count": len(names),
        "duplicates": duplicates,
        "total_rows": len(data_rows),
    }


def import_indicator_names(space_root: str | Path, system: str, filename: str, parsed: dict[str, Any]) -> dict[str, Any]:
    payload = load_imported_payload(space_root)
    systems = payload.setdefault("systems", {})
    entry = systems.get(system) if isinstance(systems.get(system), dict) else {}
    items = [item for item in entry.get("items") or [] if isinstance(item, dict) and _normalize_name(item.get("name"))]
    by_name = {_normalize_name(item.get("name")): item for item in items}
    added = 0
    now = _now()
    for name in parsed.get("names") or []:
        normalized = _normalize_name(name)
        if not normalized:
            continue
        if normalized in by_name:
            continue
        item = {"name": normalized, "added_at": now}
        items.append(item)
        by_name[normalized] = item
        added += 1
    if len(items) > MAX_IMPORTED_NAMES:
        raise ValueError(f"保存后超过 {MAX_IMPORTED_NAMES} 个指标，请先删除部分指标")
    entry = {
        "filename": Path(str(filename or "")).name,
        "updated_at": now,
        "items": items,
    }
    systems[system] = entry
    payload["updated_at"] = now
    _write_payload(space_root, payload)
    return {
        "system": system,
        "items": items,
        "count": len(items),
        "filename": entry["filename"],
        "updated_at": now,
        "added": added,
        "duplicates": int(parsed.get("duplicates") or 0) + (int(parsed.get("unique_count") or 0) - added),
        "parsed_count": int(parsed.get("unique_count") or 0),
    }


def delete_indicator_names(space_root: str | Path, system: str, names: list[str] | None = None, clear: bool = False) -> dict[str, Any]:
    payload = load_imported_payload(space_root)
    systems = payload.setdefault("systems", {})
    entry = systems.get(system) if isinstance(systems.get(system), dict) else {}
    items = [item for item in entry.get("items") or [] if isinstance(item, dict) and _normalize_name(item.get("name"))]
    if clear:
        removed = len(items)
        items = []
    else:
        remove_names = {_normalize_name(name) for name in (names or []) if _normalize_name(name)}
        if not remove_names:
            raise ValueError("请选择要删除的指标")
        kept = []
        removed = 0
        for item in items:
            if _normalize_name(item.get("name")) in remove_names:
                removed += 1
            else:
                kept.append(item)
        items = kept
    now = _now()
    if items:
        entry = {
            "filename": entry.get("filename", ""),
            "updated_at": now,
            "items": items,
        }
        systems[system] = entry
    else:
        systems.pop(system, None)
    payload["updated_at"] = now
    _write_payload(space_root, payload)
    return {
        "system": system,
        "items": items,
        "count": len(items),
        "filename": entry.get("filename", "") if items else "",
        "updated_at": now,
        "removed": removed,
    }
