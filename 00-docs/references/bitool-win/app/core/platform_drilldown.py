"""读取平台库里已保存的下钻明细配置，用来同步工具侧的下钻生成状态。

工具本地只记录「本工具生成/保存过」的下钻明细；平台库里还可能有历史配置
（别的工具、人工维护、旧版本生成）。矩阵里的「下钻明细SQL」状态如果只看本地
文件，就会把平台已有配置的指标显示成「未生成」。本模块直接读 ODR 库的
``app_indicator_drill_down_config``，按原子口径码返回「平台已有」状态与 SQL。
"""

from __future__ import annotations

import json
import threading
import time
from dataclasses import replace
from typing import Any, Callable, Iterable

from .datasource_config import DataSourceConfig, DataSourceEntry
from .db_client import connect_data_source


PLATFORM_STATUS = "platform"
PLATFORM_STATUS_LABEL = "已生成（平台）"
CONFIG_TABLE = "app_indicator_drill_down_config"
# 状态查询的结果缓存时间：矩阵切画布会频繁请求，库表很小但没必要每次都查。
CACHE_TTL_SECONDS = 30
# 连不上库时短暂退避，避免每次切画布都卡在连接超时上。
FAILURE_BACKOFF_SECONDS = 30
# 状态同步只是辅助信息，连接超时必须比主流程短。
QUERY_CONNECT_TIMEOUT_SECONDS = 3

_CACHE: dict[tuple[str, ...], tuple[float, dict[str, dict[str, Any]]]] = {}
_FAILED_AT: dict[tuple[str, ...], float] = {}
_CACHE_LOCK = threading.Lock()


def _config_sql(config_text: str) -> str:
    """从一行配置 JSON 里取出下钻 SQL。

    平台配置是「list[block]」，block 里的 ``config`` 又是 JSON 字符串，
    真正的 SQL 在 ``config.sql``；老格式可能把 SQL 放在 ``customSql``。
    """
    try:
        data = json.loads(str(config_text or ""))
    except (TypeError, ValueError):
        return ""
    blocks = data if isinstance(data, list) else [data]
    for block in blocks:
        if not isinstance(block, dict):
            continue
        inner = block.get("config")
        if isinstance(inner, str):
            try:
                inner = json.loads(inner)
            except ValueError:
                inner = None
        if isinstance(inner, dict):
            sql = str(inner.get("sql") or "").strip()
            if sql:
                return sql
        sql = str(block.get("customSql") or block.get("sql") or "").strip()
        if sql:
            return sql
    return ""


def _source_identity(source: DataSourceEntry) -> tuple[str, ...]:
    return (
        str(source.db_type or ""),
        str(source.host or ""),
        str(source.port or ""),
        str(source.database or ""),
        str(source.schema or ""),
        str(source.username or ""),
    )


def _schema(source: DataSourceEntry) -> str:
    return str(source.schema or "").strip()


def _qualified_table(source: DataSourceEntry) -> str:
    schema = _schema(source)
    return f"{schema}.{CONFIG_TABLE}" if schema else CONFIG_TABLE


def _odr_source(config: DataSourceConfig | None) -> DataSourceEntry | None:
    if config is None:
        return None
    source = config.data_sources.get("odr")
    if source is None or not source.enabled:
        return None
    return source


def _connect(source: DataSourceEntry, connect_func: Callable[..., Any] | None):
    connect = connect_func or connect_data_source
    short_source = replace(source, connect_timeout=min(int(source.connect_timeout or 3), QUERY_CONNECT_TIMEOUT_SECONDS))
    return connect(source.key, source_entry=short_source, timeout=QUERY_CONNECT_TIMEOUT_SECONDS)


def _query(source: DataSourceEntry, connect_func: Callable[..., Any] | None, sql: str, params: tuple) -> list[tuple]:
    conn = None
    try:
        conn = _connect(source, connect_func)
        cursor = conn.cursor()
        try:
            cursor.execute(sql, params)
        except TypeError:
            # 兼容只接受 SQL 的测试连接器。
            cursor.execute(sql)
        rows = cursor.fetchall()
        return list(rows or [])
    finally:
        if conn is not None:
            try:
                conn.close()
            except Exception:
                pass


def platform_drilldown_states(
    config: DataSourceConfig | None,
    connect_func: Callable[..., Any] | None = None,
    *,
    use_cache: bool = True,
) -> dict[str, dict[str, Any]]:
    """返回平台库里已有下钻明细配置的原子口径码：{code: {updated_at, blocks}}。"""
    source = _odr_source(config)
    if source is None:
        return {}
    key = _source_identity(source)
    now = time.monotonic()
    if use_cache:
        with _CACHE_LOCK:
            cached = _CACHE.get(key)
            if cached and now - cached[0] < CACHE_TTL_SECONDS:
                return cached[1]
            failed_at = _FAILED_AT.get(key)
            if failed_at is not None and now - failed_at < FAILURE_BACKOFF_SECONDS:
                return {}
    sql = (
        f"SELECT caliber_code, MAX(update_time) AS updated_at, COUNT(*) AS blocks\n"
        f"FROM {_qualified_table(source)}\n"
        "WHERE is_del = 0 AND caliber_code IS NOT NULL AND btrim(caliber_code) <> ''\n"
        "  AND btrim(COALESCE(config, '')) NOT IN ('', '[]')\n"
        "GROUP BY caliber_code"
    )
    try:
        rows = _query(source, connect_func, sql, ())
        states: dict[str, dict[str, Any]] = {}
        for row in rows:
            if not row or len(row) < 2:
                continue
            code = str(row[0] or "").strip()
            if not code:
                continue
            updated_at = row[1]
            states[code] = {
                "updated_at": updated_at.isoformat(timespec="seconds") if hasattr(updated_at, "isoformat") else str(updated_at or ""),
                "blocks": int(row[2] or 0) if len(row) > 2 and str(row[2] or "").strip() else 0,
            }
    except Exception:
        if use_cache:
            with _CACHE_LOCK:
                _FAILED_AT[key] = now
        return {}
    if use_cache:
        with _CACHE_LOCK:
            _CACHE[key] = (now, states)
            _FAILED_AT.pop(key, None)
    return states


def platform_drilldown_entry(
    indicator_code: str,
    config: DataSourceConfig | None,
    connect_func: Callable[..., Any] | None = None,
) -> dict[str, Any] | None:
    """读取单个指标在平台库里的下钻明细，返回可直接展示的条目。"""
    source = _odr_source(config)
    code = str(indicator_code or "").strip()
    if source is None or not code:
        return None
    sql = (
        "SELECT caliber_code, ads_table_name, config, custom_sql, update_time\n"
        f"FROM {_qualified_table(source)}\n"
        "WHERE is_del = 0 AND caliber_code = %s\n"
        "  AND btrim(COALESCE(config, '')) NOT IN ('', '[]')\n"
        "ORDER BY update_time DESC NULLS LAST\n"
        "LIMIT 1"
    )
    try:
        rows = _query(source, connect_func, sql, (code,))
    except Exception:
        return None
    if not rows:
        return None
    row = rows[0]
    drilldown_sql = _config_sql(row[2]) if len(row) > 2 else ""
    if not drilldown_sql and len(row) > 3:
        drilldown_sql = str(row[3] or "").strip()
    if not drilldown_sql:
        return None
    updated_at = row[4] if len(row) > 4 else None
    return {
        "indicator_code": code,
        "indicator_name": "",
        "fact_table": str(row[1] or "") if len(row) > 1 else "",
        "sql": drilldown_sql,
        "generated_at": updated_at.isoformat(timespec="seconds") if hasattr(updated_at, "isoformat") else str(updated_at or ""),
        "status": PLATFORM_STATUS,
        "status_label": PLATFORM_STATUS_LABEL,
        "source": "platform",
    }


def merge_platform_status(
    items: dict[str, dict[str, Any]],
    codes: Iterable[str],
    config: DataSourceConfig | None,
    connect_func: Callable[..., Any] | None = None,
    *,
    use_cache: bool = True,
) -> dict[str, dict[str, Any]]:
    """把「平台已有」状态合并进本地状态表；本地已生成/已保存的条目优先。"""
    unique_codes = [code for code in dict.fromkeys(str(code or "").strip() for code in codes) if code]
    if not unique_codes:
        return items
    if all(items.get(code) and items[code].get("status") not in (None, "", "not_generated") for code in unique_codes):
        return items
    states = platform_drilldown_states(config, connect_func, use_cache=use_cache)
    if not states:
        return items
    for code in unique_codes:
        current = items.get(code)
        if current and current.get("status") not in (None, "", "not_generated"):
            continue
        state = states.get(code)
        if not state:
            continue
        items[code] = {
            "status": PLATFORM_STATUS,
            "status_label": PLATFORM_STATUS_LABEL,
            "generated_at": str(state.get("updated_at") or ""),
            "saved_at": "",
            "fact_table": "",
        }
    return items
