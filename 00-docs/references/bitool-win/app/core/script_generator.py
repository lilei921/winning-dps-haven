from __future__ import annotations

import csv
import inspect
import json
import os
import re
import signal
import shutil
import subprocess
import sys
import threading
import time
from dataclasses import dataclass, replace
from pathlib import Path
from typing import Any, Callable
from urllib.parse import urlsplit, urlunsplit

from ..infra.write_guard import WriteGuard
from .datasource_config import DATAFACTORY_KEY, load_config as load_datasource_config, mask_secret
from .project_paths import TOOL_PROJECT_ROOT, normalize_project_root, resolve_optional_project_path, resolve_project_path


LAYER_NAMES = ("ADS", "DWS", "HDW", "ODS")
CONSTANT_NO_GENERATION_TEXT = "常量指标，无需生成"
DELIVERY_SUFFIXES = (
    "_指标四层脚本明细.csv",
    "_四层脚本汇总.md",
    "_生成规则说明.md",
    "_交付清单.xlsx",
)
DETAIL_COLUMNS = [
    "画布名称",
    "画布ID",
    "screen_id",
    "关联画布配置指标代码",
    "关联画布配置指标名称",
    "原子指标代码",
    "原子指标名称",
    "是否补录类",
    "指标类型",
    "事实表",
    "度量值",
    "ADS状态",
    "ADS脚本信息",
    "DWS状态",
    "DWS脚本信息",
    "HDW状态",
    "HDW脚本信息",
    "ODS状态",
    "ODS脚本信息",
    "错误信息",
    "脚本文件",
]
BI_EXECUTE_QUERY_PATH = "/prod-api/dvDataSource/executeQuery"
DEFAULT_SCRIPT_SOURCE_TIMEOUT = 600
# 平台版本号（脚本来源里每个业务系统独立维护）。指标清单接口按版本选择：
# V2604/V2505/V2410 走 V1 接口，其余（V2612）走 V2 接口。
SCRIPT_SOURCE_VERSIONS = ("V2612", "V2604", "V2505", "V2410")
DEFAULT_SCRIPT_SOURCE_VERSION = "V2612"
DEFAULT_INDICATOR_DEFINITION_SOURCE = "auto"
DEFAULT_ATOMIC_SQL_SHEET = "原子指标清单"
DEFAULT_DATASOURCE_CONFIG_PATH = TOOL_PROJECT_ROOT / "config" / "datasource.json"
DEFAULT_SOURCE_SQL_DIR_VALUE = "source_sql"
DEFAULT_SOURCE_SQL_DIR = TOOL_PROJECT_ROOT / "source_sql"
DEFAULT_DATAFACTORY_API_REQUEST_TIMEOUT = 30
BATCH_GENERATION_TIMEOUT_OVERHEAD_SECONDS = 120
BATCH_GENERATION_TIMEOUT_PER_INDICATOR_SECONDS = 180
METADATA_DATASOURCE_FILENAME = "metadata_datasource.json"
SCRIPT_GENERATION_DIR_NAME = "sg"
SCRIPT_GENERATION_BATCH_TASK_NAME = "batch"
SCRIPT_GENERATION_SQL_DIR_NAME = "sql"
SCRIPT_RUNTIME_DIR_NAME = "rt"
DEFAULT_DV_DATA_SOURCES = {
    "data_visual": "NEW_DATA_VISUAL_YYJC",
    "data_visual_zlzb": "NEW_DATA_VISUAL_ZLZB",
    "data_visual_jxkh": "NEW_DATA_VISUAL_JXKH",
    "odr60": "HOSPITAL_CUBEDB",
    "hdw": "HOSPITAL_HDW",
    "ods": "HOSPITAL_HDW",
}


class ScriptGenerationCancelled(RuntimeError):
    """Raised when a running script generation process is cancelled by the user."""


@dataclass(frozen=True)
class ScriptSourceConfig:
    bi_host: str = ""
    bi_username: str = ""
    bi_password: str = ""
    bi_version: str = DEFAULT_SCRIPT_SOURCE_VERSION
    quality_host: str = ""
    quality_username: str = ""
    quality_password: str = ""
    quality_version: str = DEFAULT_SCRIPT_SOURCE_VERSION
    performance_host: str = ""
    performance_username: str = ""
    performance_password: str = ""
    performance_version: str = DEFAULT_SCRIPT_SOURCE_VERSION
    df_host: str = ""
    df_username: str = ""
    df_password: str = ""
    df_version: str = DEFAULT_SCRIPT_SOURCE_VERSION
    datafactory_org_id: str = ""
    datafactory_org_name: str = ""
    timeout: int = DEFAULT_SCRIPT_SOURCE_TIMEOUT
    refresh_latest_scripts: bool = True
    never_refresh_source_sql: bool = False
    optimize_generated_sql: bool = True
    indicator_definition_source: str = DEFAULT_INDICATOR_DEFINITION_SOURCE
    atomic_sql_sheet: str = DEFAULT_ATOMIC_SQL_SHEET
    source_sql_dir: str = DEFAULT_SOURCE_SQL_DIR_VALUE

    def to_dict(self, include_secret: bool = True, include_internal: bool = False) -> dict[str, Any]:
        data = {
            "bi_host": self.bi_host,
            "bi_username": self.bi_username,
            "bi_password": self.bi_password,
            "bi_version": self.bi_version,
            "quality_host": self.quality_host,
            "quality_username": self.quality_username,
            "quality_password": self.quality_password,
            "quality_version": self.quality_version,
            "performance_host": self.performance_host,
            "performance_username": self.performance_username,
            "performance_password": self.performance_password,
            "performance_version": self.performance_version,
            "df_host": self.df_host,
            "df_username": self.df_username,
            "df_password": self.df_password,
            "df_version": self.df_version,
            "datafactory_org_id": self.datafactory_org_id,
            "datafactory_org_name": self.datafactory_org_name,
        }
        if include_internal:
            data.update(
                {
                    "timeout": self.timeout,
                    "refresh_latest_scripts": self.refresh_latest_scripts,
                    "never_refresh_source_sql": self.never_refresh_source_sql,
                    "optimize_generated_sql": self.optimize_generated_sql,
                    "indicator_definition_source": self.indicator_definition_source,
                    "atomic_sql_sheet": self.atomic_sql_sheet,
                    "source_sql_dir": self.source_sql_dir,
                }
            )
        if not include_secret:
            data["bi_password"] = mask_secret(data.get("bi_password", ""))
            data["quality_password"] = mask_secret(data.get("quality_password", ""))
            data["performance_password"] = mask_secret(data.get("performance_password", ""))
            data["df_password"] = mask_secret(data.get("df_password", ""))
        return data


def embedded_script_runtime_source() -> Path:
    return Path(__file__).resolve().parents[1] / "script_runtime"


def default_script_source_data() -> dict[str, Any]:
    return ScriptSourceConfig().to_dict()


def normalize_system_base_url(value: Any) -> str:
    text = str(value or "").strip().rstrip("/")
    if not text:
        return ""
    if "://" not in text:
        text = f"http://{text}"
    parts = urlsplit(text)
    if not parts.scheme or not parts.netloc:
        return text
    return urlunsplit((parts.scheme, parts.netloc, "", "", "")).rstrip("/")


def validate_script_source_url_schemes(config: ScriptSourceConfig) -> ScriptSourceConfig:
    """保存或校验脚本来源时，要求所有已填写的系统地址都是完整 HTTP(S) URL。"""
    invalid = []
    for label, value in (
        ("运营决策", config.bi_host),
        ("质量指标", config.quality_host),
        ("绩效考核", config.performance_host),
        ("数据工厂", config.df_host),
    ):
        text = str(value or "").strip()
        if not text:
            continue
        parts = urlsplit(text)
        if parts.scheme.lower() not in {"http", "https"} or not parts.netloc:
            invalid.append(label)
    if invalid:
        names = "、".join(invalid)
        raise ValueError(f"{names} IP/地址必须是以 http:// 或 https:// 开头的完整 URL，不能只填写 IP 和端口")
    return config


def host_from_execute_query_endpoint(value: Any) -> str:
    return normalize_system_base_url(value)


def build_bi_execute_query_endpoint(bi_host: str) -> str:
    base_url = normalize_system_base_url(bi_host)
    return f"{base_url}{BI_EXECUTE_QUERY_PATH}" if base_url else ""


def parse_bool(value: Any, default: bool = False) -> bool:
    if isinstance(value, bool):
        return value
    if value is None or value == "":
        return default
    text = str(value).strip().lower()
    if text in {"1", "true", "yes", "y", "on", "是"}:
        return True
    if text in {"0", "false", "no", "n", "off", "否"}:
        return False
    return default


def validate_script_source_config(data: dict[str, Any] | None) -> ScriptSourceConfig:
    raw = dict(data or {})
    timeout = max(1, int(raw.get("timeout") or DEFAULT_SCRIPT_SOURCE_TIMEOUT))
    indicator_definition_source = str(raw.get("indicator_definition_source") or DEFAULT_INDICATOR_DEFINITION_SOURCE).strip().lower()
    if indicator_definition_source not in {"db", "api", "auto"}:
        raise ValueError("indicator_definition_source 只能是 db、api 或 auto")

    def version_field(field: str) -> str:
        value = str(raw.get(field) or "").strip().upper()
        return value if value in SCRIPT_SOURCE_VERSIONS else DEFAULT_SCRIPT_SOURCE_VERSION

    return ScriptSourceConfig(
        bi_host=str(raw.get("bi_host") or host_from_execute_query_endpoint(raw.get("api_endpoint")) or "").strip(),
        bi_username=str(raw.get("bi_username") or raw.get("login_username") or "").strip(),
        bi_password=str(raw.get("bi_password") or raw.get("login_password") or ""),
        bi_version=version_field("bi_version"),
        quality_host=str(raw.get("quality_host") or "").strip(),
        quality_username=str(raw.get("quality_username") or "").strip(),
        quality_password=str(raw.get("quality_password") or ""),
        quality_version=version_field("quality_version"),
        performance_host=str(raw.get("performance_host") or "").strip(),
        performance_username=str(raw.get("performance_username") or "").strip(),
        performance_password=str(raw.get("performance_password") or ""),
        performance_version=version_field("performance_version"),
        df_host=str(raw.get("df_host") or "").strip(),
        df_username=str(raw.get("df_username") or "").strip(),
        df_password=str(raw.get("df_password") or ""),
        df_version=version_field("df_version"),
        datafactory_org_id=str(raw.get("datafactory_org_id") or raw.get("df_org_id") or "").strip(),
        datafactory_org_name=str(raw.get("datafactory_org_name") or raw.get("df_org_name") or "").strip(),
        timeout=timeout,
        refresh_latest_scripts=parse_bool(raw.get("refresh_latest_scripts"), True),
        never_refresh_source_sql=parse_bool(raw.get("never_refresh_source_sql"), False),
        optimize_generated_sql=parse_bool(raw.get("optimize_generated_sql"), True),
        indicator_definition_source=indicator_definition_source,
        atomic_sql_sheet=str(raw.get("atomic_sql_sheet") or DEFAULT_ATOMIC_SQL_SHEET).strip() or DEFAULT_ATOMIC_SQL_SHEET,
        source_sql_dir=str(raw.get("source_sql_dir") or DEFAULT_SOURCE_SQL_DIR_VALUE).strip() or DEFAULT_SOURCE_SQL_DIR_VALUE,
    )


def script_source_config_base_dir(path: Path) -> Path:
    parent = path.parent
    return parent.parent if parent.name == "config" else parent


def normalize_script_source_paths(
    config: ScriptSourceConfig,
    config_path: Path | None = None,
    project_root: str | Path | None = None,
) -> ScriptSourceConfig:
    source_sql_dir = Path(config.source_sql_dir)
    if not source_sql_dir.is_absolute():
        base_dir = script_source_config_base_dir(config_path) if config_path else normalize_project_root(project_root)
        source_sql_dir = base_dir / source_sql_dir
    return replace(config, source_sql_dir=str(source_sql_dir.resolve()))


def relativize_script_source_paths(
    config: ScriptSourceConfig,
    config_path: Path | None = None,
    project_root: str | Path | None = None,
) -> ScriptSourceConfig:
    source_sql_dir = Path(config.source_sql_dir).expanduser()
    if not source_sql_dir.is_absolute():
        return replace(config, source_sql_dir=source_sql_dir.as_posix())

    base_dir = script_source_config_base_dir(config_path) if config_path else normalize_project_root(project_root)
    try:
        source_sql_dir_text = source_sql_dir.resolve().relative_to(base_dir.resolve()).as_posix()
    except ValueError:
        source_sql_dir_text = str(source_sql_dir.resolve())
    return replace(config, source_sql_dir=source_sql_dir_text)


def load_script_source_config(path: str | Path | None, project_root: str | Path | None = None) -> ScriptSourceConfig:
    if not path:
        return normalize_script_source_paths(validate_script_source_config(None), project_root=project_root)
    config_path = resolve_project_path(path, project_root)
    if not config_path.exists():
        return normalize_script_source_paths(validate_script_source_config(None), config_path, project_root=project_root)
    return normalize_script_source_paths(
        validate_script_source_config(json.loads(config_path.read_text(encoding="utf-8"))),
        config_path,
        project_root=project_root,
    )


def save_script_source_config(
    config: ScriptSourceConfig | dict[str, Any],
    path: str | Path,
    project_root: str | Path | None = None,
) -> ScriptSourceConfig:
    config_path = resolve_project_path(path, project_root)
    normalized = config if isinstance(config, ScriptSourceConfig) else validate_script_source_config(config)
    normalized = normalize_script_source_paths(normalized, config_path, project_root=project_root)
    portable = relativize_script_source_paths(normalized, config_path, project_root=project_root)
    config_path.parent.mkdir(parents=True, exist_ok=True)
    config_path.write_text(
        json.dumps(portable.to_dict(include_secret=True, include_internal=True), ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    return normalized


def preserve_existing_script_source_secrets(
    payload: dict[str, Any],
    config_path: str | Path,
    project_root: str | Path | None = None,
) -> dict[str, Any]:
    path = resolve_project_path(config_path, project_root)
    merged = dict(payload or {})
    if not path.exists():
        return merged
    try:
        existing = load_script_source_config(path).to_dict(include_secret=True)
    except Exception:
        return merged
    for field in ("bi_password", "quality_password", "performance_password", "df_password"):
        value = str(merged.get(field) or "")
        if value and "***" in value:
            merged[field] = existing.get(field, "")
    return merged


def preserve_existing_script_source_values(
    payload: dict[str, Any],
    config_path: str | Path,
    project_root: str | Path | None = None,
) -> dict[str, Any]:
    path = resolve_project_path(config_path, project_root)
    merged = dict(payload or {})
    if not path.exists():
        return merged
    try:
        existing = load_script_source_config(path).to_dict(include_secret=True, include_internal=True)
    except Exception:
        return merged
    for field, old_value in existing.items():
        if old_value in (None, ""):
            continue
        value = merged.get(field)
        if value in (None, "") or (field.endswith("password") and "***" in str(value)):
            merged[field] = old_value
    return merged


def script_source_has_values(config: ScriptSourceConfig) -> bool:
    return any(
        (
            config.bi_host,
            config.bi_username,
            config.bi_password,
            config.quality_host,
            config.quality_username,
            config.quality_password,
            config.performance_host,
            config.performance_username,
            config.performance_password,
            config.df_host,
            config.df_username,
            config.df_password,
        )
    )


def resolve_input_folder(input_root: str | Path, folder_name: str, project_root: str | Path | None = None) -> Path:
    root = resolve_project_path(input_root, project_root)
    if not root.exists() or not root.is_dir():
        raise FileNotFoundError(f"input 目录不存在: {root}")
    if not folder_name:
        raise FileNotFoundError("未选择画布")
    folder = root / folder_name
    if not folder.exists() or not folder.is_dir() or folder.name.startswith("."):
        raise FileNotFoundError(f"input 目录下未找到文件夹: {folder_name}")
    return folder


def select_atomic_sql_input(folder: str | Path) -> Path:
    folder_path = Path(folder)
    patterns = (
        "*画布指标清单-原子指标*.xlsx",
        "*原子指标清单*.xlsx",
        "*原子指标*.xlsx",
        "*_交付清单.xlsx",
        "*.xlsx",
    )
    for pattern in patterns:
        matches = sorted(path for path in folder_path.glob(pattern) if path.is_file() and not path.name.startswith("~$"))
        if matches:
            return matches[0]
    raise FileNotFoundError(
        f"{folder_path.name} 未找到可用于生成四层脚本的 Excel 输入文件。"
        "请放置 画布指标清单-原子指标.xlsx 或 *_交付清单.xlsx；"
        "已有 *_指标四层脚本明细.csv 是生成结果，不能作为最新脚本生成输入。"
    )


def generation_command(
    config: ScriptSourceConfig,
    runtime_root: Path,
    atomic_input: Path,
    output_dir: Path,
    summary_output: Path,
    metadata_config_path: Path | None = None,
    indicator_codes: list[str] | None = None,
) -> list[str]:
    script = runtime_root / "scripts" / "generate_sql_enhanced.py"
    if not script.exists():
        raise FileNotFoundError(f"内置四层脚本生成器不存在: {script}")
    command = [sys.executable, str(script)]
    command.extend(
        [
            "--atomic-sql-input",
            str(atomic_input),
            "--atomic-sql-output-dir",
            str(output_dir),
            "--atomic-sql-summary-output",
            str(summary_output),
            "--atomic-sql-sheet",
            config.atomic_sql_sheet,
            "--indicator-definition-source",
            config.indicator_definition_source,
            "--app-indicator-config",
            str(runtime_root / "config" / "dv_datasource.json"),
            "--source-sql-dir",
            config.source_sql_dir,
        ]
    )
    if metadata_config_path:
        command.extend(["--metadata-db-config", str(metadata_config_path)])
    else:
        # 当前环境未启用 ODR 时，生成器必须显式禁止内置 localhost:5432 兜底。
        # 否则公共口径解析失败会被误报为本机 PostgreSQL 连接失败。
        command.append("--disable-metadata-db")
    normalized_indicator_codes = normalize_indicator_code_list(indicator_codes)
    if normalized_indicator_codes:
        command.extend(["--caliber-codes", ",".join(normalized_indicator_codes)])
    if config.datafactory_org_id:
        command.extend(["--datafactory-org-id", config.datafactory_org_id])
    if config.refresh_latest_scripts:
        command.append("--refresh-extract-logic")
    if config.never_refresh_source_sql:
        command.append("--never-refresh-source-sql")
    if not config.optimize_generated_sql:
        command.append("--disable-sql-performance-optimization")
    return command


def count_atomic_indicator_rows(atomic_input: Path, sheet_name: str = DEFAULT_ATOMIC_SQL_SHEET) -> int:
    try:
        from openpyxl import load_workbook
    except Exception:
        return 0
    try:
        workbook = load_workbook(atomic_input, read_only=True, data_only=True)
    except Exception:
        return 0
    try:
        worksheet = workbook[sheet_name] if sheet_name in workbook.sheetnames else workbook.active
        rows = worksheet.iter_rows(values_only=True)
        headers = [str(value or "").strip() for value in next(rows, [])]
        code_index = 0
        for candidate in ("原子指标代码", "指标代码", "口径代码"):
            if candidate in headers:
                code_index = headers.index(candidate)
                break
        count = 0
        for row in rows:
            values = list(row or [])
            code = str(values[code_index] or "").strip() if code_index < len(values) else ""
            if code:
                count += 1
        return count
    finally:
        workbook.close()


def atomic_indicator_codes(atomic_input: Path, sheet_name: str = DEFAULT_ATOMIC_SQL_SHEET) -> list[str]:
    try:
        from openpyxl import load_workbook
    except Exception:
        return []
    try:
        workbook = load_workbook(atomic_input, read_only=True, data_only=True)
    except Exception:
        return []
    try:
        worksheet = workbook[sheet_name] if sheet_name in workbook.sheetnames else workbook.active
        rows = worksheet.iter_rows(values_only=True)
        headers = [str(value or "").strip() for value in next(rows, [])]
        code_index = next(
            (headers.index(candidate) for candidate in ("原子指标代码", "指标代码", "口径代码") if candidate in headers),
            0,
        )
        return normalize_indicator_code_list(
            str(values[code_index] or "").strip()
            for row in rows
            for values in [list(row or [])]
            if code_index < len(values) and str(values[code_index] or "").strip()
        )
    finally:
        workbook.close()


def batch_generation_timeout(
    config_timeout: int,
    atomic_input: Path,
    sheet_name: str = DEFAULT_ATOMIC_SQL_SHEET,
    indicator_count_override: int | None = None,
) -> int:
    base_timeout = max(1, int(config_timeout or DEFAULT_SCRIPT_SOURCE_TIMEOUT))
    indicator_count = indicator_count_override if indicator_count_override is not None else count_atomic_indicator_rows(atomic_input, sheet_name)
    if indicator_count <= 0:
        return base_timeout
    estimated_timeout = (
        BATCH_GENERATION_TIMEOUT_OVERHEAD_SECONDS
        + indicator_count * BATCH_GENERATION_TIMEOUT_PER_INDICATOR_SECONDS
    )
    return max(base_timeout, estimated_timeout)


def single_indicator_generation_command(
    config: ScriptSourceConfig,
    runtime_root: Path,
    indicator_code: str,
    output_file: Path,
    metadata_config_path: Path | None = None,
) -> list[str]:
    script = runtime_root / "scripts" / "generate_sql_enhanced.py"
    if not script.exists():
        raise FileNotFoundError(f"内置四层脚本生成器不存在: {script}")
    command = [
        sys.executable,
        str(script),
        "--caliber-code",
        indicator_code,
        "--output",
        str(output_file),
        "--indicator-definition-source",
        config.indicator_definition_source,
        "--app-indicator-config",
        str(runtime_root / "config" / "dv_datasource.json"),
        "--source-sql-dir",
        config.source_sql_dir,
    ]
    if metadata_config_path:
        command.extend(["--metadata-db-config", str(metadata_config_path)])
    else:
        command.append("--disable-metadata-db")
    if config.datafactory_org_id:
        command.extend(["--datafactory-org-id", config.datafactory_org_id])
    if config.refresh_latest_scripts:
        command.append("--refresh-extract-logic")
    if config.never_refresh_source_sql:
        command.append("--never-refresh-source-sql")
    if not config.optimize_generated_sql:
        command.append("--disable-sql-performance-optimization")
    return command


def write_runtime_api_config(
    config: ScriptSourceConfig,
    runtime_root: Path,
    datasource_config_path: str | Path | None = None,
) -> Path | None:
    config_dir = runtime_root / "config"
    config_dir.mkdir(parents=True, exist_ok=True)
    bridge_path = config_dir / "bi_delivery.local.json"
    existing: dict[str, Any] = {}
    if bridge_path.exists():
        try:
            existing = json.loads(bridge_path.read_text(encoding="utf-8"))
        except Exception:
            existing = {}
    dv = dict(existing.get("dv") or {})
    bi_endpoint = build_bi_execute_query_endpoint(config.bi_host)
    if bi_endpoint:
        dv["endpoint"] = bi_endpoint
    if config.timeout:
        dv["timeout"] = config.timeout
    login = dict(dv.get("login") or {})
    if config.bi_username:
        login["username"] = config.bi_username
    if config.bi_password:
        login["password"] = config.bi_password
    if login:
        dv["login"] = login
    data_sources = dict(DEFAULT_DV_DATA_SOURCES)
    data_sources.update(dv.get("data_sources") or {})
    for datafactory_key in ("datafactory_new", "datafactory_old"):
        data_sources.pop(datafactory_key, None)
    dv["data_sources"] = data_sources
    database_dsids = dict(dv.get("database_dsids") or {})
    for datafactory_database in ("winning_datafactory_rc02", "winning_datafactory"):
        database_dsids.pop(datafactory_database, None)
    for database_name in data_sources.values():
        database_dsids.setdefault(database_name, "")
    dv["database_dsids"] = database_dsids
    existing["dv"] = dv
    bridge_path.write_text(json.dumps(existing, ensure_ascii=False, indent=2), encoding="utf-8")
    legacy_config = {
        "endpoint": dv.get("endpoint", ""),
        "token": dv.get("token", ""),
        "login": dv.get("login", {}),
        "data_source_field": dv.get("data_source_field", "dsId"),
        "sql_field": dv.get("sql_field", "sql"),
        "timeout": dv.get("timeout", config.timeout),
        "data_sources": dv.get("data_sources", {}),
        "database_dsids": dv.get("database_dsids", {}),
    }
    (config_dir / "dv_datasource.json").write_text(json.dumps(legacy_config, ensure_ascii=False, indent=2), encoding="utf-8")
    write_datafactory_old_job_config(config, config_dir, datasource_config_path=datasource_config_path)
    return bridge_path


def write_runtime_metadata_datasource_config(
    datasource_config_path: str | Path | None,
    runtime_root: Path,
    *,
    required: bool = True,
) -> Path | None:
    source_path = resolve_optional_project_path(datasource_config_path) or DEFAULT_DATASOURCE_CONFIG_PATH
    if not source_path.exists():
        if not required:
            return None
        raise RuntimeError(f"请先在数据源配置中维护 ODR 连接，配置文件不存在: {source_path}")
    datasource_config = load_datasource_config(source_path)
    odr_source = datasource_config.data_sources.get("odr")
    if odr_source is None:
        if not required:
            return None
        raise RuntimeError("请先在数据源配置中维护 ODR 连接")
    if not odr_source.enabled:
        if not required:
            return None
        raise RuntimeError("数据源配置中的 ODR 已禁用，无法查询指标相关信息")
    config_dir = runtime_root / "config"
    config_dir.mkdir(parents=True, exist_ok=True)
    metadata_config = {
        "metadata_source": "odr",
        "data_sources": {
            "odr": odr_source.to_dict(),
        },
    }
    target_path = config_dir / METADATA_DATASOURCE_FILENAME
    target_path.write_text(json.dumps(metadata_config, ensure_ascii=False, indent=2), encoding="utf-8")
    return target_path


def datafactory_db_config(datasource_config_path: str | Path | None) -> dict[str, Any]:
    source_path = resolve_optional_project_path(datasource_config_path) or DEFAULT_DATASOURCE_CONFIG_PATH
    if not source_path.exists():
        return {}
    datasource_config = load_datasource_config(source_path)
    source = datasource_config.data_sources.get(DATAFACTORY_KEY)
    if source is None or not source.enabled:
        return {}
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


def datafactory_api_request_timeout(config: ScriptSourceConfig) -> int:
    return max(1, min(int(config.timeout or DEFAULT_SCRIPT_SOURCE_TIMEOUT), DEFAULT_DATAFACTORY_API_REQUEST_TIMEOUT))


DATAFACTORY_NEW_LOGIC_MIN_VERSION = 2604


def datafactory_version_number(version: str) -> int:
    """把 V2612 / 2612 这类平台版本转成可比较的数字，无法解析时按 0 处理。"""
    match = re.match(r"^[Vv]?(\d+)", str(version or "").strip())
    return int(match.group(1)) if match else 0


def datafactory_uses_new_logic(version: str) -> bool:
    """DF 版本 >= V2604 使用 etl_job/etl_task + /dataintegration 新逻辑。"""
    return datafactory_version_number(version) >= DATAFACTORY_NEW_LOGIC_MIN_VERSION


def write_datafactory_old_job_config(
    config: ScriptSourceConfig,
    config_dir: Path,
    datasource_config_path: str | Path | None = None,
) -> Path | None:
    base_url = normalize_system_base_url(config.df_host)
    if not any((base_url, config.df_username, config.df_password)):
        return None
    org_id = config.datafactory_org_id or "1"
    df_config = {
        "df_version": config.df_version,
        "db": datafactory_db_config(datasource_config_path),
        "api": {
            "base_url": base_url,
            "login": {
                "username": config.df_username,
                "password": config.df_password,
                "login_page": "/webui-datafactory/login/",
            },
            "accept_system_org": org_id,
            "timeout": config.timeout,
            "login_timeout": datafactory_api_request_timeout(config),
            "request_timeout": datafactory_api_request_timeout(config),
        },
        "job": {
            "org_id": org_id,
            "org_name": config.datafactory_org_name,
        },
    }
    path = config_dir / "datafactory_old_job.json"
    path.write_text(json.dumps(df_config, ensure_ascii=False, indent=2), encoding="utf-8")
    return path


def script_api_config_candidates(config: ScriptSourceConfig) -> list[tuple[str, ScriptSourceConfig]]:
    systems = (
        ("运营决策", config.bi_host, config.bi_username, config.bi_password),
        ("质量指标", config.quality_host, config.quality_username, config.quality_password),
        ("绩效考核", config.performance_host, config.performance_username, config.performance_password),
    )
    return [
        (label, replace(config, bi_host=host, bi_username=username, bi_password=password))
        for label, host, username, password in systems
        if host and username and password
    ]


def ensure_script_source_ready(config: ScriptSourceConfig) -> ScriptSourceConfig:
    candidates = script_api_config_candidates(config)
    if not candidates:
        raise RuntimeError(
            "请先在脚本来源至少完整维护运营决策、质量指标或绩效考核其中一个系统的IP/地址、账号、密码，"
            "用于获取 ADS/DWS/DIM 抽取脚本和指标定义"
        )
    return candidates[0][1]


def resolve_available_script_source(
    config: ScriptSourceConfig,
    login_func: Callable[..., Any] | None = None,
) -> tuple[str, ScriptSourceConfig]:
    candidates = script_api_config_candidates(config)
    if not candidates:
        ensure_script_source_ready(config)
    if login_func is None:
        from app.script_runtime.scripts.execute_query import request_login_token

        login_func = request_login_token
    errors = []
    for label, candidate in candidates:
        try:
            login_func(
                build_bi_execute_query_endpoint(candidate.bi_host),
                {
                    "username": candidate.bi_username,
                    "password": candidate.bi_password,
                    "loginType": "3",
                },
                timeout=candidate.timeout,
            )
            return label, candidate
        except Exception as exc:
            errors.append(f"{label}: {exc}")
    raise RuntimeError("运营决策、质量指标、绩效考核均不可用：" + "；".join(errors))


def build_runner_env(config: ScriptSourceConfig) -> dict[str, str]:
    env = os.environ.copy()
    env["PYTHONIOENCODING"] = "utf-8"
    env["PYTHONUNBUFFERED"] = "1"
    env.setdefault("PYTHONUTF8", "1")
    # 2612 及以后版本按 app_indicator.indicator_type 判定指标类型；
    # 生成器脚本读取该变量以选择类型字段。
    env["METRICS_QUALITY_VERSION"] = config.quality_version
    return env


def run_command(command: list[str], cwd: str, timeout: int, env: dict[str, str]):
    return subprocess.run(
        command,
        cwd=cwd,
        timeout=timeout,
        env=env,
        text=True,
        encoding="utf-8",
        errors="replace",
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        check=False,
    )


def terminate_process_tree(process: subprocess.Popen) -> None:
    if process.poll() is not None:
        return
    try:
        if os.name != "nt":
            os.killpg(process.pid, signal.SIGTERM)
        else:
            process.terminate()
    except Exception:
        process.terminate()
    try:
        process.wait(timeout=1)
        return
    except subprocess.TimeoutExpired:
        pass
    try:
        if os.name != "nt":
            os.killpg(process.pid, signal.SIGKILL)
        else:
            process.kill()
    except Exception:
        process.kill()
    process.wait(timeout=1)


def subprocess_group_kwargs() -> dict[str, Any]:
    if os.name == "nt":
        creationflags = getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0)
        return {"creationflags": creationflags} if creationflags else {}
    return {"start_new_session": True}


def run_command_stream(
    command: list[str],
    cwd: str,
    timeout: int,
    env: dict[str, str],
    output_callback: Callable[[str], None] | None = None,
    cancel_callback: Callable[[], bool] | None = None,
):
    process = subprocess.Popen(
        command,
        cwd=cwd,
        env=env,
        text=True,
        encoding="utf-8",
        errors="replace",
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        bufsize=1,
        **subprocess_group_kwargs(),
    )
    stdout_lines: list[str] = []
    stderr_lines: list[str] = []

    def read_stream(stream, sink: list[str]) -> None:
        if stream is None:
            return
        for line in iter(stream.readline, ""):
            sink.append(line)
            if output_callback:
                output_callback(line.rstrip("\r\n"))
        stream.close()

    stdout_thread = threading.Thread(target=read_stream, args=(process.stdout, stdout_lines), daemon=True)
    stderr_thread = threading.Thread(target=read_stream, args=(process.stderr, stderr_lines), daemon=True)
    stdout_thread.start()
    stderr_thread.start()
    deadline = time.monotonic() + timeout if timeout else None
    while True:
        if cancel_callback and cancel_callback():
            terminate_process_tree(process)
            stdout_thread.join(timeout=1)
            stderr_thread.join(timeout=1)
            raise ScriptGenerationCancelled("用户取消")
        wait_timeout = 0.2
        if deadline is not None:
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                terminate_process_tree(process)
                stdout_thread.join(timeout=1)
                stderr_thread.join(timeout=1)
                raise subprocess.TimeoutExpired(command, timeout)
            wait_timeout = min(wait_timeout, remaining)
        try:
            returncode = process.wait(timeout=wait_timeout)
            break
        except subprocess.TimeoutExpired:
            continue
    stdout_thread.join(timeout=1)
    stderr_thread.join(timeout=1)
    return subprocess.CompletedProcess(command, returncode, "".join(stdout_lines), "".join(stderr_lines))


def runner_accepts_argument(runner: Callable[..., Any], argument_name: str) -> bool:
    try:
        signature = inspect.signature(runner)
    except (TypeError, ValueError):
        return True
    return argument_name in signature.parameters or any(
        param.kind == inspect.Parameter.VAR_KEYWORD for param in signature.parameters.values()
    )


def runner_accepts_output_callback(runner: Callable[..., Any]) -> bool:
    return runner_accepts_argument(runner, "output_callback")


def execute_generator_command(
    runner: Callable[..., Any] | None,
    command: list[str],
    cwd: str,
    timeout: int,
    env: dict[str, str],
    output_callback: Callable[[str], None] | None = None,
    cancel_callback: Callable[[], bool] | None = None,
):
    if runner is None:
        return run_command_stream(
            command=command,
            cwd=cwd,
            timeout=timeout,
            env=env,
            output_callback=output_callback,
            cancel_callback=cancel_callback,
        )
    kwargs = {"command": command, "cwd": cwd, "timeout": timeout, "env": env}
    if output_callback and runner_accepts_output_callback(runner):
        kwargs["output_callback"] = output_callback
    if cancel_callback and runner_accepts_argument(runner, "cancel_callback"):
        kwargs["cancel_callback"] = cancel_callback
    return runner(**kwargs)


def result_error(completed) -> str:
    stdout = str(getattr(completed, "stdout", "") or "").strip()
    stderr = str(getattr(completed, "stderr", "") or "").strip()
    parts = [part for part in (stderr, stdout) if part]
    message = "\n".join(parts)
    return message[-4000:] if message else "生成器执行失败，但未返回错误输出"


def write_completed_output(run_root: Path, completed) -> None:
    stdout = str(getattr(completed, "stdout", "") or "")
    stderr = str(getattr(completed, "stderr", "") or "")
    if stdout:
        (run_root / "generator_stdout.log").write_text(stdout, encoding="utf-8")
    if stderr:
        (run_root / "generator_stderr.log").write_text(stderr, encoding="utf-8")


def prepare_script_runtime(work_root: Path, source_root: str | Path | None = None, project_root: str | Path | None = None) -> Path:
    source = resolve_project_path(source_root, project_root) if source_root else embedded_script_runtime_source()
    if not source.exists():
        raise FileNotFoundError(f"内置四层脚本生成运行时不存在: {source}")
    runtime_root = work_root / SCRIPT_RUNTIME_DIR_NAME
    if runtime_root.exists():
        shutil.rmtree(runtime_root)
    shutil.copytree(source, runtime_root)
    return runtime_root


def normalize_generation_task_name(value: str | None, default: str = SCRIPT_GENERATION_BATCH_TASK_NAME) -> str:
    text = re.sub(r"[^A-Za-z0-9_-]+", "_", str(value or "").strip()).strip("_")
    return text[:48] or default


def script_generation_work_root(output_root: str | Path, task_name: str | None = None, project_root: str | Path | None = None) -> Path:
    return resolve_project_path(output_root, project_root) / SCRIPT_GENERATION_DIR_NAME / normalize_generation_task_name(task_name)


def normalize_indicator_code_list(value) -> list[str]:
    if isinstance(value, str):
        raw_codes = [item.strip() for item in value.split(",")]
    elif isinstance(value, (list, tuple, set)):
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


def filtered_atomic_sql_input(
    atomic_input: Path,
    run_root: Path,
    indicator_codes: list[str],
    sheet_name: str = DEFAULT_ATOMIC_SQL_SHEET,
) -> Path:
    codes = normalize_indicator_code_list(indicator_codes)
    if not codes:
        return atomic_input
    try:
        from openpyxl import load_workbook
    except Exception as exc:
        raise RuntimeError("当前页批量生成需要 openpyxl 过滤原子指标清单") from exc

    filtered_input = run_root / "current_page_atomic_input.xlsx"
    shutil.copy2(atomic_input, filtered_input)
    try:
        workbook = load_workbook(filtered_input)
    except Exception as exc:
        raise RuntimeError(f"无法读取原子指标输入文件，不能按当前页过滤: {atomic_input}") from exc

    try:
        worksheet = workbook[sheet_name] if sheet_name in workbook.sheetnames else workbook.active
        headers = [str(cell.value or "").strip() for cell in worksheet[1]]
        code_index = 0
        for candidate in ("指标id（caliber_code）", "caliber_code", "指标id", "原子指标代码", "指标代码", "口径代码"):
            if candidate in headers:
                code_index = headers.index(candidate) + 1
                break
        if not code_index:
            raise RuntimeError(f"{atomic_input} 缺少指标代码列，不能按当前页过滤")
        requested = set(codes)
        for row_index in range(worksheet.max_row, 1, -1):
            code = str(worksheet.cell(row_index, code_index).value or "").strip()
            if code not in requested:
                worksheet.delete_rows(row_index)
        workbook.save(filtered_input)
    finally:
        workbook.close()
    return filtered_input


def copy_delivery_outputs(runtime_root: Path, folder_name: str, target_folder: Path) -> list[str]:
    copied: list[str] = []
    source_dirs = [
        runtime_root / "output" / folder_name,
        runtime_root / "output" / normalize_folder_name(folder_name),
    ]
    seen_dirs = set()
    copies: list[tuple[Path, Path]] = []
    for source_dir in source_dirs:
        if source_dir in seen_dirs or not source_dir.exists() or not source_dir.is_dir():
            continue
        seen_dirs.add(source_dir)
        for suffix in DELIVERY_SUFFIXES:
            matches = sorted(source_dir.glob(f"*{suffix}"), key=lambda path: path.stat().st_mtime, reverse=True)
            if not matches:
                continue
            source = matches[0]
            copies.append((source, target_folder / source.name))
    if copies:
        with WriteGuard([target_folder]).transaction([target for _source, target in copies], label="copy-delivery-outputs"):
            for source, target in copies:
                shutil.copy2(source, target)
                copied.append(str(target))
    return copied


def normalize_folder_name(value: str) -> str:
    text = str(value or "").strip()
    text = re.sub(r"（\s*(\d{4})\s*年版\s*）", r"_\1版", text)
    text = re.sub(r"\(\s*(\d{4})\s*年版\s*\)", r"_\1版", text)
    text = re.sub(r"[（）()]", "_", text)
    text = re.sub(r'[\\/:*?"<>|\s]+', "_", text).strip("_")
    text = re.sub(r"_+", "_", text).strip("_")
    return text.replace("_-", "-").replace("-_", "-") or "未命名画布"


def parse_layer_markdown(path: Path) -> dict[str, Any]:
    text = path.read_text(encoding="utf-8")
    code = path.name.replace("_four_end_sql.md", "")
    code_match = re.search(r"口径代码：\s*([^\n\r]+)", text)
    name_match = re.search(r"指标名称：\s*([^\n\r]+)", text)
    if code_match:
        code = code_match.group(1).strip()
    name = name_match.group(1).strip() if name_match else ""
    layers: dict[str, str] = {}
    for index, layer in enumerate(LAYER_NAMES):
        pattern = rf"-- ===== {layer} 层计算 SQL ====="
        start = text.find(pattern)
        if start < 0:
            layers[layer] = ""
            continue
        content_start = start + len(pattern)
        next_starts = [
            text.find(rf"-- ===== {next_layer} 层计算 SQL =====", content_start)
            for next_layer in LAYER_NAMES[index + 1 :]
        ]
        next_starts = [item for item in next_starts if item >= 0]
        end = min(next_starts) if next_starts else len(text)
        layers[layer] = text[content_start:end].strip()
    return {"code": code, "name": name, "layers": layers, "path": str(path)}


def read_generation_status_rows(status_workbook_path: Path | None) -> dict[str, dict[str, str]]:
    if not status_workbook_path or not status_workbook_path.exists():
        return {}
    try:
        from openpyxl import load_workbook
    except Exception:
        return {}
    try:
        workbook = load_workbook(status_workbook_path, read_only=True, data_only=True)
    except Exception:
        return {}
    rows: dict[str, dict[str, str]] = {}
    for sheet in workbook.worksheets:
        values = list(sheet.iter_rows(values_only=True))
        if not values:
            continue
        headers = [str(value or "").strip() for value in values[0]]
        if "指标代码" not in headers:
            continue
        for raw_row in values[1:]:
            row = {header: str(value or "").strip() for header, value in zip(headers, raw_row) if header}
            code = row.get("指标代码", "")
            if code:
                rows[code] = row
    return rows


def find_detail_csv(target_folder: Path) -> Path:
    matches = sorted(target_folder.glob("*_指标四层脚本明细.csv"))
    if not matches:
        raise FileNotFoundError(f"{target_folder.name} 下未找到 *_指标四层脚本明细.csv")
    return matches[0]


def find_summary_markdown(target_folder: Path, folder_name: str) -> Path:
    matches = sorted(target_folder.glob("*_四层脚本汇总.md"))
    if matches:
        return matches[0]
    return target_folder / f"{folder_name}_四层脚本汇总.md"


def generation_layer_errors(completed) -> dict[str, str]:
    text = "\n".join(
        part
        for part in (
            str(getattr(completed, "stdout", "") or ""),
            str(getattr(completed, "stderr", "") or ""),
        )
        if part
    )
    errors: dict[str, str] = {}
    for line in text.splitlines():
        match = re.search(r"\b(ADS|DWS|HDW|ODS)\s*层\s*SQL\s*生成失败[:：]\s*(.+)", line)
        if match:
            errors[match.group(1)] = match.group(2).strip()
    return errors


def generation_layer_skips(completed) -> dict[str, str]:
    text = "\n".join(
        part
        for part in (
            str(getattr(completed, "stdout", "") or ""),
            str(getattr(completed, "stderr", "") or ""),
        )
        if part
    )
    skips: dict[str, str] = {}
    for line in text.splitlines():
        match = re.search(r"\b(ADS|DWS|HDW|ODS)\s*层\s*SQL\s*无需生成[:：]\s*(.+)", line)
        if match:
            skips[match.group(1)] = match.group(2).strip() or CONSTANT_NO_GENERATION_TEXT
    return skips


def read_detail_rows(detail_path: Path) -> tuple[list[str], list[dict[str, str]]]:
    with detail_path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        columns = list(reader.fieldnames or [])
        rows = [{column: row.get(column, "") for column in columns} for row in reader]
    for column in DETAIL_COLUMNS:
        if column not in columns:
            columns.append(column)
            for row in rows:
                row[column] = ""
    return columns, rows


def write_detail_rows(detail_path: Path, columns: list[str], rows: list[dict[str, str]]) -> None:
    with detail_path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=columns)
        writer.writeheader()
        for row in rows:
            writer.writerow({column: row.get(column, "") for column in columns})


def update_detail_csv_from_markdown(
    folder_name: str,
    target_folder: Path,
    indicator_code: str,
    markdown_path: Path,
    completed,
) -> tuple[Path, Path, list[dict[str, str]]]:
    detail_path = find_detail_csv(target_folder)
    columns, rows = read_detail_rows(detail_path)
    parsed = parse_layer_markdown(markdown_path)
    errors = generation_layer_errors(completed)
    skips = generation_layer_skips(completed)
    target_rows = [
        row
        for row in rows
        if str(row.get("原子指标代码") or "").strip() == indicator_code
    ]
    if not target_rows:
        new_row = {column: "" for column in columns}
        new_row["原子指标代码"] = indicator_code
        rows.append(new_row)
        target_rows = [new_row]

    for row in target_rows:
        if parsed.get("name"):
            row["原子指标名称"] = parsed["name"]
        if not row.get("画布名称"):
            row["画布名称"] = folder_name
        if not row.get("指标类型"):
            row["指标类型"] = "原子指标"
        if skips and all(skips.get(layer) == "补录指标，无需生成" for layer in LAYER_NAMES):
            row["是否补录类"] = "是"
        row["脚本文件"] = str(markdown_path)
        for layer in LAYER_NAMES:
            sql = str(parsed.get("layers", {}).get(layer) or "").strip()
            row[f"{layer}脚本信息"] = sql
            if sql:
                row[f"{layer}状态"] = "已生成"
            elif layer in skips:
                row[f"{layer}状态"] = skips[layer]
            else:
                row[f"{layer}状态"] = "未生成"
        messages = []
        messages.extend(f"{layer}: {message}" for layer, message in errors.items())
        messages.extend(f"{layer}: {message}" for layer, message in skips.items())
        row["错误信息"] = "; ".join(messages)
    summary_path = find_summary_markdown(target_folder, folder_name)
    with WriteGuard([target_folder]).transaction([detail_path, summary_path], label="update-detail-csv"):
        write_detail_rows(detail_path, columns, rows)
        summary_path = rewrite_summary_markdown_from_detail(detail_path, target_folder, folder_name)
    return detail_path, summary_path, rows


def summarize_detail_layer_status(row: dict[str, str]) -> str:
    return "，".join(f"{layer}={row.get(f'{layer}状态') or '未生成'}" for layer in LAYER_NAMES)


def rewrite_summary_markdown_from_detail(detail_path: Path, target_folder: Path, folder_name: str) -> Path:
    _columns, rows = read_detail_rows(detail_path)
    first = rows[0] if rows else {}
    summary_path = find_summary_markdown(target_folder, folder_name)
    full_generated_count = sum(
        1
        for row in rows
        if all((row.get(f"{layer}状态") or "") == "已生成" for layer in LAYER_NAMES)
    )
    lines = [
        f"# {folder_name} 四层脚本汇总",
        "",
        f"- 画布名称：{first.get('画布名称') or folder_name}",
        f"- screen_id：{first.get('screen_id', '')}",
        f"- 画布 ID：{first.get('画布ID', '')}",
        f"- 可生成口径数量（原子/派生）：{len(rows)}",
        f"- 四层全部生成指标数量：{full_generated_count}",
        f"- 生成时间：{time.strftime('%Y-%m-%d %H:%M:%S')}",
        "",
    ]
    for row in rows:
        code = str(row.get("原子指标代码") or "").strip()
        if not code:
            continue
        name = str(row.get("原子指标名称") or "").strip()
        lines.extend(
            [
                f"## {code} {name}".rstrip(),
                "",
                f"- 是否补录类：{row.get('是否补录类', '')}",
                f"- 指标类型：{row.get('指标类型', '')}",
                f"- fact_table：{row.get('事实表', '')}",
                f"- fact_measure：{row.get('度量值', '')}",
                f"- 状态：{summarize_detail_layer_status(row)}",
                "",
            ]
        )
        for layer, title in (
            ("ADS", "ADS 层计算脚本"),
            ("DWS", "DWS 层计算脚本"),
            ("HDW", "HDW 层计算脚本"),
            ("ODS", "ODS 层计算脚本"),
        ):
            sql = str(row.get(f"{layer}脚本信息") or "").strip()
            if not sql:
                continue
            lines.extend([f"### {title}", "", "```sql", sql.rstrip(), "```", ""])
        error = str(row.get("错误信息") or "").strip()
        if error:
            lines.extend(["### 未生成说明", "", error, ""])
    summary_path.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")
    return summary_path


def update_delivery_workbook_from_detail(target_folder: Path, indicator_code: str, rows: list[dict[str, str]]) -> Path | None:
    matches = sorted(target_folder.glob("*_交付清单.xlsx"))
    if not matches:
        return None
    workbook_path = matches[0]
    row = next((item for item in rows if str(item.get("原子指标代码") or "").strip() == indicator_code), None)
    if not row:
        return None
    try:
        from openpyxl import load_workbook
    except Exception:
        return None
    try:
        workbook = load_workbook(workbook_path)
    except Exception:
        return None

    changed = False

    def ensure_sheet_column(sheet, header: str, after_header: str) -> None:
        """旧交付清单没有“指标类型”列时，在指定列后补一列。"""
        nonlocal changed
        headers = {str(cell.value or ""): index for index, cell in enumerate(sheet[1], 1)}
        if header in headers:
            return
        after_index = headers.get(after_header)
        if not after_index:
            return
        sheet.insert_cols(after_index + 1)
        sheet.cell(1, after_index + 1).value = header
        changed = True

    def update_sheet(sheet_name: str, code_column: str, mapping: dict[str, str]) -> None:
        nonlocal changed
        if sheet_name not in workbook.sheetnames:
            return
        sheet = workbook[sheet_name]
        headers = {str(cell.value or ""): index for index, cell in enumerate(sheet[1], 1)}
        code_index = headers.get(code_column)
        if not code_index:
            return
        for row_index in range(2, sheet.max_row + 1):
            if str(sheet.cell(row_index, code_index).value or "").strip() != indicator_code:
                continue
            for column, value in mapping.items():
                column_index = headers.get(column)
                if column_index:
                    sheet.cell(row_index, column_index).value = value
                    changed = True

    if "四端脚本生成状态" in workbook.sheetnames:
        ensure_sheet_column(workbook["四端脚本生成状态"], "指标类型", "是否补录类")
    update_sheet(
        "四端脚本生成状态",
        "指标代码",
        {
            "指标名称": row.get("原子指标名称", ""),
            "是否补录类": row.get("是否补录类", ""),
            "指标类型": row.get("指标类型", ""),
            "输出文件": row.get("脚本文件", ""),
            "ADS": row.get("ADS状态", ""),
            "DWS": row.get("DWS状态", ""),
            "HDW": row.get("HDW状态", ""),
            "ODS": row.get("ODS状态", ""),
            "错误信息": row.get("错误信息", ""),
        },
    )
    update_sheet(
        "原子指标清单",
        "指标id（caliber_code）",
        {
            "指标名称（caliber_name）": row.get("原子指标名称", ""),
            "是否补录类": row.get("是否补录类", ""),
            "指标类型": row.get("指标类型", ""),
            "ADS层计算脚本": row.get("ADS脚本信息", ""),
            "DWS层计算脚本": row.get("DWS脚本信息", ""),
            "HDW层计算脚本": row.get("HDW脚本信息", ""),
            "ODS层计算脚本": row.get("ODS脚本信息", ""),
            "错误信息": row.get("错误信息", ""),
        },
    )
    if changed:
        workbook.save(workbook_path)
        return workbook_path
    return None


def build_detail_csv_from_markdown_outputs(
    folder_name: str,
    output_dir: Path,
    target_folder: Path,
    status_workbook_path: Path | None = None,
) -> Path | None:
    markdown_files = sorted(output_dir.glob("*_four_end_sql.md"))
    if not markdown_files:
        return None
    status_rows = read_generation_status_rows(status_workbook_path or output_dir.parent / "四端脚本生成状态.xlsx")
    detail_path = target_folder / f"{folder_name}_指标四层脚本明细.csv"
    with WriteGuard([target_folder]).transaction([detail_path], label="build-detail-csv"):
        with detail_path.open("w", encoding="utf-8-sig", newline="") as handle:
            writer = csv.DictWriter(handle, fieldnames=DETAIL_COLUMNS)
            writer.writeheader()
            for markdown_file in markdown_files:
                parsed = parse_layer_markdown(markdown_file)
                status_row = status_rows.get(parsed["code"], {})
                row = {
                    "画布名称": folder_name,
                    "原子指标代码": parsed["code"],
                    "原子指标名称": status_row.get("指标名称") or parsed["name"],
                    "是否补录类": status_row.get("是否补录类", ""),
                    "指标类型": status_row.get("指标类型") or "原子指标",
                    "脚本文件": str(markdown_file),
                    "错误信息": status_row.get("错误信息", ""),
                }
                for layer in LAYER_NAMES:
                    sql = parsed["layers"].get(layer, "")
                    row[f"{layer}状态"] = status_row.get(layer) or ("已生成" if sql else "未生成")
                    row[f"{layer}脚本信息"] = sql
                writer.writerow({column: row.get(column, "") for column in DETAIL_COLUMNS})
    return detail_path


def merge_batch_markdown_outputs_into_detail(
    folder_name: str,
    output_dir: Path,
    target_folder: Path,
    indicator_codes: list[str],
    status_workbook_path: Path | None = None,
) -> list[str]:
    codes = normalize_indicator_code_list(indicator_codes)
    markdown_files = sorted(output_dir.glob("*_four_end_sql.md"))
    parsed_by_code = {}
    for markdown_file in markdown_files:
        parsed = parse_layer_markdown(markdown_file)
        parsed_by_code[str(parsed.get("code") or "").strip()] = parsed

    detail_path = find_detail_csv(target_folder)
    columns, rows = read_detail_rows(detail_path)
    status_rows = read_generation_status_rows(status_workbook_path or output_dir.parent / "四端脚本生成状态.xlsx")
    copied_files: list[str] = []
    seen_files = set()

    def add_copied(path: Path | None) -> None:
        if not path:
            return
        text = str(path)
        if text in seen_files:
            return
        seen_files.add(text)
        copied_files.append(text)

    for code in codes:
        target_rows = [row for row in rows if str(row.get("原子指标代码") or "").strip() == code]
        if not target_rows:
            new_row = {column: "" for column in columns}
            new_row["原子指标代码"] = code
            rows.append(new_row)
            target_rows = [new_row]

        parsed = parsed_by_code.get(code) or {"code": code, "name": "", "layers": {}, "path": ""}
        status_row = status_rows.get(code, {})
        for row in target_rows:
            if parsed.get("name") or status_row.get("指标名称"):
                row["原子指标名称"] = status_row.get("指标名称") or parsed.get("name", "")
            if not row.get("画布名称"):
                row["画布名称"] = folder_name
            status_type = str(status_row.get("指标类型") or "").strip()
            row["指标类型"] = status_type or row.get("指标类型") or "原子指标"
            if parsed.get("path"):
                row["脚本文件"] = str(parsed["path"])
            row["错误信息"] = status_row.get("错误信息", "")
            for layer in LAYER_NAMES:
                sql = str((parsed.get("layers") or {}).get(layer) or "").strip()
                row[f"{layer}脚本信息"] = sql
                row[f"{layer}状态"] = status_row.get(layer) or ("已生成" if sql else "未生成")

    # 旧明细可能保留未展开的复合指标行；复合指标不属于原子/派生清单，避免 UI 显示“待校验”。
    rows = [
        row
        for row in rows
        if not (
            str(row.get("指标类型") or "").strip() == "复合指标"
            and not str(row.get("脚本文件") or "").strip()
        )
    ]

    summary_path = find_summary_markdown(target_folder, folder_name)
    workbook_matches = sorted(target_folder.glob("*_交付清单.xlsx"))
    targets = [detail_path, summary_path] + ([workbook_matches[0]] if workbook_matches else [])
    with WriteGuard([target_folder]).transaction(targets, label="generation-batch"):
        write_detail_rows(detail_path, columns, rows)
        add_copied(detail_path)
        add_copied(rewrite_summary_markdown_from_detail(detail_path, target_folder, folder_name))
        for code in codes:
            add_copied(update_delivery_workbook_from_detail(target_folder, code, rows))
    return copied_files


def run_layer_sql_generation(
    folder_name: str,
    input_root: str | Path,
    output_root: str | Path,
    config_path: str | Path | None = None,
    datasource_config_path: str | Path | None = None,
    runner: Callable[..., Any] | None = None,
    script_runtime_source: str | Path | None = None,
    indicator_code: str | None = None,
    indicator_codes: list[str] | None = None,
    output_callback: Callable[[str], None] | None = None,
    cancel_callback: Callable[[], bool] | None = None,
    project_root: str | Path | None = None,
) -> dict[str, Any]:
    project_root_path = normalize_project_root(project_root)
    input_root = resolve_project_path(input_root, project_root_path)
    output_root = resolve_project_path(output_root, project_root_path)
    config_path = resolve_optional_project_path(config_path, project_root_path)
    datasource_config_path = resolve_optional_project_path(datasource_config_path, project_root_path)
    script_runtime_source = resolve_optional_project_path(script_runtime_source, project_root_path)
    folder = resolve_input_folder(input_root, folder_name, project_root=project_root_path)
    indicator_code = str(indicator_code or "").strip()
    normalized_indicator_codes = normalize_indicator_code_list(indicator_codes)
    if indicator_code:
        return run_single_layer_sql_generation(
            folder_name,
            folder,
            output_root=output_root,
            config_path=config_path,
            datasource_config_path=datasource_config_path,
            runner=runner,
            script_runtime_source=script_runtime_source,
            indicator_code=indicator_code,
            output_callback=output_callback,
            cancel_callback=cancel_callback,
            project_root=project_root_path,
        )
    atomic_input = select_atomic_sql_input(folder)
    config = load_script_source_config(config_path, project_root=project_root_path)
    if runner is None:
        source_label, config = resolve_available_script_source(config)
        if output_callback:
            output_callback(f"✅ 四层脚本接口使用{source_label}系统")
    else:
        config = ensure_script_source_ready(config)

    try:
        detail_codes = detail_atomic_indicator_codes(folder)
        has_existing_detail = True
    except FileNotFoundError:
        detail_codes = []
        has_existing_detail = False
    generation_codes = normalized_indicator_codes or detail_codes or atomic_indicator_codes(
        atomic_input,
        sheet_name=config.atomic_sql_sheet,
    )
    if has_existing_detail and not generation_codes:
        raise ValueError(f"{folder_name} 未找到可生成的原子指标")

    task_name = "page" if normalized_indicator_codes else SCRIPT_GENERATION_BATCH_TASK_NAME
    run_root = script_generation_work_root(output_root, task_name, project_root=project_root_path)
    run_output_dir = run_root / SCRIPT_GENERATION_SQL_DIR_NAME
    summary_output = run_root / "四端脚本生成状态.xlsx"
    run_output_dir.mkdir(parents=True, exist_ok=True)
    command_atomic_input = filtered_atomic_sql_input(
        atomic_input,
        run_root,
        generation_codes,
        sheet_name=config.atomic_sql_sheet,
    )
    runtime_root = prepare_script_runtime(run_root, source_root=script_runtime_source, project_root=project_root_path)
    write_runtime_api_config(config, runtime_root, datasource_config_path=datasource_config_path)
    metadata_config_path = write_runtime_metadata_datasource_config(
        datasource_config_path,
        runtime_root,
        required=config.indicator_definition_source == "db",
    )
    command = generation_command(
        config,
        runtime_root,
        command_atomic_input,
        run_output_dir,
        summary_output,
        metadata_config_path,
        indicator_codes=generation_codes,
    )
    completed = execute_generator_command(
        runner,
        command=command,
        cwd=str(runtime_root),
        timeout=batch_generation_timeout(
            config.timeout,
            command_atomic_input,
            config.atomic_sql_sheet,
            indicator_count_override=len(generation_codes) if generation_codes else None,
        ),
        env=build_runner_env(config),
        output_callback=output_callback,
        cancel_callback=cancel_callback,
    )
    write_completed_output(run_root, completed)
    if int(getattr(completed, "returncode", 0) or 0) != 0:
        raise RuntimeError(result_error(completed))

    if has_existing_detail:
        copied_files = merge_batch_markdown_outputs_into_detail(
            folder_name,
            run_output_dir,
            folder,
            generation_codes,
            summary_output,
        )
    else:
        copied_files = copy_delivery_outputs(runtime_root, folder_name, folder)
    if not any(path.endswith("_指标四层脚本明细.csv") for path in copied_files):
        detail_path = build_detail_csv_from_markdown_outputs(folder_name, run_output_dir, folder, summary_output)
        if detail_path:
            copied_files.append(str(detail_path))
    if not any(path.endswith("_指标四层脚本明细.csv") for path in copied_files):
        generator_output = result_error(completed)
        raise RuntimeError(
            "四层脚本生成已执行，但未生成 *_指标四层脚本明细.csv。"
            f"生成器输出: {generator_output}。"
            f"请查看生成输出目录: {run_output_dir}"
        )
    return {
        "operation": "script_generation",
        "folder_name": folder_name,
        "input_file": str(atomic_input),
        "output_dir": str(run_output_dir),
        "summary_output": str(summary_output),
        "script_runtime": str(runtime_root),
        "copied_files": copied_files,
        "message": f"已生成并回填 {len(copied_files)} 个文件",
        **(
            {
                "indicator_codes": generation_codes,
                "indicator_count": len(generation_codes),
            }
            if generation_codes
            else {}
        ),
    }


def detail_atomic_indicator_codes(folder: Path) -> list[str]:
    detail_path = find_detail_csv(folder)
    _columns, rows = read_detail_rows(detail_path)
    return list(
        dict.fromkeys(
            str(row.get("原子指标代码") or "").strip()
            for row in rows
            if str(row.get("原子指标代码") or "").strip()
        )
    )


def run_sequential_layer_sql_generation(
    folder_name: str,
    folder: Path,
    output_root: str | Path,
    config_path: str | Path | None,
    datasource_config_path: str | Path | None,
    script_runtime_source: str | Path | None,
    indicator_codes: list[str] | None = None,
    output_callback: Callable[[str], None] | None = None,
    cancel_callback: Callable[[], bool] | None = None,
    project_root: str | Path | None = None,
) -> dict[str, Any]:
    requested_codes = normalize_indicator_code_list(indicator_codes)
    codes = requested_codes or detail_atomic_indicator_codes(folder)
    if not codes:
        raise ValueError(f"{folder_name} 未找到可生成的原子指标")

    copied_files: list[str] = []
    copied_seen: set[str] = set()
    failures: list[dict[str, str]] = []
    completed_codes: list[str] = []
    total = len(codes)
    for index, code in enumerate(codes, 1):
        if cancel_callback and cancel_callback():
            raise ScriptGenerationCancelled("用户取消")
        if output_callback:
            output_callback(f"[{index}/{total}] 独立生成并回填原子指标：{code}")
        try:
            result = run_single_layer_sql_generation(
                folder_name,
                folder,
                output_root=output_root,
                config_path=config_path,
                datasource_config_path=datasource_config_path,
                runner=None,
                script_runtime_source=script_runtime_source,
                indicator_code=code,
                output_callback=output_callback,
                cancel_callback=cancel_callback,
                project_root=project_root,
            )
        except ScriptGenerationCancelled:
            raise
        except Exception as exc:
            error = str(exc).strip() or exc.__class__.__name__
            failures.append({"indicator_code": code, "error": error})
            if output_callback:
                output_callback(f"⚠️ [{index}/{total}] 原子指标 {code} 生成失败，继续下一个：{error}")
            continue
        completed_codes.append(code)
        for path in result.get("copied_files") or []:
            if path not in copied_seen:
                copied_seen.add(path)
                copied_files.append(path)
        if output_callback:
            output_callback(f"✅ [{index}/{total}] 原子指标 {code} 已生成并回填")

    if not completed_codes:
        details = "; ".join(f"{item['indicator_code']}: {item['error']}" for item in failures)
        raise RuntimeError(f"当前画布所有原子指标均生成失败：{details}")
    failed_count = len(failures)
    message = f"已逐个生成并回填 {len(completed_codes)}/{total} 个原子指标"
    if failed_count:
        message += f"，{failed_count} 个失败"
    return {
        "operation": "page_script_generation" if requested_codes else "script_generation",
        "folder_name": folder_name,
        "indicator_codes": codes,
        "indicator_count": total,
        "completed_indicator_count": len(completed_codes),
        "failed_indicator_count": failed_count,
        "failed_indicators": failures,
        "copied_files": copied_files,
        "message": message,
    }


def run_single_layer_sql_generation(
    folder_name: str,
    folder: Path,
    output_root: str | Path,
    config_path: str | Path | None,
    datasource_config_path: str | Path | None,
    runner: Callable[..., Any] | None,
    script_runtime_source: str | Path | None,
    indicator_code: str,
    output_callback: Callable[[str], None] | None = None,
    cancel_callback: Callable[[], bool] | None = None,
    project_root: str | Path | None = None,
) -> dict[str, Any]:
    find_detail_csv(folder)
    config = load_script_source_config(config_path, project_root=project_root)
    if runner is None:
        source_label, config = resolve_available_script_source(config)
        if output_callback:
            output_callback(f"✅ 四层脚本接口使用{source_label}系统")
    else:
        config = ensure_script_source_ready(config)

    run_root = script_generation_work_root(output_root, indicator_code, project_root=project_root)
    run_output_dir = run_root / SCRIPT_GENERATION_SQL_DIR_NAME
    run_output_dir.mkdir(parents=True, exist_ok=True)
    output_file = run_output_dir / f"{indicator_code}_four_end_sql.md"
    runtime_root = prepare_script_runtime(run_root, source_root=script_runtime_source, project_root=project_root)
    write_runtime_api_config(config, runtime_root, datasource_config_path=datasource_config_path)
    metadata_config_path = write_runtime_metadata_datasource_config(
        datasource_config_path,
        runtime_root,
        required=config.indicator_definition_source == "db",
    )
    command = single_indicator_generation_command(config, runtime_root, indicator_code, output_file, metadata_config_path)
    completed = execute_generator_command(
        runner,
        command=command,
        cwd=str(runtime_root),
        timeout=config.timeout,
        env=build_runner_env(config),
        output_callback=output_callback,
        cancel_callback=cancel_callback,
    )
    write_completed_output(run_root, completed)
    if int(getattr(completed, "returncode", 0) or 0) != 0:
        raise RuntimeError(result_error(completed))
    if not output_file.exists():
        generator_output = result_error(completed)
        raise RuntimeError(
            "单指标四层脚本生成未生成输出文件。"
            f"生成器输出: {generator_output}。"
            f"预期输出文件: {output_file}"
        )

    detail_path, summary_path, rows = update_detail_csv_from_markdown(
        folder_name,
        folder,
        indicator_code,
        output_file,
        completed,
    )
    copied_files = [str(detail_path), str(summary_path)]
    workbook_path = update_delivery_workbook_from_detail(folder, indicator_code, rows)
    if workbook_path:
        copied_files.append(str(workbook_path))
    return {
        "operation": "single_script_generation",
        "folder_name": folder_name,
        "indicator_code": indicator_code,
        "input_file": str(detail_path),
        "output_dir": str(run_output_dir),
        "script_runtime": str(runtime_root),
        "copied_files": copied_files,
        "message": f"已重新生成 {indicator_code} 并回填 {len(copied_files)} 个文件",
    }
