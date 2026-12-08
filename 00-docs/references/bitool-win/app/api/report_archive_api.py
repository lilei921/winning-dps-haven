"""报表查询结果归档：保存某一次实时查询的完整结果，并支持再次打开。

存储位置：`runtime_data/env/<env>/report_archives/`
- `<id>.meta.json`：归档元数据（报表类型、环境、系统、区间、摘要、行数）；
- `<id>.report.json`：完整查询结果，用于归档记录再次打开；
- `<id>.csv`：明细导出，便于直接查看。
只读查询结果的持久化，不修改任何业务数据。
"""
from __future__ import annotations

import csv
import io
import json
import re
import uuid
from datetime import datetime
from pathlib import Path
from typing import Any

ARCHIVE_DIRNAME = "report_archives"
ARCHIVE_SCOPES = ("atomic", "canvas", "extracted", "reasonableness")
SYSTEM_KEY_ALIASES = {"运营决策": "operation", "质量指标": "quality", "绩效考核": "performance"}
ARCHIVE_ID_PATTERN = re.compile(r"^\d{8}-\d{6}-[a-z]+-[0-9a-f]{6}$")
MAX_ARCHIVE_REPORT_BYTES = 32 * 1024 * 1024


def archive_root(space: Any) -> Path:
    return Path(space.root) / ARCHIVE_DIRNAME


def _atomic_write(path: Path, data: bytes) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_name(f".{path.name}.{uuid.uuid4().hex}.tmp")
    try:
        temp.write_bytes(data)
        temp.replace(path)
    finally:
        if temp.exists():
            try:
                temp.unlink()
            except OSError:
                pass


def _normalize_scope(scope: Any) -> str:
    text = str(scope or "").strip().lower()
    if text not in ARCHIVE_SCOPES:
        raise ValueError(f"不支持的归档报表类型: {scope}")
    return text


def _normalize_system(system: Any) -> str:
    text = str(system or "").strip()
    return SYSTEM_KEY_ALIASES.get(text, text)


def _archive_id(scope: str) -> str:
    return f"{datetime.now().strftime('%Y%m%d-%H%M%S')}-{scope}-{uuid.uuid4().hex[:6]}"


def _summary_of(report: dict[str, Any]) -> dict[str, Any]:
    summary = report.get("summary")
    if not isinstance(summary, dict):
        return {}
    keys = ("total", "has_data", "zero", "rate", "nonzero", "nonzero_rate", "checked", "errors", "gray")
    return {key: summary.get(key) for key in keys if key in summary}


def _detail_status(item: dict[str, Any]) -> str:
    if str(item.get("error") or "").strip():
        return "查询失败"
    if "has_data" in item:
        return "有数据" if item.get("has_data") else "无数据"
    return str(item.get("status_text") or item.get("status") or "")


def _report_csv_bytes(report: dict[str, Any]) -> bytes:
    details = report.get("details")
    rows = details if isinstance(details, list) else []
    buffer = io.StringIO()
    writer = csv.writer(buffer)
    writer.writerow(
        ["菜单", "指标编码", "指标名称", "指标值", "状态", "说明", "是否补录", "原子指标数", "取值来源"]
    )
    for item in rows:
        if not isinstance(item, dict):
            continue
        writer.writerow(
            [
                str(item.get("menu_name") or item.get("folder_name") or ""),
                str(item.get("code") or ""),
                str(item.get("name") or ""),
                str(item.get("value") or ""),
                _detail_status(item),
                str(item.get("error") or item.get("reason") or ""),
                "是" if item.get("supplemental") else "否",
                str(item.get("atom_count") or ""),
                str(item.get("value_source") or ""),
            ]
        )
    return buffer.getvalue().encode("utf-8-sig")


def archive_report(
    space: Any,
    *,
    env_key: str,
    env_name: str,
    system: str,
    scope: str,
    start: str,
    end: str,
    report: dict[str, Any],
) -> dict[str, Any]:
    scope = _normalize_scope(scope)
    if not isinstance(report, dict):
        raise ValueError("归档内容必须是报表结果对象")
    encoded = json.dumps(report, ensure_ascii=False).encode("utf-8")
    if len(encoded) > MAX_ARCHIVE_REPORT_BYTES:
        raise ValueError(f"报表结果超过归档上限（{MAX_ARCHIVE_REPORT_BYTES // 1024 // 1024}MB）")
    archive_id = _archive_id(scope)
    meta = {
        "id": archive_id,
        "archived_at": datetime.now().isoformat(timespec="seconds"),
        "env_key": str(env_key or ""),
        "env_name": str(env_name or ""),
        "system": _normalize_system(system),
        "scope": scope,
        "start": str(start or ""),
        "end": str(end or ""),
        "row_count": len(report.get("details") or []) if isinstance(report.get("details"), list) else 0,
        "canvas_count": int((report.get("scope") or {}).get("canvas_count") or 0)
        if isinstance(report.get("scope"), dict)
        else 0,
        "summary": _summary_of(report),
    }
    root = archive_root(space)
    root.mkdir(parents=True, exist_ok=True)
    _atomic_write(root / f"{archive_id}.meta.json", json.dumps(meta, ensure_ascii=False, indent=2).encode("utf-8"))
    _atomic_write(root / f"{archive_id}.report.json", encoded)
    _atomic_write(root / f"{archive_id}.csv", _report_csv_bytes(report))
    return meta


def list_archives(space: Any, *, env_key: str = "", system: str = "", scope: str = "") -> list[dict[str, Any]]:
    root = archive_root(space)
    if not root.is_dir():
        return []
    wanted_system = _normalize_system(system)
    wanted_scope = str(scope or "").strip().lower()
    items: list[dict[str, Any]] = []
    for path in root.glob("*.meta.json"):
        try:
            meta = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        if not isinstance(meta, dict):
            continue
        if env_key and str(meta.get("env_key") or "") != env_key:
            continue
        if wanted_system and str(meta.get("system") or "") != wanted_system:
            continue
        if wanted_scope and str(meta.get("scope") or "") != wanted_scope:
            continue
        items.append(meta)
    items.sort(key=lambda item: str(item.get("archived_at") or ""), reverse=True)
    return items


def _archive_paths(space: Any, archive_id: str) -> tuple[Path, Path, Path]:
    archive_id = str(archive_id or "").strip()
    if not ARCHIVE_ID_PATTERN.fullmatch(archive_id):
        raise ValueError("归档编号不合法")
    root = archive_root(space)
    return (
        root / f"{archive_id}.meta.json",
        root / f"{archive_id}.report.json",
        root / f"{archive_id}.csv",
    )


def load_archive(space: Any, archive_id: str) -> dict[str, Any]:
    meta_path, report_path, _csv_path = _archive_paths(space, archive_id)
    if not meta_path.is_file() or not report_path.is_file():
        raise FileNotFoundError(f"归档不存在: {archive_id}")
    meta = json.loads(meta_path.read_text(encoding="utf-8"))
    report = json.loads(report_path.read_text(encoding="utf-8"))
    return {"meta": meta, "report": report}


def archive_file(space: Any, archive_id: str, fmt: str) -> tuple[Path, str]:
    meta_path, report_path, csv_path = _archive_paths(space, archive_id)
    if fmt == "csv":
        return csv_path, "text/csv; charset=utf-8"
    if fmt == "json":
        return report_path, "application/json; charset=utf-8"
    raise ValueError(f"不支持的下载格式: {fmt}")
