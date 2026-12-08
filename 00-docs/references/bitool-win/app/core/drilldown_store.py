from __future__ import annotations

import hashlib
import json
import os
import re
import tempfile
from datetime import datetime
from pathlib import Path

from app.infra.write_guard import WriteGuard
from typing import Any, Iterable


DRILLDOWN_STORE_DIRNAME = "drilldown_sql"
STATUS_NOT_GENERATED = "not_generated"
STATUS_GENERATED = "generated"
STATUS_SAVED = "saved"
STATUS_LABELS = {
    STATUS_NOT_GENERATED: "未生成",
    STATUS_GENERATED: "已生成",
    STATUS_SAVED: "已更新到系统",
}
_INVALID_PATH_CHARS = re.compile(r"[\\/:*?\"<>|]")


def _now() -> str:
    return datetime.now().isoformat(timespec="seconds")


def drilldown_store_root(environment_root: str | Path) -> Path:
    return Path(environment_root) / DRILLDOWN_STORE_DIRNAME


def sanitize_path_segment(value: str, fallback: str = "default", max_length: int = 60) -> str:
    text = _INVALID_PATH_CHARS.sub("_", str(value or "").strip())
    text = text.strip(" .")
    return text[:max_length] or fallback


def folder_segment(folder_name: str) -> str:
    """画布名可能很长或含非法字符，用截断名 + 名称哈希保证稳定且不冲突。"""
    text = str(folder_name or "").strip()
    digest = hashlib.sha1(text.encode("utf-8")).hexdigest()[:8] if text else "empty"
    return f"{sanitize_path_segment(text, 'canvas')}-{digest}"


def entry_directory(environment_root: str | Path, system: str, folder_name: str) -> Path:
    return drilldown_store_root(environment_root) / sanitize_path_segment(system, "system") / folder_segment(folder_name)


def entry_path(environment_root: str | Path, system: str, folder_name: str, indicator_code: str) -> Path:
    return entry_directory(environment_root, system, folder_name) / f"{sanitize_path_segment(indicator_code, 'indicator')}.json"


def sql_digest(sql: str) -> str:
    return hashlib.sha256(str(sql or "").replace("\r\n", "\n").strip().encode("utf-8")).hexdigest()


def entry_status(entry: dict[str, Any] | None) -> str:
    if not entry:
        return STATUS_NOT_GENERATED
    sql = str(entry.get("sql") or "").strip()
    if not sql:
        return STATUS_NOT_GENERATED
    saved_digest = str(entry.get("saved_sql_sha256") or "")
    if saved_digest and saved_digest == str(entry.get("sql_sha256") or sql_digest(sql)):
        return STATUS_SAVED
    return STATUS_GENERATED


def public_entry(entry: dict[str, Any] | None) -> dict[str, Any]:
    status = entry_status(entry)
    data = dict(entry or {})
    data["status"] = status
    data["status_label"] = STATUS_LABELS[status]
    return data


def _read_json(path: Path) -> dict[str, Any] | None:
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None
    return payload if isinstance(payload, dict) else None


def _write_json(path: Path, data: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    descriptor, temporary_name = tempfile.mkstemp(prefix=f".{path.name}.", suffix=".tmp", dir=path.parent)
    temporary = Path(temporary_name)
    try:
        with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
            json.dump(data, handle, ensure_ascii=False, indent=2)
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temporary, path)
    finally:
        try:
            temporary.unlink()
        except FileNotFoundError:
            pass


def read_entry(environment_root: str | Path, system: str, folder_name: str, indicator_code: str) -> dict[str, Any] | None:
    if not str(indicator_code or "").strip() or not str(folder_name or "").strip():
        return None
    path = entry_path(environment_root, system, folder_name, indicator_code)
    entry = _read_json(path)
    if not entry:
        return None
    entry.setdefault("indicator_code", str(indicator_code))
    return public_entry(entry)


def save_generated(
    environment_root: str | Path,
    *,
    system: str,
    folder_name: str,
    indicator_code: str,
    sql: str,
    indicator_name: str = "",
    fact_table: str = "",
) -> dict[str, Any]:
    """记录一次本地生成。保留历史保存标记，由 sql 指纹判定是否已同步。"""
    path = entry_path(environment_root, system, folder_name, indicator_code)
    existing = _read_json(path) or {}
    sql_text = str(sql or "").strip()
    entry = {
        "indicator_code": str(indicator_code or "").strip(),
        "indicator_name": str(indicator_name or existing.get("indicator_name") or "").strip(),
        "folder_name": str(folder_name or "").strip(),
        "system": str(system or "").strip(),
        "fact_table": str(fact_table or existing.get("fact_table") or "").strip(),
        "sql": sql_text,
        "sql_sha256": sql_digest(sql_text),
        "generated_at": _now(),
        "first_generated_at": str(existing.get("first_generated_at") or existing.get("generated_at") or _now()),
        "saved_at": str(existing.get("saved_at") or ""),
        "saved_sql_sha256": str(existing.get("saved_sql_sha256") or ""),
        "saved_target": str(existing.get("saved_target") or ""),
    }
    with WriteGuard([environment_root]).transaction([path], label="drilldown-save"):
        _write_json(path, entry)
    return public_entry(entry)


def mark_saved(
    environment_root: str | Path,
    *,
    system: str,
    folder_name: str,
    indicator_code: str,
    sql: str = "",
    indicator_name: str = "",
    fact_table: str = "",
    saved_target: str = "",
) -> dict[str, Any]:
    """记录一次已同步到系统。没有本地生成记录时用本次保存的 SQL 补建。"""
    path = entry_path(environment_root, system, folder_name, indicator_code)
    existing = _read_json(path) or {}
    sql_text = str(sql or existing.get("sql") or "").strip()
    entry = {
        "indicator_code": str(indicator_code or "").strip(),
        "indicator_name": str(indicator_name or existing.get("indicator_name") or "").strip(),
        "folder_name": str(folder_name or "").strip(),
        "system": str(system or "").strip(),
        "fact_table": str(fact_table or existing.get("fact_table") or "").strip(),
        "sql": sql_text,
        "sql_sha256": sql_digest(sql_text),
        "generated_at": str(existing.get("generated_at") or _now()),
        "first_generated_at": str(existing.get("first_generated_at") or existing.get("generated_at") or _now()),
        "saved_at": _now(),
        "saved_sql_sha256": sql_digest(sql_text),
        "saved_target": str(saved_target or existing.get("saved_target") or "").strip(),
    }
    _write_json(path, entry)
    return public_entry(entry)


def folder_status_map(environment_root: str | Path, system: str, folder_name: str) -> dict[str, dict[str, Any]]:
    """返回当前画布每个原子指标的下钻状态摘要，供列表页直接渲染。"""
    directory = entry_directory(environment_root, system, folder_name)
    result: dict[str, dict[str, Any]] = {}
    if not directory.is_dir():
        return result
    for path in sorted(directory.glob("*.json")):
        if path.name.startswith("."):
            continue
        entry = _read_json(path)
        if not entry:
            continue
        code = str(entry.get("indicator_code") or path.stem).strip()
        if not code:
            continue
        public = public_entry(entry)
        result[code] = {
            "status": public["status"],
            "status_label": public["status_label"],
            "generated_at": str(public.get("generated_at") or ""),
            "saved_at": str(public.get("saved_at") or ""),
            "fact_table": str(public.get("fact_table") or ""),
        }
    return result


def build_sql_bundle(entries: Iterable[dict[str, Any]], folder_name: str = "") -> str:
    """把多个指标的下钻 SQL 拼成一份可直接执行的 .sql 文件内容。"""
    blocks: list[str] = ["\n".join(
        line
        for line in (
            "-- 下钻明细查询SQL",
            f"-- 画布：{folder_name}" if folder_name else "",
            f"-- 导出时间：{_now()}",
        )
        if line
    )]
    for entry in entries:
        code = str(entry.get("indicator_code") or "").strip()
        name = str(entry.get("indicator_name") or "").strip()
        status = str(entry.get("status") or "")
        if status not in STATUS_LABELS:
            status = entry_status(entry)
        status_label = STATUS_LABELS[status]
        blocks.append("")
        blocks.append(f"-- ===== {code} {name}（{status_label}）=====")
        blocks.append(str(entry.get("sql") or "").rstrip().rstrip(";") + ";")
    return "\n".join(blocks).strip() + "\n"
