from __future__ import annotations

import argparse
import base64
import csv
import hashlib
import inspect
import json
import mimetypes
import os
import re
import subprocess
import sys
import tempfile
import threading
import time
import traceback
import uuid
import zipfile
from concurrent.futures import ThreadPoolExecutor, as_completed
from contextlib import contextmanager
from dataclasses import replace
from datetime import datetime
from decimal import Decimal, InvalidOperation
from functools import lru_cache
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
import urllib.request
from urllib.parse import parse_qs, quote, unquote, urlparse

from .application.alert_service import AlertService
from .application.readiness_service import ReadinessService
from .engine.generator.adapter import GeneratorRequest, LegacyGeneratorAdapter
from .application.case_actions import record_case_action
from .api.alerts_api import handle_alerts_get
from .api.audit_api import handle_audit_get
from .api.schedules_api import handle_schedules_get, handle_schedules_post
from .api.jobs_api import handle_jobs_get
from .api.profile_api import handle_profile_get
from .api.reports_api import build_live_output_rate_report, build_output_rate_report, load_live_indicators
from .api.report_archive_api import (
    MAX_ARCHIVE_REPORT_BYTES,
    archive_file,
    archive_report,
    list_archives,
    load_archive,
)
from .api.extracted_list_api import (
    annotate_imported_items,
    delete_indicator_names,
    get_imported_list,
    import_indicator_names,
    parse_indicator_names,
)
from .api.reasonableness_api import build_reasonableness_report, load_parent_formulas, load_rules
from .api.reasonableness_rules_api import create_rule, list_rules, load_business_rules, load_catalog, merge_business_rules, update_rule
from .infra.case_store import CaseStore
from .infra.audit_log import AuditLog
from .infra.auth import AuthConfig
from .infra.version import build_info
from .infra.scheduler import ScheduleStore
from .infra.job_queue import JobQueue, JobWorker
from .api.case_api import (
    handle_case_get,
    handle_case_approval_post,
    handle_case_delivery_post,
    handle_case_assistant_post,
    handle_cases_export,
    handle_case_package_download,
    handle_case_readiness_post,
    handle_index_rebuild,
    handle_index_summary,
    handle_issue_get,
    handle_issue_post,
)
from .core.canvas_dependencies import (
    MAX_DEPENDENCY_CSV_ROWS,
    build_canvas_dependencies,
    dependency_rows_to_xlsx,
    filter_dependency_rows,
)
from .core.canvas_summary import build_canvas_value_summary
from .core.canvas_parser import CANVAS_METADATA_FILENAME, refresh_system_canvas_menu, reparse_system_canvases
from .core.datasource_config import (
    COMBINED_HDW_ODS_KEY,
    DATAFACTORY_KEY,
    DataSourceEntry,
    load_config,
    normalize_sources,
    validate_config,
)
from .core.db_client import connect_data_source
from .core.environment_config import (
    copy_environment_profile,
    delete_environment_profile,
    load_environment_config,
    rename_environment_profile,
    save_active_datasource_config,
    save_active_script_source_config,
    set_active_profile,
)
from .core.para_cal_api import fetch_para_cal_values
from .core.indicator_list import (
    fetch_platform_drilldown_status,
    maintained_drilldown_codes,
    platform_confirmed_drilldown_codes,
    INDICATOR_LIST_CACHE_FILENAME,
    indicator_list_page,
    load_indicator_list_cache,
    refresh_indicator_list_cache,
)
from .core.layer_executor import (
    DWS_DRILLDOWN_ROW_LIMIT,
    build_dws_drilldown_sql,
    dws_drilldown_record_join_plan,
    dws_drilldown_reconciliation,
    is_drilldown_time_field,
    query_table_column_comments_for_layer,
    query_table_columns_for_layer,
    query_rows_with_columns_for_layer,
    remaining_placeholders,
    run_layer_checks,
    substitute_params,
    table_schema_and_name,
)
from .core.drilldown_store import (
    STATUS_LABELS as DRILLDOWN_STATUS_LABELS,
    STATUS_NOT_GENERATED,
    build_sql_bundle,
    folder_status_map,
    mark_saved as mark_drilldown_saved,
    read_entry as read_drilldown_entry,
    save_generated as save_drilldown_generated,
)
from .core.quality_drilldown_api import normalize_simplify_drilldown_sql, save_simplified_drilldown
from .core.platform_drilldown import merge_platform_status, platform_drilldown_entry
from .core.bi_metadata import BiMetadataClient, try_client_from_script_config
from .core.metadata_provider import (
    declared_layer_source,
    resolve_table_comments,
    resolve_table_columns,
)
from .core.project_paths import normalize_project_root, resolve_project_path
from .core.runtime_space import (
    ENVIRONMENT_DIRECTORY_NAME,
    RuntimeMigrationConflict,
    _environment_lock,
    _write_json_atomic,
    ensure_environment_runtime_space,
    migrate_legacy_runtime_data,
    resolve_environment_runtime_space,
)
from .core.scope_resolver import resolve_scope
from .core.script_generator import (
    ScriptGenerationCancelled,
    datafactory_api_request_timeout,
    datafactory_uses_new_logic,
    default_script_source_data,
    load_script_source_config,
    normalize_system_base_url,
    normalize_script_source_paths,
    relativize_script_source_paths,
    preserve_existing_script_source_values,
    preserve_existing_script_source_secrets,
    run_layer_sql_generation,
    script_source_has_values,
    validate_script_source_config,
    validate_script_source_url_schemes,
    write_runtime_api_config,
)
from .core.script_source_validator import test_script_source_logins
from .core.sql_files import LAYER_NAMES, LayerSql, index_sql_files
from .runtime.run_store import RunStore


SOURCE_ROOT = Path(__file__).resolve().parents[1]
RESOURCE_ROOT = Path(getattr(sys, "_MEIPASS", SOURCE_ROOT))
RUNTIME_ROOT = Path(sys.executable).resolve().parent if getattr(sys, "frozen", False) else SOURCE_ROOT
WEB_ROOT = RESOURCE_ROOT / "app" / "web"
DEFAULT_CONFIG_PATH = RUNTIME_ROOT / "config" / "datasource.json"
DEFAULT_SCRIPT_SOURCE_CONFIG_PATH = RUNTIME_ROOT / "config" / "script_source.json"
DEFAULT_ENVIRONMENT_CONFIG_PATH = RUNTIME_ROOT / "config" / "environments.json"
DEFAULT_RUNTIME_DATA_DIR = RUNTIME_ROOT / "runtime_data"
DEFAULT_OUTPUT_DIR = RUNTIME_ROOT / "output"
DEFAULT_INPUT_DIR = RUNTIME_ROOT / "input"
DEFAULT_DATAFACTORY_JOBS_CACHE_PATH = RUNTIME_ROOT / "source_sql" / "datafactory_job_relations.json"
DEFAULT_ODR_JOBS_CACHE_PATH = RUNTIME_ROOT / "source_sql" / "odr_job_relations.json"
DATAFACTORY_SCRIPT_DIRNAME = "datafactory_old_job"
DATAFACTORY_SCRIPT_FETCH_TIMEOUT_SECONDS = 300
# 新版 DF 父作业最多可含数百个子任务（每任务 2 次接口调用），按规模放大超时上限。
DATAFACTORY_SCRIPT_FETCH_MAX_TIMEOUT_SECONDS = 1800
ODR_EXTRACT_LOGIC_FILENAME = "app_indicator_extract_logic.json"
ODR_JOB_TYPES = ("ADS", "DWS", "DIM")
# 批量获取 ODR 抽取脚本的默认并发数；单表接口 2~60s，串行 1000+ 表要数小时。
ODR_FETCH_DEFAULT_CONCURRENCY = 4
QC_SAVED_RESULTS_DIRNAME = "saved_qc_results"
HIDDEN_INPUT_FOLDER_NAMES = {"质量指标-2025"}
MAX_DEPENDENCY_REQUEST_BYTES = 64 * 1024
DEFAULT_QC_STATEMENT_TIMEOUT_MS = 60_000
GENERATOR_ADAPTER = LegacyGeneratorAdapter()
MAX_DEPENDENCY_FOLDER_NAME_LENGTH = 255
MAX_DEPENDENCY_CSV_BYTES = 16 * 1024 * 1024
DEPENDENCY_CACHE_ENTRIES = 4
SYSTEM_INPUT_DIR_NAMES = {
    "operation": "运营决策",
    "quality": "质量指标",
    "performance": "绩效考核",
}
SYSTEM_INPUT_DIR_ALIASES = {**SYSTEM_INPUT_DIR_NAMES, **{name: name for name in SYSTEM_INPUT_DIR_NAMES.values()}}


def default_config_data() -> dict:
    return {
        "timeout": 60,
        "data_sources": {
            "odr": {
                "name": "ODR",
                "db_type": "postgresql",
                "host": "",
                "port": 5432,
                "database": "",
                "username": "",
                "password": "",
                "schema": "",
                "connect_timeout": 10,
                "enabled": False,
            },
            COMBINED_HDW_ODS_KEY: {
                "name": "HDW/ODS",
                "db_type": "postgresql",
                "host": "",
                "port": 5432,
                "database": "",
                "username": "",
                "password": "",
                "schema": "",
                "connect_timeout": 10,
                "enabled": False,
            },
            DATAFACTORY_KEY: {
                "name": "DF 数据库",
                "db_type": "postgresql",
                "host": "",
                "port": 5432,
                "database": "",
                "username": "",
                "password": "",
                "schema": "",
                "connect_timeout": 10,
                "enabled": False,
            },
        },
        "layer_routes": {"ADS": "odr", "DWS": "odr", "HDW": COMBINED_HDW_ODS_KEY, "ODS": COMBINED_HDW_ODS_KEY},
    }


def normalize_source_table_name(table_name: str) -> str:
    text = str(table_name or "").strip()
    text = text.split()[0] if text else ""
    text = text.strip("`\"[]();,")
    if "." in text:
        text = text.split(".")[-1]
    return text.strip("`\"[]();,").upper()


PROVEN_DATAFACTORY_SOURCE_SQL_ALIASES = {
    "MEDTECH_LIS_QCTAG_RPT": ("MEDTECH_LIS_REPORT",),
}


KNOWN_VIEW_SOURCE_SQL = {
    "V_BADM": """SELECT mp.src_id,
    mp.src_code,
    mp.dict_table_name,
    mp.is_del::integer AS is_del,
    s.sys_code AS src_sys_name,
    o.org_id AS src_org_code,
    mp.target_id,
    mp.target_code,
    mp.target_name
FROM public.basedata_master_data_mapping mp
JOIN public.basedata_code_system_x_org o
    ON o.code_system_id::text = mp.src_code_system_id::text
JOIN public.basedata_code_system_x_sys s
    ON s.code_system_id::text = mp.src_code_system_id::text
    AND mp.is_del::text = '0'::text
    AND o.is_del::text = '0'::text
    AND s.is_del::text = '0'::text;""",
}


def source_table_names_with_known_aliases(table_name: str) -> set[str]:
    normalized = normalize_source_table_name(table_name)
    if not normalized:
        return set()
    names = {normalized}
    names.update(PROVEN_DATAFACTORY_SOURCE_SQL_ALIASES.get(normalized, ()))
    for source_table, aliases in PROVEN_DATAFACTORY_SOURCE_SQL_ALIASES.items():
        if normalized in {normalize_source_table_name(alias) for alias in aliases}:
            names.add(source_table)
    return {name for name in names if name}


def read_source_sql_from_app_indicator_cache(source_sql_dir: Path, table_name: str) -> dict | None:
    cache_path = source_sql_dir / "app_indicator_extract_logic.json"
    if not cache_path.exists():
        return None
    data = json.loads(cache_path.read_text(encoding="utf-8"))
    rows = data.get("mappings") if isinstance(data, dict) else None
    if rows is None and isinstance(data, dict):
        rows = [{"target_table": key, **value} for key, value in data.items() if isinstance(value, dict)]
    for row in rows or []:
        if not isinstance(row, dict):
            continue
        target_table = row.get("target_table") or row.get("table") or row.get("name")
        if normalize_source_table_name(target_table) != table_name:
            continue
        source_sql = str(row.get("source_sql") or "").strip()
        if not source_sql:
            continue
        return {
            "table": table_name,
            "source": cache_path.name,
            "source_type": row.get("source_sql_source") or "app_indicator",
            "source_sql": source_sql,
        }
    return None


def read_source_sql_from_known_views(table_name: str) -> dict | None:
    source_sql = KNOWN_VIEW_SOURCE_SQL.get(table_name)
    if not source_sql:
        return None
    return {
        "table": table_name,
        "source": "builtin_view_definition",
        "source_type": "view_definition",
        "source_sql": source_sql,
    }


def iter_datafactory_markdown_source_sql(text: str):
    content = text or ""
    section_pattern = re.compile(r"^##\s+子作业([^\n]*)\n([\s\S]*?)(?=^##\s+子作业|\Z)", re.MULTILINE)
    found_section = False
    for section_match in section_pattern.finditer(content):
        found_section = True
        header_text = (section_match.group(1) or "").strip()
        # 旧 DF 导出文件的标题形如：
        # ``子作业 3 (job501... - WN_SSR_QCTAG_PROJ_TRANS（科技成果转化合同事实表）)``。
        # 这类记录没有“目标表”一行，不能只取第一对括号（那只会取得 job id）。
        # 从 job id 后的子作业名推导表名，并兼容 WN_ 前缀与中文说明后缀。
        child_job_match = re.search(r"\(job[^\n-]*-\s*(?P<job_name>.+)\)\s*$", header_text)
        child_job_text = child_job_match.group("job_name").strip() if child_job_match else ""
        section_body = section_match.group(2) or ""
        sql_match = re.search(r"```sql\s*([\s\S]*?)```", section_body, re.IGNORECASE)
        if not sql_match:
            continue
        target_match = re.search(r"目标表\s*[:：]\s*([^\n]+)", section_body, re.IGNORECASE)
        target_table = target_match.group(1).strip() if target_match else ""
        if not target_table and child_job_text:
            target_table = normalize_datafactory_child_table_name(child_job_text)
        if not target_table:
            continue
        yield target_table, sql_match.group(1).strip()
    if found_section:
        return
    pattern = re.compile(r"目标表\s*[:：]\s*([^\n]+)\s+```sql\s*([\s\S]*?)```", re.IGNORECASE)
    for match in pattern.finditer(content):
        yield match.group(1).strip(), match.group(2).strip()


def iter_datafactory_markdown_dirs(source_sql_dir: Path):
    root = Path(source_sql_dir)
    primary_dir = root if root.name == "datafactory_old_job" else root / "datafactory_old_job"
    seen = set()

    def add_dir(path: Path):
        try:
            key = path.resolve()
        except OSError:
            key = path.absolute()
        if key in seen or not path.exists() or not path.is_dir():
            return
        seen.add(key)
        yield path

    yield from add_dir(primary_dir)
    for ancestor in (root, *root.parents):
        yield from add_dir(ancestor / "datafactory-old-job-sql-extractor")


def iter_datafactory_markdown_paths(datafactory_dir: Path):
    seen = set()
    for path in sorted(datafactory_dir.glob("*_sql_scripts.md")):
        key = path.resolve()
        seen.add(key)
        yield path
    for path in sorted(datafactory_dir.rglob("*_sql_scripts.md")):
        key = path.resolve()
        if key in seen:
            continue
        seen.add(key)
        yield path


def read_source_sql_from_datafactory_markdown(source_sql_dir: Path, table_name: str) -> dict | None:
    requested_tables = source_table_names_with_known_aliases(table_name)
    for datafactory_dir in iter_datafactory_markdown_dirs(source_sql_dir):
        for path in iter_datafactory_markdown_paths(datafactory_dir):
            text = path.read_text(encoding="utf-8", errors="ignore")
            for target_table, source_sql in iter_datafactory_markdown_source_sql(text):
                if normalize_source_table_name(target_table) not in requested_tables:
                    continue
                if not source_sql:
                    continue
                return {
                    "table": table_name,
                    "source": path.name,
                    "source_type": "datafactory_old_job",
                    "source_sql": source_sql,
                }
    return None


def read_source_sql_for_table(source_sql_dir: str | Path, table_name: str) -> dict:
    normalized_table = normalize_source_table_name(table_name)
    if not normalized_table:
        raise FileNotFoundError("表名不能为空")
    root = Path(source_sql_dir)
    result = read_source_sql_from_app_indicator_cache(root, normalized_table)
    if result:
        return result
    result = read_source_sql_from_known_views(normalized_table)
    if result:
        return result
    result = read_source_sql_from_datafactory_markdown(root, normalized_table)
    if result:
        return result
    raise FileNotFoundError(f"未找到 {normalized_table} 的抽取脚本")


def app_indicator_layer_for_source_table(table_name: str) -> str:
    normalized_table = normalize_source_table_name(table_name)
    if normalized_table.startswith("ADS_"):
        return "ADS"
    if normalized_table.startswith("DWS_"):
        return "DWS"
    if normalized_table.startswith("DIM_"):
        return "DIM"
    return ""


def read_source_sql_with_live_app_indicator_fallback(
    source_config,
    table_name: str,
    datasource_config_path: str | Path | None = None,
) -> dict:
    try:
        return read_source_sql_for_table(source_config.source_sql_dir, table_name)
    except FileNotFoundError as original_error:
        normalized_table = normalize_source_table_name(table_name)
        layer = app_indicator_layer_for_source_table(normalized_table)
        if not layer:
            raise

        source_sql_dir = Path(source_config.source_sql_dir)
        cache_path = source_sql_dir / "app_indicator_extract_logic.json"
        live_failure_message = ""
        try:
            from app.script_runtime.scripts import generate_sql_enhanced as sql_generator

            extract_logic: dict[str, dict] = {}
            refresh_context = sql_generator.create_source_sql_refresh_context()
            with tempfile.TemporaryDirectory(prefix="bi-source-sql-api-") as tmp:
                runtime_root = Path(tmp)
                write_runtime_api_config(
                    source_config,
                    runtime_root,
                    datasource_config_path=datasource_config_path,
                )
                app_indicator_config = runtime_root / "config" / "dv_datasource.json"
                sql_generator.ensure_app_indicator_table_logic(
                    extract_logic,
                    layer,
                    normalized_table,
                    config_path=str(app_indicator_config),
                    cache_path=str(cache_path),
                    required=True,
                    force_refresh=True,
                    refresh_context=refresh_context,
                )

            mapping = extract_logic.get(normalized_table)
            source_sql = str((mapping or {}).get("source_sql") or "").strip()
            if source_sql:
                return {
                    "table": normalized_table,
                    "source": "appIndicator实时补取",
                    "source_type": (mapping or {}).get("source_sql_source") or "app_indicator_live",
                    "source_sql": source_sql,
                }

            refreshed = read_source_sql_from_app_indicator_cache(source_sql_dir, normalized_table)
            if refreshed:
                refreshed["source"] = f"{refreshed.get('source') or cache_path.name}（实时补取）"
                return refreshed
            missing_reason = sql_generator.app_indicator_source_sql_missing_reason(
                layer,
                normalized_table,
                refresh_context=refresh_context,
            )
            if missing_reason:
                live_failure_message = missing_reason.lstrip("；")
        except Exception as live_error:
            live_failure_message = f"实时补取 {normalized_table} 失败：{live_error}"
        if live_failure_message:
            raise FileNotFoundError(f"{original_error}；{live_failure_message}")
        raise FileNotFoundError(f"{original_error}；实时补取 {normalized_table} 未返回可用 source_sql")


def now_local_iso() -> str:
    return datetime.now().astimezone().isoformat(timespec="seconds")


def odr_extract_logic_cache_path(source_sql_dir: str | Path) -> Path:
    return Path(source_sql_dir) / ODR_EXTRACT_LOGIC_FILENAME


def read_app_indicator_extract_logic_rows(source_sql_dir: str | Path) -> tuple[list[dict], str, Path]:
    cache_path = odr_extract_logic_cache_path(source_sql_dir)
    if not cache_path.exists():
        return [], "", cache_path
    try:
        data = json.loads(cache_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return [], "", cache_path
    rows = data.get("mappings") if isinstance(data, dict) else data
    generated_at = str(data.get("generated_at") or "") if isinstance(data, dict) else ""
    return rows if isinstance(rows, list) else [], generated_at, cache_path


def odr_job_type_for_mapping(mapping: dict, target_table: str = "") -> str:
    raw = str(
        mapping.get("type")
        or mapping.get("layer")
        or mapping.get("line_flag_name")
        or mapping.get("table_type")
        or ""
    ).upper()
    if raw in ODR_JOB_TYPES:
        return raw
    inferred = app_indicator_layer_for_source_table(target_table)
    return inferred if inferred in ODR_JOB_TYPES else ""


def sql_reference_display_name(reference: str) -> str:
    text = str(reference or "").strip().strip("`\"[]();,")
    return ".".join(part.strip("`\"[]") for part in text.split(".") if part.strip("`\"[]"))


def infer_source_tables_from_sql(source_sql: str, target_table: str = "") -> list[str]:
    target = normalize_source_table_name(target_table)
    cleaned = re.sub(r"/\*[\s\S]*?\*/", " ", str(source_sql or ""))
    cleaned = re.sub(r"--[^\n]*", " ", cleaned)
    tables = []
    seen = set()
    pattern = re.compile(
        r"\b(?:FROM|JOIN)\s+([`\"\[]?[A-Za-z_][\w$]*[`\"\]]?(?:\.[`\"\[]?[A-Za-z_][\w$]*[`\"\]]?)?)",
        re.IGNORECASE,
    )
    for match in pattern.finditer(cleaned):
        display = sql_reference_display_name(match.group(1))
        normalized = normalize_source_table_name(display)
        upper_display = display.upper()
        if not normalized or normalized == target:
            continue
        if normalized.startswith(("TMP_", "TEMP_")) or upper_display.startswith(("TMP.", "TEMP.")):
            continue
        if normalized in seen:
            continue
        seen.add(normalized)
        tables.append(display)
    return tables


def odr_source_table_display(mapping: dict, source_sql: str, target_table: str) -> str:
    configured = mapping.get("source_table") or mapping.get("source_tables") or ""
    if isinstance(configured, list):
        values = [str(item).strip() for item in configured if str(item).strip()]
        if values:
            return ", ".join(values[:3])
    configured_text = str(configured or "").strip()
    if configured_text:
        return configured_text
    tables = infer_source_tables_from_sql(source_sql, target_table)
    if not tables:
        return ""
    suffix = " ..." if len(tables) > 3 else ""
    return ", ".join(tables[:3]) + suffix


def infer_odr_node_names_from_source_sql(source_sql: str) -> list[str]:
    text = str(source_sql or "")
    patterns = (
        r"^\s*--\s*CONVERTED\s+TO\s+SINGLE\s+SQL\s+NODE\s*[:：]\s*(.+?)\s*$",
        r"^\s*--\s*可视化节点\s*[:：]\s*(.+?)\s*$",
    )
    for pattern in patterns:
        match = re.search(pattern, text, flags=re.IGNORECASE | re.MULTILINE)
        if not match:
            continue
        node_name = re.split(r"[（(]", match.group(1), maxsplit=1)[0].strip()
        if node_name:
            return [node_name]
    return []


def normalize_odr_job_row(row: dict, default_fetched_at: str = "") -> dict | None:
    target_table = normalize_source_table_name(
        row.get("target_table")
        or row.get("table_name")
        or row.get("table")
        or row.get("name")
        or row.get("job_name")
        or ""
    )
    if not target_table:
        return None
    job_type = odr_job_type_for_mapping(row, target_table)
    if job_type not in ODR_JOB_TYPES:
        return None
    source_sql = str(row.get("source_sql") or row.get("allDataSql") or row.get("all_data_sql") or "").strip()
    fetched_at = str(
        row.get("extract_script_fetched_at")
        or row.get("source_sql_fetched_at")
        or (default_fetched_at if source_sql else "")
        or ""
    )
    job_id = str(
        row.get("job_id")
        or row.get("table_id")
        or row.get("id")
        or row.get("tableId")
        or target_table
        or ""
    )
    raw_node_names = (
        row.get("node_names")
        or row.get("node_name")
        or row.get("item_name")
        or infer_odr_node_names_from_source_sql(source_sql)
        or ""
    )
    if isinstance(raw_node_names, (list, tuple, set)):
        node_names = [str(value).strip() for value in raw_node_names if str(value).strip()]
    else:
        node_names = [value.strip() for value in str(raw_node_names).split(",") if value.strip()]
    node_names = list(dict.fromkeys(node_names))
    return {
        "type": job_type,
        "job_name": str(row.get("job_name") or row.get("table_name") or row.get("name") or target_table),
        "node_name": ", ".join(node_names),
        "node_names": node_names,
        "target_table": target_table,
        "source_table": odr_source_table_display(row, source_sql, target_table),
        "job_id": job_id,
        "extract_script_fetched_at": fetched_at,
        "source_sql_source": str(row.get("source_sql_source") or ""),
        "source_sql_available": bool(source_sql),
    }


def odr_job_sort_key(row: dict) -> tuple[int, str]:
    type_order = {name: index for index, name in enumerate(ODR_JOB_TYPES)}
    return (type_order.get(str(row.get("type") or ""), 99), str(row.get("target_table") or row.get("job_name") or ""))


def odr_job_relation_key(row: dict) -> tuple[str, str, str]:
    return (
        str(row.get("type") or ""),
        str(row.get("target_table") or ""),
        str(row.get("job_id") or ""),
    )


def normalize_job_targets(target_jobs) -> list[dict]:
    if not isinstance(target_jobs, list):
        return []
    return [dict(row) for row in target_jobs if isinstance(row, dict)]


def odr_job_matches_target(row: dict, target: dict) -> bool:
    target_table = normalize_source_table_name(
        target.get("target_table")
        or target.get("table_name")
        or target.get("job_name")
        or target.get("name")
        or ""
    )
    if not target_table:
        return False
    row_table = normalize_source_table_name(row.get("target_table") or row.get("job_name") or "")
    if row_table != target_table:
        return False
    target_type = str(target.get("type") or target.get("layer") or "").strip().upper()
    if target_type and str(row.get("type") or "").strip().upper() != target_type:
        return False
    target_job_id = str(target.get("job_id") or target.get("table_id") or target.get("id") or "").strip()
    if target_job_id and str(row.get("job_id") or "").strip() != target_job_id:
        return False
    return True


def select_odr_jobs_for_targets(jobs: list[dict], target_jobs=None) -> list[dict]:
    targets = normalize_job_targets(target_jobs)
    if not targets:
        return list(jobs or [])
    selected = [row for row in jobs or [] if any(odr_job_matches_target(row, target) for target in targets)]
    if not selected:
        raise ValueError("未在 ODR 作业清单中匹配到指定作业")
    return selected


def jobs_missing_extract_scripts(jobs: list[dict]) -> list[dict]:
    """筛出还没有抽取脚本的作业；已获取过脚本的作业不重复获取。"""
    return [row for row in jobs or [] if not str(row.get("extract_script_fetched_at") or "").strip()]


def odr_missing_scripts_message(jobs: list[dict], succeeded_targets: set[str]) -> str:
    """补齐缺失脚本的完成提示：命中多少、哪些表在系统里没有可用脚本。"""
    total = len(jobs)
    failed = []
    for row in jobs:
        target = normalize_source_table_name(row.get("target_table") or row.get("job_name") or "")
        if target and target not in succeeded_targets:
            failed.append(str(row.get("target_table") or row.get("job_name") or target))
    head = f"ODR 抽取脚本补齐完成：{len(succeeded_targets)}/{total} 个作业获取到脚本"
    if not failed:
        return head
    preview = "、".join(failed[:5])
    suffix = f" 等 {len(failed)} 个" if len(failed) > 5 else ""
    return f"{head}；系统未返回可用脚本：{preview}{suffix}"


def copy_odr_extract_metadata(target: dict, source: dict | None) -> dict:
    if not source:
        return target
    for key in ("extract_script_fetched_at", "source_table", "source_sql_source", "node_name"):
        value = str(source.get(key) or "").strip()
        if value and not str(target.get(key) or "").strip():
            target[key] = value
    if source.get("node_names") and not target.get("node_names"):
        target["node_names"] = list(source["node_names"])
    if source.get("source_sql_available"):
        target["source_sql_available"] = True
    return target


def merge_odr_extract_metadata(jobs: list[dict], existing_jobs: list[dict]) -> list[dict]:
    existing_by_key = {odr_job_relation_key(row): row for row in existing_jobs if isinstance(row, dict)}
    existing_by_target = {str(row.get("target_table") or ""): row for row in existing_jobs if isinstance(row, dict)}
    merged = []
    for job in jobs:
        next_job = dict(job)
        copy_odr_extract_metadata(next_job, existing_by_key.get(odr_job_relation_key(next_job)))
        copy_odr_extract_metadata(next_job, existing_by_target.get(str(next_job.get("target_table") or "")))
        merged.append(next_job)
    return sorted(merged, key=odr_job_sort_key)


def odr_jobs_from_app_indicator_cache(source_sql_dir: str | Path) -> tuple[list[dict], str, Path]:
    rows, generated_at, cache_path = read_app_indicator_extract_logic_rows(source_sql_dir)
    jobs = []
    for row in rows:
        if not isinstance(row, dict):
            continue
        job = normalize_odr_job_row(row, default_fetched_at=generated_at)
        if job:
            jobs.append(job)
    return sorted(jobs, key=odr_job_sort_key), generated_at, cache_path


def empty_odr_job_relations_cache(cache_path: Path) -> dict:
    return {
        "exists": False,
        "cache_path": str(cache_path),
        "refreshed_at": "",
        "extract_scripts_refreshed_at": "",
        "count": 0,
        "jobs": [],
    }


def load_odr_job_relations_cache(cache_path: str | Path, source_sql_dir: str | Path | None = None) -> dict:
    path = Path(cache_path)
    if path.exists():
        data = json.loads(path.read_text(encoding="utf-8"))
        jobs = data.get("jobs") if isinstance(data, dict) else []
        if not isinstance(jobs, list):
            jobs = []
        return {
            "exists": True,
            "cache_path": str(path),
            "refreshed_at": str(data.get("refreshed_at") or ""),
            "extract_scripts_refreshed_at": str(data.get("extract_scripts_refreshed_at") or ""),
            "count": len(jobs),
            "jobs": sorted(jobs, key=odr_job_sort_key),
        }
    if source_sql_dir:
        jobs, generated_at, extract_cache_path = odr_jobs_from_app_indicator_cache(source_sql_dir)
        if jobs:
            return {
                "exists": True,
                "cache_path": str(path),
                "refreshed_at": "",
                "extract_scripts_refreshed_at": generated_at,
                "count": len(jobs),
                "jobs": jobs,
                "derived_from": str(extract_cache_path),
            }
    return empty_odr_job_relations_cache(path)


def write_odr_job_relations_cache(cache_path: str | Path, payload: dict) -> dict:
    path = Path(cache_path)
    path.parent.mkdir(parents=True, exist_ok=True)
    # 增量落盘期间页面仍会读清单，必须原子替换，避免读到半个 JSON。
    temp_path = path.with_name(f"{path.name}.{os.getpid()}.{threading.get_ident()}.tmp")
    try:
        temp_path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
        os.replace(temp_path, path)
    finally:
        if temp_path.exists():
            try:
                temp_path.unlink()
            except OSError:
                pass
    return load_odr_job_relations_cache(path)


def save_odr_job_relations_cache(cache_path: str | Path, jobs: list[dict], existing: dict | None = None) -> dict:
    existing = existing or empty_odr_job_relations_cache(Path(cache_path))
    merged = merge_odr_extract_metadata(jobs, existing.get("jobs") or [])
    payload = {
        "refreshed_at": now_local_iso(),
        "extract_scripts_refreshed_at": existing.get("extract_scripts_refreshed_at") or "",
        "count": len(merged),
        "jobs": merged,
    }
    return write_odr_job_relations_cache(cache_path, payload)


def odr_api_config_candidates(script_config):
    systems = (
        ("运营决策", script_config.bi_host, script_config.bi_username, script_config.bi_password),
        ("质量指标", script_config.quality_host, script_config.quality_username, script_config.quality_password),
        (
            "绩效考核",
            script_config.performance_host,
            script_config.performance_username,
            script_config.performance_password,
        ),
    )
    return [
        (
            label,
            replace(
                script_config,
                bi_host=host,
                bi_username=username,
                bi_password=password,
            ),
        )
        for label, host, username, password in systems
        if any((host, username, password))
    ]


def _fetch_odr_job_table_list_from_config(
    script_config,
    datasource_config_path: str | Path | None = None,
) -> list[dict]:
    from app.script_runtime.scripts import generate_sql_enhanced as sql_generator

    with tempfile.TemporaryDirectory(prefix="odr-job-list-") as tmp:
        runtime_root = Path(tmp)
        write_runtime_api_config(
            script_config,
            runtime_root,
            datasource_config_path=datasource_config_path,
        )
        app_indicator_config = runtime_root / "config" / "dv_datasource.json"
        args = argparse.Namespace(
            config=str(app_indicator_config),
            layers="ads,dws,dim",
            base_url=None,
            token=None,
            timeout=None,
            extra_json=None,
            extra_json_file=None,
            extra=[],
        )
        resolved = sql_generator.app_indicator_table_fetcher.resolve_inputs(args)
        table_result = sql_generator.app_indicator_table_fetcher.fetch_table_lists(
            resolved["endpoints"],
            resolved["token"],
            payload=resolved.get("payload") or {},
            timeout=resolved.get("timeout"),
        )
        table_fetcher = sql_generator.app_indicator_table_fetcher
        table_config = table_fetcher.load_config(str(app_indicator_config))
        child_paths = table_fetcher.normalize_child_paths(table_config)

        def fetch_node_names(row: dict) -> list[str]:
            layer = str(row.get("layer") or "").strip().upper()
            table_name = str(row.get("table_name") or "").strip()
            if layer not in ODR_JOB_TYPES or not table_name:
                return []
            endpoint = table_fetcher.build_table_child_endpoint(
                resolved["base_url"],
                child_paths[layer],
                table_name,
            )
            result = table_fetcher.fetch_table_child_nodes(
                layer,
                table_name,
                endpoint,
                resolved["token"],
                timeout=resolved.get("timeout"),
            )
            return list(dict.fromkeys(
                str(node.get("item_name") or "").strip()
                for node in result.get("nodes") or []
                if node.get("enabled") and str(node.get("item_name") or "").strip()
            ))

        table_rows = [row for row in table_result.get("tables") or [] if isinstance(row, dict)]
        node_names_by_index = {}
        with ThreadPoolExecutor(max_workers=min(8, max(1, len(table_rows)))) as executor:
            futures = {executor.submit(fetch_node_names, row): index for index, row in enumerate(table_rows)}
            for future in as_completed(futures):
                try:
                    node_names_by_index[futures[future]] = future.result()
                except Exception:
                    node_names_by_index[futures[future]] = []
    jobs = []
    for index, row in enumerate(table_rows):
        job = normalize_odr_job_row(
            {
                "type": row.get("layer"),
                "table_name": row.get("table_name"),
                "table_id": row.get("table_id"),
                "job_name": row.get("table_name"),
                "node_names": node_names_by_index.get(index) or [],
            }
        )
        if job:
            jobs.append(job)
    return sorted(jobs, key=odr_job_sort_key)


def fetch_odr_job_table_list(script_config, datasource_config_path: str | Path | None = None) -> list[dict]:
    errors = []
    candidates = odr_api_config_candidates(script_config)
    if not candidates:
        raise ValueError("运营决策、质量指标、绩效考核均未配置服务地址和登录账号")
    for label, candidate in candidates:
        try:
            jobs = _fetch_odr_job_table_list_from_config(
                candidate,
                datasource_config_path=datasource_config_path,
            )
            for job in jobs:
                job["source_system"] = label
            return jobs
        except Exception as exc:
            errors.append(f"{label}: {exc}")
    raise ValueError("三个系统均无法获取 ODR 作业：" + "；".join(errors))


def refresh_odr_job_relations_cache(
    cache_path: str | Path,
    script_config,
    datasource_config_path: str | Path | None = None,
) -> dict:
    existing = load_odr_job_relations_cache(cache_path, script_config.source_sql_dir)
    try:
        jobs = fetch_odr_job_table_list(script_config, datasource_config_path=datasource_config_path)
    except Exception as exc:
        raise ValueError(f"ODR 作业清单实时刷新失败，本地缓存未变更：{exc}") from exc
    saved = save_odr_job_relations_cache(cache_path, jobs, existing=existing)
    saved["source"] = "appIndicator"
    return saved


def odr_fetch_concurrency(total: int) -> int:
    """批量获取 ODR 抽取脚本的并发数（可用 ODR_FETCH_CONCURRENCY 覆盖）。"""
    try:
        configured = int(os.environ.get("ODR_FETCH_CONCURRENCY") or ODR_FETCH_DEFAULT_CONCURRENCY)
    except (TypeError, ValueError):
        configured = ODR_FETCH_DEFAULT_CONCURRENCY
    workers = max(1, min(configured, 16))
    return max(1, min(workers, int(total or 1)))


def _fetch_odr_extract_mappings_from_config(
    script_config,
    datasource_config_path: str | Path | None = None,
    progress_callback=None,
    cancel_callback=None,
    target_jobs=None,
    on_mapping=None,
) -> list[dict]:
    from app.script_runtime.scripts import generate_sql_enhanced as sql_generator

    with tempfile.TemporaryDirectory(prefix="odr-job-scripts-") as tmp:
        runtime_root = Path(tmp)
        write_runtime_api_config(
            script_config,
            runtime_root,
            datasource_config_path=datasource_config_path,
        )
        app_indicator_config = runtime_root / "config" / "dv_datasource.json"
        targets = normalize_job_targets(target_jobs)
        if targets:
            total = len(targets)
            token_state = {"token": "", "resolved": False}
            token_lock = threading.Lock()
            # 单表接口可能被测试/扩展替换为不支持 token 的实现，此时保持逐表登录的旧行为。
            supports_batch_token = callable_accepts_argument(
                sql_generator.fetch_app_indicator_table_logic_mapping, "token"
            )

            def current_token(refresh: bool = False) -> str:
                """整批只登录一次；token 过期或被吊销时再刷新一次。"""
                if not supports_batch_token:
                    return ""
                with token_lock:
                    if refresh or not token_state["resolved"]:
                        token_state["resolved"] = True
                        try:
                            token_state["token"] = sql_generator.resolve_app_indicator_batch_token(
                                str(app_indicator_config)
                            )
                        except Exception as exc:
                            token_state["token"] = ""
                            if progress_callback:
                                progress_callback(
                                    {
                                        "status": "warning",
                                        "phase": "token",
                                        "message": f"批量登录失败，将按单表重试登录：{exc}",
                                    }
                                )
                    return token_state["token"]

            def fetch_one(index: int, target: dict) -> dict:
                table_name = normalize_source_table_name(
                    target.get("target_table")
                    or target.get("table_name")
                    or target.get("job_name")
                    or target.get("name")
                    or ""
                )
                layer = str(target.get("type") or target.get("layer") or "").strip().upper()
                if not layer:
                    layer = app_indicator_layer_for_source_table(table_name)
                result = {
                    "index": index,
                    "layer": layer,
                    "table_name": table_name,
                    "status": "failed",
                    "mapping": None,
                    "message": "",
                }
                if layer not in ODR_JOB_TYPES or not table_name:
                    result["message"] = f"ODR 作业缺少可用层级或表名: {table_name or '-'}"
                    return result
                last_error = None
                for attempt in (1, 2):
                    try:
                        token = current_token(refresh=attempt > 1)
                        mapping_kwargs = {"config_path": str(app_indicator_config)}
                        if supports_batch_token:
                            mapping_kwargs["token"] = token or None
                        mapping = sql_generator.fetch_app_indicator_table_logic_mapping(
                            layer,
                            table_name.lower(),
                            **mapping_kwargs,
                        )
                    except Exception as exc:
                        last_error = exc
                        if attempt == 1 and sql_generator.is_dv_token_expired_error(exc):
                            continue
                        break
                    if not mapping:
                        result["status"] = "skipped"
                        result["message"] = f"{layer}.{table_name} 未获取到可用 source_sql"
                        return result
                    mapping["source_sql_source"] = mapping.get("source_sql_source") or "previewChildItemSql"
                    result["status"] = "success"
                    result["mapping"] = mapping
                    result["message"] = f"已获取 {layer}.{table_name} 抽取脚本"
                    return result
                result["message"] = f"{layer}.{table_name} 抽取脚本获取失败：{last_error}"
                return result

            mappings = []
            workers = odr_fetch_concurrency(total)
            if workers > 1:
                # 并发拉取：BI 单表接口耗时 2~60s，串行拉取 1000+ 表需要数小时。
                with ThreadPoolExecutor(max_workers=workers) as pool:
                    futures = {}
                    for index, target in enumerate(targets, start=1):
                        if cancel_callback and cancel_callback():
                            for future in futures:
                                future.cancel()
                            raise ScriptGenerationCancelled("已取消 ODR 抽取脚本获取")
                        futures[pool.submit(fetch_one, index, target)] = index
                    completed = 0
                    for future in as_completed(futures):
                        result = future.result()
                        completed += 1
                        if result["mapping"]:
                            mappings.append(result["mapping"])
                            if on_mapping:
                                on_mapping(result["mapping"])
                        if progress_callback:
                            progress_callback(
                                {
                                    "status": result["status"],
                                    "phase": "table_logic",
                                    "index": result["index"],
                                    "completed": completed,
                                    "total": total,
                                    "layer": result["layer"],
                                    "table_name": result["table_name"],
                                    "message": f"{result['message']}（{completed}/{total}）",
                                }
                            )
                        if cancel_callback and cancel_callback() and completed < total:
                            for pending in futures:
                                pending.cancel()
                            raise ScriptGenerationCancelled("已取消 ODR 抽取脚本获取")
            else:
                for index, target in enumerate(targets, start=1):
                    if cancel_callback and cancel_callback():
                        raise ScriptGenerationCancelled("已取消 ODR 抽取脚本获取")
                    result = fetch_one(index, target)
                    if result["mapping"]:
                        mappings.append(result["mapping"])
                        if on_mapping:
                            on_mapping(result["mapping"])
                    if progress_callback:
                        progress_callback(
                            {
                                "status": result["status"],
                                "phase": "table_logic",
                                "index": result["index"],
                                "completed": index,
                                "total": total,
                                "layer": result["layer"],
                                "table_name": result["table_name"],
                                "message": result["message"],
                            }
                        )
            return mappings
        kwargs = {
            "config_path": str(app_indicator_config),
            "layers": ODR_JOB_TYPES,
            "progress_callback": progress_callback,
            "cancel_callback": cancel_callback,
        }
        if callable_accepts_argument(sql_generator.fetch_app_indicator_extract_mappings, "on_mapping"):
            kwargs["on_mapping"] = on_mapping
        return sql_generator.fetch_app_indicator_extract_mappings(**kwargs)


def fetch_odr_extract_mappings(
    script_config,
    datasource_config_path: str | Path | None = None,
    progress_callback=None,
    cancel_callback=None,
    target_jobs=None,
    allow_empty: bool = False,
    on_mapping=None,
) -> list[dict]:
    errors = []
    candidates = odr_api_config_candidates(script_config)
    if not candidates:
        raise ValueError("运营决策、质量指标、绩效考核均未配置服务地址和登录账号")
    for label, candidate in candidates:
        if progress_callback:
            progress_callback(
                {
                    "status": "running",
                    "phase": "system_fallback",
                    "message": f"正在通过{label}获取 ODR 抽取脚本",
                }
            )
        try:
            fetch_kwargs = {
                "datasource_config_path": datasource_config_path,
                "progress_callback": progress_callback,
                "cancel_callback": cancel_callback,
                "target_jobs": target_jobs,
            }
            if callable_accepts_argument(_fetch_odr_extract_mappings_from_config, "on_mapping"):
                fetch_kwargs["on_mapping"] = on_mapping
            mappings = _fetch_odr_extract_mappings_from_config(candidate, **fetch_kwargs)
            if mappings:
                for mapping in mappings:
                    mapping["source_system"] = label
                return mappings
            errors.append(f"{label}: 未获取到抽取脚本")
        except ScriptGenerationCancelled:
            # 取消是用户操作，不能被当成“换一个系统重试”的理由。
            raise
        except Exception as exc:
            errors.append(f"{label}: {exc}")
    if allow_empty:
        # 补齐缺失脚本：子集在系统里没有可用脚本是正常结果，不应让整个任务失败。
        return []
    raise ValueError("三个系统均无法获取 ODR 抽取脚本：" + "；".join(errors))


def write_odr_extract_logic_cache(
    mappings: list[dict],
    source_sql_dir: str | Path,
    config_path: str | Path | None = None,
    merge_existing: bool = False,
) -> Path:
    from app.script_runtime.scripts import generate_sql_enhanced as sql_generator

    cache_path = odr_extract_logic_cache_path(source_sql_dir)
    cache_mappings = list(mappings or [])
    if merge_existing:
        merged_by_target = {
            normalize_source_table_name(row.get("target_table")): row
            for row in sql_generator.read_extract_logic_cache(str(cache_path))
            if isinstance(row, dict) and normalize_source_table_name(row.get("target_table"))
        }
        for mapping in cache_mappings:
            target_table = normalize_source_table_name(mapping.get("target_table") if isinstance(mapping, dict) else "")
            if target_table:
                merged_by_target[target_table] = mapping
        cache_mappings = list(merged_by_target.values())
    sql_generator.write_extract_logic_cache(cache_mappings, str(cache_path), config_path=str(config_path or ""))
    return cache_path


ODR_FETCH_CHECKPOINT_EVERY = 20
ODR_FETCH_CHECKPOINT_SECONDS = 30.0


def apply_odr_fetch_mappings(all_jobs: list[dict], mapping_jobs: list[dict], fetched_at: str):
    """把已获取的脚本回写到作业清单行，返回（更新后的清单, 命中目标表集合）。"""
    mapping_by_target = {
        normalize_source_table_name(row.get("target_table")): row
        for row in mapping_jobs or []
        if isinstance(row, dict) and normalize_source_table_name(row.get("target_table"))
    }
    updated_jobs = []
    updated_targets = set()
    for row in all_jobs or []:
        target_table = normalize_source_table_name(row.get("target_table") or row.get("job_name") or "")
        next_row = dict(row)
        if target_table in mapping_by_target:
            next_row.update(mapping_by_target[target_table])
            next_row["extract_script_fetched_at"] = fetched_at
            updated_targets.add(target_table)
        updated_jobs.append(next_row)
    for target_table, mapping_job in mapping_by_target.items():
        if target_table not in updated_targets:
            next_row = dict(mapping_job)
            next_row["extract_script_fetched_at"] = fetched_at
            updated_jobs.append(next_row)
    return sorted(updated_jobs, key=odr_job_sort_key), set(mapping_by_target)


def fetch_and_save_odr_job_scripts(
    cache_path: str | Path,
    script_config,
    datasource_config_path: str | Path | None = None,
    progress_callback=None,
    cancel_callback=None,
    target_jobs=None,
    missing_only: bool = False,
) -> dict:
    cache = load_odr_job_relations_cache(cache_path, script_config.source_sql_dir)
    all_jobs = cache.get("jobs") or []
    if not all_jobs:
        raise ValueError("未找到本地 ODR 作业清单缓存，请先点击刷新并保存")
    jobs = select_odr_jobs_for_targets(all_jobs, target_jobs)
    if missing_only:
        jobs = jobs_missing_extract_scripts(jobs)
        if not jobs:
            return {
                "refreshed_at": cache.get("refreshed_at") or "",
                "extract_scripts_refreshed_at": cache.get("extract_scripts_refreshed_at") or "",
                "count": len(all_jobs),
                "job_count": len(all_jobs),
                "jobs": all_jobs,
                "fetched_job_count": 0,
                "skipped": True,
                "message": "ODR 抽取脚本已全部获取，没有需要补齐的作业",
            }

    if progress_callback:
        progress_callback(
            {
                "status": "running",
                "phase": "cache",
                "total": len(jobs),
                "message": f"已加载 ODR 作业清单，本次获取 {len(jobs)} 个作业",
            }
        )
    if cancel_callback and cancel_callback():
        raise ScriptGenerationCancelled("已取消 ODR 抽取脚本获取")

    fetched_at = now_local_iso()
    # 一律与已有脚本合并：局部补取不能覆盖其它表的脚本；全量重取时个别表失败
    # 也不能把之前已获取的好脚本删掉（清单里删掉的表留一条无主缓存，无副作用）。
    merge_existing = True
    state = {"jobs": list(all_jobs)}

    def normalize_mapping_jobs(mapping_list) -> list[dict]:
        normalized = []
        for mapping in mapping_list or []:
            if not isinstance(mapping, dict):
                continue
            job = normalize_odr_job_row(mapping, default_fetched_at=fetched_at)
            if job and job.get("source_sql_available"):
                normalized.append(job)
        return normalized

    def persist_batch(batch: list[dict]) -> set[str]:
        """增量落盘：先合并写抽取脚本缓存，再把获取时间回写作业清单。"""
        usable = [
            mapping
            for mapping in batch or []
            if isinstance(mapping, dict) and normalize_source_table_name(mapping.get("target_table"))
        ]
        if not usable:
            return set()
        write_odr_extract_logic_cache(
            usable,
            script_config.source_sql_dir,
            config_path=datasource_config_path,
            merge_existing=True,
        )
        state["jobs"], targets = apply_odr_fetch_mappings(
            state["jobs"], normalize_mapping_jobs(usable), fetched_at
        )
        write_odr_job_relations_cache(
            cache_path,
            {
                "refreshed_at": cache.get("refreshed_at") or "",
                "extract_scripts_refreshed_at": fetched_at,
                "count": len(state["jobs"]),
                "jobs": state["jobs"],
            },
        )
        return targets

    # 批量拉取耗时很长，边取边存：中途失败/取消也不会丢掉已获取的脚本。
    checkpoint_lock = threading.Lock()
    collected: list[dict] = []
    last_checkpoint = {"count": 0, "at": time.monotonic()}

    def on_mapping(mapping) -> None:
        if not isinstance(mapping, dict):
            return
        batch = []
        with checkpoint_lock:
            collected.append(mapping)
            unsaved = len(collected) - last_checkpoint["count"]
            if unsaved >= ODR_FETCH_CHECKPOINT_EVERY or (
                time.monotonic() - last_checkpoint["at"] >= ODR_FETCH_CHECKPOINT_SECONDS
            ):
                batch = collected[last_checkpoint["count"] :]
                last_checkpoint["count"] = len(collected)
                last_checkpoint["at"] = time.monotonic()
        if not batch:
            return
        try:
            persist_batch(batch)
        except Exception as exc:
            if progress_callback:
                progress_callback(
                    {
                        "status": "warning",
                        "phase": "checkpoint",
                        "message": f"ODR 抽取脚本增量保存失败（不影响继续获取）：{exc}",
                    }
                )

    def take_pending() -> list[dict]:
        with checkpoint_lock:
            pending = collected[last_checkpoint["count"] :]
            last_checkpoint["count"] = len(collected)
            last_checkpoint["at"] = time.monotonic()
        return pending

    extract_kwargs = {"datasource_config_path": datasource_config_path}
    if progress_callback and callable_accepts_argument(fetch_odr_extract_mappings, "progress_callback"):
        extract_kwargs["progress_callback"] = progress_callback
    if cancel_callback and callable_accepts_argument(fetch_odr_extract_mappings, "cancel_callback"):
        extract_kwargs["cancel_callback"] = cancel_callback
    # 始终按清单里的作业逐个获取：既能复用并发拉取，也保证只取清单内的表。
    if callable_accepts_argument(fetch_odr_extract_mappings, "target_jobs"):
        extract_kwargs["target_jobs"] = jobs
    if missing_only and callable_accepts_argument(fetch_odr_extract_mappings, "allow_empty"):
        extract_kwargs["allow_empty"] = True
    if callable_accepts_argument(fetch_odr_extract_mappings, "on_mapping"):
        extract_kwargs["on_mapping"] = on_mapping
    try:
        mappings = fetch_odr_extract_mappings(script_config, **extract_kwargs)
    except Exception:
        pending = take_pending()
        if pending:
            try:
                persist_batch(pending)
            except Exception:
                pass
        raise
    pending = take_pending()
    if pending:
        try:
            persist_batch(pending)
        except Exception as exc:
            if progress_callback:
                progress_callback(
                    {
                        "status": "warning",
                        "phase": "checkpoint",
                        "message": f"ODR 抽取脚本增量保存失败（不影响继续获取）：{exc}",
                    }
                )
    mapping_jobs = normalize_mapping_jobs(mappings)
    if not mapping_jobs:
        if missing_only:
            return {
                "refreshed_at": cache.get("refreshed_at") or "",
                "extract_scripts_refreshed_at": cache.get("extract_scripts_refreshed_at") or "",
                "count": len(all_jobs),
                "job_count": len(jobs),
                "jobs": all_jobs,
                "fetched_job_count": 0,
                "failed_job_count": len(jobs),
                "skipped": True,
                "message": odr_missing_scripts_message(jobs, set()),
            }
        raise ValueError("ODR 抽取脚本获取完成但未返回可用 source_sql")

    if cancel_callback and cancel_callback():
        raise ScriptGenerationCancelled("已取消 ODR 抽取脚本获取")
    if progress_callback:
        progress_callback(
            {
                "status": "running",
                "phase": "write_cache",
                "total": len(jobs),
                "fetched_job_count": len(mapping_jobs),
                "message": f"正在保存 ODR 抽取脚本缓存，已获取 {len(mapping_jobs)} 个作业脚本",
            }
        )
    # 补齐缺失脚本时只取了子集，必须与已有抽取逻辑缓存合并，不能覆盖掉已获取的脚本。
    source_sql_cache_path = write_odr_extract_logic_cache(
        mappings,
        script_config.source_sql_dir,
        config_path=datasource_config_path,
        merge_existing=merge_existing,
    )
    state["jobs"], succeeded_targets = apply_odr_fetch_mappings(state["jobs"], mapping_jobs, fetched_at)
    payload = {
        "refreshed_at": cache.get("refreshed_at") or "",
        "extract_scripts_refreshed_at": fetched_at,
        "count": len(state["jobs"]),
        "jobs": state["jobs"],
    }
    saved = write_odr_job_relations_cache(cache_path, payload)
    if progress_callback:
        progress_callback(
            {
                "status": "success",
                "phase": "done",
                "total": len(jobs),
                "fetched_job_count": len(succeeded_targets),
                "failed_job_count": max(0, len(jobs) - len(succeeded_targets)),
                "message": f"ODR 抽取脚本已获取并保存，命中 {len(succeeded_targets)} 个作业",
            }
        )
    result = {
        **saved,
        "source_sql_cache_path": str(source_sql_cache_path),
        "job_count": len(jobs),
        "fetched_job_count": len(succeeded_targets),
        "failed_job_count": max(0, len(jobs) - len(succeeded_targets)),
    }
    if missing_only:
        result["message"] = odr_missing_scripts_message(jobs, succeeded_targets)
    return result


def find_odr_job(cache_path: str | Path, source_sql_dir: str | Path, target_table: str, job_id: str = "") -> dict:
    cache = load_odr_job_relations_cache(cache_path, source_sql_dir)
    normalized_target = normalize_source_table_name(target_table)
    for row in cache.get("jobs") or []:
        if normalized_target and normalize_source_table_name(row.get("target_table")) != normalized_target:
            continue
        if job_id and str(row.get("job_id") or "") != str(job_id):
            continue
        return row
    return {}


def read_saved_odr_job_source_sql(source_sql_dir: str | Path, query: dict, cache_path: str | Path | None = None) -> dict:
    target_table = (
        (query.get("target_table") or [""])[0]
        or (query.get("job_name") or [""])[0]
        or (query.get("table") or [""])[0]
    )
    job_id = (query.get("job_id") or [""])[0]
    normalized_target = normalize_source_table_name(target_table)
    if not normalized_target:
        raise FileNotFoundError("未指定 ODR 目标表")
    data = read_source_sql_from_app_indicator_cache(Path(source_sql_dir), normalized_target)
    if not data:
        raise FileNotFoundError("未找到该 ODR 作业已保存抽取脚本，请先点击“重新获取全部脚本”或“补齐缺失脚本”")
    row = find_odr_job(cache_path, source_sql_dir, normalized_target, job_id=job_id) if cache_path else {}
    source_sql = data.get("source_sql") or ""
    return {
        "type": row.get("type") or app_indicator_layer_for_source_table(normalized_target),
        "job_name": row.get("job_name") or normalized_target,
        "job_id": row.get("job_id") or job_id or normalized_target,
        "target_table": normalized_target,
        "source_table": row.get("source_table") or odr_source_table_display({}, source_sql, normalized_target),
        "source": data.get("source") or ODR_EXTRACT_LOGIC_FILENAME,
        "source_type": data.get("source_type") or "",
        "source_sql": source_sql,
    }


def classify_script_generation_step(message: str) -> dict | None:
    detail = re.sub(r"\x1b\[[0-9;]*m", "", str(message or "")).strip()
    if not detail:
        return None
    if "❌" in detail or "Traceback" in detail:
        status = "failed"
    elif "⚠" in detail or "生成失败" in detail or "缺少" in detail:
        status = "warning"
    elif "✅" in detail or "已生成" in detail or "已保存" in detail or "已写入" in detail or "完成" in detail:
        status = "success"
    elif detail.startswith(("正在", "开始", "🔄")):
        status = "running"
    else:
        status = "info"

    indicator_match = re.search(r"正在查询指标\s+([A-Za-z0-9_]+)", detail)
    if indicator_match:
        title = f"查询指标 {indicator_match.group(1)}"
    elif "ADS/DWS/DIM" in detail and "抽取逻辑" in detail:
        title = "加载 ADS/DWS/DIM source_sql"
    elif "DataFactory" in detail and "HDW" in detail and "source_sql" in detail:
        if "补取" in detail or "未在旧 DataFactory SQL 缓存命中" in detail:
            title = "补取 DF HDW source_sql"
        elif "刷新" in detail or "强制" in detail or "实时" in detail:
            title = "刷新 DF HDW source_sql"
        else:
            title = "获取 DF HDW source_sql"
    elif "source_sql" in detail and ("缓存" in detail or "写入" in detail or "保存" in detail):
        title = "写入 source_sql 缓存"
    elif "找到指标" in detail or "指标名称" in detail or "事实表" in detail or "度量值" in detail:
        title = "解析指标信息"
    elif "补取" in detail and "抽取逻辑" in detail:
        title = "补取 ADS/DWS/DIM source_sql"
    elif "生成各层 SQL" in detail or "生成四端" in detail or "生成四层" in detail:
        title = "生成四端 SQL"
    else:
        layer_match = re.search(r"\b(ADS|DWS|HDW|ODS)\s*层\s*SQL", detail)
        if layer_match:
            title = f"{layer_match.group(1)} 层 SQL"
        elif "已处理" in detail or "回填" in detail:
            title = "回填画布文件"
        elif "输出文件" in detail or "SQL 已保存" in detail:
            title = "写出脚本文件"
        else:
            title = "执行生成器步骤"
    return {"title": title, "status": status, "detail": detail}


def script_generation_step_percent(step: dict | None, current_percent: int = 5) -> int:
    if not step:
        return current_percent

    current = max(5, min(96, int(current_percent or 5)))
    title = str(step.get("title") or "")
    status = str(step.get("status") or "")
    detail = str(step.get("detail") or "")
    detail_upper = detail.upper()

    target = 0
    if title.startswith("查询指标"):
        target = 18
    elif title == "加载 ADS/DWS/DIM source_sql":
        target = 12 if status != "success" else 15
    elif title == "解析指标信息":
        target = 25
    elif title == "补取 ADS/DWS/DIM source_sql":
        target = 32
    elif title == "生成四端 SQL":
        target = 42 if "生成各层 SQL" in detail or detail.startswith("正在") else 10
    elif title == "ADS 层 SQL":
        target = 50 if "已生成" in detail else 44
    elif title == "DWS 层 SQL":
        target = 60 if "已生成" in detail else 54
    elif title == "HDW 层 SQL":
        target = 70 if "已生成" in detail else 64
    elif title in {"刷新 DF HDW source_sql", "补取 DF HDW source_sql", "获取 DF HDW source_sql"}:
        target = 82 if status == "success" else 74
    elif title == "ODS 层 SQL":
        target = 88 if "已生成" in detail else 84
    elif title == "写出脚本文件":
        target = 92
    elif title == "回填画布文件":
        target = 96
    elif "刷新 ADS 表" in detail:
        target = 30
    elif "刷新 DWS 表" in detail:
        target = 36
    elif "刷新 DIM 表" in detail:
        target = 40
    elif "DATAFACTORY" in detail_upper and "SOURCE_SQL" in detail_upper:
        target = 82 if status == "success" else 74

    if target:
        return max(current, min(96, target))

    # 未归类的日志只做早期缓慢推进，避免大量缓存/配置日志把进度推到接近完成。
    return max(current, min(40, current + 1))


def scale_script_generation_batch_percent(local_percent: int, indicator_index: int, indicator_total: int) -> int:
    if indicator_total <= 1:
        return max(5, min(96, int(local_percent or 5)))
    index = max(1, min(int(indicator_index or 1), indicator_total))
    start = 5 + int((index - 1) * 90 / indicator_total)
    end = 5 + int(index * 90 / indicator_total)
    span = max(1, end - start)
    local = max(5, min(96, int(local_percent or 5)))
    scaled = start + int((local - 5) * span / 91)
    return max(start, min(end, scaled))


def normalize_script_indicator_codes(value) -> list[str]:
    if isinstance(value, str):
        raw_codes = [item.strip() for item in value.split(",")]
    elif isinstance(value, list):
        raw_codes = [str(item or "").strip() for item in value]
    else:
        raw_codes = []
    codes: list[str] = []
    seen = set()
    for code in raw_codes:
        if not code or code in seen:
            continue
        seen.add(code)
        codes.append(code)
    return codes


def script_generation_operation(indicator_code: str = "", indicator_codes: list[str] | None = None) -> str:
    if indicator_code:
        return "single_script_generation"
    if indicator_codes:
        return "page_script_generation"
    return "script_generation"


def clone_script_generation_steps(steps: list[dict]) -> list[dict]:
    return [dict(step) for step in steps]


def json_response(handler: BaseHTTPRequestHandler, status: int, payload: dict) -> None:
    body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    handler.send_response(status)
    handler.send_header("Content-Type", "application/json; charset=utf-8")
    handler.send_header("Content-Length", str(len(body)))
    handler.end_headers()
    handler.wfile.write(body)


def read_json_body(handler: BaseHTTPRequestHandler) -> dict:
    length = int(handler.headers.get("Content-Length") or 0)
    if not length:
        return {}
    body = handler.rfile.read(length).decode("utf-8")
    return json.loads(body) if body else {}


def preserve_existing_passwords(payload: dict, config_file: Path) -> dict:
    if not config_file.exists():
        return payload
    try:
        existing = load_config(config_file).to_dict(include_password=True)
    except Exception:
        return payload
    merged = json.loads(json.dumps(payload, ensure_ascii=False))
    for key, source in (merged.get("data_sources") or {}).items():
        password = str(source.get("password") or "")
        if password and "***" not in password:
            continue
        existing_sources = existing.get("data_sources") or {}
        old_password = (existing_sources.get(key) or {}).get("password") or ""
        if not old_password and key == COMBINED_HDW_ODS_KEY:
            old_password = ((existing_sources.get("hdw") or {}).get("password") or (existing_sources.get("ods") or {}).get("password") or "")
        if old_password:
            source["password"] = old_password
    return merged


def result_zip(run_dir: Path) -> Path:
    zip_path = run_dir / "result.zip"
    excluded_parts = {"config", ".request-snapshots"}
    excluded_names = {
        "_environment_run.json",
        "_environment.json",
        "_legacy_bootstrap.json",
        "_legacy_migration.json",
        "_legacy_migration_incomplete.json",
    }
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        for path in sorted(run_dir.rglob("*")):
            relative = path.relative_to(run_dir)
            if (
                path.is_file()
                and not path.is_symlink()
                and path.name != zip_path.name
                and path.name not in excluded_names
                and not excluded_parts.intersection(relative.parts)
                and not any(part.startswith(".migration-") for part in relative.parts)
            ):
                archive.write(path, relative)
    return zip_path


def normalize_qc_condition_value(value):
    if isinstance(value, dict):
        return {str(key): normalize_qc_condition_value(value[key]) for key in sorted(value)}
    if isinstance(value, list):
        return sorted(normalize_qc_condition_value(item) for item in value)
    if value is None:
        return ""
    return str(value).strip()


def qc_condition_from_payload(payload: dict) -> dict:
    params = payload.get("params") if isinstance(payload.get("params"), dict) else {}
    indicator_codes = payload.get("indicator_codes") or []
    if isinstance(indicator_codes, str):
        indicator_codes = [item.strip() for item in indicator_codes.split(",") if item.strip()]
    return {
        "version": 2,
        "active_profile": str(payload.get("_active_profile") or "default").strip() or "default",
        "system": str(payload.get("system") or "").strip(),
        "folder_name": str(payload.get("folder_name") or "").strip(),
        "indicator_code": str(payload.get("indicator_code") or "").strip(),
        "indicator_codes": normalize_qc_condition_value(indicator_codes),
        "params": normalize_qc_condition_value(
            {
                "start": params.get("start", ""),
                "end": params.get("end", ""),
                "hospital_key": params.get("hospital_key", ""),
                "hospital_soid": params.get("hospital_soid", ""),
            }
        ),
    }


def qc_condition_signature(condition: dict) -> str:
    encoded = json.dumps(condition, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def saved_qc_results_index_path(runs_root: str | Path) -> Path:
    return Path(runs_root) / QC_SAVED_RESULTS_DIRNAME / "index.json"


def load_saved_qc_results_index(runs_root: str | Path) -> dict:
    path = saved_qc_results_index_path(runs_root)
    if not path.exists():
        return {"version": 1, "entries": {}}
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return {"version": 1, "entries": {}}
    entries = data.get("entries") if isinstance(data, dict) else {}
    return {"version": 1, "entries": entries if isinstance(entries, dict) else {}}


def write_saved_qc_results_index(runs_root: str | Path, index: dict) -> None:
    path = saved_qc_results_index_path(runs_root)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(index, ensure_ascii=False, indent=2), encoding="utf-8")


def save_qc_result_snapshot(runs_root: str | Path, run_id: str, payload: dict, progress: dict) -> dict:
    condition = qc_condition_from_payload(payload)
    signature = qc_condition_signature(condition)
    index = load_saved_qc_results_index(runs_root)
    entry = {
        "signature": signature,
        "condition": condition,
        "run_id": run_id,
        "saved_at": datetime.now().isoformat(timespec="seconds"),
        "folder_name": condition.get("folder_name", ""),
        "indicator_code": condition.get("indicator_code", ""),
        "status": progress.get("status", ""),
        "result": progress.get("result") or {},
    }
    index["entries"][signature] = entry
    write_saved_qc_results_index(runs_root, index)
    return entry


def read_run_json_file(run_dir: Path, filename: str, default):
    path = run_dir / filename
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else default


def read_run_text_file(run_dir: Path, filename: str, default: str = "") -> str:
    path = run_dir / filename
    return path.read_text(encoding="utf-8") if path.exists() else default


def query_saved_qc_result(runs_root: str | Path, payload: dict) -> dict:
    condition = qc_condition_from_payload(payload)
    signature = qc_condition_signature(condition)
    entry = load_saved_qc_results_index(runs_root).get("entries", {}).get(signature)
    if not entry:
        return {"found": False, "signature": signature, "condition": condition}
    run_id = str(entry.get("run_id") or "")
    run_dir = Path(runs_root) / run_id
    if not run_id or not run_dir.exists():
        return {"found": False, "signature": signature, "condition": condition, "stale": True}
    return {
        "found": True,
        "signature": signature,
        "condition": condition,
        "run_id": run_id,
        "saved_at": entry.get("saved_at", ""),
        "progress": read_run_json_file(run_dir, "progress.json", {}),
        "logs": read_run_text_file(run_dir, "run.log"),
        "layer_results": read_run_json_file(run_dir, "layer_check_results.json", []),
        "consistency_results": read_run_json_file(run_dir, "layer_consistency_results.json", []),
        "summary": read_run_json_file(run_dir, "summary.json", {}),
    }


def read_consistency_summary(run_dir: Path) -> dict:
    result_path = run_dir / "layer_consistency_results.json"
    rows = json.loads(result_path.read_text(encoding="utf-8")) if result_path.exists() else []
    consistent_count = sum(1 for row in rows if row.get("is_consistent") == "是")
    return {
        "consistent_count": consistent_count,
        "inconsistent_count": len(rows) - consistent_count,
        "consistency_count": len(rows),
        "consistency_path": str(result_path) if result_path.exists() else "",
    }


def test_datasource_connections(config_data, connect_func=None) -> dict:
    connect = connect_func or connect_data_source
    results = {}
    raw_sources = normalize_sources(dict((config_data or {}).get("data_sources") or {}))
    source_definitions = (
        ("odr", "ODR"),
        (COMBINED_HDW_ODS_KEY, "HDW/ODS"),
        (DATAFACTORY_KEY, "DF 数据库"),
    )
    for key, default_name in source_definitions:
        raw_source = raw_sources.get(key)
        if not isinstance(raw_source, dict):
            results[key] = {
                "status": "unconfigured",
                "name": default_name,
                "error": "未维护数据源配置",
            }
            continue
        try:
            source = DataSourceEntry.from_dict(key, raw_source)
        except Exception as exc:
            results[key] = {
                "status": "failed",
                "name": str(raw_source.get("name") or default_name),
                "error": f"配置格式错误: {str(exc).strip() or exc.__class__.__name__}",
            }
            continue
        if not source.enabled:
            results[key] = {"status": "disabled", "name": source.name, "error": ""}
            continue
        missing_fields = [
            field_name
            for field_name in ("host", "database", "username")
            if not getattr(source, field_name)
        ]
        if missing_fields:
            results[key] = {
                "status": "unconfigured",
                "name": source.name or default_name,
                "error": f"未维护完整，缺少: {', '.join(missing_fields)}",
            }
            continue
        conn = None
        cursor = None
        try:
            conn = connect(source.key, source_entry=source)
            cursor = conn.cursor()
            cursor.execute("select 1 as bi_value")
            cursor.fetchall()
            results[key] = {"status": "ready", "name": source.name, "error": ""}
        except Exception as exc:
            message = str(exc).strip() or exc.__class__.__name__
            target = f"{source.host}:{source.port}/{source.database}"
            results[key] = {"status": "failed", "name": source.name, "error": f"连接 {target} 失败: {message}"}
        finally:
            if cursor is not None and hasattr(cursor, "close"):
                cursor.close()
            if conn is not None and hasattr(conn, "close"):
                conn.close()
    failed = {
        key: item
        for key, item in results.items()
        if item["status"] in {"failed", "unconfigured"}
    }
    ready_count = sum(1 for item in results.values() if item["status"] == "ready")
    return {
        "status": "partial" if failed and ready_count else "failed" if failed else "ready",
        "mode": "direct_query",
        "test_sql": "select 1 as bi_value",
        "sources": results,
        "failed": failed,
    }


DATAFACTORY_JOB_RELATIONS_SQL = """
SELECT DISTINCT
  parent.id AS parent_job_id,
  parent.job_name AS parent_job_name,
  child.id AS child_job_id,
  child.job_name AS child_job_name,
  child.org_id,
  org.org_name
FROM datatransfer_job child
JOIN datatransfer_job parent
  ON child.parent_id = parent.id
 AND child.org_id = parent.org_id
LEFT JOIN sys_org org ON child.org_id = org.org_id
WHERE parent.is_del = 0
  AND parent.is_enable = 0
  AND child.is_del = 0
  AND child.is_enable = 0
ORDER BY parent.job_name, child.job_name, child.org_id
"""

# 新版 DF（2612 数据集成）作业模型：etl_job 为父作业、etl_task 为子任务；
# 旧版 datatransfer_job 在新版库里是空表，因此旧查询命中 0 行时回退到这套查询。
DATAFACTORY_JOB_RELATIONS_NEW_SQL = """
SELECT DISTINCT
  parent.id AS parent_job_id,
  parent.job_name AS parent_job_name,
  child.id AS child_job_id,
  child.task_name AS child_job_name,
  child.org_id,
  COALESCE(org.org_name, '') AS org_name
FROM etl_task child
JOIN etl_job parent ON child.job_id = parent.id
LEFT JOIN sys_org org ON child.org_id = org.org_id
WHERE COALESCE(parent.is_del, 0) = 0
  AND COALESCE(child.is_del, 0) = 0
ORDER BY parent.job_name, child.task_name, child.org_id
"""

# 机构清单优先走 DF 系统接口（登录账号即可拿到全部机构），DF 数据库未
# 配置/不可达时仍能填充“当前机构”下拉。
DATAFACTORY_ORG_INFO_PATH = "/portalService/portal/login/getHospitalInfo"

# 机构下拉不能只取“有作业的机构”：新建但尚未导入作业的机构（例如
# 2612发版-基准）在 datatransfer_job 里没有任何行，也必须能选中。
DATAFACTORY_ORGS_SQL = """
SELECT org_id, org_name
FROM sys_org
WHERE org_id <> 0
  AND COALESCE(is_del, 0) = 0
ORDER BY org_name
"""


def stringify_db_value(value) -> str:
    return "" if value is None else str(value)


def list_datafactory_job_relations(config, connect_func=None, df_version=None) -> dict:
    source = config.data_sources.get(DATAFACTORY_KEY)
    if source is None or not source.enabled:
        raise ValueError("请先在数据源维护中配置并启用 DF 数据库")

    version = str(df_version or "").strip()
    # 指定版本时严格按版本选择作业模型：V2604+ 只查 etl_job/etl_task，旧版本只查
    # datatransfer_job；未指定版本时保留旧的“先旧表、空表再新表”兼容探测。
    use_new_logic = datafactory_uses_new_logic(version) if version else None
    connect = connect_func or connect_data_source
    conn = None
    cursor = None
    try:
        conn = connect(source.key, source_entry=source)
        cursor = conn.cursor()
        rows = []
        if use_new_logic is True:
            cursor.execute(DATAFACTORY_JOB_RELATIONS_NEW_SQL)
            rows = cursor.fetchall()
        elif use_new_logic is False:
            cursor.execute(DATAFACTORY_JOB_RELATIONS_SQL)
            rows = cursor.fetchall()
        else:
            try:
                cursor.execute(DATAFACTORY_JOB_RELATIONS_SQL)
                rows = cursor.fetchall()
            except Exception:
                # 纯新版 DF 库没有 datatransfer_job；事务已失败，回滚后再查新表。
                rows = []
                if hasattr(conn, "rollback"):
                    conn.rollback()
            if not rows:
                # 新版 DF 库：旧表 datatransfer_job 为空或不存在，改查 etl_job / etl_task。
                try:
                    cursor.execute(DATAFACTORY_JOB_RELATIONS_NEW_SQL)
                    rows = cursor.fetchall()
                except Exception:
                    rows = []
    finally:
        if cursor is not None and hasattr(cursor, "close"):
            cursor.close()
        if conn is not None and hasattr(conn, "close"):
            conn.close()

    jobs = []
    for row in rows:
        jobs.append(
            {
                "parent_job_id": stringify_db_value(row[0]),
                "parent_job_name": stringify_db_value(row[1]),
                "child_job_id": stringify_db_value(row[2]),
                "child_job_name": stringify_db_value(row[3]),
                "org_id": stringify_db_value(row[4]),
                "org_name": stringify_db_value(row[5]),
            }
        )
    return {"count": len(jobs), "jobs": jobs}


def fetch_datafactory_orgs_via_api(script_config, timeout: int | None = None) -> list[dict[str, str]]:
    """通过 DF 系统接口获取全部机构：/portalService/portal/login/getHospitalInfo。

    入参只有维护的登录账号（userId）。接口不可用、未配置账号或返回结构
    异常时返回空列表，由调用方回退到 DF 数据库的 sys_org 查询。
    """
    if script_config is None:
        return []
    base_url = normalize_system_base_url(str(getattr(script_config, "df_host", "") or ""))
    user_id = str(getattr(script_config, "df_username", "") or "").strip()
    if not base_url or not user_id:
        return []
    url = base_url + DATAFACTORY_ORG_INFO_PATH
    payload = json.dumps({"userId": user_id}, ensure_ascii=False).encode("utf-8")
    request = urllib.request.Request(
        url,
        data=payload,
        headers={"Content-Type": "application/json", "Accept": "application/json"},
        method="POST",
    )
    wait = int(timeout or min(8, datafactory_api_request_timeout(script_config)))
    try:
        with urllib.request.urlopen(request, timeout=wait) as response:
            body = json.loads(response.read().decode("utf-8"))
    except Exception:
        return []
    if not isinstance(body, dict) or body.get("success") is False:
        return []
    rows = body.get("data")
    if isinstance(rows, dict):
        rows = rows.get("list") or rows.get("records") or []
    orgs: list[dict[str, str]] = []
    seen: set[str] = set()
    for row in rows or []:
        if not isinstance(row, dict):
            continue
        org_id = str(row.get("dataId") or row.get("orgId") or "").strip()
        org_name = str(row.get("dataName") or row.get("orgName") or "").strip()
        if not org_id or org_id == "0" or org_id in seen:
            continue
        seen.add(org_id)
        orgs.append({"org_id": org_id, "org_name": org_name or org_id})
    return orgs


def list_datafactory_orgs(config, connect_func=None, script_config=None) -> list[dict[str, str]]:
    """列出 DF 全部可用机构，供“当前机构”下拉使用。

    优先走 DF 系统接口（与 DF Web 登录同一套账号），接口不可用时回退到
    DF 数据库 sys_org。机构清单与作业清单解耦：没有作业的机构也要出现。
    """
    api_orgs = fetch_datafactory_orgs_via_api(script_config)
    if api_orgs:
        return api_orgs
    source = config.data_sources.get(DATAFACTORY_KEY)
    if source is None or not source.enabled:
        return []
    connect = connect_func or connect_data_source
    conn = None
    cursor = None
    try:
        conn = connect(source.key, source_entry=source)
        cursor = conn.cursor()
        cursor.execute(DATAFACTORY_ORGS_SQL)
        rows = cursor.fetchall()
    except Exception:
        return []
    finally:
        if cursor is not None and hasattr(cursor, "close"):
            cursor.close()
        if conn is not None and hasattr(conn, "close"):
            conn.close()

    orgs = []
    for row in rows or []:
        org_id = stringify_db_value(row[0]).strip()
        if not org_id or org_id == "0":
            continue
        orgs.append(
            {
                "org_id": org_id,
                "org_name": stringify_db_value(row[1]).strip() or org_id,
            }
        )
    return orgs


def datafactory_job_relation_key(row: dict) -> tuple[str, str, str, str, str]:
    return (
        str(row.get("parent_job_id") or ""),
        str(row.get("parent_job_name") or ""),
        str(row.get("child_job_id") or ""),
        str(row.get("child_job_name") or ""),
        str(row.get("org_id") or ""),
    )


def datafactory_job_matches_target(row: dict, target: dict) -> bool:
    row_key = datafactory_job_relation_key(row)
    target_key = datafactory_job_relation_key(target)
    if row_key == target_key:
        return True
    target_child_id = str(target.get("child_job_id") or "").strip()
    target_org_id = str(target.get("org_id") or "").strip()
    if target_child_id and target_org_id:
        return (
            str(row.get("child_job_id") or "").strip() == target_child_id
            and str(row.get("org_id") or "").strip() == target_org_id
        )
    target_child_name = str(target.get("child_job_name") or "").strip()
    target_parent_name = str(target.get("parent_job_name") or "").strip()
    if target_child_name and target_parent_name:
        return (
            str(row.get("child_job_name") or "").strip() == target_child_name
            and str(row.get("parent_job_name") or "").strip() == target_parent_name
            and (not target_org_id or str(row.get("org_id") or "").strip() == target_org_id)
        )
    return False


def select_datafactory_jobs_for_targets(jobs: list[dict], target_jobs=None) -> list[dict]:
    targets = normalize_job_targets(target_jobs)
    if not targets:
        return list(jobs or [])
    selected = [row for row in jobs or [] if any(datafactory_job_matches_target(row, target) for target in targets)]
    if not selected:
        raise ValueError("未在 DF 作业清单中匹配到指定作业")
    return selected


def copy_datafactory_extract_metadata(target: dict, source: dict | None) -> dict:
    if not source:
        return target
    for key in ("extract_script_fetched_at",):
        value = str(source.get(key) or "").strip()
        if value:
            target[key] = value
    return target


def merge_datafactory_extract_metadata(jobs: list[dict], existing_jobs: list[dict]) -> list[dict]:
    existing_by_key = {datafactory_job_relation_key(row): row for row in existing_jobs if isinstance(row, dict)}
    merged = []
    for job in jobs:
        next_job = dict(job)
        copy_datafactory_extract_metadata(next_job, existing_by_key.get(datafactory_job_relation_key(next_job)))
        merged.append(next_job)
    return merged


def empty_datafactory_job_relations_cache(cache_path: Path) -> dict:
    return {
        "exists": False,
        "cache_path": str(cache_path),
        "refreshed_at": "",
        "extract_scripts_refreshed_at": "",
        "count": 0,
        "jobs": [],
        "orgs": [],
    }


def load_datafactory_job_relations_cache(cache_path: str | Path) -> dict:
    path = Path(cache_path)
    if not path.exists():
        return empty_datafactory_job_relations_cache(path)
    data = json.loads(path.read_text(encoding="utf-8"))
    jobs = data.get("jobs") if isinstance(data, dict) else []
    if not isinstance(jobs, list):
        jobs = []
    orgs = data.get("orgs") if isinstance(data, dict) else []
    if not isinstance(orgs, list):
        orgs = []
    return {
        "exists": True,
        "cache_path": str(path),
        "refreshed_at": str(data.get("refreshed_at") or ""),
        "extract_scripts_refreshed_at": str(data.get("extract_scripts_refreshed_at") or ""),
        "count": len(jobs),
        "jobs": jobs,
        "orgs": orgs,
    }


def write_datafactory_job_relations_cache(cache_path: str | Path, payload: dict) -> dict:
    path = Path(cache_path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    return load_datafactory_job_relations_cache(path)


def save_datafactory_job_relations_cache(cache_path: str | Path, data: dict) -> dict:
    path = Path(cache_path)
    jobs = data.get("jobs") if isinstance(data, dict) else []
    if not isinstance(jobs, list):
        jobs = []
    existing = load_datafactory_job_relations_cache(path) if path.exists() else empty_datafactory_job_relations_cache(path)
    jobs = merge_datafactory_extract_metadata(jobs, existing.get("jobs") or [])
    orgs = data.get("orgs") if isinstance(data, dict) else None
    if not isinstance(orgs, list):
        orgs = existing.get("orgs") or []
    payload = {
        "refreshed_at": datetime.now().astimezone().isoformat(timespec="seconds"),
        "extract_scripts_refreshed_at": existing.get("extract_scripts_refreshed_at") or "",
        "count": len(jobs),
        "jobs": jobs,
        "orgs": orgs,
    }
    return write_datafactory_job_relations_cache(path, payload)


def merge_datafactory_orgs(primary: list[dict], secondary: list[dict] | None) -> list[dict]:
    """合并机构列表：保留 primary 顺序，补齐 secondary 中未出现的机构。"""
    merged: list[dict] = []
    seen: set[str] = set()
    for org in list(primary or []) + list(secondary or []):
        if not isinstance(org, dict):
            continue
        org_id = str(org.get("org_id") or "").strip()
        if not org_id or org_id in seen:
            continue
        seen.add(org_id)
        merged.append(org)
    return merged


def refresh_datafactory_job_relations_cache(
    config,
    cache_path: str | Path,
    connect_func=None,
    script_config=None,
) -> dict:
    data = list_datafactory_job_relations(
        config,
        connect_func=connect_func,
        df_version=getattr(script_config, "df_version", None) if script_config is not None else None,
    )
    orgs = list_datafactory_orgs(config, connect_func=connect_func, script_config=script_config)
    if orgs:
        data["orgs"] = orgs
    return save_datafactory_job_relations_cache(cache_path, data)


def normalize_datafactory_job_text(value: str) -> str:
    return re.sub(r"\s+", " ", str(value or "").strip()).upper()


def normalize_datafactory_child_table_name(job_name: str) -> str:
    raw_name = str(job_name or "").strip()
    # DataFactory 的展示名称常附带中文/英文括号说明；说明不是物理表名。
    raw_name = re.sub(r"\s*[（(][^（）()]*[）)]\s*$", "", raw_name)
    name = normalize_source_table_name(raw_name)
    # WN_ 是三方中间库作业命名空间，不属于 HDW 表名。
    if name.upper().startswith("WN_"):
        name = name[3:]
    for suffix in ("定时同步", "同步"):
        if name.endswith(suffix):
            name = name[: -len(suffix)].strip()
            break
    return re.sub(r"_(?:5[0-9X]|60)$", "", name, flags=re.IGNORECASE)


def datafactory_script_output_root(source_sql_dir: str | Path) -> Path:
    root = Path(source_sql_dir)
    return root if root.name == DATAFACTORY_SCRIPT_DIRNAME else root / DATAFACTORY_SCRIPT_DIRNAME


def safe_datafactory_filename_part(value: str) -> str:
    part = str(value or "").strip()
    part = re.sub(r'[\\/:*?"<>|\s]+', "_", part)
    part = re.sub(r"_+", "_", part).strip("._ ")
    return part or "target"


def datafactory_script_output_filename(job_name: str) -> str:
    return f"{safe_datafactory_filename_part(job_name)}_sql_scripts.md"


def datafactory_script_org_dir_name(org_id: str, org_name: str = "") -> str:
    org = safe_datafactory_filename_part(org_id or org_name or "default")
    return f"org_{org}"


def iter_datafactory_job_script_sections(text: str, source_path: str | Path = ""):
    content = text or ""
    section_pattern = re.compile(r"^##\s+子作业[^\n]*\n([\s\S]*?)(?=^##\s+子作业|\Z)", re.MULTILINE)
    header_pattern = re.compile(r"^##\s+子作业[^\n]*\(job(?P<job_id>.*?)\s+-\s+(?P<job_name>.*?)\)\s*$")
    for match in section_pattern.finditer(content):
        full_section = match.group(0)
        header = full_section.splitlines()[0] if full_section.splitlines() else ""
        header_match = header_pattern.match(header)
        if not header_match:
            continue
        body = match.group(1) or ""
        sql_match = re.search(r"```sql\s*([\s\S]*?)```", body, re.IGNORECASE)
        target_match = re.search(r"目标表\s*[:：]\s*([^\n]+)", body, re.IGNORECASE)
        target_tables = []
        if target_match:
            target_tables = [
                normalize_source_table_name(part)
                for part in re.split(r"[,，]\s*", target_match.group(1))
                if normalize_source_table_name(part)
            ]
        source_sql = sql_match.group(1).strip() if sql_match else ""
        yield {
            "child_job_id": str(header_match.group("job_id") or "").strip(),
            "child_job_name": str(header_match.group("job_name") or "").strip(),
            "target_tables": target_tables,
            "source_sql": source_sql,
            "source": str(source_path),
        }


def iter_saved_datafactory_job_scripts(source_sql_dir: str | Path):
    for datafactory_dir in iter_datafactory_markdown_dirs(Path(source_sql_dir)):
        for path in iter_datafactory_markdown_paths(datafactory_dir):
            try:
                text = path.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            for section in iter_datafactory_job_script_sections(text, source_path=path):
                yield section


def datafactory_job_script_match_score(row: dict, section: dict) -> int:
    score = 0
    child_id = str(row.get("child_job_id") or "").strip()
    child_name = normalize_datafactory_job_text(row.get("child_job_name") or "")
    child_table = normalize_datafactory_child_table_name(row.get("child_job_name") or "")
    section_id = str(section.get("child_job_id") or "").strip()
    section_name = normalize_datafactory_job_text(section.get("child_job_name") or "")
    section_table = normalize_datafactory_child_table_name(section.get("child_job_name") or "")
    if child_id and child_id == section_id:
        score += 20
    if child_name and child_name == section_name:
        score += 10
    if child_table and child_table == section_table:
        score += 5
    if child_table and child_table in set(section.get("target_tables") or []):
        score += 3
    org_id = str(row.get("org_id") or "").strip()
    source_path = str(section.get("source") or "")
    if org_id and datafactory_script_org_dir_name(org_id) in source_path:
        score += 4
    return score


def datafactory_job_matches_saved_section(row: dict, section: dict) -> bool:
    """有子作业 ID 时只按 ID 精确匹配，避免把同名/同目标表的其他作业脚本当成本作业。"""
    child_id = str(row.get("child_job_id") or "").strip()
    if child_id:
        return child_id == str(section.get("child_job_id") or "").strip()
    return datafactory_job_script_match_score(row, section) > 0


def find_saved_datafactory_job_script(source_sql_dir: str | Path, row: dict) -> dict | None:
    sections = list(iter_saved_datafactory_job_scripts(source_sql_dir))
    child_id = str(row.get("child_job_id") or "").strip()
    if child_id:
        exact_sections = [
            section
            for section in sections
            if str(section.get("child_job_id") or "").strip() == child_id
        ]
        if exact_sections:
            sections = exact_sections
    matches = []
    for section in sections:
        score = datafactory_job_script_match_score(row, section)
        if score <= 0:
            continue
        source_sql = str(section.get("source_sql") or "").strip()
        if not source_sql:
            continue
        source = Path(section.get("source") or "")
        try:
            mtime = source.stat().st_mtime
        except OSError:
            mtime = 0
        matches.append((score, mtime, section))
    if not matches:
        return None
    matches.sort(key=lambda item: (item[0], item[1]), reverse=True)
    return matches[0][2]


def datafactory_db_config_from_active(config) -> dict:
    source = config.data_sources.get(DATAFACTORY_KEY)
    if source is None or not source.enabled:
        raise ValueError("请先在数据源维护中配置并启用 DF 数据库")
    return {
        "host": source.host,
        "port": source.port,
        "database": source.database,
        "username": source.username,
        "password": source.password,
        "schema": source.schema,
        "connect_timeout": source.connect_timeout,
        "sslmode": source.sslmode,
    }


def datafactory_request_timeout(config) -> int:
    return max(1, min(int(config.timeout or 600), 30))


def build_datafactory_extract_config(script_config, datasource_config, org_id: str, org_name: str = "") -> dict:
    base_url = normalize_system_base_url(script_config.df_host)
    if not base_url:
        raise ValueError("请先在脚本来源维护数据工厂 IP/地址")
    if not script_config.df_username or not script_config.df_password:
        raise ValueError("请先在脚本来源维护数据工厂账号和密码")
    request_timeout = datafactory_request_timeout(script_config)
    return {
        "df_version": str(getattr(script_config, "df_version", "") or ""),
        "db": datafactory_db_config_from_active(datasource_config),
        "api": {
            "base_url": base_url,
            "login": {
                "username": script_config.df_username,
                "password": script_config.df_password,
                "login_page": "/webui-datafactory/login/",
            },
            "accept_system_org": org_id or script_config.datafactory_org_id or "1",
            "timeout": script_config.timeout,
            "login_timeout": request_timeout,
            "request_timeout": request_timeout,
        },
        "job": {
            "org_id": org_id or script_config.datafactory_org_id or "1",
            "org_name": org_name or script_config.datafactory_org_name,
        },
    }


def group_datafactory_jobs(jobs: list[dict]) -> list[dict]:
    groups: dict[tuple[str, str, str, str], dict] = {}
    for row in jobs:
        parent_id = str(row.get("parent_job_id") or "").strip()
        parent_name = str(row.get("parent_job_name") or "").strip()
        org_id = str(row.get("org_id") or "").strip()
        org_name = str(row.get("org_name") or "").strip()
        if not parent_id and not parent_name:
            continue
        key = (parent_id, parent_name, org_id, org_name)
        groups.setdefault(
            key,
            {
                "parent_job_id": parent_id,
                "parent_job_name": parent_name,
                "org_id": org_id,
                "org_name": org_name,
                "jobs": [],
            },
        )["jobs"].append(row)
    return list(groups.values())


def datafactory_fetch_timeout(group_job_count: int) -> int:
    """按父作业子任务数量放大子进程超时，避免大作业被 300s 固定超时打断。"""
    estimated = 60 + int(group_job_count or 0) * 4
    return min(DATAFACTORY_SCRIPT_FETCH_MAX_TIMEOUT_SECONDS, max(DATAFACTORY_SCRIPT_FETCH_TIMEOUT_SECONDS, estimated))


def fetch_and_save_datafactory_job_scripts(
    cache_path: str | Path,
    script_config,
    datasource_config,
    progress_callback=None,
    cancel_callback=None,
    target_jobs=None,
    missing_only: bool = False,
) -> dict:
    cache = load_datafactory_job_relations_cache(cache_path)
    all_jobs = cache.get("jobs") or []
    if not all_jobs:
        raise ValueError("未找到本地 DF 作业清单缓存，请先点击刷新并保存")
    jobs = select_datafactory_jobs_for_targets(all_jobs, target_jobs)
    if missing_only:
        jobs = jobs_missing_extract_scripts(jobs)
        if not jobs:
            return {
                "refreshed_at": cache.get("refreshed_at") or "",
                "extract_scripts_refreshed_at": cache.get("extract_scripts_refreshed_at") or "",
                "count": len(all_jobs),
                "jobs": all_jobs,
                "orgs": cache.get("orgs") or [],
                "group_count": 0,
                "success_group_count": 0,
                "failed_group_count": 0,
                "fetched_job_count": 0,
                "skipped": True,
                "message": "DF 抽取脚本已全部获取，没有需要补齐的子作业",
            }

    source_sql_dir = Path(script_config.source_sql_dir)
    output_root = datafactory_script_output_root(source_sql_dir)
    extractor_script = RESOURCE_ROOT / "app" / "script_runtime" / "datafactory_old_job" / "scripts" / "get_job_sql.py"
    if not extractor_script.exists():
        raise FileNotFoundError(f"未找到 DF 抽取脚本提取器: {extractor_script}")

    groups = group_datafactory_jobs(jobs)
    total_groups = len(groups)
    # 父作业的子任务总数按清单全量统计（本次可能只选了其中一行）。
    parent_job_counts: dict[tuple[str, str], int] = {}
    for row in all_jobs:
        count_key = (str(row.get("parent_job_id") or ""), str(row.get("org_id") or ""))
        parent_job_counts[count_key] = parent_job_counts.get(count_key, 0) + 1
    fetched_at = datetime.now().astimezone().isoformat(timespec="seconds")
    group_results = []
    succeeded_keys: set[tuple[str, str, str, str, str]] = set()
    env = os.environ.copy()
    env["PYTHONIOENCODING"] = "utf-8"
    env["PYTHONUNBUFFERED"] = "1"

    with tempfile.TemporaryDirectory(prefix="df-job-scripts-") as tmp:
        tmp_root = Path(tmp)
        for index, group in enumerate(groups, start=1):
            if cancel_callback and cancel_callback():
                raise ScriptGenerationCancelled("已取消 DF 抽取脚本获取")
            org_id = str(group.get("org_id") or "")
            org_name = str(group.get("org_name") or "")
            parent_name = str(group.get("parent_job_name") or "")
            parent_id = str(group.get("parent_job_id") or "")
            display_name = parent_name or parent_id
            if progress_callback:
                progress_callback(
                    {
                        "index": index,
                        "total": total_groups,
                        "status": "running",
                        "parent_job_id": parent_id,
                        "parent_job_name": parent_name,
                        "org_id": org_id,
                        "org_name": org_name,
                        "message": f"正在获取 DF 父作业 {index}/{total_groups}: {display_name}",
                    }
                )
            group_output_dir = output_root / datafactory_script_org_dir_name(org_id, org_name)
            group_output_dir.mkdir(parents=True, exist_ok=True)
            group_config = build_datafactory_extract_config(script_config, datasource_config, org_id, org_name)
            config_path = tmp_root / f"datafactory_old_job_{safe_datafactory_filename_part(org_id or 'default')}_{len(group_results)}.json"
            config_path.write_text(json.dumps(group_config, ensure_ascii=False, indent=2), encoding="utf-8")
            cmd = [sys.executable, str(extractor_script), str(config_path), display_name]
            if parent_id:
                cmd.extend(["--job-id", parent_id])
            output_file = group_output_dir / datafactory_script_output_filename(display_name)
            try:
                completed = subprocess.run(
                    cmd,
                    cwd=str(group_output_dir),
                    text=True,
                    capture_output=True,
                    timeout=datafactory_fetch_timeout(
                        parent_job_counts.get((parent_id, org_id), len(group.get("jobs") or []))
                    ),
                    env=env,
                )
            except subprocess.TimeoutExpired as exc:
                result_item = {
                    "parent_job_id": parent_id,
                    "parent_job_name": parent_name,
                    "org_id": org_id,
                    "status": "failed",
                    "message": f"抽取脚本获取超时: {exc}",
                }
                group_results.append(result_item)
                if progress_callback:
                    progress_callback({**result_item, "index": index, "total": total_groups})
                continue
            except OSError as exc:
                result_item = {
                    "parent_job_id": parent_id,
                    "parent_job_name": parent_name,
                    "org_id": org_id,
                    "status": "failed",
                    "message": str(exc),
                }
                group_results.append(result_item)
                if progress_callback:
                    progress_callback({**result_item, "index": index, "total": total_groups})
                continue

            if int(completed.returncode or 0) != 0:
                detail = "\n".join(part for part in ((completed.stdout or "").strip(), (completed.stderr or "").strip()) if part)
                if len(detail) > 800:
                    detail = detail[:800] + "..."
                result_item = {
                    "parent_job_id": parent_id,
                    "parent_job_name": parent_name,
                    "org_id": org_id,
                    "status": "failed",
                    "message": detail or "DF 抽取脚本提取器返回非零退出码",
                }
                group_results.append(result_item)
                if progress_callback:
                    progress_callback({**result_item, "index": index, "total": total_groups})
                continue

            if not output_file.exists():
                markdown_files = sorted(group_output_dir.glob("*_sql_scripts.md"), key=lambda path: path.stat().st_mtime, reverse=True)
                output_file = markdown_files[0] if markdown_files else output_file
            sections = []
            if output_file.exists():
                sections = list(iter_datafactory_job_script_sections(output_file.read_text(encoding="utf-8", errors="ignore"), output_file))
            if not sections:
                # 新版 DF 的 REMOTESHELL 等任务只有脚本命令、没有可提取 SQL。
                result_item = {
                    "parent_job_id": parent_id,
                    "parent_job_name": parent_name,
                    "org_id": org_id,
                    "status": "skipped",
                    "script_path": str(output_file),
                    "section_count": 0,
                    "matched_job_count": 0,
                    "message": "DF 未返回可用 SQL（该父作业多为 REMOTESHELL/脚本类任务）",
                }
                group_results.append(result_item)
                if progress_callback:
                    progress_callback({**result_item, "index": index, "total": total_groups})
                continue
            matched_count = 0
            for row in group.get("jobs") or []:
                matched_section = next(
                    (
                        section
                        for section in sections
                        if str(section.get("source_sql") or "").strip()
                        and datafactory_job_matches_saved_section(row, section)
                    ),
                    None,
                )
                if matched_section:
                    succeeded_keys.add(datafactory_job_relation_key(row))
                    matched_count += 1
            result_item = {
                "parent_job_id": parent_id,
                "parent_job_name": parent_name,
                "org_id": org_id,
                "status": "success",
                "script_path": str(output_file),
                "section_count": len(sections),
                "matched_job_count": matched_count,
            }
            group_results.append(result_item)
            if progress_callback:
                progress_callback({**result_item, "index": index, "total": total_groups})

    updated_jobs = []
    for row in all_jobs:
        next_row = dict(row)
        if datafactory_job_relation_key(next_row) in succeeded_keys:
            next_row["extract_script_fetched_at"] = fetched_at
        updated_jobs.append(next_row)
    payload = {
        "refreshed_at": cache.get("refreshed_at") or "",
        "extract_scripts_refreshed_at": fetched_at,
        "count": len(updated_jobs),
        "jobs": updated_jobs,
        "orgs": cache.get("orgs") or [],
    }
    saved = write_datafactory_job_relations_cache(cache_path, payload)
    failed_groups = [item for item in group_results if item.get("status") != "success"]
    return {
        **saved,
        "group_count": len(groups),
        "success_group_count": len(groups) - len(failed_groups),
        "failed_group_count": len(failed_groups),
        "fetched_job_count": len(succeeded_keys),
        "results": group_results,
    }


def run_datafactory_job_script_fetch_job(
    run_id: str,
    cache_path: str | Path,
    script_config,
    datasource_config,
    store: RunStore,
    target_jobs=None,
    missing_only: bool = False,
) -> None:
    operation = "datafactory_job_script_fetch"
    run_dir = store.run_path(run_id)
    totals = {
        "groups": 0,
        "completed_groups": 0,
        "success_groups": 0,
        "failed_groups": 0,
        "fetched_jobs": 0,
    }
    completed_keys = set()

    def progress_callback(event: dict) -> None:
        total = max(int(event.get("total") or totals["groups"] or 1), 1)
        index = max(int(event.get("index") or 0), 0)
        status = str(event.get("status") or "running")
        parent_name = str(event.get("parent_job_name") or event.get("parent_job_id") or "-")
        org_id = str(event.get("org_id") or "")
        totals["groups"] = max(totals["groups"], total)
        if status != "running":
            key = (index, str(event.get("parent_job_id") or ""), parent_name, org_id)
            if key not in completed_keys:
                completed_keys.add(key)
                totals["completed_groups"] += 1
                if status == "success":
                    totals["success_groups"] += 1
                    totals["fetched_jobs"] += int(event.get("matched_job_count") or 0)
                else:
                    totals["failed_groups"] += 1
        completed = max(totals["completed_groups"], min(index - 1 if status == "running" else index, total))
        percent = min(95, 5 + int(completed * 90 / total))
        if status == "running":
            current_step = str(event.get("message") or f"正在获取 DF 父作业 {index}/{total}: {parent_name}")
        elif status == "success":
            current_step = f"已获取 DF 父作业 {index}/{total}: {parent_name}"
        else:
            current_step = f"DF 父作业获取失败 {index}/{total}: {parent_name}"
        store.update_progress(
            run_id,
            status="running",
            percent=percent,
            current_step=current_step,
            totals=dict(totals),
            result={"operation": operation, "run_id": run_id},
        )


        if status == "running":
            store.append_log(run_id, current_step)
        elif status == "success":
            store.append_log(run_id, f"{current_step}，匹配 {int(event.get('matched_job_count') or 0)} 个子作业")
        else:
            store.append_log(run_id, f"{current_step}: {event.get('message') or ''}".rstrip())

    try:
        store.update_progress(
            run_id,
            status="running",
            percent=1,
            current_step="准备获取 DF 抽取脚本",
            totals=dict(totals),
            result={"operation": operation, "run_id": run_id},
        )
        store.append_log(run_id, "开始获取并保存 DF 抽取脚本")
        fetch_kwargs = {
            "progress_callback": progress_callback,
            "cancel_callback": lambda: store.is_cancel_requested(run_id),
        }
        if target_jobs is not None and callable_accepts_argument(fetch_and_save_datafactory_job_scripts, "target_jobs"):
            fetch_kwargs["target_jobs"] = target_jobs
        if missing_only and callable_accepts_argument(fetch_and_save_datafactory_job_scripts, "missing_only"):
            fetch_kwargs["missing_only"] = True
        data = fetch_and_save_datafactory_job_scripts(
            cache_path,
            script_config,
            datasource_config,
            **fetch_kwargs,
        )
        def int_result(name: str, fallback: int = 0) -> int:
            value = data.get(name)
            return int(value) if value is not None else int(fallback or 0)

        final_totals = {
            "groups": int_result("group_count", totals["groups"]),
            "completed_groups": int_result("group_count", totals["completed_groups"]),
            "success_groups": int_result("success_group_count", totals["success_groups"]),
            "failed_groups": int_result("failed_group_count", totals["failed_groups"]),
            "fetched_jobs": int_result("fetched_job_count", totals["fetched_jobs"]),
        }
        failed_groups = final_totals["failed_groups"]
        message = str(data.get("message") or f"DF 抽取脚本已获取并保存，命中 {final_totals['fetched_jobs']} 个子作业")
        if failed_groups and not data.get("skipped"):
            message = f"{message}，{failed_groups} 个父作业获取失败"
        result = {**data, "operation": operation, "run_id": run_id, "message": message}
        (run_dir / "datafactory_job_script_fetch_result.json").write_text(
            json.dumps(result, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        store.update_progress(
            run_id,
            status="success",
            percent=100,
            current_step=message,
            totals=final_totals,
            result=result,
        )
        store.append_log(run_id, message)
    except ScriptGenerationCancelled as exc:
        message = str(exc) or "已取消 DF 抽取脚本获取"
        store.update_progress(
            run_id,
            status="cancelled",
            percent=100,
            current_step=message,
            totals=dict(totals),
            result={"operation": operation, "run_id": run_id},
        )
        store.append_log(run_id, message)
    except Exception as exc:
        (run_dir / "error.log").write_text(traceback.format_exc(), encoding="utf-8")
        store.append_log(run_id, f"DF 抽取脚本获取失败: {exc}")
        store.update_progress(
            run_id,
            status="failed",
            percent=100,
            current_step="失败",
            error=str(exc),
            totals=dict(totals),
            result={"operation": operation, "run_id": run_id},
        )


def run_odr_job_script_fetch_job(
    run_id: str,
    cache_path: str | Path,
    script_config,
    datasource_config_path: str | Path | None,
    store: RunStore,
    target_jobs=None,
    missing_only: bool = False,
) -> None:
    operation = "odr_job_script_fetch"
    run_dir = store.run_path(run_id)
    totals = {
        "jobs": 0,
        "completed_jobs": 0,
        "success_jobs": 0,
        "skipped_jobs": 0,
        "failed_jobs": 0,
        "fetched_jobs": 0,
    }
    completed_keys = set()
    progress_lock = threading.Lock()

    def progress_callback(event: dict) -> None:
        status = str(event.get("status") or "running")
        total = max(int(event.get("total") or totals["jobs"] or 1), 1)
        index = max(int(event.get("index") or 0), 0)
        layer = str(event.get("layer") or "")
        table_name = str(event.get("table_name") or "")
        with progress_lock:
            totals["jobs"] = max(totals["jobs"], total)

            if status in {"success", "skipped", "failed"}:
                key = (index, layer, table_name)
                if key not in completed_keys:
                    completed_keys.add(key)
                    totals["completed_jobs"] += 1
                    if status == "success":
                        totals["success_jobs"] += 1
                        totals["fetched_jobs"] += 1
                    elif status == "skipped":
                        totals["skipped_jobs"] += 1
                    else:
                        totals["failed_jobs"] += 1

            completed = totals["completed_jobs"]
            if status in {"running", "warning"}:
                completed = max(completed, min(max(int(event.get("completed") or 0), index - 1), total))
            percent = min(95, 5 + int(completed * 90 / total))
            current_step = str(event.get("message") or "正在获取 ODR 抽取脚本")
            store.update_progress(
                run_id,
                status="running",
                percent=percent,
                current_step=current_step,
                totals=dict(totals),
                result={"operation": operation, "run_id": run_id},
            )
            store.append_log(run_id, current_step)

    try:
        store.update_progress(
            run_id,
            status="running",
            percent=1,
            current_step="准备获取 ODR 抽取脚本",
            totals=dict(totals),
            result={"operation": operation, "run_id": run_id},
        )
        store.append_log(run_id, "开始获取并保存 ODR 抽取脚本")
        fetch_kwargs = {
            "datasource_config_path": datasource_config_path,
            "progress_callback": progress_callback,
            "cancel_callback": lambda: store.is_cancel_requested(run_id),
        }
        if target_jobs is not None and callable_accepts_argument(fetch_and_save_odr_job_scripts, "target_jobs"):
            fetch_kwargs["target_jobs"] = target_jobs
        if missing_only and callable_accepts_argument(fetch_and_save_odr_job_scripts, "missing_only"):
            fetch_kwargs["missing_only"] = True
        data = fetch_and_save_odr_job_scripts(
            cache_path,
            script_config,
            **fetch_kwargs,
        )

        def int_result(name: str, fallback: int = 0) -> int:
            value = data.get(name)
            return int(value) if value is not None else int(fallback or 0)

        fetched_jobs = int_result("fetched_job_count", totals["fetched_jobs"])
        failed_jobs = int_result("failed_job_count", totals["failed_jobs"] + totals["skipped_jobs"])
        final_job_count = int_result("job_count", int_result("count", totals["jobs"]))
        final_totals = {
            "jobs": final_job_count,
            "completed_jobs": final_job_count,
            "success_jobs": fetched_jobs,
            "skipped_jobs": max(0, failed_jobs - totals["failed_jobs"]),
            "failed_jobs": totals["failed_jobs"],
            "fetched_jobs": fetched_jobs,
        }
        message = str(data.get("message") or f"ODR 抽取脚本已获取并保存，命中 {fetched_jobs} 个作业")
        if failed_jobs and not data.get("skipped"):
            message = f"{message}，{failed_jobs} 个作业未命中脚本"
        result = {**data, "operation": operation, "run_id": run_id, "message": message}
        (run_dir / "odr_job_script_fetch_result.json").write_text(
            json.dumps(result, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        store.update_progress(
            run_id,
            status="success",
            percent=100,
            current_step=message,
            totals=final_totals,
            result=result,
        )
        store.append_log(run_id, message)
    except ScriptGenerationCancelled as exc:
        message = str(exc) or "已取消 ODR 抽取脚本获取"
        store.update_progress(
            run_id,
            status="cancelled",
            percent=100,
            current_step=message,
            totals=dict(totals),
            result={"operation": operation, "run_id": run_id},
        )
        store.append_log(run_id, message)
    except Exception as exc:
        if store.is_cancel_requested(run_id) or "已取消 ODR 抽取脚本获取" in str(exc):
            message = str(exc) or "已取消 ODR 抽取脚本获取"
            store.update_progress(
                run_id,
                status="cancelled",
                percent=100,
                current_step=message,
                totals=dict(totals),
                result={"operation": operation, "run_id": run_id},
            )
            store.append_log(run_id, message)
            return
        (run_dir / "error.log").write_text(traceback.format_exc(), encoding="utf-8")
        store.append_log(run_id, f"ODR 抽取脚本获取失败: {exc}")
        store.update_progress(
            run_id,
            status="failed",
            percent=100,
            current_step="失败",
            error=str(exc),
            totals=dict(totals),
            result={"operation": operation, "run_id": run_id},
        )


def read_saved_datafactory_job_source_sql(source_sql_dir: str | Path, query: dict) -> dict:
    row = {
        "parent_job_id": (query.get("parent_job_id") or [""])[0],
        "parent_job_name": (query.get("parent_job_name") or [""])[0],
        "child_job_id": (query.get("child_job_id") or [""])[0],
        "child_job_name": (query.get("child_job_name") or [""])[0],
        "org_id": (query.get("org_id") or [""])[0],
        "org_name": (query.get("org_name") or [""])[0],
    }
    if not row["child_job_id"] and not row["child_job_name"]:
        raise FileNotFoundError("未指定 DF 子作业")
    section = find_saved_datafactory_job_script(source_sql_dir, row)
    if not section:
        raise FileNotFoundError("未找到该 DF 子作业已保存的抽取脚本，请先点击“重新获取全部脚本”或“补齐缺失脚本”")
    return {
        "parent_job_id": row["parent_job_id"],
        "parent_job_name": row["parent_job_name"],
        "child_job_id": section.get("child_job_id") or row["child_job_id"],
        "child_job_name": section.get("child_job_name") or row["child_job_name"],
        "org_id": row["org_id"],
        "org_name": row["org_name"],
        "target_tables": section.get("target_tables") or [],
        "source": section.get("source") or "",
        "source_sql": section.get("source_sql") or "",
    }


def list_input_folders(input_root: Path, *, include_empty: bool = False) -> list[dict]:
    if not input_root.exists() or not input_root.is_dir():
        return []
    directory_mtime_ns = input_root.stat().st_mtime_ns
    metadata_signature = tuple(
        (
            path.name,
            (path / CANVAS_METADATA_FILENAME).stat().st_mtime_ns,
            (path / CANVAS_METADATA_FILENAME).stat().st_size,
        )
        for path in input_root.iterdir()
        if path.is_dir()
        and not path.name.startswith(".")
        and path.name not in HIDDEN_INPUT_FOLDER_NAMES
        and (path / CANVAS_METADATA_FILENAME).is_file()
    )
    folders = [
        dict(item)
        for item in _list_input_folders_cached(
            str(input_root.resolve()), directory_mtime_ns, metadata_signature
        )
    ]
    visible = []
    for folder in folders:
        if folder.get("menu_visible") is False:
            continue
        path = Path(folder["path"])
        detail_files = sorted(path.glob("*_指标四层脚本明细.csv"))
        atomic_count = 0
        if detail_files:
            detail_path = detail_files[0]
            stat = detail_path.stat()
            atomic_count = _atomic_indicator_count_cached(
                str(detail_path.resolve()),
                stat.st_mtime_ns,
                stat.st_size,
            )
        folder["atomic_indicator_count"] = atomic_count
        is_visible_menu_canvas = bool(str(folder.get("report_id") or "").strip())
        if include_empty or atomic_count > 0 or folder.get("menu_only") is True or is_visible_menu_canvas:
            visible.append(folder)
    deduped: dict[str, dict] = {}
    unkeyed = []
    for folder in visible:
        report_id = str(folder.get("report_id") or "").strip()
        if not report_id:
            unkeyed.append(folder)
            continue
        current = deduped.get(report_id)
        preference = (folder.get("atomic_indicator_count", 0), folder.get("menu_only") is not True)
        current_preference = (
            current.get("atomic_indicator_count", 0),
            current.get("menu_only") is not True,
        ) if current else None
        if current is None or preference > current_preference:
            deduped[report_id] = folder
    visible = sorted([*deduped.values(), *unkeyed], key=_input_folder_sort_key)
    for index, folder in enumerate(visible, start=1):
        folder["index"] = index
    return visible


def _input_folder_sort_key(item: dict[str, Any]) -> tuple[int, Decimal, str]:
    text = str(item.get("cdsx") or "").strip()
    if text:
        try:
            return (0, Decimal(text), item["name"])
        except InvalidOperation:
            pass
    return (1, Decimal(0), item["name"])


@lru_cache(maxsize=64)
def _list_input_folders_cached(
    input_root: str,
    directory_mtime_ns: int,
    metadata_signature: tuple[tuple[str, int, int], ...] = (),
) -> tuple[dict, ...]:
    root = Path(input_root)
    folders = []
    for path in root.iterdir():
        if not path.is_dir() or path.name.startswith(".") or path.name in HIDDEN_INPUT_FOLDER_NAMES:
            continue
        folder = {
            "name": path.name,
            "path": str(path.resolve()),
            "cdsx": "",
            "menu_title": "",
            "menu_path": "",
            "menu_parent_cdsx": "",
            "menu_only": False,
            "menu_visible": True,
            "report_id": "",
        }
        metadata_path = path / CANVAS_METADATA_FILENAME
        if metadata_path.is_file() and not metadata_path.is_symlink():
            try:
                metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
                if isinstance(metadata, dict):
                    folder["cdsx"] = str(metadata.get("cdsx") or "").strip()
                    folder["menu_title"] = str(metadata.get("menu_title") or "").strip()
                    folder["menu_path"] = str(metadata.get("menu_path") or "").strip()
                    folder["menu_parent_cdsx"] = str(metadata.get("menu_parent_cdsx") or "").strip()
                    folder["menu_only"] = metadata.get("menu_only") is True
                    folder["menu_visible"] = metadata.get("menu_visible") is not False
                    folder["report_id"] = str(metadata.get("report_id") or "").strip()
            except (OSError, ValueError):
                pass
        folders.append(folder)
    folders = sorted(folders, key=_input_folder_sort_key)
    for index, folder in enumerate(folders, start=1):
        folder["index"] = index
    return tuple(folders)


@lru_cache(maxsize=512)
def _atomic_indicator_count_cached(detail_path: str, file_mtime_ns: int, file_size: int) -> int:
    with Path(detail_path).open("r", encoding="utf-8-sig", newline="") as handle:
        return sum(
            1
            for row in csv.DictReader(handle)
            if str(row.get("原子指标代码") or "").strip()
        )


def system_input_root(input_root: Path, system: Any = "") -> Path:
    system_key = str(system or "").strip()
    if not system_key:
        return input_root
    directory_name = SYSTEM_INPUT_DIR_ALIASES.get(system_key)
    if not directory_name:
        raise ValueError(f"不支持的系统: {system_key}")
    return input_root / directory_name


def input_folder_path(input_root: Path, folder_name: str) -> Path:
    if not folder_name:
        raise FileNotFoundError("未指定 input 文件夹")
    if not input_root.exists() or not input_root.is_dir():
        raise FileNotFoundError(f"input 目录不存在: {input_root}")
    for path in input_root.iterdir():
        if path.is_dir() and not path.name.startswith(".") and path.name == folder_name:
            return path
    raise FileNotFoundError(f"input 目录下未找到文件夹: {folder_name}")


def read_layer_sql_detail(input_root: Path, folder_name: str) -> dict:
    folder = input_folder_path(input_root, folder_name)
    matches = sorted(folder.glob("*_指标四层脚本明细.csv"))
    if not matches:
        raise FileNotFoundError(f"{folder_name} 下未找到 *_指标四层脚本明细.csv")
    detail_path = matches[0]
    stat = detail_path.stat()
    if stat.st_size > MAX_DEPENDENCY_CSV_BYTES:
        raise ValueError(f"画布明细文件超过限制（最大 {MAX_DEPENDENCY_CSV_BYTES} 字节）")
    return _read_layer_sql_detail_cached(
        str(detail_path.resolve()),
        stat.st_mtime_ns,
        stat.st_size,
        folder.name,
    )


def read_canvas_dependencies(input_root: Path, folder_name: str) -> dict:
    folder = input_folder_path(input_root, folder_name)
    matches = sorted(folder.glob("*_指标四层脚本明细.csv"))
    if not matches:
        raise FileNotFoundError(f"{folder_name} 下未找到 *_指标四层脚本明细.csv")
    detail_path = matches[0]
    stat = detail_path.stat()
    if stat.st_size > MAX_DEPENDENCY_CSV_BYTES:
        raise ValueError(f"画布明细文件超过限制（最大 {MAX_DEPENDENCY_CSV_BYTES} 字节）")
    return _read_canvas_dependencies_cached(
        str(detail_path.resolve()), stat.st_mtime_ns, stat.st_size, folder.name
    )


@lru_cache(maxsize=DEPENDENCY_CACHE_ENTRIES)
def _read_canvas_dependencies_cached(
    detail_path_text: str,
    file_mtime_ns: int,
    file_size: int,
    folder_name: str,
) -> dict:
    detail = _read_layer_sql_detail_cached(
        detail_path_text, file_mtime_ns, file_size, folder_name
    )
    return build_canvas_dependencies(detail)


@lru_cache(maxsize=DEPENDENCY_CACHE_ENTRIES)
def _read_layer_sql_detail_cached(
    detail_path_text: str,
    file_mtime_ns: int,
    file_size: int,
    folder_name: str,
) -> dict:
    detail_path = Path(detail_path_text)
    with detail_path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        columns = reader.fieldnames or []
        rows = []
        for row_index, row in enumerate(reader, start=1):
            if row_index > MAX_DEPENDENCY_CSV_ROWS:
                raise ValueError(f"画布明细行数超过限制（最大 {MAX_DEPENDENCY_CSV_ROWS} 行）")
            rows.append({column: row.get(column, "") for column in columns})
    return {
        "folder_name": folder_name,
        "file_name": detail_path.name,
        "file_path": str(detail_path.resolve()),
        "columns": columns,
        "rows": rows,
        "row_count": len(rows),
    }


def layer_sql_index_from_detail(detail: dict) -> dict[str, LayerSql]:
    source_path = Path(detail.get("file_path") or "")
    sql_index: dict[str, LayerSql] = {}
    for row in detail.get("rows") or []:
        code = str(row.get("原子指标代码") or "").strip()
        if not code:
            continue
        existing = sql_index.get(code)
        layers = dict(existing.layers) if existing else {}
        for layer in LAYER_NAMES:
            sql = str(row.get(f"{layer}脚本信息") or "").strip()
            if sql and layer not in layers:
                layers[layer] = sql
        sql_index[code] = LayerSql(indicator_code=code, path=source_path, layers=layers)
    return sql_index


def normalize_dws_drilldown_limit(value: Any, default: int = DWS_DRILLDOWN_ROW_LIMIT) -> int:
    try:
        limit = int(value)
    except Exception:
        limit = default
    return max(1, min(limit, 5000))


def _find_indicator_canvas_dir(input_root: Path, indicator_code: str) -> str:
    """在系统 input 目录下查找包含该原子指标的画布目录名。

    仅用于失败提示：指标可能属于其他画布，直接给出归属画布比“未找到”更可操作。
    """
    code = str(indicator_code or "").strip()
    if not code or not input_root.is_dir():
        return ""
    try:
        folders = sorted(
            path
            for path in input_root.iterdir()
            if path.is_dir() and not path.is_symlink() and not path.name.startswith(".")
        )
    except OSError:
        return ""
    for folder in folders:
        matches = sorted(folder.glob("*_指标四层脚本明细.csv"))
        if not matches:
            continue
        try:
            with matches[0].open("r", encoding="utf-8-sig", newline="") as handle:
                for row in csv.DictReader(handle):
                    if str(row.get("原子指标代码") or "").strip() == code:
                        return folder.name
        except OSError:
            continue
    return ""


def find_indicator_detail_row(detail: dict, indicator_code: str, input_root: Path | None = None) -> dict:
    code = str(indicator_code or "").strip()
    if not code:
        raise ValueError("未指定原子指标代码")
    for row in detail.get("rows") or []:
        if str(row.get("原子指标代码") or "").strip() == code:
            return row
    hint = ""
    if input_root is not None:
        owner = _find_indicator_canvas_dir(input_root, code)
        if owner:
            hint = f"（该指标属于画布「{owner}」，请先切换到该画布再操作）"
    raise FileNotFoundError(f"{detail.get('folder_name') or ''} 未找到原子指标: {code}{hint}")


def drilldown_record_columns(
    drilldown: dict[str, Any],
    config,
    connect_func=None,
    record_version: str = "",
    metadata_client: BiMetadataClient | None = None,
    client_error: str = "",
) -> dict[str, list[str]]:
    """下钻取患者姓名时，查备用表的列元数据。

    返回 {备用表名: [列名...]}（缺失表返回空列表）；
    就诊域无法判定或无需兜底时返回空 dict。查询只取元数据，不执行业务查询。
    """
    plans = dws_drilldown_record_join_plan(
        drilldown.get("table_refs") or [],
        drilldown.get("table") or {},
        drilldown.get("selected_fields") or [],
        record_version,
    )
    if not plans:
        return {}
    primary_ref = str((drilldown.get("table") or {}).get("table_ref") or "")
    schema_name, _table_name = table_schema_and_name(primary_ref)
    refs = []
    for plan in plans:
        table_ref = f"{schema_name}.{plan}" if schema_name else plan
        # qualifier 必须用表名本身：候选表共用别名会让结果 dict 互相覆盖，
        # 导致不存在的旧表名错误继承新表的列清单。
        refs.append({"table_ref": table_ref, "qualifier": plan})
    columns = resolve_table_columns(
        "DWS",
        refs,
        config,
        connect_func=connect_func,
        client=metadata_client,
        client_error=client_error,
        required=False,
    )
    return {plan: list(columns.get(plan) or []) for plan in plans}


def dws_drilldown_from_payload(
    payload: dict,
    input_root: Path,
    config_path: Path,
    connect_func=None,
    metadata_client: BiMetadataClient | None = None,
    client_error: str = "",
) -> dict:
    folder_name = str(payload.get("folder_name") or "").strip()
    indicator_code = str(payload.get("indicator_code") or "").strip()
    if not folder_name:
        raise ValueError("未选择画布")
    if not indicator_code:
        raise ValueError("未指定原子指标代码")

    system_root = system_input_root(input_root, payload.get("system"))
    detail = read_layer_sql_detail(system_root, folder_name)
    row = find_indicator_detail_row(detail, indicator_code, system_root)
    dws_sql = str(row.get("DWS脚本信息") or "").strip()
    if not dws_sql:
        status = str(row.get("DWS状态") or "").strip()
        reason = str(row.get("DWS错误原因") or row.get("DWS未生成原因") or "").strip()
        suffix = f"：{reason}" if reason else (f"（{status}）" if status else "")
        raise ValueError(f"{indicator_code} 未找到 DWS 层计算 SQL{suffix}")

    config = load_config(config_path)
    source = config.layer_source("DWS")
    rendered_dws_sql = substitute_params(dws_sql, payload.get("params") or {}, schema=source.schema)
    placeholders = remaining_placeholders(rendered_dws_sql)
    if placeholders:
        raise ValueError(f"DWS 明细 SQL 仍包含未替换参数: {', '.join(placeholders)}")

    limit = normalize_dws_drilldown_limit(payload.get("limit"))
    db_type = str(getattr(source, "db_type", "") or "postgresql")
    # 备用表版本由数据源配置声明（record_table_version）：new 用 DWS_OD_* 系列，
    # old 用 DWS_INP_ENCOUNTER_D / DWS_OUTP_REGISTER_MAIN_D。
    # 指定版本后按表名直接使用，不核对表是否存在（大神 2026-11-06 指示）。
    record_version = str(getattr(config, "record_table_version", "") or "").strip().lower()
    initial_drilldown = build_dws_drilldown_sql(rendered_dws_sql, row_limit=limit + 1, db_type=db_type)
    if initial_drilldown.get("error"):
        raise ValueError(initial_drilldown["error"])
    available_columns = query_table_columns_for_layer(
        "DWS",
        initial_drilldown.get("table_refs") or [],
        config,
        connect_func=connect_func,
    )
    drilldown = build_dws_drilldown_sql(rendered_dws_sql, row_limit=limit + 1, available_columns=available_columns, db_type=db_type)
    if drilldown.get("error"):
        raise ValueError(drilldown["error"])
    # 参与表没有患者姓名时，按就诊域关联住院/门诊备用表兜底（大神 2026-11-05 规则）。
    record_columns = drilldown_record_columns(
        drilldown, config, connect_func=connect_func, record_version=record_version
    )
    if record_columns or record_version:
        drilldown = build_dws_drilldown_sql(
            rendered_dws_sql,
            row_limit=limit + 1,
            available_columns=available_columns,
            db_type=db_type,
            extra_table_columns=record_columns,
            record_version=record_version,
        )
        if drilldown.get("error"):
            raise ValueError(drilldown["error"])
    metadata_refs = list(drilldown.get("table_refs") or [])
    for join_key, table_name in (("hospital_join", "DIM_HOSPITAL"), ("dept_join", "DIM_DEPT"), ("encounter_type_join", "DIM_ENCOUNTER_TYPE")):
        join = drilldown.get(join_key) or {}
        alias = str(join.get("alias") or "").strip()
        if alias:
            metadata_refs.append({"table_ref": f"ODR60.{table_name}", "qualifier": alias})
    record_join = drilldown.get("patient_record_join") or {}
    if record_join.get("alias") and record_join.get("record_table"):
        record_ref = str((drilldown.get("table") or {}).get("table_ref") or "")
        record_schema, _ = table_schema_and_name(record_ref)
        metadata_refs.append(
            {
                "table_ref": f"{record_schema}.{record_join['record_table']}" if record_schema else record_join["record_table"],
                "qualifier": record_join["alias"],
            }
        )
    comments = query_table_column_comments_for_layer("DWS", metadata_refs, config, connect_func=connect_func)
    rendered_sql = apply_drilldown_column_comments(str(drilldown.get("sql") or ""), comments, db_type=db_type)
    save_template = build_dws_drilldown_for_system_save(
        payload,
        input_root,
        config_path,
        connect_func=connect_func,
        metadata_client=metadata_client,
        client_error=client_error,
    )
    displayed_sql = normalize_simplify_drilldown_sql(save_template["sql"])

    metric_queried = query_rows_with_columns_for_layer("DWS", rendered_dws_sql, config, connect_func=connect_func)
    queried = query_rows_with_columns_for_layer("DWS", rendered_sql, config, connect_func=connect_func)
    rows = queried.get("rows") or []
    limited = len(rows) > limit
    if limited:
        rows = rows[:limit]
    reconciliation = dws_drilldown_reconciliation(metric_queried.get("rows") or [], rows, drilldown, limited=limited)
    field_groups: dict[str, int] = {}
    for field in drilldown.get("selected_fields") or []:
        reason = str(field.get("reason") or "other")
        field_groups[reason] = field_groups.get(reason, 0) + 1
    return {
        "folder_name": detail.get("folder_name") or folder_name,
        "file_name": detail.get("file_name") or "",
        "indicator_code": indicator_code,
        "indicator_name": str(row.get("原子指标名称") or row.get("指标名称") or "").strip(),
        "dws_status": str(row.get("DWS状态") or "").strip(),
        "source": source.key,
        "database": source.database,
        "schema": source.schema,
        "table": drilldown.get("table") or {},
        "selected_fields": drilldown.get("selected_fields") or [],
        "field_groups": field_groups,
        "grain": drilldown.get("grain") or {},
        "reconciliation": reconciliation,
        "fallback_to_all": bool(drilldown.get("fallback_to_all")),
        "conditions": drilldown.get("conditions") or [],
        "sql": displayed_sql,
        "columns": queried.get("columns") or [],
        "rows": rows,
        "row_count": len(rows),
        "limit": limit,
        "limited": limited,
    }


# 注释里的「对应<字段>」「关联<维表>」「主键」「核心时间字段」「全院…标识」等
# 是字段来源、时间口径、主键定位或全院级标识说明，用空格跟在中文列名后面，
# 并不是列名的一部分。不剥离的话，下钻明细会返回带空格的列名，例如
# 「科室名称 对应bed_dept_名称」「出院时间 核心时间字段」「患者ID 全院患者唯一标识」。
_COLUMN_COMMENT_ANNOTATION_KEYWORDS = (
    "对应",
    "关联",
    "业务主键",
    "主键",
    "核心时间字段",
    "主要统计时间",
    "统计时间维度",
    "时间维度",
    "全院",
)
_COLUMN_COMMENT_SOURCE_ANNOTATION = re.compile(
    # 说明既可能用空格分隔（「就诊标识 关联…」），也可能用短横线
    # （「病区标识-关联字典病区代码」），两种都要在说明词处截断。
    r"(?:\s+|[-–—])(?=(?:" + "|".join(re.escape(word) for word in _COLUMN_COMMENT_ANNOTATION_KEYWORDS) + r"))"
)


def _strip_column_source_annotation(label: str) -> str:
    """去掉列名后面用空格分隔的来源/口径/主键说明，保留前面的中文列名。

    「科室名称 对应bed_dept_名称」→「科室名称」
    「病区名称 对应bed_ward_名称」→「病区名称」
    「出院时间 核心时间字段」→「出院时间」
    「就诊时间 主要统计时间」→「就诊时间」
    「系统SOID 主键组成部分」→「系统SOID」
    「患者ID 全院患者唯一标识」→「患者ID」
    「就诊标识 全院就诊唯一编号」→「就诊标识」
    「科室代理键 关联维度：dim_dept 对应bed_dept_key」→「科室代理键」
    不含上述说明的注释（如「麻醉医生 Ⅲ 助代理键」）原样返回。
    """
    return _COLUMN_COMMENT_SOURCE_ANNOTATION.split(label, maxsplit=1)[0].strip()


def _strip_flag_value_annotation(label: str) -> str:
    """去掉「…标志 1:是」「…标志 主诊断∈{…}」这类取值/口径说明。

    只有「名称以『标志』结尾 + 空格 + 说明」才剥离；名称本身带空格的
    （「18F-FDG PET/CT检查类型标志」「中重度AD JAK抑制剂使用标志」）保持原样。
    """
    head, separator, _tail = label.partition(" ")
    if separator and head.endswith("标志") and re.search(r"[\u4e00-\u9fff]", head):
        return head
    return label


def _strip_code_standard_annotation(label: str) -> str:
    """去掉「诊断代码 ICD编码」这类编码标准说明，保留前面的中文列名。

    只认「空格 + ICD…编码/代码」的说明；「主要诊断ICD代码」「ICD-10四位亚目编码」
    这类本身就是名称（没有空格分隔）的保持原样。
    """
    head, separator, tail = label.partition(" ")
    if separator and re.fullmatch(r"(?i)icd[-0-9a-z]*[编代]码", tail.strip()):
        return head
    return label


_DEFAULT_SPACE_ANNOTATION = re.compile(r"\s+")


def _strip_default_space_annotation(label: str) -> str:
    """默认规则：带空格的列名只取空格前的部分。

    例：「出院时间 事件时间discharge_时间」→「出院时间」。
    空格前不含中文的（「APACHE II评分」「RHD 复检代码」）保持原样，
    避免把真正的英文名截断。
    """
    head, separator, _tail = label.partition(" ")
    if separator and re.search(r"[\u4e00-\u9fff]", head):
        return head
    return label


def display_name_from_column_comment(comment: str) -> str:
    """字段备注的首段即为下钻展示使用的中文列名。

    展示列名必须来自数据库列名或注释中的中文名。注释若为迁移标注
    （如「PERSON_ID；ODR60既有字段」）或不含中文的杂项文本，一律返回空串，
    调用方会保留原样 —— 即字段本身的数据库列名，绝不让标注文本混入列名。
    """
    text = str(comment or "").strip()
    if not text:
        return ""
    if "既有字段" in text:
        # 迁移/来源标注，不是字段名：直接放弃该注释，保留数据库列名。
        return ""
    raw_label = re.split(r"[，,；;（(]", text, maxsplit=1)[0].strip().rstrip(")）")
    label = _strip_code_standard_annotation(
        _strip_flag_value_annotation(_strip_column_source_annotation(raw_label))
    )
    if not is_flag_drilldown_label(label):
        # 标志列整列丢弃，名称保持原样以便识别；其它列默认只取空格前的部分。
        label = _strip_default_space_annotation(label)
    if label == "原科室代码":
        return "科室代码"
    if label != raw_label:
        # 注释里带了说明时，名称按作者写的原样保留，不再做英文后缀归一化：
        # 「患者ID 全院患者唯一标识」要的是「患者ID」，不是「患者代码」。
        return label if re.search(r"[\u4e00-\u9fff]", label) else ""
    # 展示列名不保留“中文 + 英文缩写”的混合形式，例如“体检就诊ID”。
    # 只转换常见字段后缀，避免猜测普通英文业务词。
    suffix_names = (
        ("SOID", "标识"),
        ("CODE", "代码"),
        ("NAME", "名称"),
        ("TIME", "时间"),
        ("DATE", "日期"),
        ("KEY", "代理键"),
        ("NO", "编码"),
        ("ID", "代码"),
    )
    if re.search(r"[\u4e00-\u9fff]", label):
        upper_label = label.upper()
        for suffix, chinese_name in suffix_names:
            if upper_label.endswith(suffix) and len(label) > len(suffix):
                return label[:-len(suffix)] + chinese_name
        return label
    # 首段不含中文（如纯英文「PERSON_ID」或标识符文本）：不是中文名，
    # 放弃该注释，让调用方保留字段本身的数据库列名作为展示列名。
    return ""


# 下钻 SQL 里「表别名.字段 AS 输出别名」的匹配。输出别名单独捕获，
# 双层结构（Doris 去重分支）需要用它在内外两层之间传递中文列名。
# 姓名列可能是 COALESCE(备用表姓名, 参与表姓名) 形式（record 优先但要能回落），
# 这种形态不是单个「别名.字段」，需要单独匹配并在注释映射时取 record 那一侧的列。
_DRILLDOWN_FIELD_PATTERN = re.compile(
    r"(?P<expression>(?P<qualifier>[A-Z_][A-Z0-9_$#]*)\.(?P<field>[A-Z_][A-Z0-9_$#]*))"
    r"\s+AS\s+(?P<alias>[A-Za-z_][A-Za-z0-9_$#]*)(?=\s*(?:,|\bFROM\b))",
    flags=re.IGNORECASE,
)
# COALESCE(别名.字段, 别名.字段) AS 输出别名：取第一个参数（record 侧）做注释映射。
_DRILLDOWN_COALESCE_PATTERN = re.compile(
    r"COALESCE\(\s*(?P<qualifier>[A-Z_][A-Z0-9_$#]*)\.(?P<field>[A-Z_][A-Z0-9_$#]*)"
    r"(?:\s*,\s*[A-Z_][A-Z0-9_$#]*\.[A-Z_][A-Z0-9_$#]*)?\s*\)"
    r"\s+AS\s+(?P<alias>[A-Za-z_][A-Za-z0-9_$#]*)(?=\s*(?:,|\bFROM\b))",
    flags=re.IGNORECASE,
)
# 双层结构的外层投影：SELECT drilldown_base.<别名> ...
_DRILLDOWN_BASE_REF_PATTERN = re.compile(
    r"\bdrilldown_base\.(?P<alias>[A-Za-z_][A-Za-z0-9_$#]*)",
    flags=re.IGNORECASE,
)
# 重复中文列名要整列丢弃，但正则替换无法直接删掉相邻逗号，
# 先用占位符标记，替换完再统一清理逗号。
_DRILLDOWN_DROP_TOKEN_PREFIX = "__DRILLDOWN_DROP_"
# 「…标志」「…标志-1:是」「…标志 1:是」都是布尔标志列，明细里没有业务价值，
# 直接从下钻投影里去掉（2026-11-30 用户要求）。「肿瘤标志物」这类名称不以标志
# 结尾、后面也没有分隔符，不会被误删。
_DRILLDOWN_FLAG_LABEL = re.compile(r"标志(?:$|[-\s:：])")

# 部分 ODR 表的字段备注是迁移标注（“PERSON_ID；ODR60既有字段，按数据库实表结构”），
# 解析不出中文名，下钻 SQL 会回退成英文列名。这里按「表名 + 字段」补已确认的兜底名，
# 只在备注解析不出中文时生效，不影响正常备注和其他表。
_DRILLDOWN_FIELD_FALLBACK_LABELS: dict[tuple[str, str], str] = {
    ("DWS_ET_BUSI_D", "PERSON_ID"): "患者标识",
    ("DWS_ET_BUSI_D", "FULL_NAME"): "姓名",
    ("DWS_ET_BUSI_D", "ENCOUNTER_ID"): "就诊标识",
    ("DWS_INP_DISCHARGED_D", "PERSON_ID"): "患者标识",
    ("DWS_INP_DISCHARGED_D", "BIRTH_DATE"): "出生日期",
    ("DWS_INP_DISCHARGED_D", "AGE"): "年龄",
    ("DWS_INP_DISCHARGED_D", "ENCOUNTER_ID"): "就诊标识",
    ("DWS_INP_DISCHARGED_D", "ADMITTED_AT"): "入院时间",
    ("DWS_INP_DISCHARGED_D", "DISCHARGED_AT"): "出院时间",
    ("DWS_INP_DISCHARGED_D", "BED_NO"): "床位编码",
    ("DWS_INP_DISCHARGED_D", "DOCTOR_NAME"): "医生姓名",
    ("DWS_INP_PAI_VST_D", "DEPT_NAME"): "科室名称",
}


def fallback_drilldown_label(qualifier: str, field: str) -> str:
    """表+字段级中文名兜底；未配置时返回空串。"""
    return _DRILLDOWN_FIELD_FALLBACK_LABELS.get((str(qualifier or "").upper(), str(field or "").upper()), "")


# 指标专属的补充明细列：这些字段在当前事实表里真实存在，但 DWS 计算 SQL
# 没有引用，默认生成不会带出。按口径代码精确注入，避免影响其他指标。
_EXTRA_DRILLDOWN_COLUMNS: dict[str, list[tuple[str, str]]] = {
    # 人员：人数指标必须能落到人
    "HSI08080087_1": [
        ("DWS_OPER_ANES_HRC_D.EMPLOYEE_ID", "员工标识"),
        ("DWS_OPER_ANES_HRC_D.EMPLOYEE_NAME", "员工姓名"),
    ],
    "HSI08080088_1": [
        ("DWS_OPER_ANES_HRC_D.EMPLOYEE_ID", "员工标识"),
        ("DWS_OPER_ANES_HRC_D.EMPLOYEE_NAME", "员工姓名"),
        ("CASE WHEN COALESCE(DWS_OPER_ANES_HRC_D.FOD_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否固定"),
    ],
    "HSI08080124_1": [
        ("DWS_OPER_ANES_HRC_D.EMPLOYEE_ID", "员工标识"),
        ("DWS_OPER_ANES_HRC_D.EMPLOYEE_NAME", "员工姓名"),
    ],
    # 签署医师
    "HSI03032318_1": [
        ("DWS_PE_REPORT_D.SIGN_DOCTOR_ID", "签署医师标识"),
        ("DWS_PE_REPORT_D.SIGN_DOCTOR_NAME", "签署医师"),
    ],
    # 超声仪器
    "HSI03031517_1": [
        ("DWS_MEDTECH_RIS_INST_D.EXAM_INST_NO", "仪器编号"),
        ("DWS_MEDTECH_RIS_INST_D.EXAM_INST_NAME", "仪器名称"),
    ],
    "HSI03031518_1": [
        ("DWS_MEDTECH_RIS_INST_D.EXAM_INST_NO", "仪器编号"),
        ("DWS_MEDTECH_RIS_INST_D.EXAM_INST_NAME", "仪器名称"),
    ],
    # 超声申请单
    "HSI03031520_1": [
        ("DWS_MEDTECH_RIS_REQ_D.MEDTECH_RIS_REQ_NO", "申请单号"),
        ("DWS_MEDTECH_RIS_REQ_D.REQ_TYPE_NAME", "检查项目"),
        ("DWS_MEDTECH_RIS_REQ_D.REQ_DOCTOR_BY_NAME", "申请医师"),
        ("DWS_MEDTECH_RIS_REQ_D.REQ_STATUS_NAME", "申请状态"),
    ],
    "HSI03031521_1": [
        ("DWS_MEDTECH_RIS_REQ_D.MEDTECH_RIS_REQ_NO", "申请单号"),
        ("DWS_MEDTECH_RIS_REQ_D.REQ_TYPE_NAME", "检查项目"),
        ("DWS_MEDTECH_RIS_REQ_D.REQ_DOCTOR_BY_NAME", "申请医师"),
        ("DWS_MEDTECH_RIS_REQ_D.REQ_STATUS_NAME", "申请状态"),
        ("TO_CHAR(NULLIF(CAST(DWS_MEDTECH_RIS_REQ_D.REQ_RECEIVE_AT AS text), '')::timestamp, 'YYYY-MM-DD HH24:MI:SS')", "申请接收时间"),
    ],
    # 检查项目/部位
    "HSI03032322_1": [
        ("DWS_PE_MIIS_D.EXAM_ITEM_NAME", "检查项目"),
        ("DWS_PE_MIIS_D.EXAM_SITE_NAME", "检查部位"),
    ],
    # 手卫生
    "HSI03032869_1": [
        ("DWS_HAI_HH_D.HH_INDICATION_NAME", "手卫生时机"),
        ("DWS_HAI_HH_D.STAFF_TYPE", "人员类型代码"),
        ("CASE WHEN COALESCE(DWS_HAI_HH_D.HH_SURVEY_EXECUTE_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否执行"),
        ("CASE WHEN COALESCE(DWS_HAI_HH_D.HH_SURVEY_PASS_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否合格"),
    ],
    "HSI03032870_1": [
        ("DWS_HAI_HH_D.HH_INDICATION_NAME", "手卫生时机"),
        ("DWS_HAI_HH_D.STAFF_TYPE", "人员类型代码"),
        ("CASE WHEN COALESCE(DWS_HAI_HH_D.HH_SURVEY_EXECUTE_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否执行"),
        ("CASE WHEN COALESCE(DWS_HAI_HH_D.HH_SURVEY_PASS_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否合格"),
    ],
    # 消毒/透析用水监测
    "HSI03034132_1": [
        ("TO_CHAR(DWS_THR_HDT_MON_D.CHECK_AT, 'YYYY-MM')", "检测月份"),
        ("DWS_THR_HDT_MON_D.MONITOR_ITEM_NAME", "监测项目"),
        ("CASE WHEN COALESCE(DWS_THR_HDT_MON_D.HD_ROOM_STERILE_PASS_FLAG, 0) = 1 THEN '合格' ELSE '不合格' END", "检测结果"),
        ("CASE WHEN COALESCE(DWS_THR_HDT_MON_D.EXPECTED_CHECK_MONTH_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否应检"),
        ("DWS_THR_HDT_MON_D.AIR_COLONY_COUNT", "空气菌落数"),
        ("DWS_THR_HDT_MON_D.SURFACE_COLONY_COUNT", "物表菌落数"),
    ],
    "HSI03034133_1": [
        ("TO_CHAR(DWS_THR_HDT_MON_D.CHECK_AT, 'YYYY-MM')", "检测月份"),
        ("DWS_THR_HDT_MON_D.MONITOR_ITEM_NAME", "监测项目"),
        ("CASE WHEN COALESCE(DWS_THR_HDT_MON_D.EXPECTED_CHECK_MONTH_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否应检"),
        ("DWS_THR_HDT_MON_D.AIR_COLONY_COUNT", "空气菌落数"),
        ("DWS_THR_HDT_MON_D.SURFACE_COLONY_COUNT", "物表菌落数"),
    ],
    "HSI03034134_1": [
        ("TO_CHAR(DWS_THR_HDT_MON_D.CHECK_AT, 'YYYY-MM')", "检测月份"),
        ("DWS_THR_HDT_MON_D.MONITOR_ITEM_NAME", "监测项目"),
        ("CASE WHEN COALESCE(DWS_THR_HDT_MON_D.HD_WATER_BIO_PASS_FLAG, 0) = 1 THEN '合格' ELSE '不合格' END", "检测结果"),
        ("CASE WHEN COALESCE(DWS_THR_HDT_MON_D.EXPECTED_CHECK_MONTH_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否应检"),
        ("DWS_THR_HDT_MON_D.WATER_BACTERIA_COUNT", "菌落数"),
        ("DWS_THR_HDT_MON_D.WATER_ENDOTOXIN_EU_ML", "内毒素EU/mL"),
    ],
    "HSI03034135_1": [
        ("TO_CHAR(DWS_THR_HDT_MON_D.CHECK_AT, 'YYYY-MM')", "检测月份"),
        ("DWS_THR_HDT_MON_D.MONITOR_ITEM_NAME", "监测项目"),
        ("CASE WHEN COALESCE(DWS_THR_HDT_MON_D.EXPECTED_CHECK_MONTH_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否应检"),
        ("DWS_THR_HDT_MON_D.WATER_BACTERIA_COUNT", "菌落数"),
        ("DWS_THR_HDT_MON_D.WATER_ENDOTOXIN_EU_ML", "内毒素EU/mL"),
    ],
    "HSI03034155_1": [
        ("TO_CHAR(DWS_THR_PDT_MON_D.CHECK_AT, 'YYYY-MM')", "检测月份"),
        ("DWS_THR_PDT_MON_D.MONITOR_ITEM_NAME", "监测项目"),
        ("CASE WHEN COALESCE(DWS_THR_PDT_MON_D.PD_ROOM_STERILE_PASS_FLAG, 0) = 1 THEN '合格' ELSE '不合格' END", "检测结果"),
        ("CASE WHEN COALESCE(DWS_THR_PDT_MON_D.EXPECTED_CHECK_MONTH_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否应检"),
        ("DWS_THR_PDT_MON_D.AIR_COLONY_COUNT", "空气菌落数"),
        ("DWS_THR_PDT_MON_D.SURFACE_COLONY_COUNT", "物表菌落数"),
    ],
    "HSI03034156_1": [
        ("TO_CHAR(DWS_THR_PDT_MON_D.CHECK_AT, 'YYYY-MM')", "检测月份"),
        ("DWS_THR_PDT_MON_D.MONITOR_ITEM_NAME", "监测项目"),
        ("CASE WHEN COALESCE(DWS_THR_PDT_MON_D.EXPECTED_CHECK_MONTH_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否应检"),
        ("DWS_THR_PDT_MON_D.AIR_COLONY_COUNT", "空气菌落数"),
        ("DWS_THR_PDT_MON_D.SURFACE_COLONY_COUNT", "物表菌落数"),
    ],
    # 术种
    "HSI03034264_1": [
        ("DWS_OPER_SURG_TYPE_D.SURGERY_TYPE_NAME", "术种名称"),
        ("DWS_OPER_SURG_TYPE_D.SURGERY_LEVEL_NAME", "手术等级"),
        ("CASE WHEN COALESCE(DWS_OPER_SURG_TYPE_D.ACTUAL_PERFORMED_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否实际开展"),
        ("TO_CHAR(NULLIF(CAST(DWS_OPER_SURG_TYPE_D.LAST_PERFORMED_AT AS text), '')::timestamp, 'YYYY-MM-DD HH24:MI:SS')", "最近开展时间"),
    ],
    "HSI03034265_1": [
        ("DWS_OPER_SURG_TYPE_D.SURGERY_TYPE_NAME", "术种名称"),
        ("DWS_OPER_SURG_TYPE_D.SURGERY_LEVEL_NAME", "手术等级"),
        ("CASE WHEN COALESCE(DWS_OPER_SURG_TYPE_D.REGISTERED_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否备案"),
        ("TO_CHAR(NULLIF(CAST(DWS_OPER_SURG_TYPE_D.REGISTRATION_AT AS text), '')::timestamp, 'YYYY-MM-DD HH24:MI:SS')", "备案时间"),
    ],
    "HSI03034406_1": [
        ("DWS_OPER_SURG_TYPE_D.SURGERY_TYPE_NAME", "术种名称"),
        ("DWS_OPER_SURG_TYPE_D.SURGERY_LEVEL_NAME", "手术等级"),
        ("CASE WHEN COALESCE(DWS_OPER_SURG_TYPE_D.ACTUAL_PERFORMED_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否实际开展"),
        ("TO_CHAR(NULLIF(CAST(DWS_OPER_SURG_TYPE_D.LAST_PERFORMED_AT AS text), '')::timestamp, 'YYYY-MM-DD HH24:MI:SS')", "最近开展时间"),
    ],
    "HSI03034407_1": [
        ("DWS_OPER_SURG_TYPE_D.SURGERY_TYPE_NAME", "术种名称"),
        ("DWS_OPER_SURG_TYPE_D.SURGERY_LEVEL_NAME", "手术等级"),
        ("CASE WHEN COALESCE(DWS_OPER_SURG_TYPE_D.ACTUAL_PERFORMED_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否实际开展"),
        ("TO_CHAR(NULLIF(CAST(DWS_OPER_SURG_TYPE_D.LAST_PERFORMED_AT AS text), '')::timestamp, 'YYYY-MM-DD HH24:MI:SS')", "最近开展时间"),
    ],
    "HSI03034408_1": [
        ("DWS_OPER_SURG_TYPE_D.SURGERY_TYPE_NAME", "术种名称"),
        ("DWS_OPER_SURG_TYPE_D.SURGERY_LEVEL_NAME", "手术等级"),
        ("CASE WHEN COALESCE(DWS_OPER_SURG_TYPE_D.REGISTERED_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否备案"),
        ("TO_CHAR(NULLIF(CAST(DWS_OPER_SURG_TYPE_D.REGISTRATION_AT AS text), '')::timestamp, 'YYYY-MM-DD HH24:MI:SS')", "备案时间"),
    ],
    "HSI03034409_1": [
        ("DWS_OPER_SURG_TYPE_D.SURGERY_TYPE_NAME", "术种名称"),
        ("DWS_OPER_SURG_TYPE_D.SURGERY_LEVEL_NAME", "手术等级"),
        ("CASE WHEN COALESCE(DWS_OPER_SURG_TYPE_D.REGISTERED_FLAG, 0) = 1 THEN '是' ELSE '否' END", "是否备案"),
        ("TO_CHAR(NULLIF(CAST(DWS_OPER_SURG_TYPE_D.REGISTRATION_AT AS text), '')::timestamp, 'YYYY-MM-DD HH24:MI:SS')", "备案时间"),
    ],
    "HSI03034661_1": [
        ("DWS_OPER_SURG_TYPE_D.SURGERY_TYPE_NAME", "术种名称"),
        ("DWS_OPER_SURG_TYPE_D.SURGERY_LEVEL_NAME", "手术等级"),
    ],
    # VAS
    "HSI08080112_1": [
        ("DWS_OPER_ANES_PROC_D.ANALG_VAS_SCORE", "VAS评分"),
    ],
    # 移植随访
    "HSI03034419_1": [
        ("TO_CHAR(NULLIF(CAST(DWS_INP_AHSCT_FUP_D.FOLLOWUP_1Y_AT AS text), '')::timestamp, 'YYYY-MM-DD HH24:MI:SS')", "随访时间"),
        ("DWS_INP_AHSCT_FUP_D.FOLLOWUP_1Y_STATUS_CODE", "随访状态代码"),
        ("DWS_INP_AHSCT_FUP_D.DISEASE_STATUS_1Y_CODE", "疾病状态代码"),
        ("CASE WHEN COALESCE(DWS_INP_AHSCT_FUP_D.OS_1Y_FLAG, 0) = 1 THEN '是' ELSE '否' END", "1年存活"),
    ],
    "HSI03034420_1": [
        ("TO_CHAR(NULLIF(CAST(DWS_INP_AHSCT_FUP_D.FOLLOWUP_1Y_AT AS text), '')::timestamp, 'YYYY-MM-DD HH24:MI:SS')", "随访时间"),
        ("DWS_INP_AHSCT_FUP_D.FOLLOWUP_1Y_STATUS_CODE", "随访状态代码"),
        ("DWS_INP_AHSCT_FUP_D.DISEASE_STATUS_1Y_CODE", "疾病状态代码"),
        ("CASE WHEN COALESCE(DWS_INP_AHSCT_FUP_D.DFS_1Y_FLAG, 0) = 1 THEN '是' ELSE '否' END", "1年无病存活"),
    ],
}


def _top_level_keyword_position(sql: str, keyword: str) -> int:
    """返回最外层 FROM 的位置（跳过字符串/子查询）。"""
    depth = 0
    index = 0
    quote = ""
    target = keyword.upper()
    while index < len(sql):
        char = sql[index]
        if quote:
            if char == quote:
                if index + 1 < len(sql) and sql[index + 1] == quote:
                    index += 2
                    continue
                quote = ""
            index += 1
            continue
        if char in "'\"":
            quote = char
            index += 1
            continue
        if char == "(":
            depth += 1
            index += 1
            continue
        if char == ")":
            depth -= 1
            index += 1
            continue
        if depth == 0 and sql[index:index + len(keyword)].upper() == target:
            before = sql[index - 1] if index else " "
            after = sql[index + len(keyword)] if index + len(keyword) < len(sql) else " "
            if not (before.isalnum() or before == "_") and not (after.isalnum() or after == "_"):
                return index
        index += 1
    return -1


def inject_extra_drilldown_columns(sql: str, indicator_code: str) -> str:
    """按指标补充事实表里存在、但 DWS 计算 SQL 未引用的业务明细列。"""
    items = _EXTRA_DRILLDOWN_COLUMNS.get(str(indicator_code or "").strip())
    if not items or ") drilldown_base" in sql:
        return sql
    from_at = _top_level_keyword_position(sql, "FROM")
    if from_at < 0:
        return sql
    existing = {
        match.group(1).casefold()
        for match in re.finditer(r'AS\s+"([^"]+)"', sql[:from_at], flags=re.IGNORECASE)
    }
    additions: list[str] = []
    for expression, label in items:
        if label.casefold() in existing:
            continue
        additions.append(f'{expression} AS "{label}"')
        existing.add(label.casefold())
    if not additions:
        return sql
    return sql[:from_at].rstrip() + ",\n       " + ",\n       ".join(additions) + "\n" + sql[from_at:]


_DRILLDOWN_DROP_LABEL = re.compile(r"^班次类型(?:代码|编码)-\d+白班$")


def is_flag_drilldown_label(label: str) -> bool:
    """列名是否是「…标志」这类布尔标志列。"""
    return bool(_DRILLDOWN_FLAG_LABEL.search(str(label or "")))


def is_dropped_drilldown_label(label: str) -> bool:
    """是否属于明确不展示的列（代理键、班次类型代码带具体班次值后缀）。"""
    text = str(label or "").strip()
    return bool(_DRILLDOWN_DROP_LABEL.match(text)) or text.endswith("代理键")


def normalize_drilldown_label(label: str) -> str:
    """清理列名里的冗余/说明标记；保留业务列本身。"""
    text = str(label or "").strip()
    text = re.sub(r"[-－]冗(?:余)?$", "", text).strip()
    # 说明型列名：只保留分号前的主名称。
    if "；" in text:
        text = text.split("；", 1)[0].strip()
    # 「登记日期-患者在该班次的登记日期」这类补充说明不是列名的一部分。
    if text.startswith("登记日期-") and "患者" in text:
        text = "登记日期"
    return text


def _strip_dropped_projection(sql: str) -> str:
    """删除投影里被标记丢弃的列，并连带清理多余逗号。

    占位符替换的是「表别名.字段 AS 输出别名」整段，前后逗号留在原文里，
    因此要按「前导逗号优先、后置逗号次之、裸占位符兜底」三档清理。
    """
    patterns = (
        r",\s*" + re.escape(_DRILLDOWN_DROP_TOKEN_PREFIX) + r"\d+__",
        re.escape(_DRILLDOWN_DROP_TOKEN_PREFIX) + r"\d+__\s*,",
        re.escape(_DRILLDOWN_DROP_TOKEN_PREFIX) + r"\d+__",
    )
    for pattern in patterns:
        sql = re.sub(pattern, "", sql)
    return sql


def _drilldown_outer_split(sql: str) -> tuple[str, str] | None:
    """拆分双层下钻 SQL 的外层投影与内层查询。

    双层结构（历史 Doris 去重口径或人工维护的下钻 SQL）：
        SELECT <外层投影> FROM ( <内层> ) drilldown_base WHERE ...
    外层投影引用内层别名，内层别名一旦被改名，外层引用就会指向不存在的列。
    切分点用括号配对定位，不依赖查找 "FROM (" —— 内层 FROM 子句里若还有嵌套
    派生表，按关键字查找会定位错。
    非双层结构返回 None。
    """
    close_index = sql.rfind(") drilldown_base")
    if close_index == -1:
        return None
    # 从内层子查询的右括号向左做括号配对，定位它自己的左括号。
    depth = 1
    open_paren = close_index - 1
    while open_paren >= 0:
        char = sql[open_paren]
        if char == ")":
            depth += 1
        elif char == "(":
            depth -= 1
            if depth == 0:
                break
        open_paren -= 1
    if open_paren < 0:
        return None
    # 左括号本身留给内层，两段拼接后仍与原 SQL 完全一致。
    return sql[:open_paren], sql[open_paren:]


def _drilldown_time_expression(expression: str, field: str, is_doris: bool) -> str:
    """按数据库方言格式化时间列的取值表达式。"""
    if not is_drilldown_time_field(field):
        return expression
    date_only = field.endswith("_DATE") or field == "TIME_KEY"
    if is_doris:
        # Doris 用 date_format，无 PostgreSQL 的 ::timestamp 强转与 TO_CHAR。
        if date_only:
            return f"date_format(CAST({expression} AS datetime), '%Y-%m-%d')"
        return f"date_format(CAST({expression} AS datetime), '%Y-%m-%d %H:%i:%s')"
    format_pattern = "YYYY-MM-DD" if date_only else "YYYY-MM-DD HH24:MI:SS"
    # DWS 时间列可能是 timestamp/date，也可能是 varchar；先统一转文本，
    # 空字符串置空，再转换 timestamp，确保 TO_CHAR 对两种物理类型都可执行。
    return f"TO_CHAR(NULLIF(CAST({expression} AS text), '')::timestamp, '{format_pattern}')"


def _apply_drilldown_labels_flat(
    sql: str,
    comments_by_qualifier: dict[str, dict[str, str]],
    is_doris: bool,
) -> str:
    """单层下钻 SQL：直接把输出别名替换为中文列名。

    多张表可能共用同一个中文注释（DEPT_CODE、DEPT_NO、SOURCE_DEPT_NO 都叫
    「科室代码」），逐个字段独立改名会让结果集出现重复列名 —— 下游按列名取数
    时只能命中一列，另一列静默丢失。这里同一中文名**只保留最先出现的那一列**，
    后续重复列直接从投影里删掉（不是退回英文别名，避免明细里出现同义冗余列）。

    姓名列可能是 COALESCE(备用表姓名, 参与表姓名) 形式（record 优先但要能回落），
    中文注释取 record 侧那一列。
    """
    used_labels: set[str] = set()
    dropped = 0

    def label_for(qualifier: str, field: str) -> str:
        label = display_name_from_column_comment((comments_by_qualifier.get(qualifier) or {}).get(field, ""))
        return normalize_drilldown_label(label or fallback_drilldown_label(qualifier, field))

    def replace(match: re.Match[str]) -> str:
        nonlocal dropped
        qualifier = match.group("qualifier").upper()
        field = match.group("field").upper()
        label = label_for(qualifier, field)
        if not label:
            return match.group(0)
        if is_flag_drilldown_label(label) or is_dropped_drilldown_label(label):
            dropped += 1
            return f"{_DRILLDOWN_DROP_TOKEN_PREFIX}{dropped}__"
        if label.casefold() in used_labels:
            dropped += 1
            return f"{_DRILLDOWN_DROP_TOKEN_PREFIX}{dropped}__"
        used_labels.add(label.casefold())
        expression = _drilldown_time_expression(match.group("expression"), field, is_doris)
        return f'{expression} AS "{label}"'

    def replace_coalesce(match: re.Match[str]) -> str:
        nonlocal dropped
        qualifier = match.group("qualifier").upper()
        field = match.group("field").upper()
        label = label_for(qualifier, field)
        if not label:
            return match.group(0)
        if is_flag_drilldown_label(label) or is_dropped_drilldown_label(label):
            dropped += 1
            return f"{_DRILLDOWN_DROP_TOKEN_PREFIX}{dropped}__"
        if label.casefold() in used_labels:
            dropped += 1
            return f"{_DRILLDOWN_DROP_TOKEN_PREFIX}{dropped}__"
        used_labels.add(label.casefold())
        return f'{match.group(0).rsplit("AS", 1)[0].strip()} AS "{label}"'

    # 先处理 COALESCE：其内部含「别名.字段」片段，若让普通模式先跑，
    # 会把 COALESCE 里的 record 姓名列当成独立投影列改写，产生错误的中文别名。
    sql = _DRILLDOWN_COALESCE_PATTERN.sub(replace_coalesce, sql)
    return _strip_dropped_projection(_DRILLDOWN_FIELD_PATTERN.sub(replace, sql))


def _apply_drilldown_labels_two_layer(
    outer_sql: str,
    inner_sql: str,
    comments_by_qualifier: dict[str, dict[str, str]],
    is_doris: bool,
) -> str:
    """双层下钻 SQL：内层保留英文别名，中文列名加在外层投影上。

    内层别名是外层 `drilldown_base.<别名>` 的引用目标，不能改名；
    中文列名只能出现在最外层，用户看到的输出列名才不会与内层脱节。
    """
    alias_labels: dict[str, str] = {}
    used_labels: set[str] = set()
    dropped_aliases: set[str] = set()
    dropped = 0

    def label_for(qualifier: str, field: str) -> str:
        label = display_name_from_column_comment((comments_by_qualifier.get(qualifier) or {}).get(field, ""))
        return normalize_drilldown_label(label or fallback_drilldown_label(qualifier, field))

    def replace_inner(match: re.Match[str]) -> str:
        qualifier = match.group("qualifier").upper()
        field = match.group("field").upper()
        label = label_for(qualifier, field)
        if not label:
            return match.group(0)
        expression = _drilldown_time_expression(match.group("expression"), field, is_doris)
        alias = match.group("alias")
        if is_flag_drilldown_label(label) or is_dropped_drilldown_label(label):
            # 标志/指定不展示列：外层投影丢弃，内层保留原样即可。
            dropped_aliases.add(alias.lower())
            return match.group(0)
        if label.casefold() in used_labels:
            # 中文名已被前面的列占用：外层投影整列丢弃，内层保持原样即可。
            dropped_aliases.add(alias.lower())
            return match.group(0)
        used_labels.add(label.casefold())
        alias_labels[alias.lower()] = label
        # 内层保留英文别名：外层 drilldown_base.<别名> 依赖它。
        return f"{expression} AS {alias}"

    def replace_inner_coalesce(match: re.Match[str]) -> str:
        qualifier = match.group("qualifier").upper()
        field = match.group("field").upper()
        label = label_for(qualifier, field)
        if not label:
            return match.group(0)
        alias = match.group("alias")
        if is_flag_drilldown_label(label) or is_dropped_drilldown_label(label):
            dropped_aliases.add(alias.lower())
            return match.group(0)
        if label.casefold() in used_labels:
            dropped_aliases.add(alias.lower())
            return match.group(0)
        used_labels.add(label.casefold())
        alias_labels[alias.lower()] = label
        # 内层保留英文别名：外层 drilldown_base.<别名> 依赖它。
        return match.group(0)

    # COALESCE 先处理，避免普通模式把 COALESCE 内部的 record 姓名列当成独立投影列。
    inner_sql = _DRILLDOWN_COALESCE_PATTERN.sub(replace_inner_coalesce, inner_sql)
    inner_sql = _DRILLDOWN_FIELD_PATTERN.sub(replace_inner, inner_sql)

    def replace_outer(match: re.Match[str]) -> str:
        nonlocal dropped
        alias = match.group("alias")
        key = alias.lower()
        if key in dropped_aliases:
            dropped += 1
            return f"{_DRILLDOWN_DROP_TOKEN_PREFIX}{dropped}__"
        label = alias_labels.get(key)
        if not label:
            return match.group(0)
        return f'{match.group(0)} AS "{label}"'

    outer_sql = _strip_dropped_projection(_DRILLDOWN_BASE_REF_PATTERN.sub(replace_outer, outer_sql))
    return outer_sql + inner_sql


def apply_drilldown_column_comments(
    sql: str,
    comments_by_qualifier: dict[str, dict[str, str]],
    db_type: str = "postgresql",
) -> str:
    """将 SELECT 中的字段英文别名替换为表元数据中的中文列名。"""
    is_doris = str(db_type or "").lower() == "doris"
    split = _drilldown_outer_split(sql)
    if split is not None:
        outer_sql, inner_sql = split
        return _apply_drilldown_labels_two_layer(outer_sql, inner_sql, comments_by_qualifier, is_doris)
    if ") drilldown_base" in sql:
        # 认出了双层结构却没定位到外层边界，宁可不改名，也不能产出引用失效的 SQL。
        return sql
    return _apply_drilldown_labels_flat(sql, comments_by_qualifier, is_doris)


def build_dws_drilldown_from_dws_sql(
    dws_sql: str,
    indicator_code: str,
    indicator_name: str,
    config_path: Path,
    connect_func=None,
    metadata_client: BiMetadataClient | None = None,
    client_error: str = "",
) -> dict[str, Any]:
    """从一段 DWS 层计算 SQL 反推可保存到指标系统的下钻明细 SQL。

    画布行来源与独立生成本（无画布，见 build_standalone_dws_drilldown_for_system_save）
    共用本函数：入参只依赖 DWS SQL 文本与表元数据。
    传 metadata_client 时字段元数据优先走 BI 接口，接口缺失的表才回退数据库。
    """
    config = load_config(config_path)
    # 只读 db_type/schema：即使 DWS 数据源未启用，也要能靠 BI 接口生成 SQL。
    source = declared_layer_source(config, "DWS")
    db_type = str(getattr(source, "db_type", "") or "postgresql")
    # 备用表版本由数据源配置声明；指定后按表名直接用，不核对表是否存在。
    record_version = str(getattr(config, "record_table_version", "") or "").strip().lower()
    initial = build_dws_drilldown_sql(dws_sql, db_type=db_type)
    if initial.get("error"):
        raise ValueError(initial["error"])
    available_columns = resolve_table_columns(
        "DWS",
        initial.get("table_refs") or [],
        config,
        connect_func=connect_func,
        client=metadata_client,
        client_error=client_error,
    )
    drilldown = build_dws_drilldown_sql(dws_sql, available_columns=available_columns, db_type=db_type)
    if drilldown.get("error") or not drilldown.get("sql"):
        raise ValueError(drilldown.get("error") or "无法生成 DWS 下钻 SQL")
    # 参与表没有患者姓名时，按就诊域关联住院/门诊备用表兜底（大神 2026-11-05 规则）。
    record_columns = drilldown_record_columns(
        drilldown,
        config,
        connect_func=connect_func,
        record_version=record_version,
        metadata_client=metadata_client,
        client_error=client_error,
    )
    if record_columns or record_version:
        drilldown = build_dws_drilldown_sql(
            dws_sql,
            available_columns=available_columns,
            db_type=db_type,
            extra_table_columns=record_columns,
            record_version=record_version,
        )
        if drilldown.get("error") or not drilldown.get("sql"):
            raise ValueError(drilldown.get("error") or "无法生成 DWS 下钻 SQL")
    metadata_refs = list(drilldown.get("table_refs") or [])
    for join_key, table_name in (("hospital_join", "DIM_HOSPITAL"), ("dept_join", "DIM_DEPT"), ("encounter_type_join", "DIM_ENCOUNTER_TYPE")):
        join = drilldown.get(join_key) or {}
        alias = str(join.get("alias") or "").strip()
        if alias:
            metadata_refs.append({"table_ref": f"ODR60.{table_name}", "qualifier": alias})
    record_join = drilldown.get("patient_record_join") or {}
    if record_join.get("alias") and record_join.get("record_table"):
        record_ref = str((drilldown.get("table") or {}).get("table_ref") or "")
        record_schema, _ = table_schema_and_name(record_ref)
        metadata_refs.append(
            {
                "table_ref": f"{record_schema}.{record_join['record_table']}" if record_schema else record_join["record_table"],
                "qualifier": record_join["alias"],
            }
        )
    comments = resolve_table_comments(
        "DWS",
        metadata_refs,
        config,
        connect_func=connect_func,
        client=metadata_client,
    )
    labeled_sql = apply_drilldown_column_comments(drilldown["sql"], comments, db_type=db_type)
    labeled_sql = inject_extra_drilldown_columns(labeled_sql, indicator_code)
    return {
        "indicator_code": indicator_code,
        "indicator_name": indicator_name,
        "fact_table": str((drilldown.get("table") or {}).get("table_name") or ""),
        "sql": normalize_simplify_drilldown_sql(labeled_sql),
        "dimension_columns": drilldown_primary_dimension_columns(drilldown, available_columns),
    }


def drilldown_primary_dimension_columns(
    drilldown: dict[str, Any],
    available_columns: dict[str, list[str]],
) -> dict[str, str]:
    """返回主表可用于维度映射的键列（医院/科室）。

    下钻 SQL 展示的是医院名称、科室代码这类描述字段，并不包含 HOSPITAL_KEY /
    DEPT_KEY；保存到指标系统时若不显式给出，维度映射会为空。

    平台维度映射统一用「院区名称 / hospital_key」：DIM_HOSPITAL JOIN 的别名
    能直接取到 hospital_key，主表没有该列时用 JOIN 别名兜底。
    """
    primary = drilldown.get("table") or {}
    alias = str(primary.get("qualifier") or "").strip()
    if not alias:
        return {}
    columns = {str(item).upper() for item in (available_columns.get(alias.upper()) or [])}
    hints: dict[str, str] = {}
    for key, column in (("hospital_key", "HOSPITAL_KEY"), ("dept_key", "DEPT_KEY")):
        if column in columns:
            hints[key] = f"{alias}.{column}"
    hospital_alias = str((drilldown.get("hospital_join") or {}).get("alias") or "").strip()
    if hospital_alias and "hospital_key" not in hints:
        hints["hospital_key"] = f"{hospital_alias}.HOSPITAL_KEY"
    return hints


def build_dws_drilldown_for_system_save(
    payload: dict,
    input_root: Path,
    config_path: Path,
    connect_func=None,
    metadata_client: BiMetadataClient | None = None,
    client_error: str = "",
) -> dict[str, Any]:
    """生成可保存到质量指标系统的下钻 SQL，不执行明细查询。"""
    folder_name = str(payload.get("folder_name") or "").strip()
    indicator_code = str(payload.get("indicator_code") or "").strip()
    if not folder_name or not indicator_code:
        raise ValueError("未选择画布或原子指标")
    system_root = system_input_root(input_root, payload.get("system"))
    detail = read_layer_sql_detail(system_root, folder_name)
    row = find_indicator_detail_row(detail, indicator_code, system_root)
    dws_sql = str(row.get("DWS脚本信息") or "").strip()
    if not dws_sql:
        raise ValueError(f"{indicator_code} 未找到 DWS 层计算 SQL")
    return build_dws_drilldown_from_dws_sql(
        dws_sql,
        indicator_code,
        str(row.get("原子指标名称") or row.get("指标名称") or "").strip(),
        config_path,
        connect_func=connect_func,
        metadata_client=metadata_client,
        client_error=client_error,
    )


# 独立生成 DWS SQL 时的固定归属：无画布可挂，统一记到质量指标系统下的虚拟画布目录。
STANDALONE_DWS_SYSTEM = "quality"
STANDALONE_DWS_FOLDER_NAME = "指标清单-独立生成"


def build_standalone_dws_drilldown_for_system_save(
    indicator_code: str,
    script_config,
    datasource_config_path: Path | None,
    connect_func=None,
    log=None,
    metadata_client: BiMetadataClient | None = None,
    client_error: str = "",
) -> dict[str, Any]:
    """无画布指标的独立下钻生成：按口径代码生成 DWS 层计算 SQL，再反推下钻明细 SQL。

    链路（与画布行生成完全解耦）：
      1. 从 ODR 元数据库 / 运营决策 API 取指标口径定义（load_indicator_caliber_definition）；
      2. 确保该指标依赖的 ADS/DWS 表抽取逻辑就绪（appIndicator 实时补取 + 本地缓存）；
      3. generate_single_indicator_four_end_sql 生成 DWS 层计算 SQL；
      4. 复用 build_dws_drilldown_from_dws_sql 反推下钻明细 SQL。
    """
    from app.core.script_generator import (
        write_runtime_api_config,
        write_runtime_metadata_datasource_config,
    )
    from app.script_runtime.scripts import generate_sql_enhanced as sql_generator

    def emit(message: str) -> None:
        if callable(log):
            log(message)

    code = str(indicator_code or "").strip()
    if not code:
        raise ValueError("未指定指标口径代码")
    with tempfile.TemporaryDirectory(prefix="standalone-dws-") as tmp:
        runtime_root = Path(tmp)
        write_runtime_api_config(script_config, runtime_root, datasource_config_path=datasource_config_path)
        metadata_config_path = write_runtime_metadata_datasource_config(
            datasource_config_path,
            runtime_root,
            required=str(getattr(script_config, "indicator_definition_source", "") or "") == "db",
        )
        db_config = {
            "metadata_db_config": str(metadata_config_path) if metadata_config_path else "",
            "metadata_db_disabled": metadata_config_path is None,
            "app_indicator_config": str(runtime_root / "config" / "dv_datasource.json"),
            "indicator_definition_source": str(getattr(script_config, "indicator_definition_source", "") or "auto"),
            "source_sql_dir": str(getattr(script_config, "source_sql_dir", "") or ""),
            "extract_logic_cache": "",
            "refresh_extract_logic": bool(getattr(script_config, "refresh_latest_scripts", False)),
            "never_refresh_source_sql": bool(getattr(script_config, "never_refresh_source_sql", False)),
            "datafactory_org_id": str(getattr(script_config, "datafactory_org_id", "") or ""),
            "optimize_generated_sql": bool(getattr(script_config, "optimize_generated_sql", True)),
        }
        # 生成器内部部分查询走模块级 CURRENT_DB_CONFIG；同环境并发任务配置一致，直接设置。
        sql_generator.CURRENT_DB_CONFIG = dict(db_config)

        emit(f"{code} 独立生成：正在查询指标口径定义")
        indicators = sql_generator.load_indicator_caliber_definition(code, db_config)
        if not indicators:
            raise ValueError(f"ODR 元数据/接口中未查到指标定义：{code}")
        indicator = indicators[0]
        # 清单编码可能无序号后缀，平台口径定义以带后缀代码为准，写回/落盘统一用解析后的编码。
        matched_code = str(indicator.get("caliber_code") or "").strip()
        if matched_code:
            code = matched_code
        indicator_name = str(indicator.get("indicator_name") or "").strip()
        emit(f"{code} 独立生成：指标「{indicator_name}」，事实表 {indicator.get('fact_table') or '未声明'}")

        extract_logic = sql_generator.load_extract_logic(db_config)
        sql_generator.ensure_app_indicator_logic_for_indicator(
            indicator,
            extract_logic,
            config_path=db_config["app_indicator_config"],
            cache_path=sql_generator.resolve_app_indicator_extract_logic_cache(db_config),
            force_refresh=sql_generator.should_refresh_source_sql(db_config),
        )
        emit(f"{code} 独立生成：正在生成 DWS 层计算 SQL")
        result = sql_generator.generate_single_indicator_four_end_sql(indicator, extract_logic)
        dws_sql = str(result.get("dws_sql") or "").strip()
        if not dws_sql:
            errors = result.get("layer_errors") or {}
            skips = result.get("layer_skips") or {}
            reason = str(errors.get("DWS") or skips.get("DWS") or errors.get("ADS") or "未知原因")
            raise ValueError(f"独立生成 DWS 层计算 SQL 失败：{reason}")

    if metadata_client is None and not client_error:
        metadata_client, client_error = try_client_from_script_config(script_config, STANDALONE_DWS_SYSTEM)
    payload = build_dws_drilldown_from_dws_sql(
        dws_sql,
        code,
        indicator_name,
        datasource_config_path,
        connect_func=connect_func,
        metadata_client=metadata_client,
        client_error=client_error,
    )
    payload["dws_sql"] = dws_sql
    payload["source_label"] = "独立生成DWS"
    return payload


def generate_drilldown_sql_entries(
    payload: dict[str, Any],
    space_root: Path,
    input_root: Path,
    config_path: Path,
    connect_func=None,
    metadata_client: BiMetadataClient | None = None,
    client_error: str = "",
) -> dict[str, Any]:
    """按指标批量生成下钻明细查询 SQL，只落本地记录，不写入指标系统。"""
    system = str(payload.get("system") or "").strip()
    folder_name = str(payload.get("folder_name") or "").strip()
    if not folder_name:
        raise ValueError("未选择画布")
    raw_codes = payload.get("indicator_codes")
    if raw_codes is None:
        raw_codes = [payload.get("indicator_code")]
    if isinstance(raw_codes, str):
        raw_codes = [raw_codes]
    codes: list[str] = []
    seen: set[str] = set()
    for item in raw_codes or []:
        code = str(item or "").strip()
        if code and code not in seen:
            seen.add(code)
            codes.append(code)
    if not codes:
        raise ValueError("未指定原子指标")

    results: list[dict[str, Any]] = []
    successes: list[dict[str, Any]] = []
    for code in codes:
        try:
            drilldown = build_dws_drilldown_for_system_save(
                {"system": system, "folder_name": folder_name, "indicator_code": code},
                input_root,
                config_path,
                connect_func=connect_func,
                metadata_client=metadata_client,
                client_error=client_error,
            )
            entry = save_drilldown_generated(
                space_root,
                system=system,
                folder_name=folder_name,
                indicator_code=drilldown["indicator_code"],
                sql=drilldown["sql"],
                indicator_name=drilldown.get("indicator_name") or "",
                fact_table=drilldown.get("fact_table") or "",
            )
        except Exception as exc:
            results.append(
                {
                    "indicator_code": code,
                    "status": STATUS_NOT_GENERATED,
                    "status_label": DRILLDOWN_STATUS_LABELS[STATUS_NOT_GENERATED],
                    "error": str(exc),
                }
            )
            continue
        item = {
            "indicator_code": entry["indicator_code"],
            "indicator_name": entry.get("indicator_name") or "",
            "status": entry["status"],
            "status_label": entry["status_label"],
            "generated_at": entry.get("generated_at") or "",
            "saved_at": entry.get("saved_at") or "",
            "fact_table": entry.get("fact_table") or "",
            "sql": entry.get("sql") or "",
        }
        results.append(item)
        successes.append(item)

    export = bool(payload.get("export"))
    summary = {
        "folder_name": folder_name,
        "system": system,
        "results": results,
        "total": len(codes),
        "generated": len(successes),
        "failed": len(codes) - len(successes),
    }
    if export and successes:
        summary["bundle"] = build_sql_bundle(successes, folder_name)
    return summary


def quality_atomic_indicator_codes(detail: dict[str, Any]) -> tuple[list[str], int]:
    """返回画布中可更新下钻的原子指标代码，并排除常量指标。"""
    codes: list[str] = []
    skipped_constant = 0
    seen: set[str] = set()
    for row in detail.get("rows") or []:
        indicator_type = str(row.get("指标类型") or "").strip()
        indicator_name = str(row.get("原子指标名称") or row.get("指标名称") or "").strip()
        code = str(row.get("原子指标代码") or "").strip()
        if "常量" in indicator_type or "常量" in indicator_name:
            skipped_constant += 1
            continue
        if indicator_type != "原子指标" or not code or code in seen:
            continue
        seen.add(code)
        codes.append(code)
    return codes, skipped_constant


def canvas_drilldown_codes(detail: dict[str, Any]) -> list[str]:
    """画布里参与下钻状态同步的原子口径码（去重保序）。"""
    codes = [
        str(row.get("原子指标代码") or "").strip()
        for row in detail.get("rows") or []
    ]
    return [code for code in dict.fromkeys(codes) if code]


def attach_platform_drilldown_status(active, items: dict, detail: dict, connect_func) -> dict:
    """把平台库里已有的下钻配置合并进矩阵状态；读库失败时保持本地状态。"""
    try:
        config = active.datasource
    except Exception:
        return items
    try:
        return merge_platform_status(items, canvas_drilldown_codes(detail), config, connect_func)
    except Exception:
        return items


def run_quality_canvas_drilldown_save_job(
    run_id: str,
    system: str,
    folder_name: str,
    indicator_codes: list[str],
    skipped_constant: int,
    script_source,
    store: RunStore,
    input_root: Path,
    config_path: Path,
    connect_func=None,
    space_root: Path | None = None,
    case_db_path=None,
) -> None:
    """串行更新当前画布的下钻 SQL，并把每个指标的进度写入运行记录。"""
    total = len(indicator_codes)
    success = 0
    failed: list[dict[str, str]] = []
    metadata_client, client_error = try_client_from_script_config(script_source, system)
    if metadata_client is not None:
        store.append_log(run_id, "字段元数据来源：BI appIndicator 接口（缺失表回退数据库）")
    elif client_error:
        store.append_log(run_id, f"BI 元数据接口不可用，回退数据库：{client_error}")
    try:
        store.update_progress(
            run_id,
            status="running",
            percent=1,
            current_step="准备更新下钻明细 SQL",
            totals={"total_atomic": total, "processed": 0, "success": 0, "failed": 0, "skipped_constant": skipped_constant},
        )
        store.append_log(run_id, f"待更新原子指标 {total} 个，跳过常量指标 {skipped_constant} 个")
        for index, indicator_code in enumerate(indicator_codes, start=1):
            if store.is_cancel_requested(run_id):
                store.append_log(run_id, "用户取消更新")
                store.update_progress(
                    run_id,
                    status="cancelled",
                    percent=100,
                    current_step="已取消",
                    totals={"total_atomic": total, "processed": index - 1, "success": success, "failed": len(failed), "skipped_constant": skipped_constant},
                    result={"operation": "quality_drilldown_save", "failed": failed},
                )
                return
            store.update_progress(
                run_id,
                status="running",
                percent=max(1, int((index - 1) * 95 / max(total, 1))),
                current_step=f"正在更新（{index}/{total}）：{indicator_code}",
                totals={"total_atomic": total, "processed": index - 1, "success": success, "failed": len(failed), "skipped_constant": skipped_constant},
            )
            try:
                drilldown = build_dws_drilldown_for_system_save(
                    {"system": system, "folder_name": folder_name, "indicator_code": indicator_code},
                    input_root,
                    config_path,
                    connect_func=connect_func,
                    metadata_client=metadata_client,
                    client_error=client_error,
                )
                save_simplified_drilldown(
                    script_source,
                    drilldown["indicator_code"],
                    drilldown["sql"],
                    drilldown["fact_table"],
                    system=system,
                    dimension_columns=drilldown.get("dimension_columns") or {},
                )
                if space_root is not None:
                    try:
                        mark_drilldown_saved(
                            space_root,
                            system=system,
                            folder_name=folder_name,
                            indicator_code=drilldown["indicator_code"],
                            sql=drilldown["sql"],
                            indicator_name=drilldown.get("indicator_name") or "",
                            fact_table=drilldown.get("fact_table") or "",
                        )
                    except Exception as store_exc:
                        store.append_log(run_id, f"{indicator_code} 下钻状态记录失败：{store_exc}")
                success += 1
                store.append_log(run_id, f"{indicator_code} 更新成功")
            except Exception as exc:
                failed.append({"indicator_code": indicator_code, "error": str(exc)})
                store.append_log(run_id, f"{indicator_code} 更新失败：{exc}")
            processed = index
            store.update_progress(
                run_id,
                status="running",
                percent=min(96, int(processed * 95 / max(total, 1))),
                current_step=f"已处理 {processed}/{total} 个原子指标",
                totals={"total_atomic": total, "processed": processed, "success": success, "failed": len(failed), "skipped_constant": skipped_constant},
            )
        summary = {"total_atomic": total, "success": success, "failed": len(failed), "skipped_constant": skipped_constant}
        store.update_progress(
            run_id,
            status="success",
            percent=100,
            current_step="下钻明细 SQL 更新完成",
            totals={**summary, "processed": total},
            result={"operation": "quality_drilldown_save", "summary": summary, "failed": failed},
        )
        store.append_log(run_id, f"更新完成：成功 {success}，失败 {len(failed)}，跳过常量 {skipped_constant}")
        _record_case_action_safely(
            store,
            run_id,
            case_db_path,
            system=system,
            canvas_dir=folder_name,
            action="drilldown",
            ok=not failed,
            detail=f"下钻更新完成：成功 {success}，失败 {len(failed)}",
        )
    except Exception as exc:
        store.append_log(run_id, f"批量更新失败：{exc}")
        store.update_progress(run_id, status="failed", percent=100, current_step="更新失败", error=str(exc))
        _record_case_action_safely(
            store,
            run_id,
            case_db_path,
            system=system,
            canvas_dir=folder_name,
            action="drilldown",
            ok=False,
            detail=f"下钻更新失败: {exc}",
        )


# 指标清单下钻任务：原子指标代码 -> 画布位置索引的进程内缓存（按明细文件 mtime 失效）。
INDICATOR_DRILLDOWN_TARGET_INDEX_CACHE: dict[str, tuple[tuple, dict[str, list[dict[str, str]]]]] = {}
INDICATOR_DRILLDOWN_TARGET_INDEX_LOCK = threading.Lock()


def indicator_drilldown_target_index(input_root: Path) -> dict[str, list[dict[str, str]]]:
    """扫描当前环境三个业务系统的画布明细，建立 原子指标代码 -> 画布位置 索引。

    只收录带 DWS 层计算 SQL 的原子指标（与下钻明细 SQL 生成口径一致，
    见 batch_generate_save_drilldown.eligible_codes）。索引按各画布明细
    CSV 的 mtime 签名缓存，画布重新解析后自动失效。
    """
    signature: list[tuple[str, str, int]] = []
    for system in SYSTEM_INPUT_DIR_NAMES:
        system_root = input_root / SYSTEM_INPUT_DIR_NAMES[system]
        if not system_root.is_dir():
            continue
        for folder in system_root.iterdir():
            if not folder.is_dir() or folder.name.startswith("."):
                continue
            matches = sorted(folder.glob("*_指标四层脚本明细.csv"))
            if not matches:
                continue
            try:
                signature.append((system, folder.name, int(matches[0].stat().st_mtime_ns)))
            except OSError:
                continue
    signature_key = tuple(sorted(signature))
    cache_key = str(input_root.resolve())
    with INDICATOR_DRILLDOWN_TARGET_INDEX_LOCK:
        cached = INDICATOR_DRILLDOWN_TARGET_INDEX_CACHE.get(cache_key)
        if cached and cached[0] == signature_key:
            return cached[1]

    index: dict[str, list[dict[str, str]]] = {}
    for system in SYSTEM_INPUT_DIR_NAMES:
        system_root = input_root / SYSTEM_INPUT_DIR_NAMES[system]
        if not system_root.is_dir():
            continue
        for folder in sorted(system_root.iterdir(), key=lambda item: item.name):
            if not folder.is_dir() or folder.name.startswith("."):
                continue
            try:
                detail = read_layer_sql_detail(system_root, folder.name)
            except (FileNotFoundError, ValueError, OSError):
                continue
            for row in detail.get("rows") or []:
                indicator_type = str(row.get("指标类型") or "").strip()
                indicator_name = str(row.get("原子指标名称") or row.get("指标名称") or "").strip()
                code = str(row.get("原子指标代码") or "").strip()
                if "常量" in indicator_type or "常量" in indicator_name:
                    continue
                if indicator_type != "原子指标" or not code:
                    continue
                if not str(row.get("DWS脚本信息") or "").strip():
                    continue
                entries = index.setdefault(code, [])
                if any(
                    entry["system"] == system and entry["folder_name"] == folder.name
                    for entry in entries
                ):
                    continue
                entries.append(
                    {
                        "system": system,
                        "folder_name": folder.name,
                        "indicator_name": indicator_name,
                    }
                )
    with INDICATOR_DRILLDOWN_TARGET_INDEX_LOCK:
        INDICATOR_DRILLDOWN_TARGET_INDEX_CACHE[cache_key] = (signature_key, index)
    return index


def resolve_indicator_drilldown_jobs(
    input_root: Path, codes: list[str]
) -> tuple[list[dict[str, str]], list[dict[str, str]]]:
    """把指标清单编码解析成 (system, folder, code) 生成任务。

    同一编码出现在多个画布时取系统顺序（运营决策 → 质量指标 → 绩效考核）
    靠前的第一个画布；解析不到的编码连同原因返回，由任务日志说明。
    """
    index = indicator_drilldown_target_index(input_root)
    jobs: list[dict[str, str]] = []
    unresolved: list[dict[str, str]] = []
    seen: set[tuple[str, str, str]] = set()
    for code in codes:
        entries = index.get(code) or []
        if not entries:
            unresolved.append(
                {
                    "indicator_code": code,
                    "reason": "当前环境画布中未找到该原子指标（或无 DWS 层计算 SQL），将尝试独立生成",
                }
            )
            continue
        entry = entries[0]
        key = (entry["system"], entry["folder_name"], code)
        if key in seen:
            continue
        seen.add(key)
        jobs.append(
            {
                "system": entry["system"],
                "folder_name": entry["folder_name"],
                "indicator_code": code,
                "indicator_name": entry.get("indicator_name") or "",
            }
        )
    return jobs, unresolved


def run_indicator_list_drilldown_job(
    run_id: str,
    mode: str,
    jobs: list[dict[str, str]],
    unresolved: list[dict[str, str]],
    script_source,
    store: RunStore,
    input_root: Path,
    config_path: Path,
    connect_func=None,
    space_root: Path | None = None,
) -> None:
    """串行处理指标清单提交的下钻任务：全部本地生成，update 模式再写回指标系统。

    画布未命中的编码自动转「独立生成」路径（按口径代码生成 DWS 层计算 SQL，
    无画布依赖）；独立生成也失败的编码才记为跳过。
    """
    save_mode = mode == "update"
    action = "更新" if save_mode else "生成"
    total = len(jobs)
    generated = updated = 0
    failed: list[dict[str, str]] = []
    skipped = len(unresolved)
    metadata_clients: dict[str, tuple[BiMetadataClient | None, str]] = {}

    def metadata_for(system_key: str) -> tuple[BiMetadataClient | None, str]:
        key = str(system_key or "")
        if key not in metadata_clients:
            metadata_clients[key] = try_client_from_script_config(script_source, key)
        return metadata_clients[key]
    try:
        store.update_progress(
            run_id,
            status="running",
            percent=1,
            current_step=f"准备{action}下钻明细 SQL",
            totals={
                "total": total + skipped,
                "processed": 0,
                "generated": 0,
                "updated": 0,
                "failed": 0,
                "skipped": skipped,
            },
        )
        # 画布未命中的编码先尝试独立生成 DWS SQL；成功则转为无画布任务。
        standalone_payloads: list[dict[str, Any]] = []
        still_unresolved: list[dict[str, str]] = []
        for item in unresolved:
            code = str(item.get("indicator_code") or "")
            try:
                payload = build_standalone_dws_drilldown_for_system_save(
                    code,
                    script_source,
                    config_path,
                    connect_func=connect_func,
                    log=lambda message: store.append_log(run_id, str(message)),
                    metadata_client=metadata_for(STANDALONE_DWS_SYSTEM)[0],
                    client_error=metadata_for(STANDALONE_DWS_SYSTEM)[1],
                )
            except Exception as exc:  # noqa: BLE001 - 单指标失败记为跳过原因
                reason = f"{item.get('reason')}；独立生成 DWS SQL 失败：{exc}"
                still_unresolved.append({"indicator_code": code, "reason": reason})
                store.append_log(run_id, f"{code} 跳过：{reason}")
                continue
            standalone_payloads.append(payload)
        skipped = len(still_unresolved)
        unresolved = still_unresolved
        total = total + len(standalone_payloads)
        for payload in standalone_payloads:
            jobs.append(
                {
                    "system": STANDALONE_DWS_SYSTEM,
                    "folder_name": STANDALONE_DWS_FOLDER_NAME,
                    "indicator_code": str(payload.get("indicator_code") or ""),
                    "indicator_name": str(payload.get("indicator_name") or ""),
                    "prebuilt_payload": payload,
                }
            )
        store.update_progress(
            run_id,
            status="running",
            percent=1,
            current_step=f"准备{action}下钻明细 SQL",
            totals={
                "total": total + skipped,
                "processed": 0,
                "generated": 0,
                "updated": 0,
                "failed": 0,
                "skipped": skipped,
            },
        )
        for index, job in enumerate(jobs, start=1):
            code = str(job.get("indicator_code") or "")
            if store.is_cancel_requested(run_id):
                store.append_log(run_id, "用户取消任务")
                store.update_progress(
                    run_id,
                    status="cancelled",
                    percent=100,
                    current_step="已取消",
                    totals={
                        "total": total + skipped,
                        "processed": index - 1,
                        "generated": generated,
                        "updated": updated,
                        "failed": len(failed),
                        "skipped": skipped,
                    },
                    result={"operation": "indicator_list_drilldown", "mode": mode},
                )
                return
            store.update_progress(
                run_id,
                status="running",
                percent=max(1, int((index - 1) * 95 / max(total, 1))),
                current_step=f"正在{action}（{index}/{total}）：{code}",
                totals={
                    "total": total + skipped,
                    "processed": index - 1,
                    "generated": generated,
                    "updated": updated,
                    "failed": len(failed),
                    "skipped": skipped,
                },
            )
            try:
                prebuilt = job.get("prebuilt_payload")
                if prebuilt:
                    drilldown = dict(prebuilt)
                else:
                    job_client, job_client_error = metadata_for(job.get("system") or "")
                    drilldown = build_dws_drilldown_for_system_save(
                        {
                            "system": job.get("system") or "",
                            "folder_name": job.get("folder_name") or "",
                            "indicator_code": code,
                        },
                        input_root,
                        config_path,
                        connect_func=connect_func,
                        metadata_client=job_client,
                        client_error=job_client_error,
                    )
                save_drilldown_generated(
                    space_root,
                    system=job.get("system") or "",
                    folder_name=job.get("folder_name") or "",
                    indicator_code=drilldown["indicator_code"],
                    sql=drilldown["sql"],
                    indicator_name=drilldown.get("indicator_name") or "",
                    fact_table=drilldown.get("fact_table") or "",
                )
                generated += 1
                if save_mode:
                    save_result = save_simplified_drilldown(
                        script_source,
                        drilldown["indicator_code"],
                        drilldown["sql"],
                        drilldown["fact_table"],
                        system=job.get("system") or "",
                        dimension_columns=drilldown.get("dimension_columns") or {},
                    )
                    if save_result.get("dimensions_fallback"):
                        store.append_log(
                            run_id,
                            f"{code} 平台指标定义未配置维度，已回退标准维度（hospital_key/time_key/dept_key）",
                        )
                    mark_drilldown_saved(
                        space_root,
                        system=job.get("system") or "",
                        folder_name=job.get("folder_name") or "",
                        indicator_code=drilldown["indicator_code"],
                        sql=drilldown["sql"],
                        indicator_name=drilldown.get("indicator_name") or "",
                        fact_table=drilldown.get("fact_table") or "",
                    )
                    updated += 1
                    store.append_log(run_id, f"{code} 已写回指标系统")
                else:
                    store.append_log(run_id, f"{code} 生成成功")
            except Exception as exc:  # noqa: BLE001 - 单指标失败不影响后续
                failed.append({"indicator_code": code, "error": str(exc)})
                store.append_log(run_id, f"{code} {action}失败：{exc}")
            store.update_progress(
                run_id,
                status="running",
                percent=min(96, int(index * 95 / max(total, 1))),
                current_step=f"已处理 {index}/{total} 个指标",
                totals={
                    "total": total + skipped,
                    "processed": index,
                    "generated": generated,
                    "updated": updated,
                    "failed": len(failed),
                    "skipped": skipped,
                },
            )
        summary = {
            "total": total + skipped,
            "generated": generated,
            "updated": updated,
            "failed": len(failed),
            "skipped": skipped,
        }
        store.update_progress(
            run_id,
            status="success",
            percent=100,
            current_step=f"下钻明细 SQL {action}完成",
            totals={**summary, "processed": total},
            result={
                "operation": "indicator_list_drilldown",
                "mode": mode,
                "summary": summary,
                "failed": failed,
                "unresolved": unresolved,
            },
        )
        store.append_log(
            run_id,
            f"{action}完成：生成 {generated}"
            + (f"，写回系统 {updated}" if save_mode else "")
            + f"，失败 {len(failed)}，跳过 {skipped}",
        )
    except Exception as exc:
        store.append_log(run_id, f"批量{action}失败：{exc}")
        store.update_progress(run_id, status="failed", percent=100, current_step=f"{action}失败", error=str(exc))


def _record_case_action_safely(
    store,
    run_id: str,
    case_db_path,
    *,
    system: str,
    canvas_dir: str,
    action: str,
    ok: bool,
    detail: str,
) -> None:
    if not case_db_path:
        return
    try:
        record_case_action(
            case_db_path,
            env_key=Path(store.root).parent.name,
            system=SYSTEM_INPUT_DIR_NAMES.get(system, system),
            canvas_dir=canvas_dir,
            action=action,
            ok=ok,
            detail=detail,
            run_id=run_id,
        )
    except Exception as exc:  # Case 状态失败不能影响主任务
        store.append_log(run_id, f"Case 状态更新失败: {exc}")


def _refresh_case_index_safely(store, run_id: str, case_db_path, *, system: str, folder_name: str) -> None:
    if not case_db_path:
        return
    try:
        from app.infra.file_indexer import CaseFileIndexer

        env_path = Path(store.root).parent
        runtime_root = env_path.parent.parent
        CaseFileIndexer(runtime_root, case_db_path).index_environment(env_path)
        if folder_name:
            record_case_action(
                case_db_path,
                env_key=env_path.name,
                system=SYSTEM_INPUT_DIR_NAMES.get(system, system),
                canvas_dir=folder_name,
                action="parse",
                ok=True,
                detail="画布重新解析完成",
                run_id=run_id,
            )
    except Exception as exc:  # 索引刷新失败不能影响解析任务
        store.append_log(run_id, f"Case 索引刷新失败: {exc}")


def run_folder_qc_job(
    run_id: str,
    payload: dict,
    config_path: Path,
    store: RunStore,
    input_root: Path,
    connect_func=None,
    case_db_path=None,
) -> None:
    run_dir = store.run_path(run_id)
    input_root = system_input_root(input_root, payload.get("system"))
    folder_name = str(payload.get("folder_name") or "").strip()
    indicator_code = str(payload.get("indicator_code") or "").strip()
    condition = qc_condition_from_payload(payload)
    (run_dir / "qc_condition.json").write_text(json.dumps(condition, ensure_ascii=False, indent=2), encoding="utf-8")
    indicator_codes = [
        str(code).strip()
        for code in (payload.get("indicator_codes") or [])
        if str(code).strip()
    ]
    if indicator_code:
        indicator_codes = [indicator_code]
    try:
        store.update_progress(run_id, status="running", percent=3, current_step="读取画布四层脚本明细")
        detail = read_layer_sql_detail(input_root, folder_name)
        (run_dir / "input_layer_sql_detail.json").write_text(json.dumps(detail, ensure_ascii=False, indent=2), encoding="utf-8")
        sql_index = layer_sql_index_from_detail(detail)
        if not sql_index:
            raise ValueError(f"{folder_name} 未找到可执行的原子指标 SQL")
        detail_rows = detail.get("rows") or []
        if indicator_codes:
            missing_codes = [code for code in indicator_codes if code not in sql_index]
            if missing_codes:
                raise ValueError(f"{folder_name} 未找到当前指标四层脚本: {', '.join(missing_codes)}")
            sql_index = {code: sql_index[code] for code in indicator_codes}
            detail_rows = [
                row
                for row in detail_rows
                if str(row.get("原子指标代码") or "").strip() in sql_index
            ]

        config = load_config(config_path)
        if indicator_code:
            store.append_log(run_id, f"开始校验 {folder_name} / {indicator_code} 四端结果")
        else:
            store.append_log(run_id, f"开始执行画布 {folder_name}，原子指标 {len(sql_index)} 个")

        def progress_callback(event):
            total = max(int(event.get("total") or 1), 1)
            done = int(event.get("done") or 0)
            percent = 5 + int(done * 85 / total)
            row = event.get("row") or {}
            store.update_progress(
                run_id,
                status="running",
                percent=min(percent, 95),
                current_step=f"{row.get('indicator_code')} {row.get('layer')} {row.get('status')}",
                totals={"configured": len(detail_rows), "atomic": len(sql_index), "layers": total},
            )
            store.append_log(run_id, f"{row.get('indicator_code')} {row.get('layer')} {row.get('status')} {row.get('result_value')}")

        results = run_layer_checks(
            sql_index,
            config=config,
            output_dir=run_dir,
            params=payload.get("params") or {},
            connect_func=connect_func,
            progress_callback=progress_callback,
            cancel_callback=lambda: store.is_cancel_requested(run_id),
            read_only=True,
            statement_timeout_ms=DEFAULT_QC_STATEMENT_TIMEOUT_MS,
        )
        if store.is_cancel_requested(run_id):
            store.update_progress(run_id, status="cancelled", percent=100, current_step="已取消")
            return

        consistency_summary = read_consistency_summary(run_dir)
        zip_path = result_zip(run_dir)
        failed_count = sum(1 for row in results if row.get("status") not in {"success", "not_generated"})
        result_payload = {
            **consistency_summary,
            "folder_name": folder_name,
            "indicator_code": indicator_code,
            "indicator_count": len(sql_index),
            "configured_count": len(detail_rows),
            "layer_count": len(results),
            "failed_layer_count": failed_count,
            "zip_path": str(zip_path),
            "download_url": f"/download/{run_id}/result.zip",
            "run_id": run_id,
        }
        progress = store.update_progress(
            run_id,
            status="success",
            percent=100,
            current_step="完成",
            result=result_payload,
        )
        saved_entry = save_qc_result_snapshot(store.root, run_id, payload, progress)
        result_payload = {
            **result_payload,
            "saved_qc_result": True,
            "saved_qc_result_at": saved_entry.get("saved_at", ""),
            "saved_qc_result_signature": saved_entry.get("signature", ""),
        }
        _record_case_action_safely(
            store,
            run_id,
            case_db_path,
            system=str(payload.get("system") or ""),
            canvas_dir=folder_name,
            action="verify",
            ok=failed_count == 0,
            detail=f"校验完成，失败层 {failed_count} 个",
        )
        store.update_progress(
            run_id,
            status="success",
            percent=100,
            current_step="完成",
            result=result_payload,
        )
        store.append_log(run_id, f"{indicator_code} 四端结果校验完成" if indicator_code else "画布批量校验完成")
    except Exception as exc:
        (run_dir / "error.log").write_text(traceback.format_exc(), encoding="utf-8")
        store.append_log(run_id, f"画布批量校验失败: {exc}")
        store.update_progress(run_id, status="failed", percent=100, current_step="失败", error=str(exc))
        _record_case_action_safely(
            store,
            run_id,
            case_db_path,
            system=str(payload.get("system") or ""),
            canvas_dir=folder_name,
            action="verify",
            ok=False,
            detail=f"校验失败: {exc}",
        )


def callable_accepts_argument(func, argument_name: str) -> bool:
    try:
        signature = inspect.signature(func)
    except (TypeError, ValueError):
        return True
    return argument_name in signature.parameters or any(
        param.kind == inspect.Parameter.VAR_KEYWORD for param in signature.parameters.values()
    )


def run_script_generation_job(
    run_id: str,
    payload: dict,
    store: RunStore,
    input_root: Path,
    script_source_config_path: Path,
    datasource_config_path: Path,
    script_generator_runner=None,
    case_db_path=None,
) -> None:
    run_dir = store.run_path(run_id)
    input_root = system_input_root(input_root, payload.get("system"))
    folder_name = str(payload.get("folder_name") or "").strip()
    indicator_code = str(payload.get("indicator_code") or "").strip()
    indicator_codes = [] if indicator_code else normalize_script_indicator_codes(payload.get("indicator_codes"))
    operation = script_generation_operation(indicator_code, indicator_codes)
    steps: list[dict] = []
    progress_percent = 5
    local_step_percent = 5
    batch_indicator_index = 1
    batch_indicator_total = max(len(indicator_codes), 1)

    def cancel_callback() -> bool:
        return store.is_cancel_requested(run_id)

    def result_base(logic_results: list[dict]) -> dict:
        result = {
            "operation": operation,
            "folder_name": folder_name,
            "indicator_code": indicator_code,
            "run_id": run_id,
            "logic_results": logic_results,
        }
        if indicator_codes:
            result["indicator_codes"] = indicator_codes
            result["indicator_count"] = len(indicator_codes)
        return result

    def mark_cancelled(detail: str = "已取消") -> None:
        cancel_step = {"title": "脚本生成取消", "status": "warning", "detail": detail}
        if not steps or steps[-1].get("detail") != detail:
            steps.append(cancel_step)
        logic_results = clone_script_generation_steps(steps)
        store.append_log(run_id, detail)
        store.update_progress(
            run_id,
            status="cancelled",
            percent=100,
            current_step="已取消",
            steps=logic_results,
            result=result_base(logic_results),
        )
    def publish_script_step(message: str) -> None:
        nonlocal progress_percent, local_step_percent, batch_indicator_index, batch_indicator_total
        step = classify_script_generation_step(message)
        if not step:
            return
        if indicator_codes and step.get("title", "").startswith("查询指标 "):
            current_code = step["title"].replace("查询指标 ", "", 1).strip()
            if current_code in indicator_codes:
                next_index = indicator_codes.index(current_code) + 1
                if next_index != batch_indicator_index:
                    batch_indicator_index = next_index
                    local_step_percent = 5
        else:
            batch_match = re.search(r"\[(\d+)\s*/\s*(\d+)\].*?([A-Za-z0-9_]+)", step.get("detail", ""))
            if batch_match:
                next_index = int(batch_match.group(1))
                logged_total = max(1, int(batch_match.group(2)))
                current_code = batch_match.group(3)
                accepted = not indicator_codes or current_code in indicator_codes
                if accepted:
                    batch_indicator_total = logged_total
                if accepted and next_index != batch_indicator_index:
                    batch_indicator_index = max(1, min(next_index, logged_total))
                    local_step_percent = 5
        if steps and steps[-1].get("detail") == step["detail"]:
            return
        steps.append(step)
        if len(steps) > 120:
            del steps[:-120]
        local_step_percent = script_generation_step_percent(step, local_step_percent)
        next_percent = (
            scale_script_generation_batch_percent(local_step_percent, batch_indicator_index, batch_indicator_total)
            if not indicator_code and batch_indicator_total > 1
            else local_step_percent
        )
        progress_percent = max(progress_percent, next_percent)
        store.update_progress(
            run_id,
            status="running",
            percent=progress_percent,
            current_step=step["detail"],
            steps=clone_script_generation_steps(steps),
        )

    try:
        if indicator_code:
            initial_step = "准备重新生成当前指标四端计算脚本"
        elif indicator_codes:
            initial_step = f"准备生成当前页 {len(indicator_codes)} 个指标四端计算脚本"
        else:
            initial_step = "准备生成当前画布四端计算脚本"
        store.update_progress(
            run_id,
            status="running",
            percent=5,
            current_step=initial_step,
            steps=[],
        )
        publish_script_step(initial_step)
        if indicator_code:
            store.append_log(run_id, f"开始重新生成 {folder_name} / {indicator_code} 四端计算脚本")
        elif indicator_codes:
            store.append_log(run_id, f"开始生成画布 {folder_name} 当前页 {len(indicator_codes)} 个指标四端计算脚本")
        else:
            store.append_log(run_id, f"开始生成画布 {folder_name} 四端计算脚本")

        def log_callback(message: str):
            if message:
                text = str(message)
                store.append_log(run_id, text)
                publish_script_step(text)

        def invoke_script_generator(target_indicator_code: str = "", target_indicator_codes: list[str] | None = None) -> dict:
            if script_generator_runner:
                kwargs = {"log_callback": log_callback}
                if target_indicator_code and callable_accepts_argument(script_generator_runner, "indicator_code"):
                    kwargs["indicator_code"] = target_indicator_code
                if target_indicator_codes and callable_accepts_argument(script_generator_runner, "indicator_codes"):
                    kwargs["indicator_codes"] = target_indicator_codes
                if callable_accepts_argument(script_generator_runner, "datasource_config_path"):
                    kwargs["datasource_config_path"] = datasource_config_path
                if callable_accepts_argument(script_generator_runner, "cancel_callback"):
                    kwargs["cancel_callback"] = cancel_callback
                return script_generator_runner(
                    folder_name,
                    input_root,
                    run_dir,
                    script_source_config_path,
                    **kwargs,
                )
            return GENERATOR_ADAPTER.generate(
                GeneratorRequest(
                    folder_name=folder_name,
                    input_root=input_root,
                    output_root=run_dir,
                    config_path=script_source_config_path,
                    datasource_config_path=datasource_config_path,
                    indicator_code=target_indicator_code or None,
                    indicator_codes=target_indicator_codes or None,
                    output_callback=log_callback,
                    cancel_callback=cancel_callback,
                )
            )

        def update_running_batch_completion(done: int, code: str) -> None:
            nonlocal progress_percent
            complete_percent = min(96, 5 + int(done * 90 / batch_indicator_total))
            progress_percent = max(progress_percent, complete_percent)
            store.update_progress(
                run_id,
                status="running",
                percent=progress_percent,
                current_step=f"已完成当前页 {done}/{batch_indicator_total} 个指标：{code}",
                steps=clone_script_generation_steps(steps),
            )

        if indicator_codes:
            if store.is_cancel_requested(run_id):
                mark_cancelled()
                return
            publish_script_step(f"开始批量生成当前页 {batch_indicator_total} 个指标四端计算脚本")
            batch_result = invoke_script_generator(target_indicator_codes=indicator_codes)
            if store.is_cancel_requested(run_id):
                mark_cancelled()
                return
            update_running_batch_completion(batch_indicator_total, indicator_codes[-1])
            result = {
                **batch_result,
                "operation": operation,
                "folder_name": folder_name,
                "indicator_codes": indicator_codes,
                "indicator_count": len(indicator_codes),
                "copied_files": batch_result.get("copied_files") or [],
                "message": batch_result.get("message")
                or f"已生成当前页 {len(indicator_codes)} 个指标并回填 {len(batch_result.get('copied_files') or [])} 个文件",
            }
        else:
            result = invoke_script_generator(indicator_code)

        if store.is_cancel_requested(run_id):
            mark_cancelled()
            return
        final_message = result.get("message") or "四端计算脚本生成完成"
        if not steps or steps[-1].get("detail") != final_message:
            steps.append({"title": "回填画布文件", "status": "success", "detail": final_message})
        logic_results = clone_script_generation_steps(steps)
        _record_case_action_safely(
            store,
            run_id,
            case_db_path,
            system=str(payload.get("system") or ""),
            canvas_dir=folder_name,
            action="generate",
            ok=True,
            detail=final_message,
        )
        store.update_progress(
            run_id,
            status="success",
            percent=100,
            current_step=final_message,
            steps=logic_results,
            result={
                **result,
                "run_id": run_id,
                "logic_results": logic_results,
            },
        )
        store.append_log(run_id, final_message)
    except ScriptGenerationCancelled as exc:
        mark_cancelled(str(exc) or "已取消")
    except Exception as exc:
        error_message = str(exc)
        if not steps or steps[-1].get("detail") != error_message:
            steps.append({"title": "脚本生成失败", "status": "failed", "detail": error_message})
        logic_results = clone_script_generation_steps(steps)
        (run_dir / "error.log").write_text(traceback.format_exc(), encoding="utf-8")
        store.append_log(run_id, f"四层脚本生成失败: {exc}")
        store.update_progress(
            run_id,
            status="failed",
            percent=100,
            current_step="失败",
            error=error_message,
            steps=logic_results,
            result=result_base(logic_results),
        )
        _record_case_action_safely(
            store,
            run_id,
            case_db_path,
            system=str(payload.get("system") or ""),
            canvas_dir=folder_name,
            action="generate",
            ok=False,
            detail=f"生成失败: {error_message}",
        )


def run_system_script_generation_job(
    run_id: str,
    payload: dict,
    store: RunStore,
    input_root: Path,
    script_source_config_path: Path,
    datasource_config_path: Path,
    script_generator_runner=None,
) -> None:
    run_dir = store.run_path(run_id)
    system = str(payload.get("system") or "").strip()
    system_root = system_input_root(input_root, system)
    steps: list[dict] = []
    canvas_results: list[dict] = []
    failed_canvases: list[dict] = []

    try:
        folders = [
            folder for folder in list_input_folders(system_root)
            if int(folder.get("atomic_indicator_count") or 0) > 0
        ]
        if not folders:
            raise ValueError("当前系统没有可生成四层计算 SQL 的画布")
        total = len(folders)
        store.update_progress(
            run_id,
            status="running",
            percent=2,
            current_step=f"准备生成当前系统 {total} 个画布的四层计算脚本",
            totals={"canvases": total},
        )
        store.append_log(run_id, f"开始串行生成当前系统 {total} 个画布的四层计算脚本")

        for index, folder in enumerate(folders, 1):
            if store.is_cancel_requested(run_id):
                result = {
                    "operation": "system_script_generation",
                    "system": system,
                    "canvas_count": total,
                    "completed_canvas_count": len(canvas_results),
                    "failed_canvas_count": len(failed_canvases),
                    "canvas_results": canvas_results,
                    "failed_canvases": failed_canvases,
                    "indicator_count": sum(int(item.get("indicator_count") or 0) for item in canvas_results),
                    "message": "当前系统全部画布四层计算脚本生成已取消",
                    "run_id": run_id,
                }
                store.update_progress(run_id, status="cancelled", percent=100, current_step="已取消", steps=steps, result=result)
                return

            folder_name = str(folder.get("name") or "").strip()
            canvas_output = run_dir / "canvases" / f"{index:04d}"
            start_message = f"[{index}/{total}] 开始生成画布：{folder_name}"
            steps.append({"title": f"生成画布 {index}/{total}", "status": "running", "detail": start_message})
            store.append_log(run_id, start_message)
            store.update_progress(
                run_id,
                status="running",
                percent=2 + int((index - 1) * 94 / total),
                current_step=start_message,
                steps=clone_script_generation_steps(steps[-120:]),
            )

            def log_callback(message: str, *, canvas_index: int = index, canvas_name: str = folder_name) -> None:
                if not message:
                    return
                text = str(message)
                store.append_log(run_id, f"[{canvas_index}/{total}] {canvas_name}: {text}")
                store.update_progress(
                    run_id,
                    status="running",
                    percent=2 + int((canvas_index - 0.5) * 94 / total),
                    current_step=f"[{canvas_index}/{total}] {canvas_name}: {text}",
                    steps=clone_script_generation_steps(steps[-120:]),
                )

            try:
                if script_generator_runner:
                    kwargs = {"log_callback": log_callback}
                    if callable_accepts_argument(script_generator_runner, "datasource_config_path"):
                        kwargs["datasource_config_path"] = datasource_config_path
                    if callable_accepts_argument(script_generator_runner, "cancel_callback"):
                        kwargs["cancel_callback"] = lambda: store.is_cancel_requested(run_id)
                    generated = script_generator_runner(
                        folder_name,
                        system_root,
                        canvas_output,
                        script_source_config_path,
                        **kwargs,
                    )
                else:
                    generated = GENERATOR_ADAPTER.generate(
                        GeneratorRequest(
                            folder_name=folder_name,
                            input_root=system_root,
                            output_root=canvas_output,
                            config_path=script_source_config_path,
                            datasource_config_path=datasource_config_path,
                            output_callback=log_callback,
                            cancel_callback=lambda: store.is_cancel_requested(run_id),
                        )
                    )
                canvas_results.append({"folder_name": folder_name, **generated})
                steps.append({"title": f"生成画布 {index}/{total}", "status": "success", "detail": f"{folder_name} 生成完成"})
            except ScriptGenerationCancelled:
                store.request_cancel(run_id)
                continue
            except Exception as exc:
                error_message = str(exc)
                failed_canvases.append({"folder_name": folder_name, "error": error_message})
                steps.append({"title": f"生成画布 {index}/{total}", "status": "failed", "detail": f"{folder_name}: {error_message}"})
                store.append_log(run_id, f"[{index}/{total}] {folder_name} 生成失败: {error_message}")

        indicator_count = sum(int(item.get("indicator_count") or 0) for item in canvas_results)
        failed_indicator_count = sum(int(item.get("failed_indicator_count") or 0) for item in canvas_results)
        message = f"当前系统全部画布生成完成：成功 {len(canvas_results)} 个，失败 {len(failed_canvases)} 个"
        result = {
            "operation": "system_script_generation",
            "system": system,
            "canvas_count": total,
            "completed_canvas_count": len(canvas_results),
            "failed_canvas_count": len(failed_canvases),
            "canvas_results": canvas_results,
            "failed_canvases": failed_canvases,
            "indicator_count": indicator_count,
            "completed_indicator_count": max(0, indicator_count - failed_indicator_count),
            "failed_indicator_count": failed_indicator_count,
            "message": message,
            "run_id": run_id,
            "logic_results": clone_script_generation_steps(steps[-120:]),
        }
        store.update_progress(run_id, status="success", percent=100, current_step=message, steps=result["logic_results"], result=result)
        store.append_log(run_id, message)
    except Exception as exc:
        (run_dir / "error.log").write_text(traceback.format_exc(), encoding="utf-8")
        store.append_log(run_id, f"当前系统全部画布四层脚本生成失败: {exc}")
        store.update_progress(
            run_id,
            status="failed",
            percent=100,
            current_step="失败",
            error=str(exc),
            result={"operation": "system_script_generation", "system": system, "message": str(exc), "run_id": run_id},
        )


def run_qc_job(run_id: str, payload: dict, config_path: Path, store: RunStore, project_root: Path | None = None) -> None:
    run_dir = store.run_path(run_id)
    try:
        store.update_progress(run_id, status="running", percent=3, current_step="解析校验范围")
        store.append_log(run_id, "开始解析校验范围")
        scope = resolve_scope(payload, project_root=project_root)
        (run_dir / "scope.json").write_text(json.dumps(scope, ensure_ascii=False, indent=2), encoding="utf-8")
        if store.is_cancel_requested(run_id):
            store.update_progress(run_id, status="cancelled", percent=100, current_step="已取消")
            return

        config = load_config(config_path)
        sql_index = index_sql_files(payload.get("sql_dir") or "", project_root=project_root)
        selected_codes = set(scope.get("atomic_codes") or [])
        selected_sql = {code: layer_sql for code, layer_sql in sql_index.items() if code in selected_codes}
        store.update_progress(
            run_id,
            status="running",
            percent=10,
            current_step="执行分层 SQL",
            totals={"configured": len(scope.get("configured_indicators", [])), "atomic": len(selected_codes), "sql": len(selected_sql)},
        )
        store.append_log(run_id, f"待执行原子指标 {len(selected_sql)} 个，缺失 SQL {len(scope.get('missing_sql_codes', []))} 个")

        def progress_callback(event):
            total = max(int(event.get("total") or 1), 1)
            done = int(event.get("done") or 0)
            percent = 10 + int(done * 70 / total)
            row = event.get("row") or {}
            store.update_progress(
                run_id,
                status="running",
                percent=min(percent, 80),
                current_step=f"{row.get('indicator_code')} {row.get('layer')} {row.get('status')}",
            )
            store.append_log(run_id, f"{row.get('indicator_code')} {row.get('layer')} {row.get('status')} {row.get('result_value')}")

        run_layer_checks(
            selected_sql,
            config=config,
            output_dir=run_dir,
            params=payload.get("params") or {},
            progress_callback=progress_callback,
            cancel_callback=lambda: store.is_cancel_requested(run_id),
            read_only=True,
            statement_timeout_ms=DEFAULT_QC_STATEMENT_TIMEOUT_MS,
        )
        if store.is_cancel_requested(run_id):
            store.update_progress(run_id, status="cancelled", percent=100, current_step="已取消")
            return

        store.update_progress(run_id, status="running", percent=85, current_step="汇总画布配置指标结果值")
        summary = build_canvas_value_summary(
            canvas_indicators_path=payload.get("canvas_indicators_path"),
            indicator_definitions_path=payload.get("indicator_definitions_path"),
            atomic_expansion_path=payload.get("atomic_expansion_path"),
            layer_results_path=run_dir / "layer_check_results.json",
            output_dir=run_dir,
            dependency_fields_path=payload.get("dependency_fields_path"),
            project_root=project_root,
        )
        consistency_summary = read_consistency_summary(run_dir)
        (run_dir / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
        zip_path = result_zip(run_dir)
        store.update_progress(
            run_id,
            status="success",
            percent=100,
            current_step="完成",
            result={
                **summary,
                **consistency_summary,
                "zip_path": str(zip_path),
                "download_url": f"/download/{run_id}/result.zip",
                "run_id": run_id,
            },
        )
        store.append_log(run_id, "校验完成")
    except Exception as exc:
        (run_dir / "error.log").write_text(traceback.format_exc(), encoding="utf-8")
        store.append_log(run_id, f"校验失败: {exc}")
        store.update_progress(run_id, status="failed", percent=100, current_step="失败", error=str(exc))


def run_canvas_reparse_job(
    run_id: str,
    payload: dict,
    store: RunStore,
    input_root: Path,
    script_source_config_path: Path,
    canvas_parser_runner=None,
    case_db_path=None,
) -> None:
    run_dir = store.run_path(run_id)
    system = str(payload.get("system") or "").strip()
    folder_name = str(payload.get("folder_name") or "").strip()

    def update(percent: int, step: str) -> None:
        store.append_log(run_id, step)
        store.update_progress(run_id, status="running", percent=percent, current_step=step)

    try:
        update(1, "已提交重新解析画布任务")
        config = load_script_source_config(script_source_config_path)
        runner = canvas_parser_runner or reparse_system_canvases
        runner_kwargs = {"progress": update}
        if folder_name and callable_accepts_argument(runner, "folder_name"):
            runner_kwargs["folder_name"] = folder_name
        result = runner(system, config, system_input_root(input_root, system), **runner_kwargs)
        result = {**result, "run_id": run_id}
        store.update_progress(run_id, status="success", percent=100, current_step="画布重新解析完成", result=result)
        store.append_log(run_id, f"画布重新解析完成，共写入 {result.get('parsed_canvas_count', 0)} 个画布")
        _refresh_case_index_safely(store, run_id, case_db_path, system=system, folder_name=folder_name)
    except Exception as exc:
        (run_dir / "error.log").write_text(traceback.format_exc(), encoding="utf-8")
        store.append_log(run_id, f"画布重新解析失败: {exc}")
        store.update_progress(run_id, status="failed", percent=100, current_step="失败", error=str(exc))


def run_canvas_menu_reparse_job(
    run_id: str,
    payload: dict,
    store: RunStore,
    input_root: Path,
    script_source_config_path: Path,
    canvas_menu_parser_runner=None,
    case_db_path=None,
) -> None:
    run_dir = store.run_path(run_id)
    system = str(payload.get("system") or "").strip()

    def update(percent: int, step: str) -> None:
        store.append_log(run_id, step)
        store.update_progress(run_id, status="running", percent=percent, current_step=step)

    try:
        update(1, "已提交重新解析菜单任务")
        config = load_script_source_config(script_source_config_path)
        runner = canvas_menu_parser_runner or refresh_system_canvas_menu
        result = runner(system, config, system_input_root(input_root, system), progress=update)
        result = {**result, "run_id": run_id}
        store.update_progress(run_id, status="success", percent=100, current_step="菜单重新解析完成", result=result)
        store.append_log(run_id, f"菜单重新解析完成，共刷新 {result.get('parsed_canvas_count', 0)} 个画布")
        _refresh_case_index_safely(store, run_id, case_db_path, system=system, folder_name="")
    except Exception as exc:
        (run_dir / "error.log").write_text(traceback.format_exc(), encoding="utf-8")
        store.append_log(run_id, f"菜单重新解析失败: {exc}")
        store.update_progress(run_id, status="failed", percent=100, current_step="失败", error=str(exc))


def create_handler(
    config_path: str | Path | None = None,
    output_dir: str | Path | None = None,
    datasource_connector=None,
    input_dir: str | Path | None = None,
    script_source_config_path: str | Path | None = None,
    environment_config_path: str | Path | None = None,
    datafactory_jobs_cache_path: str | Path | None = None,
    odr_jobs_cache_path: str | Path | None = None,
    runtime_data_dir: str | Path | None = None,
    legacy_source_sql_dir: str | Path | None = None,
    script_generator_runner=None,
    canvas_parser_runner=None,
    canvas_menu_parser_runner=None,
    script_source_tester=None,
    project_root: str | Path | None = None,
    start_scheduler: bool = False,
):
    project_root_path = normalize_project_root(project_root)
    config_file = resolve_project_path(config_path, project_root_path) if config_path else DEFAULT_CONFIG_PATH
    script_source_config_file = (
        resolve_project_path(script_source_config_path, project_root_path)
        if script_source_config_path
        # 未显式指定时，与 datasource 配置同目录，避免测试/自定义配置回写仓库默认路径
        else config_file.with_name("script_source.json")
    )
    environment_config_file = (
        resolve_project_path(environment_config_path, project_root_path)
        if environment_config_path
        else config_file.with_name("environments.json")
    )
    datafactory_jobs_cache_file = (
        resolve_project_path(datafactory_jobs_cache_path, project_root_path)
        if datafactory_jobs_cache_path
        else DEFAULT_DATAFACTORY_JOBS_CACHE_PATH
    )
    odr_jobs_cache_file = (
        resolve_project_path(odr_jobs_cache_path, project_root_path)
        if odr_jobs_cache_path
        else DEFAULT_ODR_JOBS_CACHE_PATH
    )
    runs_root = resolve_project_path(output_dir, project_root_path) if output_dir else DEFAULT_OUTPUT_DIR
    input_root = resolve_project_path(input_dir, project_root_path) if input_dir else DEFAULT_INPUT_DIR
    if runtime_data_dir:
        runtime_data_root = resolve_project_path(runtime_data_dir, project_root_path)
    elif project_root is not None:
        runtime_data_root = project_root_path / "runtime_data"
    else:
        config_parent = config_file.parent
        runtime_data_root = (config_parent.parent if config_parent.name == "config" else config_parent) / "runtime_data"
    if legacy_source_sql_dir:
        legacy_source_sql_root = resolve_project_path(legacy_source_sql_dir, project_root_path)
    elif datafactory_jobs_cache_path or odr_jobs_cache_path:
        cache_parents = {
            path.parent.resolve()
            for path in (datafactory_jobs_cache_file, odr_jobs_cache_file)
            if (datafactory_jobs_cache_path and path == datafactory_jobs_cache_file)
            or (odr_jobs_cache_path and path == odr_jobs_cache_file)
        }
        if len(cache_parents) != 1:
            raise ValueError("自定义 DF/ODR 缓存必须位于同一个 legacy source_sql 目录")
        legacy_source_sql_root = next(iter(cache_parents))
    else:
        legacy_source_sql_root = Path(
            normalize_script_source_paths(
                load_script_source_config(script_source_config_file, project_root=project_root_path),
                script_source_config_file,
                project_root=project_root_path,
            ).source_sql_dir
        )
    legacy_bootstrap_marker = runtime_data_root / "_legacy_bootstrap.json"
    case_db_path = runtime_data_root / "_control" / "case_store.sqlite3"
    audit_log = AuditLog(runtime_data_root / "_control" / "audit.sqlite3")
    auth_config = AuthConfig(tokens_file=str(Path(environment_config_file).parent / "auth_tokens.json"))
    schedule_store = ScheduleStore(runtime_data_root / "_control" / "schedules.sqlite3")
    queue_key = hashlib.sha1(
        f"{runtime_data_root}|{runs_root}|{input_root}".encode("utf-8")
    ).hexdigest()[:12]
    job_queue = JobQueue(runtime_data_root / "_control" / f"jobs-{queue_key}.sqlite3")
    alert_service = AlertService(CaseStore(case_db_path), job_queue, schedule_store)
    job_worker_lock = threading.Lock()
    job_worker_started = False

    def run_system_generation_from_queue(payload: dict) -> dict:
        job_run_id = str(payload["run_id"])
        job_store = RunStore(Path(payload["output_root"]))
        run_system_script_generation_job(
            job_run_id,
            payload.get("payload") or {},
            job_store,
            Path(payload["input_root"]),
            Path(payload["script_source_config_path"]),
            Path(payload["datasource_config_path"]),
            script_generator_runner,
        )
        return {"run_id": job_run_id}

    def run_verification_from_queue(payload: dict) -> dict:
        job_run_id = str(payload["run_id"])
        job_store = RunStore(Path(payload["output_root"]))
        run_folder_qc_job(
            job_run_id,
            payload.get("payload") or {},
            Path(payload["datasource_config_path"]),
            job_store,
            Path(payload["input_root"]),
            datasource_connector,
            case_db_path,
        )
        return {"run_id": job_run_id}

    def ensure_job_worker() -> None:
        nonlocal job_worker_started
        if job_worker_started:
            return
        with job_worker_lock:
            if job_worker_started:
                return
            worker = JobWorker(
                job_queue,
                {
                    "generate_system": run_system_generation_from_queue,
                    "verify_canvas": run_verification_from_queue,
                },
            )
            threading.Thread(
                target=worker.run,
                kwargs={"max_jobs": None, "idle_sleep": 0.2},
                daemon=True,
            ).start()
            job_worker_started = True
    run_stores: dict[str, tuple[RunStore, str]] = {}
    run_stores_lock = threading.Lock()
    # 每个输出目录只保留一个 RunStore：它记录着本进程内仍在运行的任务。
    # 每次请求新建 RunStore 会把正在跑的任务误判成“运行中断”。
    run_store_cache: dict[str, RunStore] = {}

    def environment_config():
        return load_environment_config(environment_config_file, config_file, script_source_config_file)

    def runtime_context(profile_key: str | None = None):
        config = environment_config()
        key = str(profile_key or config.active_profile)
        active = config.profiles.get(key)
        if active is None:
            raise ValueError(f"当前环境不存在: {key}")
        # Runtime trees are fully validated when the service starts and whenever
        # an environment is created, switched, renamed, copied, or migrated.
        # Read-only requests only resolve the active paths and perform cheap
        # top-level symlink checks; recursively scanning every file here made
        # each menu/detail request O(all files in all environments).
        space = resolve_environment_runtime_space(runtime_data_root, active.key)
        for runtime_path in (space.input_root, space.source_sql_root, space.output_root):
            if runtime_path.is_symlink():
                raise ValueError(f"环境运行子目录不能是符号链接: {runtime_path.name}")
        script_config = normalize_script_source_paths(
            active.script_source,
            script_source_config_file,
            project_root=project_root_path,
        )
        # source_sql is an environment-owned runtime path. Never trust a
        # profile's historical/shared source_sql_dir for runtime reads/writes.
        script_config = replace(script_config, source_sql_dir=str(space.source_sql_root))
        return active, space, script_config

    def runtime_store(space) -> RunStore:
        key = str(Path(space.output_root).resolve())
        with run_stores_lock:
            store = run_store_cache.get(key)
            if store is None:
                store = RunStore(space.output_root)
                run_store_cache[key] = store
            return store

    def validate_scope_payload_paths(payload: dict[str, Any], space) -> dict[str, Any]:
        allowed_roots = [
            project_root_path.resolve(),
            space.input_root.resolve(),
            space.source_sql_root.resolve(),
            space.output_root.resolve(),
            input_root.resolve(),
            legacy_source_sql_root.resolve(),
            runs_root.resolve(),
        ]
        if config_file.parent.name != "config":
            allowed_roots.append(config_file.parent.resolve())
        normalized = dict(payload)
        for key in (
            "canvas_indicators_path",
            "indicator_definitions_path",
            "atomic_expansion_path",
            "dependency_fields_path",
            "sql_dir",
        ):
            raw_value = payload.get(key)
            if not raw_value:
                continue
            candidate = resolve_project_path(raw_value, project_root_path)
            if candidate.is_symlink():
                raise ValueError(f"路径不允许使用符号链接: {key}")
            resolved = candidate.resolve()
            if not any(resolved == root or resolved.is_relative_to(root) for root in allowed_roots):
                raise ValueError(f"路径超出当前环境或项目允许范围: {key}")
            normalized[key] = str(resolved)
        return normalized

    def register_run(store: RunStore, run, environment_key: str) -> None:
        _write_json_atomic(
            run.path / "_environment_run.json",
            {"environment_key": environment_key, "run_id": run.run_id},
        )
        with run_stores_lock:
            run_stores[run.run_id] = (store, environment_key)

    def backfill_environment_run_ownership(space, environment_key: str) -> int:
        """Attach owner metadata to structurally valid runs copied from legacy output."""
        count = 0
        if not space.output_root.exists() or space.output_root.is_symlink():
            return count
        for run_dir in space.output_root.iterdir():
            run_id = run_dir.name
            if (
                not re.fullmatch(r"[A-Za-z0-9_-]+", run_id)
                or not run_dir.is_dir()
                or run_dir.is_symlink()
            ):
                continue
            progress_path = run_dir / "progress.json"
            metadata_path = run_dir / "_environment_run.json"
            if not progress_path.is_file() or progress_path.is_symlink() or metadata_path.exists():
                continue
            try:
                progress = json.loads(progress_path.read_text(encoding="utf-8"))
            except (OSError, ValueError, TypeError):
                continue
            if not isinstance(progress, dict) or str(progress.get("run_id") or "") != run_id:
                continue
            _write_json_atomic(
                metadata_path,
                {"environment_key": environment_key, "run_id": run_id, "backfilled": True},
            )
            count += 1
        return count

    def store_for_run(run_id: str):
        if not re.fullmatch(r"[A-Za-z0-9_-]+", str(run_id or "")):
            raise FileNotFoundError("运行不存在")
        with run_stores_lock:
            registered = run_stores.get(run_id)
        if registered:
            return registered
        environments_root = runtime_data_root / ENVIRONMENT_DIRECTORY_NAME
        if environments_root.exists():
            for environment_dir in environments_root.iterdir():
                if not environment_dir.is_dir() or environment_dir.is_symlink():
                    continue
                candidate = environment_dir / "output" / run_id
                if candidate.is_symlink():
                    continue
                metadata_path = candidate / "_environment_run.json"
                if not metadata_path.is_file() or metadata_path.is_symlink():
                    continue
                metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
                if metadata.get("run_id") != run_id or metadata.get("environment_key") != environment_dir.name:
                    continue
                store = RunStore(environment_dir / "output")
                with run_stores_lock:
                    run_stores[run_id] = (store, environment_dir.name)
                return store, environment_dir.name
        raise FileNotFoundError(f"运行不存在: {run_id}")

    def environment_cache_paths(space) -> tuple[Path, Path]:
        return (
            space.source_sql_root / datafactory_jobs_cache_file.name,
            space.source_sql_root / odr_jobs_cache_file.name,
        )

    def bootstrap_legacy_once(active) -> dict[str, Any] | None:
        """Copy the legacy tree to exactly one selected environment."""
        def response(data: dict[str, Any], *, already_bootstrapped: bool) -> dict[str, Any]:
            owner = str(data.get("owner") or data.get("environment_key") or active.key)
            copied = int(data.get("copied_file_count") or data.get("copied") or 0)
            skipped = int(data.get("skipped_identical_file_count") or data.get("skipped") or 0)
            return {
                **data,
                "environment_key": owner,
                "owner": owner,
                "requested_environment_key": active.key,
                "already_bootstrapped": already_bootstrapped,
                "copied": copied,
                "skipped": skipped,
                "copied_file_count": copied,
                "skipped_identical_file_count": skipped,
                "copied_directory_count": int(data.get("copied_directory_count") or 0),
                "hash_verified": bool(data.get("hash_verified", True)),
                "sources": data.get("sources") if isinstance(data.get("sources"), dict) else {},
                "legacy_preserved": True,
            }

        runtime_data_root.mkdir(parents=True, exist_ok=True)
        with _environment_lock(runtime_data_root):
            if legacy_bootstrap_marker.exists():
                marker = json.loads(legacy_bootstrap_marker.read_text(encoding="utf-8"))
                owner = str(marker.get("environment_key") or "")
                if not owner:
                    raise ValueError("历史目录迁移归属标记无效")
                owner_profile = environment_config().profiles.get(owner)
                owner_space = resolve_environment_runtime_space(runtime_data_root, owner)
                owner_metadata: dict[str, Any] = {}
                if owner_space.metadata_path.is_file() and not owner_space.metadata_path.is_symlink():
                    owner_metadata = json.loads(owner_space.metadata_path.read_text(encoding="utf-8"))
                if (
                    owner_profile is None
                    and owner != active.key
                    and str(owner_metadata.get("environment_name") or "") == active.name
                ):
                    migration = migrate_legacy_runtime_data(
                        runtime_data_root,
                        active.key,
                        active.name,
                        {
                            "input": owner_space.input_root,
                            "source_sql": owner_space.source_sql_root,
                            "output": owner_space.output_root,
                        },
                    )
                    marker = {
                        **migration,
                        "environment_key": active.key,
                        "rekeyed_from_environment_key": owner,
                        "legacy_preserved": True,
                    }
                    _write_json_atomic(legacy_bootstrap_marker, marker)
                    owner = active.key
                    owner_profile = active
                if owner_profile:
                    owner_space = ensure_environment_runtime_space(
                        runtime_data_root, owner_profile.key, owner_profile.name
                    )
                    marker["backfilled_run_count"] = backfill_environment_run_ownership(
                        owner_space, owner
                    )
                return response({**marker, "status": "already_bootstrapped"}, already_bootstrapped=True)
            recovered = []
            environments_root = runtime_data_root / ENVIRONMENT_DIRECTORY_NAME
            if environments_root.exists():
                for manifest_path in environments_root.glob("*/_legacy_migration.json"):
                    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
                    if manifest.get("status") == "complete":
                        recovered.append(manifest)
            owners = {str(item.get("environment_key") or "") for item in recovered}
            owners.discard("")
            if len(owners) > 1:
                raise RuntimeError(f"发现多个 legacy 迁移归属，拒绝启动: {', '.join(sorted(owners))}")
            if len(owners) == 1:
                owner = next(iter(owners))
                manifest = recovered[0]
                marker_data = {
                    **manifest,
                    "environment_key": owner,
                    "completed_at": manifest.get("completed_at"),
                    "migration_id": manifest.get("migration_id"),
                    "mode": "copy",
                    "legacy_preserved": True,
                    "recovered_from_manifest": True,
                }
                _write_json_atomic(legacy_bootstrap_marker, marker_data)
                owner_profile = environment_config().profiles.get(owner)
                if owner_profile:
                    owner_space = ensure_environment_runtime_space(
                        runtime_data_root, owner_profile.key, owner_profile.name
                    )
                    marker_data["backfilled_run_count"] = backfill_environment_run_ownership(
                        owner_space, owner
                    )
                return response({**marker_data, "status": "recovered"}, already_bootstrapped=True)
            manifest = migrate_legacy_runtime_data(
                runtime_data_root,
                active.key,
                active.name,
                {"input": input_root, "source_sql": legacy_source_sql_root, "output": runs_root},
            )
            marker_data = {
                **manifest,
                "environment_key": active.key,
                "completed_at": manifest.get("completed_at"),
                "migration_id": manifest.get("migration_id"),
                "mode": "copy",
                "legacy_preserved": True,
            }
            space = ensure_environment_runtime_space(runtime_data_root, active.key, active.name)
            marker_data["backfilled_run_count"] = backfill_environment_run_ownership(
                space, active.key
            )
            _write_json_atomic(legacy_bootstrap_marker, marker_data)
            return response(marker_data, already_bootstrapped=False)

    def write_environment_snapshot(run_id: str, active, space, store: RunStore) -> tuple[Path, Path]:
        snapshot_dir = store.run_path(run_id) / "config"
        snapshot_dir.mkdir(parents=True, exist_ok=True)
        datasource_snapshot = snapshot_dir / "datasource.json"
        script_source_snapshot = snapshot_dir / "script_source.json"
        script_source_data = normalize_script_source_paths(
            active.script_source,
            script_source_config_file,
            project_root=project_root_path,
        )
        script_source_data = replace(
            script_source_data,
            source_sql_dir=str(space.source_sql_root),
        ).to_dict(include_secret=True, include_internal=True)
        datasource_snapshot.write_text(json.dumps(active.datasource_data, ensure_ascii=False, indent=2), encoding="utf-8")
        script_source_snapshot.write_text(json.dumps(script_source_data, ensure_ascii=False, indent=2), encoding="utf-8")
        os.chmod(datasource_snapshot, 0o600)
        os.chmod(script_source_snapshot, 0o600)
        return datasource_snapshot, script_source_snapshot

    def write_request_datasource_snapshot(active, space, label: str) -> Path:
        snapshot_dir = space.output_root / ".request-snapshots"
        snapshot_dir.mkdir(parents=True, exist_ok=True)
        snapshot = snapshot_dir / f"{label}-{uuid.uuid4().hex}.json"
        _write_json_atomic(snapshot, active.datasource_data)
        os.chmod(snapshot, 0o600)
        return snapshot

    @contextmanager
    def request_datasource_snapshot(active, space, label: str):
        snapshot = write_request_datasource_snapshot(active, space, label)
        try:
            yield snapshot
        finally:
            try:
                snapshot.unlink()
            except FileNotFoundError:
                pass

    # Upgrade bootstrap is owned by the profile active at service startup.
    # Failure is explicit so the service never opens an empty canonical tree.
    bootstrap_legacy_once(environment_config().active())

    class ToolHandler(BaseHTTPRequestHandler):
        server_version = "BICanvasValueTool/0.1"

        def log_message(self, format, *args):
            return None

        def do_GET(self):
            try:
                parsed = urlparse(self.path)
                path = parsed.path
                if path.startswith("/api/") and path != "/api/health":
                    identity = auth_config.identity(self.headers)
                    if identity is None:
                        return self.send_json({"error": "未认证"}, status=HTTPStatus.UNAUTHORIZED)
                    if not auth_config.can(identity, "GET", path):
                        return self.send_json({"error": "无权限"}, status=HTTPStatus.FORBIDDEN)
                if path == "/api/health":
                    queue_counts = {"queued": 0, "running": 0, "failed": 0}
                    try:
                        for job in job_queue.list(limit=500):
                            if job.get("state") in queue_counts:
                                queue_counts[job["state"]] += 1
                    except Exception:
                        pass
                    return self.send_json({"status": "ok", **build_info(), "queue": queue_counts})
                if path == "/api/cases/export":
                    return handle_cases_export(self, parsed, case_db_path)
                if path.startswith("/api/cases/") and path.endswith("/package/download"):
                    return handle_case_package_download(
                        self, parsed, case_db_path, runtime_data_root, environment_config_file
                    )
                if path == "/api/cases" or path.startswith("/api/cases/"):
                    return handle_case_get(self, parsed, case_db_path, runtime_data_root, environment_config_file)
                if path == "/api/issues" or path.startswith("/api/issues/"):
                    return handle_issue_get(self, parsed, case_db_path)
                if path == "/api/index/summary":
                    return handle_index_summary(self, parsed, case_db_path)
                if path == "/api/jobs":
                    return handle_jobs_get(self, parsed, job_queue)
                if path == "/api/audit":
                    return handle_audit_get(self, parsed, audit_log)
                if path == "/api/schedules":
                    return handle_schedules_get(self, parsed, schedule_store)
                if path == "/api/alerts":
                    return handle_alerts_get(self, parsed, alert_service)
                if path == "/api/hospital-profile":
                    return handle_profile_get(self, environment_config_file)
                if path == "/api/datasources":
                    return self.handle_get_datasources()
                if path == "/api/script-source":
                    return self.handle_get_script_source()
                if path == "/api/datafactory/jobs":
                    return self.handle_get_datafactory_jobs()
                if path == "/api/datafactory/jobs/source-sql":
                    return self.handle_get_datafactory_job_source_sql(parsed)
                if path == "/api/odr/jobs":
                    return self.handle_get_odr_jobs()
                if path == "/api/odr/jobs/source-sql":
                    return self.handle_get_odr_job_source_sql(parsed)
                if path == "/api/indicator-list":
                    return self.handle_get_indicator_list(parsed)
                if path == "/api/indicator-list/drilldown-status":
                    return self.handle_get_indicator_drilldown_status(parsed)
                if path == "/api/environments":
                    return self.handle_get_environments()
                if path == "/api/environments/runtime":
                    active = environment_config().active()
                    space = ensure_environment_runtime_space(runtime_data_root, active.key, active.name)
                    return self.send_json({"data": self.runtime_space_payload(space)})
                if path == "/api/input-folders":
                    return self.handle_get_input_folders(parsed)
                if path == "/api/input-layer-sql":
                    return self.handle_get_input_layer_sql(parsed)
                if path == "/api/drilldown-sql":
                    return self.handle_get_drilldown_sql(parsed)
                if path == "/api/drilldown-sql/status":
                    return self.handle_get_drilldown_sql_status(parsed)
                if path == "/api/canvas-dependencies":
                    return self.handle_get_canvas_dependencies(parsed)
                if path == "/api/source-sql":
                    return self.handle_get_source_sql(parsed)
                if path == "/api/reports/output-rate":
                    return self.handle_get_reports_output_rate(parsed)
                if path == "/api/reports/extracted-list":
                    return self.handle_get_extracted_list(parsed)
                if path == "/api/reports/reasonableness/rules/catalog":
                    return self.handle_get_reports_reasonableness_catalog()
                if path == "/api/reports/reasonableness/rules":
                    return self.handle_get_reports_reasonableness_rules()
                if path == "/api/reports/reasonableness":
                    return self.handle_get_reports_reasonableness(parsed)
                if path == "/api/reports/archives":
                    return self.handle_get_report_archives(parsed)
                if path.startswith("/api/reports/archives/"):
                    return self.handle_get_report_archive(path, parsed)
                if path == "/api/runs":
                    active, space, _script_config = runtime_context()
                    return self.send_json({"data": runtime_store(space).list_runs(), "environment_key": active.key})
                if path.startswith("/api/runs/"):
                    return self.handle_run_get(path)
                if path.startswith("/download/"):
                    return self.handle_download(path)
                return self.handle_static(path)
            except Exception as exc:
                return self.send_error_json(exc)

        def do_POST(self):
            try:
                parsed = urlparse(self.path)
                path = parsed.path
                identity = auth_config.identity(self.headers)
                allowed = identity is not None and auth_config.can(identity, "POST", path)
                try:
                    audit_log.record(
                        actor=(identity or {}).get("actor") or self.headers.get("X-Actor", "local"),
                        method="POST",
                        path=path,
                        ip=self.client_address[0] if self.client_address else "",
                        user_agent=self.headers.get("User-Agent", ""),
                        outcome="requested" if allowed else "denied",
                    )
                except Exception:
                    pass
                if identity is None:
                    return self.send_json({"error": "未认证"}, status=HTTPStatus.UNAUTHORIZED)
                if not allowed:
                    return self.send_json({"error": "无权限"}, status=HTTPStatus.FORBIDDEN)
                if path == "/api/index/rebuild":
                    return handle_index_rebuild(self, runtime_data_root, case_db_path)
                if path.startswith("/api/cases/") and path.endswith("/readiness"):
                    return handle_case_readiness_post(self, parsed, case_db_path, runtime_data_root, environment_config_file)
                if path == "/api/canvas-dependencies/export":
                    content_length = int(self.headers.get("Content-Length") or 0)
                    if content_length > MAX_DEPENDENCY_REQUEST_BYTES:
                        self.close_connection = True
                        return self.send_json(
                            {"error": f"依赖导出请求超过限制（最大 {MAX_DEPENDENCY_REQUEST_BYTES} 字节）"},
                            status=HTTPStatus.REQUEST_ENTITY_TOO_LARGE,
                        )
                if path == "/api/reports/archive":
                    content_length = int(self.headers.get("Content-Length") or 0)
                    if content_length > MAX_ARCHIVE_REPORT_BYTES + 1024 * 1024:
                        self.close_connection = True
                        return self.send_json(
                            {"error": f"归档内容超过限制（最大 {MAX_ARCHIVE_REPORT_BYTES // 1024 // 1024}MB）"},
                            status=HTTPStatus.REQUEST_ENTITY_TOO_LARGE,
                        )
                payload = read_json_body(self)
                if path == "/api/reports/extracted-list/import":
                    return self.handle_post_extracted_list_import(payload)
                if path == "/api/reports/extracted-list/delete":
                    return self.handle_post_extracted_list_delete(payload)
                if path == "/api/reports/archive":
                    return self.handle_post_report_archive(payload)
                if path == "/api/reports/reasonableness/rules":
                    return self.handle_post_reports_reasonableness_rules(payload, identity)
                case_action_suffix = next(
                    (suffix for suffix in ("/generate", "/verify", "/drilldown") if path.startswith("/api/cases/") and path.endswith(suffix)),
                    "",
                )
                if case_action_suffix:
                    case_id = unquote(path[len("/api/cases/") : -len(case_action_suffix)])
                    if not case_id or not Path(case_db_path).is_file():
                        return self.send_json({"error": "索引尚未建立或 case_id 无效"}, status=HTTPStatus.NOT_FOUND)
                    case_row = CaseStore(case_db_path).get_case(case_id)
                    if not case_row:
                        return self.send_json({"error": f"Case 不存在: {case_id}"}, status=HTTPStatus.NOT_FOUND)
                    active_profile = environment_config().active()
                    if case_row["env_key"] != active_profile.key:
                        return self.send_json(
                            {"error": f"Case 属于 {case_row['env_key']}，当前环境是 {active_profile.key}，请先切换环境"},
                            status=HTTPStatus.CONFLICT,
                        )
                    if case_action_suffix == "/generate":
                        readiness = ReadinessService(
                            CaseStore(case_db_path),
                            runtime_data_root,
                            config_path=environment_config_file,
                        ).evaluate(case_id)
                        if not readiness.get("ready_for_generation"):
                            blockers = [
                                blocker
                                for gate in readiness.get("gates", [])
                                for blocker in gate.get("blockers", [])
                            ]
                            return self.send_json(
                                {"error": "生成前门禁（G0–G2）未通过", "blockers": blockers, "readiness": readiness},
                                status=HTTPStatus.CONFLICT,
                            )
                    system_key = {label: key for key, label in SYSTEM_INPUT_DIR_NAMES.items()}.get(case_row["system"], case_row["system"])
                    payload = dict(payload)
                    payload["system"] = system_key
                    payload["folder_name"] = case_row["canvas_dir"]
                    path = {
                        "/generate": "/api/generate-layer-sql",
                        "/verify": "/api/run-folder",
                        "/drilldown": "/api/quality-drilldown/save-canvas",
                    }[case_action_suffix]
                if path.startswith("/api/cases/") and (
                    path.endswith("/deliver") or path.endswith("/manifest") or path.endswith("/package")
                ):
                    action = "deliver" if path.endswith("/deliver") else "manifest" if path.endswith("/manifest") else "package"
                    return handle_case_delivery_post(
                        self,
                        parsed,
                        case_db_path,
                        runtime_data_root,
                        environment_config_file,
                        action,
                    )
                if path.startswith("/api/cases/") and path.endswith("/assistant/attribution"):
                    return handle_case_assistant_post(self, parsed, case_db_path, payload)
                if path.startswith("/api/cases/") and path.endswith("/approvals"):
                    return handle_case_approval_post(self, parsed, case_db_path, payload)
                if path == "/api/schedules" or path == "/api/schedules/tick" or path.startswith("/api/schedules/"):
                    return handle_schedules_post(self, parsed, payload, schedule_store, job_queue)
                if path.startswith("/api/issues/"):
                    return handle_issue_post(self, parsed, case_db_path, payload)
                if path == "/api/canvas-dependencies/export":
                    return self.handle_export_canvas_dependencies(payload)
                if path == "/api/datasources":
                    payload = preserve_existing_passwords(payload, config_file)
                    config = save_active_datasource_config(
                        environment_config_file,
                        config_file,
                        script_source_config_file,
                        payload,
                    )
                    return self.send_json({"data": config.to_dict(include_password=False)})
                if path == "/api/script-source":
                    payload = preserve_existing_script_source_secrets(payload, script_source_config_file)
                    validate_script_source_url_schemes(validate_script_source_config(payload))
                    config = save_active_script_source_config(
                        environment_config_file,
                        config_file,
                        script_source_config_file,
                        payload,
                    )
                    data = relativize_script_source_paths(
                        config,
                        script_source_config_file,
                        project_root=project_root_path,
                    ).to_dict(include_secret=False, include_internal=True)
                    return self.send_json({"data": data})
                if path == "/api/datafactory/jobs/refresh":
                    return self.handle_refresh_datafactory_jobs()
                if path == "/api/datafactory/jobs/extract-scripts":
                    return self.handle_extract_datafactory_job_scripts(payload)
                if path == "/api/odr/jobs/refresh":
                    return self.handle_refresh_odr_jobs()
                if path == "/api/odr/jobs/extract-scripts":
                    return self.handle_extract_odr_job_scripts(payload)
                if path == "/api/indicator-list/refresh":
                    return self.handle_refresh_indicator_list()
                if path == "/api/environments":
                    key = str(payload.get("key") or "").strip()
                    name = str(payload.get("name") or key).strip()
                    copy_from = str(payload.get("copy_from") or "").strip() or None
                    profile = copy_environment_profile(
                        environment_config_file,
                        config_file,
                        script_source_config_file,
                        key,
                        name,
                        copy_from=copy_from,
                        blank=bool(payload.get("blank")),
                    )
                    target_space = ensure_environment_runtime_space(
                        runtime_data_root,
                        profile.key,
                        profile.name,
                    )
                    runtime_copy = None
                    if copy_from and not bool(payload.get("blank")):
                        source_profile = environment_config().profiles.get(copy_from)
                        if source_profile is None:
                            raise ValueError(f"复制来源环境不存在: {copy_from}")
                        source_space = ensure_environment_runtime_space(
                            runtime_data_root,
                            source_profile.key,
                            source_profile.name,
                        )
                        runtime_copy = migrate_legacy_runtime_data(
                            runtime_data_root,
                            profile.key,
                            profile.name,
                            {
                                "input": source_space.input_root,
                                "source_sql": source_space.source_sql_root,
                                "output": source_space.output_root,
                            },
                        )
                    return self.send_json({
                        "data": environment_config().to_dict(include_secret=False),
                        "environment_key": environment_config().active_profile,
                        "runtime": self.runtime_space_payload(target_space),
                        "runtime_copy": runtime_copy,
                    })
                if path == "/api/environments/active":
                    key = str(payload.get("key") or "").strip()
                    current = environment_config()
                    target = current.profiles.get(key)
                    if target is None:
                        raise ValueError(f"当前环境不存在: {key}")
                    try:
                        migration = bootstrap_legacy_once(target)
                        target_space = ensure_environment_runtime_space(
                            runtime_data_root,
                            target.key,
                            target.name,
                        )
                    except RuntimeMigrationConflict as exc:
                        return self.send_json(
                            {"error": str(exc), "code": "runtime_migration_conflict", "conflicts": exc.conflicts},
                            status=HTTPStatus.CONFLICT,
                        )
                    config = set_active_profile(environment_config_file, config_file, script_source_config_file, key)
                    active = config.active()
                    space = target_space
                    return self.send_json({
                        "data": config.to_dict(include_secret=False),
                        "environment_key": active.key,
                        "runtime": self.runtime_space_payload(space),
                        "legacy_migration": migration,
                    })
                if path == "/api/environments/rename":
                    key = str(payload.get("key") or "").strip()
                    name = str(payload.get("name") or "").strip()
                    config = rename_environment_profile(
                        environment_config_file,
                        config_file,
                        script_source_config_file,
                        key,
                        name,
                    )
                    profile = config.profiles[key]
                    ensure_environment_runtime_space(runtime_data_root, profile.key, profile.name)
                    return self.send_json({
                        "data": config.to_dict(include_secret=False),
                        "environment_key": config.active_profile,
                    })
                if path == "/api/environments/runtime/migrate-legacy":
                    active = environment_config().active()
                    try:
                        manifest = bootstrap_legacy_once(active)
                    except RuntimeMigrationConflict as exc:
                        return self.send_json(
                            {"error": str(exc), "code": "runtime_migration_conflict", "conflicts": exc.conflicts},
                            status=HTTPStatus.CONFLICT,
                        )
                    return self.send_json({"data": manifest, "environment_key": active.key})
                if path == "/api/script-source/test":
                    active, space, active_script_config = runtime_context()
                    if payload:
                        payload = preserve_existing_script_source_values(payload, script_source_config_file)
                        config = validate_script_source_config(payload)
                        validate_script_source_url_schemes(config)
                        if script_source_has_values(config) or script_source_config_file.exists():
                            config = save_active_script_source_config(
                                environment_config_file,
                                config_file,
                                script_source_config_file,
                                config,
                            )
                    else:
                        config = active_script_config
                    tester = script_source_tester or test_script_source_logins
                    result = tester(config)
                    display_config = relativize_script_source_paths(
                        config,
                        script_source_config_file,
                        project_root=project_root_path,
                    ).to_dict(include_secret=False, include_internal=True)
                    data = {**result, "config": display_config}
                    if result["status"] != "ready":
                        details = []
                        for key, item in result.get("failed", {}).items():
                            details.append(f"{item.get('name') or key}: {item.get('error')}")
                        return self.send_json(
                            {"error": f"脚本来源登录校验失败: {'; '.join(details)}", "data": data},
                            status=HTTPStatus.BAD_REQUEST,
                        )
                    return self.send_json({"data": data, "environment_key": active.key})
                if path == "/api/datasources/test":
                    active, _space, _script_config = runtime_context()
                    payload = preserve_existing_passwords(payload, config_file) if payload else payload
                    result = test_datasource_connections(
                        payload or active.datasource_data,
                        connect_func=datasource_connector,
                    )
                    if result["status"] != "ready":
                        details = []
                        for key, item in result["failed"].items():
                            details.append(f"{item.get('name') or key}: {item.get('error')}")
                        return self.send_json(
                            {"error": f"数据源校验失败: {'; '.join(details)}", "data": result},
                            status=HTTPStatus.BAD_REQUEST,
                        )
                    return self.send_json({"data": result, "environment_key": active.key})
                if path == "/api/scope/resolve":
                    active, space, _script_config = runtime_context()
                    payload = validate_scope_payload_paths(payload, space)
                    return self.send_json(
                        {"data": resolve_scope(payload, project_root=project_root_path), "environment_key": active.key}
                    )
                if path == "/api/qc-results/query":
                    active, space, _script_config = runtime_context()
                    query_payload = dict(payload or {})
                    query_payload["_active_profile"] = active.key
                    return self.send_json({"data": query_saved_qc_result(space.output_root, query_payload), "environment_key": active.key})
                if path == "/api/dws-drilldown":
                    active, space, script_config = runtime_context()
                    system = str(payload.get("system") or "").strip()
                    metadata_client, client_error = (
                        try_client_from_script_config(script_config, system) if system else (None, "")
                    )
                    with request_datasource_snapshot(active, space, "dws-drilldown") as datasource_snapshot:
                        data = dws_drilldown_from_payload(
                            payload,
                            space.input_root,
                            datasource_snapshot,
                            connect_func=datasource_connector,
                            metadata_client=metadata_client,
                            client_error=client_error,
                        )
                    return self.send_json({"data": data, "environment_key": active.key})
                if path == "/api/drilldown-sql/generate":
                    system = str(payload.get("system") or "").strip()
                    if system not in SYSTEM_INPUT_DIR_NAMES:
                        return self.send_json({"error": "未选择有效系统"}, status=HTTPStatus.BAD_REQUEST)
                    folder_name = str(payload.get("folder_name") or "").strip()
                    if not folder_name:
                        return self.send_json({"error": "未选择画布"}, status=HTTPStatus.BAD_REQUEST)
                    active, space, script_config = runtime_context()
                    metadata_client, client_error = try_client_from_script_config(script_config, system)
                    with request_datasource_snapshot(active, space, "drilldown-sql") as datasource_snapshot:
                        data = generate_drilldown_sql_entries(
                            payload,
                            space.root,
                            space.input_root,
                            datasource_snapshot,
                            connect_func=datasource_connector,
                            metadata_client=metadata_client,
                            client_error=client_error,
                        )
                    return self.send_json({"data": data, "environment_key": active.key})
                if path == "/api/indicator-list/drilldown":
                    mode = str(payload.get("mode") or "generate").strip()
                    if mode not in {"generate", "update"}:
                        return self.send_json({"error": "不支持的操作类型"}, status=HTTPStatus.BAD_REQUEST)
                    raw_codes = payload.get("codes")
                    if isinstance(raw_codes, str):
                        raw_codes = [raw_codes]
                    codes: list[str] = []
                    seen_codes: set[str] = set()
                    for item in raw_codes or []:
                        code = str(item or "").strip()
                        if code and code not in seen_codes:
                            seen_codes.add(code)
                            codes.append(code)
                    if not codes:
                        return self.send_json({"error": "未指定指标"}, status=HTTPStatus.BAD_REQUEST)
                    if len(codes) > 500:
                        return self.send_json({"error": "单次最多处理 500 个指标"}, status=HTTPStatus.BAD_REQUEST)
                    active, space, script_config = runtime_context()
                    jobs, unresolved = resolve_indicator_drilldown_jobs(space.input_root, codes)
                    store = runtime_store(space)
                    action = "更新" if mode == "update" else "生成"
                    run = store.create_run(f"{action}指标清单下钻明细 SQL")
                    register_run(store, run, active.key)
                    datasource_snapshot, _script_snapshot = write_environment_snapshot(run.run_id, active, space, store)
                    thread = threading.Thread(
                        target=run_indicator_list_drilldown_job,
                        args=(
                            run.run_id,
                            mode,
                            jobs,
                            unresolved,
                            script_config,
                            store,
                            space.input_root,
                            datasource_snapshot,
                            datasource_connector,
                            space.root,
                        ),
                        daemon=True,
                    )
                    thread.start()
                    return self.send_json(
                        {
                            "data": {
                                "run_id": run.run_id,
                                "mode": mode,
                                "total": len(jobs),
                                "skipped": len(unresolved),
                                "unresolved": unresolved[:20],
                            },
                            "environment_key": active.key,
                        }
                    )
                if path == "/api/quality-drilldown/save":
                    system = str(payload.get("system") or "").strip()
                    if system not in SYSTEM_INPUT_DIR_NAMES:
                        return self.send_json({"error": "未选择有效系统"}, status=HTTPStatus.BAD_REQUEST)
                    active, space, script_config = runtime_context()
                    metadata_client, client_error = try_client_from_script_config(script_config, system)
                    with request_datasource_snapshot(active, space, "quality-drilldown") as datasource_snapshot:
                        drilldown = build_dws_drilldown_for_system_save(
                            payload,
                            space.input_root,
                            datasource_snapshot,
                            connect_func=datasource_connector,
                            metadata_client=metadata_client,
                            client_error=client_error,
                        )
                    result = save_simplified_drilldown(
                        script_config,
                        drilldown["indicator_code"],
                        drilldown["sql"],
                        drilldown["fact_table"],
                        system=system,
                        dimension_columns=drilldown.get("dimension_columns") or {},
                    )
                    entry = mark_drilldown_saved(
                        space.root,
                        system=system,
                        folder_name=str(payload.get("folder_name") or "").strip(),
                        indicator_code=drilldown["indicator_code"],
                        sql=drilldown["sql"],
                        indicator_name=drilldown.get("indicator_name") or "",
                        fact_table=drilldown.get("fact_table") or "",
                        saved_target=str(result.get("target_system_label") or ""),
                    )
                    return self.send_json(
                        {
                            "data": {
                                **drilldown,
                                "data_source_name": "odr60",
                                "save_result": result["response"],
                                "drilldown_status": entry["status"],
                                "drilldown_status_label": entry["status_label"],
                                "saved_at": entry.get("saved_at") or "",
                            },
                            "environment_key": active.key,
                        }
                    )
                if path == "/api/quality-drilldown/save-canvas":
                    system = str(payload.get("system") or "").strip()
                    if system not in SYSTEM_INPUT_DIR_NAMES:
                        return self.send_json({"error": "未选择有效系统"}, status=HTTPStatus.BAD_REQUEST)
                    folder_name = str(payload.get("folder_name") or "").strip()
                    if not folder_name:
                        return self.send_json({"error": "未选择画布"}, status=HTTPStatus.BAD_REQUEST)
                    active, space, script_config = runtime_context()
                    detail = read_layer_sql_detail(system_input_root(space.input_root, system), folder_name)
                    indicator_codes, skipped_constant = quality_atomic_indicator_codes(detail)
                    store = runtime_store(space)
                    run = store.create_run(f"更新画布下钻明细 SQL-{folder_name}")
                    register_run(store, run, active.key)
                    datasource_snapshot, _script_snapshot = write_environment_snapshot(run.run_id, active, space, store)
                    thread = threading.Thread(
                        target=run_quality_canvas_drilldown_save_job,
                        args=(
                            run.run_id,
                            system,
                            folder_name,
                            indicator_codes,
                            skipped_constant,
                            script_config,
                            store,
                            space.input_root,
                            datasource_snapshot,
                            datasource_connector,
                            space.root,
                            case_db_path,
                        ),
                        daemon=True,
                    )
                    thread.start()
                    return self.send_json({"data": {"run_id": run.run_id, "total_atomic": len(indicator_codes), "skipped_constant": skipped_constant}, "environment_key": active.key})
                if path == "/api/run":
                    active, space, _script_config = runtime_context()
                    payload = validate_scope_payload_paths(payload, space)
                    store = runtime_store(space)
                    run = store.create_run(payload.get("canvas_id") or payload.get("indicator_code") or "qc")
                    register_run(store, run, active.key)
                    datasource_snapshot, _script_source_snapshot = write_environment_snapshot(run.run_id, active, space, store)
                    thread = threading.Thread(
                        target=run_qc_job,
                        args=(run.run_id, payload, datasource_snapshot, store, project_root_path),
                        daemon=True,
                    )
                    thread.start()
                    return self.send_json({"data": {"run_id": run.run_id}, "environment_key": active.key})
                if path == "/api/run-folder":
                    folder_name = str(payload.get("folder_name") or "").strip()
                    if not folder_name:
                        return self.send_json({"error": "未选择画布"}, status=HTTPStatus.BAD_REQUEST)
                    payload = dict(payload)
                    active, space, _script_config = runtime_context()
                    payload["_active_profile"] = active.key
                    indicator_code = str(payload.get("indicator_code") or "").strip()
                    run_name = f"{folder_name}-{indicator_code}" if indicator_code else folder_name
                    store = runtime_store(space)
                    run = store.create_run(run_name)
                    register_run(store, run, active.key)
                    datasource_snapshot, _script_source_snapshot = write_environment_snapshot(run.run_id, active, space, store)
                    ensure_job_worker()
                    job_queue.enqueue(
                        "verify_canvas",
                        {
                            "run_id": run.run_id,
                            "output_root": str(space.output_root),
                            "input_root": str(space.input_root),
                            "datasource_config_path": str(datasource_snapshot),
                            "payload": payload,
                        },
                        run_id=run.run_id,
                        idempotency_key=f"verify_canvas:{active.key}:{run.run_id}",
                    )
                    return self.send_json({"data": {"run_id": run.run_id, "queued": True}, "environment_key": active.key})
                if path == "/api/generate-layer-sql":
                    folder_name = str(payload.get("folder_name") or "").strip()
                    if not folder_name:
                        return self.send_json({"error": "未选择画布"}, status=HTTPStatus.BAD_REQUEST)
                    indicator_code = str(payload.get("indicator_code") or "").strip()
                    indicator_codes = [] if indicator_code else normalize_script_indicator_codes(payload.get("indicator_codes"))
                    if indicator_code:
                        run_name = f"重新生成四端脚本-{folder_name}-{indicator_code}"
                    elif indicator_codes:
                        run_name = f"生成当前页四层脚本-{folder_name}-{len(indicator_codes)}个指标"
                    else:
                        run_name = f"生成四层脚本-{folder_name}"
                    active, space, _script_config = runtime_context()
                    store = runtime_store(space)
                    run = store.create_run(run_name)
                    register_run(store, run, active.key)
                    datasource_snapshot, script_source_snapshot = write_environment_snapshot(run.run_id, active, space, store)
                    thread = threading.Thread(
                        target=run_script_generation_job,
                        args=(run.run_id, payload, store, space.input_root, script_source_snapshot, datasource_snapshot, script_generator_runner, case_db_path),
                        daemon=True,
                    )
                    thread.start()
                    return self.send_json({"data": {"run_id": run.run_id}, "environment_key": active.key})
                if path == "/api/generate-system-layer-sql":
                    system = str(payload.get("system") or "").strip()
                    if system not in SYSTEM_INPUT_DIR_NAMES:
                        return self.send_json({"error": "未选择有效系统"}, status=HTTPStatus.BAD_REQUEST)
                    active, space, _script_config = runtime_context()
                    available_folders = [
                        folder for folder in list_input_folders(system_input_root(space.input_root, system))
                        if int(folder.get("atomic_indicator_count") or 0) > 0
                    ]
                    if not available_folders:
                        return self.send_json({"error": "当前系统没有可生成四层计算 SQL 的画布"}, status=HTTPStatus.BAD_REQUEST)
                    store = runtime_store(space)
                    run = store.create_run(f"生成当前系统全部画布四层脚本-{SYSTEM_INPUT_DIR_NAMES[system]}")
                    register_run(store, run, active.key)
                    datasource_snapshot, script_source_snapshot = write_environment_snapshot(run.run_id, active, space, store)
                    ensure_job_worker()
                    job_queue.enqueue(
                        "generate_system",
                        {
                            "run_id": run.run_id,
                            "output_root": str(space.output_root),
                            "input_root": str(space.input_root),
                            "script_source_config_path": str(script_source_snapshot),
                            "datasource_config_path": str(datasource_snapshot),
                            "payload": payload,
                        },
                        run_id=run.run_id,
                        idempotency_key=f"generate_system:{active.key}:{run.run_id}",
                    )
                    return self.send_json({"data": {"run_id": run.run_id, "canvas_count": len(available_folders), "queued": True}, "environment_key": active.key})
                if path == "/api/reparse-canvases":
                    system = str(payload.get("system") or "").strip()
                    if system not in SYSTEM_INPUT_DIR_NAMES:
                        return self.send_json({"error": "未选择有效系统"}, status=HTTPStatus.BAD_REQUEST)
                    folder_name = str(payload.get("folder_name") or "").strip()
                    run_label = f"重新解析当前画布-{folder_name}" if folder_name else f"重新解析画布-{SYSTEM_INPUT_DIR_NAMES[system]}"
                    active, space, _script_config = runtime_context()
                    store = runtime_store(space)
                    run = store.create_run(run_label)
                    register_run(store, run, active.key)
                    _datasource_snapshot, script_source_snapshot = write_environment_snapshot(run.run_id, active, space, store)
                    thread = threading.Thread(
                        target=run_canvas_reparse_job,
                        args=(run.run_id, payload, store, space.input_root, script_source_snapshot, canvas_parser_runner, case_db_path),
                        daemon=True,
                    )
                    thread.start()
                    return self.send_json({"data": {"run_id": run.run_id}, "environment_key": active.key})
                if path == "/api/reparse-canvas-menu":
                    system = str(payload.get("system") or "").strip()
                    if system not in SYSTEM_INPUT_DIR_NAMES:
                        return self.send_json({"error": "未选择有效系统"}, status=HTTPStatus.BAD_REQUEST)
                    active, space, _script_config = runtime_context()
                    store = runtime_store(space)
                    run = store.create_run(f"重新解析菜单-{SYSTEM_INPUT_DIR_NAMES[system]}")
                    register_run(store, run, active.key)
                    _datasource_snapshot, script_source_snapshot = write_environment_snapshot(run.run_id, active, space, store)
                    thread = threading.Thread(
                        target=run_canvas_menu_reparse_job,
                        args=(run.run_id, payload, store, space.input_root, script_source_snapshot, canvas_menu_parser_runner, case_db_path),
                        daemon=True,
                    )
                    thread.start()
                    return self.send_json({"data": {"run_id": run.run_id}, "environment_key": active.key})
                if path.startswith("/api/runs/") and path.endswith("/cancel"):
                    run_id = path.split("/")[3]
                    store, environment_key = store_for_run(run_id)
                    store.request_cancel(run_id)
                    return self.send_json({"data": store.read_progress(run_id), "environment_key": environment_key})
                return self.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)
            except Exception as exc:
                return self.send_error_json(exc)

        def do_DELETE(self):
            try:
                parsed = urlparse(self.path)
                path = parsed.path
                try:
                    audit_log.record(
                        actor=self.headers.get("X-Actor", "local"),
                        method="DELETE",
                        path=path,
                        ip=self.client_address[0] if self.client_address else "",
                        user_agent=self.headers.get("User-Agent", ""),
                    )
                except Exception:
                    pass
                identity = auth_config.identity(self.headers)
                if identity is None:
                    return self.send_json({"error": "未认证"}, status=HTTPStatus.UNAUTHORIZED)
                if not auth_config.can(identity, "DELETE", path):
                    return self.send_json({"error": "无权限"}, status=HTTPStatus.FORBIDDEN)
                if path.startswith("/api/environments/"):
                    key = unquote(path.split("/")[-1])
                    config = delete_environment_profile(
                        environment_config_file,
                        config_file,
                        script_source_config_file,
                        key,
                    )
                    return self.send_json({"data": config.to_dict(include_secret=False)})
                return self.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)
            except Exception as exc:
                return self.send_error_json(exc)

        def handle_get_datasources(self):
            active = environment_config().active()
            try:
                data = active.datasource.to_dict(include_password=False)
            except Exception:
                data = default_config_data()
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_get_script_source(self):
            active = environment_config().active()
            data = relativize_script_source_paths(
                active.script_source,
                script_source_config_file,
                project_root=project_root_path,
            ).to_dict(include_secret=False, include_internal=True)
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_get_datafactory_jobs(self):
            active, space, script_config = runtime_context()
            df_cache, _odr_cache = environment_cache_paths(space)
            data = load_datafactory_job_relations_cache(df_cache)
            api_orgs = fetch_datafactory_orgs_via_api(script_config)
            if api_orgs:
                data["orgs"] = merge_datafactory_orgs(api_orgs, data.get("orgs") or [])
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_refresh_datafactory_jobs(self):
            active, space, script_config = runtime_context()
            df_cache, _odr_cache = environment_cache_paths(space)
            data = refresh_datafactory_job_relations_cache(
                active.datasource,
                df_cache,
                connect_func=datasource_connector,
                script_config=script_config,
            )
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_extract_datafactory_job_scripts(self, payload=None):
            active, space, script_config = runtime_context()
            df_cache, _odr_cache = environment_cache_paths(space)
            target_jobs = payload.get("targets") if isinstance(payload, dict) and isinstance(payload.get("targets"), list) else None
            missing_only = bool(payload.get("missing_only")) if isinstance(payload, dict) else False
            if isinstance(payload, dict) and payload.get("async"):
                store = runtime_store(space)
                run = store.create_run("DF抽取脚本获取")
                register_run(store, run, active.key)
                thread = threading.Thread(
                    target=run_datafactory_job_script_fetch_job,
                    args=(run.run_id, df_cache, script_config, active.datasource, store, target_jobs, missing_only),
                    daemon=True,
                )
                thread.start()
                return self.send_json({"data": {"run_id": run.run_id}, "environment_key": active.key})
            fetch_kwargs = {}
            if target_jobs is not None and callable_accepts_argument(fetch_and_save_datafactory_job_scripts, "target_jobs"):
                fetch_kwargs["target_jobs"] = target_jobs
            if missing_only and callable_accepts_argument(fetch_and_save_datafactory_job_scripts, "missing_only"):
                fetch_kwargs["missing_only"] = True
            data = fetch_and_save_datafactory_job_scripts(
                df_cache,
                script_config,
                active.datasource,
                **fetch_kwargs,
            )
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_get_datafactory_job_source_sql(self, parsed):
            try:
                active, _space, script_config = runtime_context()
                data = read_saved_datafactory_job_source_sql(
                    script_config.source_sql_dir,
                    parse_qs(parsed.query),
                )
                return self.send_json({"data": data, "environment_key": active.key})
            except FileNotFoundError as exc:
                return self.send_json({"error": str(exc)}, status=HTTPStatus.NOT_FOUND)

        def handle_get_odr_jobs(self):
            active, space, script_config = runtime_context()
            _df_cache, odr_cache = environment_cache_paths(space)
            data = load_odr_job_relations_cache(odr_cache, script_config.source_sql_dir)
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_refresh_odr_jobs(self):
            active, space, script_config = runtime_context()
            _df_cache, odr_cache = environment_cache_paths(space)
            with request_datasource_snapshot(active, space, "odr-refresh") as datasource_snapshot:
                data = refresh_odr_job_relations_cache(
                    odr_cache,
                    script_config,
                    datasource_config_path=datasource_snapshot,
                )
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_extract_odr_job_scripts(self, payload=None):
            active, space, script_config = runtime_context()
            _df_cache, odr_cache = environment_cache_paths(space)
            target_jobs = payload.get("targets") if isinstance(payload, dict) and isinstance(payload.get("targets"), list) else None
            missing_only = bool(payload.get("missing_only")) if isinstance(payload, dict) else False
            if isinstance(payload, dict) and payload.get("async"):
                store = runtime_store(space)
                run = store.create_run("ODR抽取脚本获取")
                register_run(store, run, active.key)
                datasource_snapshot, _script_snapshot = write_environment_snapshot(run.run_id, active, space, store)
                thread = threading.Thread(
                    target=run_odr_job_script_fetch_job,
                    args=(run.run_id, odr_cache, script_config, datasource_snapshot, store, target_jobs, missing_only),
                    daemon=True,
                )
                thread.start()
                return self.send_json({"data": {"run_id": run.run_id}, "environment_key": active.key})
            with request_datasource_snapshot(active, space, "odr-extract") as datasource_snapshot:
                fetch_kwargs = {"datasource_config_path": datasource_snapshot}
                if target_jobs is not None and callable_accepts_argument(fetch_and_save_odr_job_scripts, "target_jobs"):
                    fetch_kwargs["target_jobs"] = target_jobs
                if missing_only and callable_accepts_argument(fetch_and_save_odr_job_scripts, "missing_only"):
                    fetch_kwargs["missing_only"] = True
                data = fetch_and_save_odr_job_scripts(
                    odr_cache,
                    script_config,
                    **fetch_kwargs,
                )
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_get_odr_job_source_sql(self, parsed):
            try:
                active, space, script_config = runtime_context()
                _df_cache, odr_cache = environment_cache_paths(space)
                data = read_saved_odr_job_source_sql(
                    script_config.source_sql_dir,
                    parse_qs(parsed.query),
                    cache_path=odr_cache,
                )
                return self.send_json({"data": data, "environment_key": active.key})
            except FileNotFoundError as exc:
                return self.send_json({"error": str(exc)}, status=HTTPStatus.NOT_FOUND)

        @staticmethod
        def indicator_list_cache_path(space) -> Path:
            return space.source_sql_root / INDICATOR_LIST_CACHE_FILENAME

        @staticmethod
        def report_space_for_env(env_key: str):
            active, space, _script_config = runtime_context()
            if env_key and env_key != active.key:
                profile = environment_config().profiles.get(env_key)
                if profile is None:
                    raise ValueError(f"环境不存在: {env_key}")
                return active, resolve_environment_runtime_space(runtime_data_root, env_key)
            return active, space

        @staticmethod
        def extracted_list_with_matches(data, target_space, system):
            try:
                indicators = load_live_indicators(target_space.input_root, system)
            except Exception:
                indicators = []
            available = [str(item.get("name") or "") for item in indicators]
            by_name: dict[str, list[dict[str, Any]]] = {}
            for item in indicators:
                name = str(item.get("name") or "").strip()
                if name:
                    by_name.setdefault(name, []).append(item)

            def menu_order(item: dict[str, Any]) -> tuple[float, float, str]:
                def number(value):
                    try:
                        return float(str(value or "").strip())
                    except ValueError:
                        return 1e9
                return (
                    number(item.get("menu_parent_cdsx")),
                    number(item.get("menu_cdsx")),
                    str(item.get("folder_name") or ""),
                )

            menu_names: dict[str, str] = {}
            menu_counts: dict[str, int] = {}
            for name, rows in by_name.items():
                generated = [item for item in rows if "已生成" in str(item.get("ads_status") or "")]
                candidates = sorted(generated or rows, key=menu_order)
                chosen = candidates[0]
                menu_names[name] = str(chosen.get("menu_name") or chosen.get("folder_name") or "").strip()
                menu_counts[name] = len({
                    str(item.get("menu_name") or item.get("folder_name") or "").strip()
                    for item in rows
                    if str(item.get("menu_name") or item.get("folder_name") or "").strip()
                })
            return {**data, **annotate_imported_items(data.get("items") or [], available, menu_names=menu_names, menu_counts=menu_counts)}

        def handle_get_extracted_list(self, parsed):
            query = parse_qs(parsed.query)
            system = str((query.get("system") or ["quality"])[0] or "quality").strip()
            if system not in SYSTEM_INPUT_DIR_NAMES:
                raise ValueError("未选择有效系统")
            env_key = str((query.get("env") or [""])[0] or "").strip()
            active, target_space = self.report_space_for_env(env_key)
            data = get_imported_list(target_space.root, system)
            data = self.extracted_list_with_matches(data, target_space, system)
            data["environment_key"] = env_key or active.key
            return self.send_json({"data": data})

        def handle_post_extracted_list_import(self, payload):
            system = str(payload.get("system") or "").strip()
            if system not in SYSTEM_INPUT_DIR_NAMES:
                return self.send_json({"error": "未选择有效系统"}, status=HTTPStatus.BAD_REQUEST)
            filename = str(payload.get("filename") or "指标清单").strip()
            encoded = str(payload.get("content_base64") or "").strip()
            if not encoded:
                return self.send_json({"error": "未读取到文件内容"}, status=HTTPStatus.BAD_REQUEST)
            try:
                content = base64.b64decode(encoded, validate=True)
            except Exception:
                return self.send_json({"error": "文件内容不是有效的 Base64"}, status=HTTPStatus.BAD_REQUEST)
            if len(content) > 10 * 1024 * 1024:
                return self.send_json({"error": "文件超过 10MB，请拆分后导入"}, status=HTTPStatus.REQUEST_ENTITY_TOO_LARGE)
            env_key = str(payload.get("env") or "").strip()
            try:
                active, target_space = self.report_space_for_env(env_key)
                parsed = parse_indicator_names(filename, content)
                data = import_indicator_names(target_space.root, system, filename, parsed)
                data = self.extracted_list_with_matches(data, target_space, system)
            except ValueError as exc:
                return self.send_json({"error": str(exc)}, status=HTTPStatus.BAD_REQUEST)
            data["environment_key"] = env_key or active.key
            return self.send_json({"data": data})

        def handle_post_extracted_list_delete(self, payload):
            system = str(payload.get("system") or "").strip()
            if system not in SYSTEM_INPUT_DIR_NAMES:
                return self.send_json({"error": "未选择有效系统"}, status=HTTPStatus.BAD_REQUEST)
            raw_names = payload.get("names")
            if isinstance(raw_names, str):
                raw_names = [raw_names]
            names = [str(item or "").strip() for item in raw_names or [] if str(item or "").strip()]
            clear = bool(payload.get("clear"))
            if not clear and not names:
                return self.send_json({"error": "请选择要删除的指标"}, status=HTTPStatus.BAD_REQUEST)
            env_key = str(payload.get("env") or "").strip()
            try:
                active, target_space = self.report_space_for_env(env_key)
                data = delete_indicator_names(target_space.root, system, names=names, clear=clear)
                data = self.extracted_list_with_matches(data, target_space, system)
            except ValueError as exc:
                return self.send_json({"error": str(exc)}, status=HTTPStatus.BAD_REQUEST)
            data["environment_key"] = env_key or active.key
            return self.send_json({"data": data})

        def handle_get_reports_output_rate(self, parsed):
            query = parse_qs(parsed.query)

            def query_value(key: str, default: str = "") -> str:
                values = query.get(key) or []
                return str(values[0]) if values else default

            try:
                days = max(1, min(365, int(query_value("days", "30") or "30")))
            except (TypeError, ValueError):
                days = 30
            system = query_value("system", "quality") or "quality"
            scope = query_value("scope", "atomic").strip().lower() or "atomic"
            if scope not in {"atomic", "canvas"}:
                raise ValueError(f"不支持的统计粒度: {scope}")
            start = query_value("start", "").strip()
            end = query_value("end", "").strip()
            for label, value in (("start", start), ("end", end)):
                if value:
                    try:
                        datetime.strptime(value[:10], "%Y-%m-%d")
                    except ValueError as exc:
                        raise ValueError(f"日期格式应为 YYYY-MM-DD: {label}={value}") from exc
            env_key = query_value("env", "").strip()
            active, space, active_script_config = runtime_context()
            if env_key and env_key != active.key:
                profile = environment_config().profiles.get(env_key)
                if profile is None:
                    raise ValueError(f"环境不存在: {env_key}")
                target_space = resolve_environment_runtime_space(runtime_data_root, env_key)
                environment_name = profile.name
                target_datasource = profile.datasource
                target_script_config = profile.script_source
            else:
                env_key = active.key
                target_space = space
                environment_name = active.name
                target_datasource = active.datasource
                target_script_config = active_script_config
            live = query_value("live", "") in {"1", "true", "yes"}
            if scope == "canvas" and not live:
                raise ValueError("菜单页面指标出数率仅支持实时统计")
            if live:
                if not start or not end:
                    raise ValueError("实时统计必须指定统计区间 start/end")
                source = (target_datasource.data_sources or {}).get("odr") if target_datasource else None
                if source is None or not getattr(source, "enabled", False) or not str(getattr(source, "host", "") or "").strip():
                    raise ValueError(f"{environment_name} 未配置并启用 ODR 数据源，无法实时查询业务库")
                data = build_live_output_rate_report(
                    target_space.input_root,
                    system,
                    start,
                    end,
                    connect=lambda: connect_data_source("odr", source_entry=source),
                    workers=8,
                    scope=scope,
                    script_source=target_script_config,
                )
            else:
                data = build_output_rate_report(target_space.output_root, days=days, system=system, start=start, end=end)
            data["environment_key"] = env_key
            data["environment_name"] = environment_name
            return self.send_json({"data": data, "environment_key": env_key})

        @staticmethod
        def archive_space_for_env(env_key: str):
            active, space, _script_config = runtime_context()
            if env_key and env_key != active.key:
                profile = environment_config().profiles.get(env_key)
                if profile is None:
                    raise ValueError(f"环境不存在: {env_key}")
                return profile.name, resolve_environment_runtime_space(runtime_data_root, env_key)
            return active.name, space

        def handle_post_report_archive(self, payload):
            env_key = str(payload.get("env") or "").strip()
            env_name, space = self.archive_space_for_env(env_key)
            active, _space, _script_config = runtime_context()
            env_key = env_key or active.key
            meta = archive_report(
                space,
                env_key=env_key,
                env_name=env_name,
                system=str(payload.get("system") or "").strip(),
                scope=str(payload.get("scope") or "").strip(),
                start=str(payload.get("start") or "").strip(),
                end=str(payload.get("end") or "").strip(),
                report=payload.get("report"),
            )
            return self.send_json({"data": meta, "environment_key": env_key})

        def handle_get_report_archives(self, parsed):
            query = parse_qs(parsed.query)

            def query_value(key: str, default: str = "") -> str:
                values = query.get(key) or []
                return str(values[0]) if values else default

            env_key = query_value("env").strip()
            _env_name, space = self.archive_space_for_env(env_key)
            active, _space, _script_config = runtime_context()
            env_key = env_key or active.key
            items = list_archives(
                space,
                env_key=env_key,
                system=query_value("system").strip(),
                scope=query_value("scope").strip(),
            )
            return self.send_json({"data": items, "environment_key": env_key})

        def handle_get_report_archive(self, path, parsed):
            query = parse_qs(parsed.query)

            def query_value(key: str, default: str = "") -> str:
                values = query.get(key) or []
                return str(values[0]) if values else default

            rest = path[len("/api/reports/archives/") :].strip("/")
            parts = [part for part in rest.split("/") if part]
            if not parts:
                raise ValueError("未指定归档编号")
            archive_id = parts[0]
            env_key = query_value("env").strip()
            _env_name, space = self.archive_space_for_env(env_key)
            if len(parts) > 1 and parts[1] == "download":
                file_path, content_type = archive_file(space, archive_id, query_value("format", "csv").strip().lower())
                if not file_path.is_file():
                    raise FileNotFoundError(f"归档文件不存在: {file_path.name}")
                data = file_path.read_bytes()
                self.send_response(HTTPStatus.OK)
                self.send_header("Content-Type", content_type)
                self.send_header("Content-Disposition", f'attachment; filename="{file_path.name}"')
                self.send_header("Content-Length", str(len(data)))
                self.send_header("Cache-Control", "no-store")
                self.end_headers()
                self.wfile.write(data)
                return
            payload = load_archive(space, archive_id)
            return self.send_json({"data": payload})

        def reasonableness_rules_path(self):
            path = config_file.with_name("reasonableness_rules.json")
            if not path.exists():
                path = SOURCE_ROOT / "config" / "reasonableness_rules.json"
            return path

        def reasonableness_catalog_path(self):
            path = config_file.with_name("indicator_rule_catalog.json")
            if not path.exists():
                path = SOURCE_ROOT / "config" / "indicator_rule_catalog.json"
            return path

        def handle_get_reports_reasonableness_catalog(self):
            catalog_path = self.reasonableness_catalog_path()
            payload = load_catalog(catalog_path)
            payload["path"] = str(catalog_path)
            return self.send_json({"data": payload})

        def handle_get_reports_reasonableness_rules(self):
            rules_path = self.reasonableness_rules_path()
            payload = list_rules(rules_path)
            payload["path"] = str(rules_path)
            return self.send_json({"data": payload})

        def handle_post_reports_reasonableness_rules(self, payload, identity):
            rules_path = self.reasonableness_rules_path()
            actor = str((identity or {}).get("actor") or "local")
            action = str(payload.get("action") or "update").strip().lower()
            if action == "create":
                rule = create_rule(rules_path, payload, actor=actor)
                outcome = "created"
            else:
                rule = update_rule(rules_path, payload.get("code"), payload, actor=actor)
                outcome = "updated"
            try:
                audit_log.record(
                    actor=actor,
                    method="POST",
                    path="/api/reports/reasonableness/rules",
                    ip=self.client_address[0] if self.client_address else "",
                    user_agent=self.headers.get("User-Agent", ""),
                    outcome=outcome,
                )
            except Exception:
                pass
            return self.send_json({"data": rule})

        def handle_get_reports_reasonableness(self, parsed):
            query = parse_qs(parsed.query)

            def query_value(key: str, default: str = "") -> str:
                values = query.get(key) or []
                return str(values[0]) if values else default

            system = query_value("system", "quality") or "quality"
            start = query_value("start", "").strip()
            end = query_value("end", "").strip()
            if not start or not end:
                raise ValueError("合理性分析必须指定统计区间 start/end")
            for label, value in (("start", start), ("end", end)):
                try:
                    datetime.strptime(value[:10], "%Y-%m-%d")
                except ValueError as exc:
                    raise ValueError(f"日期格式应为 YYYY-MM-DD: {label}={value}") from exc
            env_key = query_value("env", "").strip()
            active, space, active_script_config = runtime_context()
            if env_key and env_key != active.key:
                profile = environment_config().profiles.get(env_key)
                if profile is None:
                    raise ValueError(f"环境不存在: {env_key}")
                target_space = resolve_environment_runtime_space(runtime_data_root, env_key)
                environment_name = profile.name
                target_datasource = profile.datasource
                target_script_config = profile.script_source
            else:
                env_key = active.key
                target_space = space
                environment_name = active.name
                target_datasource = active.datasource
                target_script_config = active_script_config
            source = (target_datasource.data_sources or {}).get("odr") if target_datasource else None
            if source is None or not getattr(source, "enabled", False) or not str(getattr(source, "host", "") or "").strip():
                raise ValueError(f"{environment_name} 未配置并启用 ODR 数据源，无法实时查询业务库")
            try:
                probe = connect_data_source("odr", source_entry=source)
                probe.close()
            except Exception as exc:  # noqa: BLE001 - 连接失败直接给出明确提示，避免全量显示“数据不足”
                raise ValueError(f"ODR 数据源连接失败：{str(exc)[:300]}") from exc
            live = build_live_output_rate_report(
                target_space.input_root,
                system,
                start,
                end,
                connect=lambda: connect_data_source("odr", source_entry=source),
                workers=8,
                script_source=target_script_config,
            )
            rules_path = self.reasonableness_rules_path()
            rules = load_rules(rules_path)
            catalog = load_catalog(self.reasonableness_catalog_path())
            rules = merge_business_rules(rules, load_business_rules(catalog))
            parent_formulas = load_parent_formulas(target_space.input_root, system)
            parent_values: dict[tuple[str, str], dict[str, Any]] = {}
            targets: list[dict[str, str]] = []
            seen_codes: set[str] = set()
            for parents in parent_formulas.values():
                for code, parent in parents.items():
                    if not str(parent.get("formula") or "").strip() or code in seen_codes:
                        continue
                    seen_codes.add(code)
                    targets.append({"code": code, "name": str(parent.get("name") or code)})
            if targets:
                try:
                    composite_values = fetch_para_cal_values(
                        target_script_config, system, targets, start, end
                    )
                except Exception:  # noqa: BLE001 - 平台接口失败时回退本地公式计算
                    composite_values = {}
                for folder, parents in parent_formulas.items():
                    for code in parents:
                        value = composite_values.get(code)
                        if value and value.get("value") is not None:
                            parent_values[(folder, code)] = value
            data = build_reasonableness_report(
                live.get("details") or [],
                parent_formulas,
                rules,
                system=system,
                start=start,
                end=end,
                canvas_count=int((live.get("scope") or {}).get("canvas_count") or 0),
                parent_values=parent_values,
            )
            data["environment_key"] = env_key
            data["environment_name"] = environment_name
            data["rules_source"] = str(rules_path)
            return self.send_json({"data": data, "environment_key": env_key})

        def handle_get_indicator_list(self, parsed):
            active, space, script_config = runtime_context()
            query = parse_qs(parsed.query)

            def query_value(key: str, default: str = "") -> str:
                values = query.get(key) or []
                return str(values[0]) if values else default

            def query_int(key: str, default: int) -> int:
                try:
                    return int(query_value(key, str(default)) or default)
                except (TypeError, ValueError):
                    return default

            cache = load_indicator_list_cache(self.indicator_list_cache_path(space))
            maintained = set(maintained_drilldown_codes(space.root)) | platform_confirmed_drilldown_codes(
                getattr(script_config, "bi_host", "")
            )
            data = indicator_list_page(
                cache,
                keyword=query_value("keyword"),
                page=query_int("page", 1),
                page_size=query_int("page_size", 50),
                maintained_drilldown=maintained,
                indicator_type=query_value("indicator_type"),
                drilldown_status=query_value("drilldown_status"),
            )
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_get_indicator_drilldown_status(self, parsed):
            active, space, script_config = runtime_context()
            raw_ids = (parse_qs(parsed.query).get("ids") or [""])[0]
            ids = [item for item in (raw_ids.split(",") if raw_ids else []) if item.strip()][:200]
            if not ids:
                return self.send_json({"data": {}, "errors": [], "environment_key": active.key})
            status, errors = fetch_platform_drilldown_status(
                script_config,
                ids,
                environment_root=space.root,
                timeout=60,
            )
            return self.send_json({"data": status, "errors": errors, "environment_key": active.key})

        def handle_refresh_indicator_list(self):
            active, space, script_config = runtime_context()
            cache = refresh_indicator_list_cache(self.indicator_list_cache_path(space), script_config)
            data = {key: value for key, value in cache.items() if key != "items"}
            data["items"] = []
            return self.send_json({"data": data, "environment_key": active.key})

        def handle_get_environments(self):
            return self.send_json({"data": environment_config().to_dict(include_secret=False)})
        @staticmethod
        def runtime_space_payload(space):
            base = Path("runtime_data") / ENVIRONMENT_DIRECTORY_NAME / space.profile_key
            return {
                "environment_key": space.profile_key,
                "root": base.as_posix(),
                "input_root": (base / "input").as_posix(),
                "source_sql_root": (base / "source_sql").as_posix(),
                "output_root": (base / "output").as_posix(),
                "metadata_path": (base / "_environment.json").as_posix(),
            }

        def handle_get_input_folders(self, parsed):
            active, space, _script_config = runtime_context()
            query = parse_qs(parsed.query)
            system = (query.get("system") or [""])[0]
            include_empty = str((query.get("include_empty") or [""])[0]).strip().lower() in {
                "1",
                "true",
                "yes",
            }
            selected_input_root = system_input_root(space.input_root, system)
            return self.send_json({"data": {
                "root": str(selected_input_root.resolve()),
                "system": system,
                "folders": list_input_folders(selected_input_root, include_empty=include_empty),
            }, "environment_key": active.key})

        def handle_get_input_layer_sql(self, parsed):
            query = parse_qs(parsed.query)
            folder_name = (query.get("folder") or [""])[0]
            system = (query.get("system") or [""])[0]
            try:
                active, space, _script_config = runtime_context()
                data = read_layer_sql_detail(system_input_root(space.input_root, system), folder_name)
                data["drilldown"] = folder_status_map(space.root, system, folder_name)
                data["drilldown"] = attach_platform_drilldown_status(
                    active, data["drilldown"], data, datasource_connector
                )
                return self.send_json({"data": data, "environment_key": active.key})
            except FileNotFoundError as exc:
                return self.send_json({"error": str(exc)}, status=HTTPStatus.NOT_FOUND)

        def handle_get_drilldown_sql(self, parsed):
            query = parse_qs(parsed.query)
            system = (query.get("system") or [""])[0]
            folder_name = (query.get("folder") or [""])[0]
            indicator_code = (query.get("code") or [""])[0]
            active, space, _script_config = runtime_context()
            entry = read_drilldown_entry(space.root, system, folder_name, indicator_code)
            if not entry:
                # 本地没有生成记录时，回退到平台库里的既有配置，保证状态与明细一致。
                entry = platform_drilldown_entry(indicator_code, active.datasource, datasource_connector)
                if entry:
                    try:
                        detail = read_layer_sql_detail(system_input_root(space.input_root, system), folder_name)
                    except (FileNotFoundError, ValueError):
                        detail = {}
                    for row in detail.get("rows") or []:
                        if str(row.get("原子指标代码") or "").strip() == str(indicator_code or "").strip():
                            entry["indicator_name"] = str(row.get("原子指标名称") or row.get("指标名称") or "").strip()
                            break
            if not entry:
                return self.send_json(
                    {"error": "该原子指标尚未生成下钻明细SQL"},
                    status=HTTPStatus.NOT_FOUND,
                )
            return self.send_json({"data": entry, "environment_key": active.key})

        def handle_get_drilldown_sql_status(self, parsed):
            query = parse_qs(parsed.query)
            system = (query.get("system") or [""])[0]
            folder_name = (query.get("folder") or [""])[0]
            active, space, _script_config = runtime_context()
            items = folder_status_map(space.root, system, folder_name)
            try:
                detail = read_layer_sql_detail(system_input_root(space.input_root, system), folder_name)
            except (FileNotFoundError, ValueError):
                detail = {}
            items = attach_platform_drilldown_status(active, items, detail, datasource_connector)
            return self.send_json(
                {
                    "data": {"folder_name": folder_name, "system": system, "items": items},
                    "environment_key": active.key,
                }
            )

        def handle_get_canvas_dependencies(self, parsed):
            query = parse_qs(parsed.query)
            folder_name = (query.get("folder") or [""])[0]
            system = (query.get("system") or [""])[0]
            environment_key = (query.get("environment_key") or [""])[0].strip()
            if not environment_key:
                raise ValueError("未指定环境标识")
            if len(folder_name) > MAX_DEPENDENCY_FOLDER_NAME_LENGTH:
                raise ValueError(f"画布名称长度超过限制（最大 {MAX_DEPENDENCY_FOLDER_NAME_LENGTH} 字符）")
            try:
                active, space, _script_config = runtime_context(environment_key)
                data = read_canvas_dependencies(system_input_root(space.input_root, system), folder_name)
                return self.send_json({"data": data, "environment_key": active.key})
            except FileNotFoundError as exc:
                return self.send_json({"error": str(exc)}, status=HTTPStatus.NOT_FOUND)

        def handle_export_canvas_dependencies(self, payload):
            system = str(payload.get("system") or "").strip()
            folder_name = str(payload.get("folder_name") or "").strip()
            environment_key = str(payload.get("environment_key") or "").strip()
            if system not in SYSTEM_INPUT_DIR_NAMES:
                raise ValueError("未选择有效系统")
            if not folder_name:
                raise ValueError("未选择画布")
            if not environment_key:
                raise ValueError("未指定环境标识")
            if len(folder_name) > MAX_DEPENDENCY_FOLDER_NAME_LENGTH:
                raise ValueError(f"画布名称长度超过限制（最大 {MAX_DEPENDENCY_FOLDER_NAME_LENGTH} 字符）")
            active, space, _script_config = runtime_context(environment_key)
            dependency_data = read_canvas_dependencies(system_input_root(space.input_root, system), folder_name)
            rows = filter_dependency_rows(
                dependency_data["rows"],
                search=payload.get("search") or "",
                layer=payload.get("layer") or "",
                status=payload.get("status") or "",
            )
            body = dependency_rows_to_xlsx(rows, folder_name, status_layer=payload.get("layer") or "")
            safe_stem = re.sub(r'[\\/:*?"<>|]+', "_", folder_name).strip(" .") or "当前画布"
            filename = f"指标依赖字典_{safe_stem}.xlsx"
            self.send_response(HTTPStatus.OK)
            self.send_header("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
            self.send_header("Content-Disposition", f"attachment; filename*=UTF-8''{quote(filename)}")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("X-Environment-Key", active.key)
            self.end_headers()
            self.wfile.write(body)

        def handle_get_source_sql(self, parsed):
            table_name = (parse_qs(parsed.query).get("table") or [""])[0]
            try:
                active, space, source_config = runtime_context()
                with request_datasource_snapshot(active, space, "source-sql") as datasource_snapshot:
                    data = read_source_sql_with_live_app_indicator_fallback(
                        source_config,
                        table_name,
                        datasource_config_path=datasource_snapshot,
                    )
                return self.send_json({"data": data, "environment_key": active.key})
            except FileNotFoundError as exc:
                return self.send_json({"error": str(exc)}, status=HTTPStatus.NOT_FOUND)

        def handle_run_get(self, path: str):
            parts = path.split("/")
            if len(parts) < 4:
                return self.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)
            run_id = parts[3]
            store, environment_key = store_for_run(run_id)
            tail = parts[4] if len(parts) > 4 else "progress"
            if tail == "progress":
                return self.send_json({"data": store.read_progress(run_id), "environment_key": environment_key})
            if tail == "logs":
                return self.send_json({"data": store.read_logs(run_id)})
            if tail == "layer-results":
                result_path = store.run_path(run_id) / "layer_check_results.json"
                data = json.loads(result_path.read_text(encoding="utf-8")) if result_path.exists() else []
                return self.send_json({"data": data})
            if tail == "consistency-results":
                result_path = store.run_path(run_id) / "layer_consistency_results.json"
                data = json.loads(result_path.read_text(encoding="utf-8")) if result_path.exists() else []
                return self.send_json({"data": data})
            if tail == "summary":
                result_path = store.run_path(run_id) / "summary.json"
                data = json.loads(result_path.read_text(encoding="utf-8")) if result_path.exists() else {}
                return self.send_json({"data": data})
            return self.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)

        def handle_download(self, path: str):
            parts = path.split("/")
            if len(parts) != 4:
                return self.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)
            run_id = parts[2]
            store, _environment_key = store_for_run(run_id)
            filename = unquote(parts[3])
            if not filename or filename in {".", ".."} or Path(filename).name != filename:
                return self.send_json({"error": "file_not_found"}, status=HTTPStatus.NOT_FOUND)
            run_path = store.run_path(run_id).resolve()
            file_path = (run_path / filename).resolve()
            if file_path.parent != run_path:
                return self.send_json({"error": "file_not_found"}, status=HTTPStatus.NOT_FOUND)
            unresolved_file_path = run_path / filename
            if unresolved_file_path.is_symlink() or not file_path.exists() or not file_path.is_file():
                return self.send_json({"error": "file_not_found"}, status=HTTPStatus.NOT_FOUND)
            body = file_path.read_bytes()
            self.send_response(HTTPStatus.OK)
            self.send_header("Content-Type", "application/octet-stream")
            self.send_header("Content-Disposition", f'attachment; filename="{filename}"')
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def handle_static(self, path: str):
            web_root = WEB_ROOT.resolve()
            decoded = unquote(path)
            relative = Path("index.html") if decoded in ("", "/") else Path(decoded.lstrip("/"))
            if relative.is_absolute() or ".." in relative.parts:
                return self.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)
            unresolved = WEB_ROOT / relative
            cursor = WEB_ROOT
            if WEB_ROOT.is_symlink():
                return self.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)
            for part in relative.parts:
                cursor = cursor / part
                if cursor.is_symlink():
                    return self.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)
            target = unresolved.resolve()
            if (
                (target != web_root and not target.is_relative_to(web_root))
                or not target.exists()
                or not target.is_file()
            ):
                return self.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)
            body = target.read_bytes()
            content_type = mimetypes.guess_type(str(target))[0] or "application/octet-stream"
            if target.suffix.lower() in {".html", ".css", ".js"}:
                content_type += "; charset=utf-8"
            self.send_response(HTTPStatus.OK)
            self.send_header("Content-Type", content_type)
            self.send_header("Content-Length", str(len(body)))
            if target.suffix.lower() in {".html", ".css", ".js"}:
                self.send_header("Cache-Control", "no-cache, no-store, must-revalidate")
                self.send_header("Pragma", "no-cache")
                self.send_header("Expires", "0")
            self.end_headers()
            self.wfile.write(body)

        def send_json(self, payload: dict, status: int = HTTPStatus.OK):
            return json_response(self, int(status), payload)

        def send_error_json(self, exc: Exception):
            return self.send_json({"error": str(exc)}, status=HTTPStatus.BAD_REQUEST)

    if start_scheduler:
        ensure_job_worker()

        def scheduler_loop() -> None:
            while True:
                try:
                    schedule_store.tick(job_queue)
                except Exception:
                    pass
                time.sleep(30)

        threading.Thread(target=scheduler_loop, daemon=True).start()

    return ToolHandler


def run_server(
    host: str,
    port: int,
    config_path: str | Path | None = None,
    output_dir: str | Path | None = None,
    script_source_config_path: str | Path | None = None,
    environment_config_path: str | Path | None = None,
    project_root: str | Path | None = None,
):
    handler = create_handler(
        config_path=config_path,
        output_dir=output_dir,
        script_source_config_path=script_source_config_path,
        environment_config_path=environment_config_path,
        project_root=project_root,
        start_scheduler=True,
    )
    server = ThreadingHTTPServer((host, port), handler)
    print(f"BI canvas value tool: http://{host}:{server.server_port}/")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("BI canvas value tool stopped.")
    finally:
        server.server_close()


def main(argv=None):
    parser = argparse.ArgumentParser(description="BI 画布指标结果值校验工具")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--config", default="config/datasource.json")
    parser.add_argument("--script-source-config", default="config/script_source.json")
    parser.add_argument("--environment-config", default="config/environments.json")
    parser.add_argument("--output", default="output")
    parser.add_argument("--project-root", default=str(RUNTIME_ROOT))
    args = parser.parse_args(argv)
    run_server(
        args.host,
        args.port,
        config_path=args.config,
        output_dir=args.output,
        script_source_config_path=args.script_source_config,
        environment_config_path=args.environment_config,
        project_root=args.project_root,
    )


if __name__ == "__main__":
    main()
