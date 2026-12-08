from __future__ import annotations

import json
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

from .project_paths import resolve_project_path


COMBINED_HDW_ODS_KEY = "hdw_ods"
DATAFACTORY_KEY = "datafactory"
REQUIRED_SOURCE_KEYS = ("odr", COMBINED_HDW_ODS_KEY)
OPTIONAL_SOURCE_KEYS = (DATAFACTORY_KEY,)
DEFAULT_LAYER_ROUTES = {"ADS": "odr", "DWS": "odr", "HDW": COMBINED_HDW_ODS_KEY, "ODS": COMBINED_HDW_ODS_KEY}
LEGACY_HDW_ODS_KEYS = ("hdw", "ods")
SUPPORTED_ANALYTICS_DB_TYPES = ("postgresql", "doris")
SUPPORTED_HDW_ODS_DB_TYPES = (*SUPPORTED_ANALYTICS_DB_TYPES, "sqlserver")
DEFAULT_DB_PORTS = {"postgresql": 5432, "doris": 9030, "sqlserver": 1433}
# 下钻明细取患者姓名的备用表版本（大神 2026-11-05 / 11-06 指定）：
#   new → 住院 DWS_OD_INP_RECORD_D / 门诊 DWS_OD_OUTP_RECORD_D
#   old → 住院 DWS_INP_ENCOUNTER_D / 门诊 DWS_OUTP_REGISTER_MAIN_D
# 指定版本后按表名直接使用，不核对表是否存在。
RECORD_TABLE_VERSIONS = ("new", "old")


def default_port_for_db_type(db_type: str) -> int:
    return DEFAULT_DB_PORTS.get(str(db_type or "").lower(), 5432)


@dataclass(frozen=True)
class DataSourceEntry:
    key: str
    name: str = ""
    db_type: str = "postgresql"
    host: str = ""
    port: int = 5432
    database: str = ""
    username: str = ""
    password: str = ""
    schema: str = ""
    connect_timeout: int = 10
    sslmode: str = ""
    enabled: bool = True
    table_schema_overrides: dict[str, str] = field(default_factory=dict)

    @classmethod
    def from_dict(cls, key: str, data: dict[str, Any]) -> "DataSourceEntry":
        db_type = str(data.get("db_type") or data.get("dbType") or "postgresql").lower()
        enabled_value = data.get("enabled")
        enabled = (
            bool(enabled_value)
            if enabled_value is not None
            else any(
                str(data.get(field_name) or "").strip()
                for field_name in ("host", "database", "username", "user", "password", "schema")
            )
        )
        return cls(
            key=key,
            name=str(data.get("name") or key.upper()),
            db_type=db_type,
            host=str(data.get("host") or "").strip(),
            port=int(data.get("port") or default_port_for_db_type(db_type)),
            database=str(data.get("database") or ""),
            username=str(data.get("username") or data.get("user") or ""),
            password=str(data.get("password") or ""),
            schema=str(data.get("schema") or ""),
            connect_timeout=int(data.get("connect_timeout") or data.get("connectTimeout") or 10),
            sslmode=str(data.get("sslmode") or ""),
            enabled=enabled,
            table_schema_overrides={
                str(k): str(v)
                for k, v in (data.get("table_schema_overrides") or data.get("tableSchemaOverrides") or {}).items()
                if k and v
            },
        )

    def to_dict(self) -> dict[str, Any]:
        return {
            "name": self.name,
            "db_type": self.db_type,
            "host": self.host,
            "port": self.port,
            "database": self.database,
            "username": self.username,
            "password": self.password,
            "schema": self.schema,
            "connect_timeout": self.connect_timeout,
            "sslmode": self.sslmode,
            "enabled": self.enabled,
            "table_schema_overrides": dict(self.table_schema_overrides),
        }


@dataclass(frozen=True)
class DataSourceConfig:
    timeout: int = 60
    data_sources: dict[str, DataSourceEntry] = field(default_factory=dict)
    layer_routes: dict[str, str] = field(default_factory=lambda: dict(DEFAULT_LAYER_ROUTES))
    # 下钻明细取患者姓名的备用表版本："new" 用 DWS_OD_* 系列，
    # "old" 用 DWS_INP_ENCOUNTER_D / DWS_OUTP_REGISTER_MAIN_D。
    # 空串表示按元数据自动择优。大神 2026-11-06 指示：指定版本时不核对表是否存在。
    record_table_version: str = ""

    def layer_source_declaration(self, layer: str) -> DataSourceEntry:
        """返回层路由声明的数据源，不校验 enabled。

        仅用于读取 db_type / schema 等静态配置（例如只靠 BI 接口取字段元数据时，
        生成下钻 SQL 仍需要知道 SQL 方言），真正连库仍应使用 layer_source。
        """
        layer_name = str(layer or "").upper()
        source_key = self.layer_routes.get(layer_name) or DEFAULT_LAYER_ROUTES.get(layer_name)
        if not source_key:
            raise ValueError(f"未配置 {layer_name} 层数据源路由")
        source = self.data_sources.get(source_key)
        if source is None:
            raise ValueError(f"{layer_name} 层路由的数据源不存在: {source_key}")
        return source

    def layer_source(self, layer: str) -> DataSourceEntry:
        layer_name = str(layer or "").upper()
        source_key = self.layer_routes.get(layer_name) or DEFAULT_LAYER_ROUTES.get(layer_name)
        if not source_key:
            raise ValueError(f"未配置 {layer_name} 层数据源路由")
        source = self.data_sources.get(source_key)
        if source is None:
            raise ValueError(f"{layer_name} 层路由的数据源不存在: {source_key}")
        if not source.enabled:
            raise ValueError(f"{layer_name} 层数据源未配置或未启用: {source_key}")
        return source

    def to_dict(self, include_password: bool = True) -> dict[str, Any]:
        sources = {}
        for key, source in self.data_sources.items():
            item = source.to_dict()
            if not include_password:
                item["password"] = mask_secret(item.get("password", ""))
            sources[key] = item
        data = {
            "timeout": self.timeout,
            "data_sources": sources,
            "layer_routes": dict(self.layer_routes),
        }
        if self.record_table_version:
            data["record_table_version"] = self.record_table_version
        return data


def mask_secret(value: str) -> str:
    text = str(value or "")
    if not text:
        return ""
    if len(text) <= 8:
        return "***"
    return f"{text[:4]}***{text[-4:]}"


def validate_config(data: dict[str, Any]) -> DataSourceConfig:
    if not isinstance(data, dict):
        raise ValueError("数据源配置必须是 JSON 对象")
    timeout = int(data.get("timeout") or 60)

    raw_sources = data.get("data_sources") or {}
    if not isinstance(raw_sources, dict):
        raise ValueError("data_sources 必须是对象")
    raw_sources = normalize_sources(raw_sources)
    sources: dict[str, DataSourceEntry] = {}
    for key in REQUIRED_SOURCE_KEYS:
        raw = raw_sources.get(key)
        if raw is None:
            raise ValueError(f"缺少 {key} 数据源配置")
        source = DataSourceEntry.from_dict(key, raw)
        supported_types = SUPPORTED_HDW_ODS_DB_TYPES if key == COMBINED_HDW_ODS_KEY else SUPPORTED_ANALYTICS_DB_TYPES
        if source.db_type not in supported_types:
            raise ValueError(f"{key} 数据源类型仅支持: {', '.join(supported_types)}")
        if source.enabled:
            for field_name in ("host", "database", "username"):
                if not getattr(source, field_name):
                    raise ValueError(f"{key} 数据源缺少 {field_name}")
        sources[key] = source
    for key in OPTIONAL_SOURCE_KEYS:
        raw = raw_sources.get(key) or default_optional_source_data(key)
        source = DataSourceEntry.from_dict(key, raw)
        if source.db_type != "postgresql":
            raise ValueError(f"{key} 数据源必须是 postgresql")
        if source.enabled:
            for field_name in ("host", "database", "username"):
                if not getattr(source, field_name):
                    raise ValueError(f"{key} 数据源缺少 {field_name}")
        sources[key] = source

    routes = {str(k).upper(): normalize_source_key(v) for k, v in (data.get("layer_routes") or DEFAULT_LAYER_ROUTES).items()}
    for layer, source_key in DEFAULT_LAYER_ROUTES.items():
        routes.setdefault(layer, source_key)
    for layer, source_key in routes.items():
        if source_key not in sources:
            raise ValueError(f"{layer} 层路由的数据源不存在: {source_key}")

    record_table_version = str(data.get("record_table_version") or "").strip().lower()
    if record_table_version and record_table_version not in RECORD_TABLE_VERSIONS:
        raise ValueError(
            f"record_table_version 仅支持: {', '.join(sorted(RECORD_TABLE_VERSIONS))}"
        )

    return DataSourceConfig(
        timeout=timeout,
        data_sources=sources,
        layer_routes=routes,
        record_table_version=record_table_version,
    )


def normalize_source_key(value: Any) -> str:
    key = str(value or "").lower()
    return COMBINED_HDW_ODS_KEY if key in LEGACY_HDW_ODS_KEYS else key


def default_optional_source_data(key: str) -> dict[str, Any]:
    if key == DATAFACTORY_KEY:
        return {
            "name": "DF 数据库",
            "db_type": "postgresql",
            "host": "",
            "port": 5432,
            "database": "",
            "username": "",
            "password": "",
            "schema": "",
            "connect_timeout": 10,
            "sslmode": "",
            "enabled": False,
            "table_schema_overrides": {},
        }
    return {"name": key.upper(), "db_type": "postgresql", "enabled": False}


def normalize_sources(raw_sources: dict[str, Any]) -> dict[str, Any]:
    normalized = {str(key).lower(): value for key, value in raw_sources.items()}
    if COMBINED_HDW_ODS_KEY not in normalized:
        for legacy_key in LEGACY_HDW_ODS_KEYS:
            legacy_source = normalized.get(legacy_key)
            if legacy_source is not None:
                combined = dict(legacy_source)
                combined["name"] = "HDW/ODS"
                normalized[COMBINED_HDW_ODS_KEY] = combined
                break
    return normalized


def load_config(path: str | Path, project_root: str | Path | None = None) -> DataSourceConfig:
    config_path = resolve_project_path(path, project_root)
    data = json.loads(config_path.read_text(encoding="utf-8"))
    return validate_config(data)


def save_config(config: DataSourceConfig | dict[str, Any], path: str | Path, project_root: str | Path | None = None) -> DataSourceConfig:
    normalized = config if isinstance(config, DataSourceConfig) else validate_config(config)
    config_path = resolve_project_path(path, project_root)
    config_path.parent.mkdir(parents=True, exist_ok=True)
    config_path.write_text(json.dumps(normalized.to_dict(include_password=True), ensure_ascii=False, indent=2), encoding="utf-8")
    return normalized
