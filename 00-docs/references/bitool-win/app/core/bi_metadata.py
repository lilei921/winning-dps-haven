"""通过 BI 的 appIndicator 接口读取表字段元数据。

下钻明细 SQL 生成原本直接连 DWS 数据库查 information_schema / 字段备注；
现场经常只提供 BI 账号、不给数据库账号，因此增加本模块作为元数据来源：

    GET /prod-api/appIndicator/appCaliber/common/getColumns?tableName=<table>

接口返回每个字段的 columnName / remarks / ordinalPosition / tableSchemaName，
足以替代现有的两条数据库查询（列清单 + 字段备注）。

注意：
- tableName 必须传裸表名（不能带 schema 前缀），且接口区分大小写，故按
  原样 / 小写 / 大写 依次尝试。
- 传空 tableName 会返回整个 schema 的所有列（实测 9MB），这里强制拒绝。
- 列元数据按 (base_url, schema, table) 做进程内 TTL 缓存，批量生成同一画布时
  不会对同一张表重复请求。
"""

from __future__ import annotations

import json
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from dataclasses import dataclass
from typing import Any, Callable

COLUMNS_PATH = "/prod-api/appIndicator/appCaliber/common/getColumns"
DEFAULT_TIMEOUT = 30
DEFAULT_CACHE_TTL = 600.0
MAX_TABLE_NAME_LENGTH = 256

FetchJson = Callable[[str, dict[str, str], int], dict[str, Any]]


class BiMetadataError(RuntimeError):
    """BI 元数据接口调用失败。"""


@dataclass(frozen=True)
class ColumnMeta:
    name: str
    remarks: str = ""
    ordinal: int = 0

    @property
    def upper(self) -> str:
        return self.name.upper()


_CACHE: dict[tuple[str, str, str], tuple[float, tuple[ColumnMeta, ...]]] = {}
_CACHE_LOCK = threading.Lock()


def clear_metadata_cache() -> None:
    """清空进程内元数据缓存（测试与手工刷新使用）。"""
    with _CACHE_LOCK:
        _CACHE.clear()


def _cache_get(key: tuple[str, str, str], ttl: float) -> tuple[ColumnMeta, ...] | None:
    if ttl <= 0:
        return None
    now = time.monotonic()
    with _CACHE_LOCK:
        cached = _CACHE.get(key)
        if cached is None:
            return None
        expires_at, columns = cached
        if expires_at <= now:
            _CACHE.pop(key, None)
            return None
        return columns


def _cache_put(key: tuple[str, str, str], columns: list[ColumnMeta], ttl: float) -> None:
    if ttl <= 0:
        return
    with _CACHE_LOCK:
        _CACHE[key] = (time.monotonic() + ttl, tuple(columns))


def _default_fetch_json(url: str, headers: dict[str, str], timeout: int) -> dict[str, Any]:
    request = urllib.request.Request(url, headers=headers, method="GET")
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            body = response.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as exc:
        raise BiMetadataError(f"BI 元数据接口返回 HTTP {exc.code}") from exc
    except urllib.error.URLError as exc:
        raise BiMetadataError(f"BI 元数据接口不可达：{exc.reason}") from exc
    except OSError as exc:
        raise BiMetadataError(f"BI 元数据接口访问失败：{exc}") from exc
    try:
        payload = json.loads(body)
    except ValueError as exc:
        raise BiMetadataError("BI 元数据接口返回的不是合法 JSON") from exc
    if not isinstance(payload, dict):
        raise BiMetadataError("BI 元数据接口返回格式错误")
    if payload.get("success") is False:
        detail = payload.get("errorDetail") or payload.get("msg") or payload.get("message")
        raise BiMetadataError(str(detail or "BI 元数据接口调用失败"))
    return payload


def normalize_table_name(table_name: str) -> str:
    """只保留裸表名；拒绝空表名（空值会让接口整库返回）。"""
    text = str(table_name or "").strip().strip("`\"[]")
    if not text:
        return ""
    text = text.split(".")[-1].strip().strip("`\"[]")
    if not text or len(text) > MAX_TABLE_NAME_LENGTH:
        return ""
    return text


class BiMetadataClient:
    """appIndicator 表字段元数据客户端。"""

    def __init__(
        self,
        base_url: str,
        token: str = "",
        *,
        timeout: int = DEFAULT_TIMEOUT,
        schema_hint: str = "",
        token_provider: Callable[[], str] | None = None,
        fetch_json: FetchJson | None = None,
        cache_ttl: float = DEFAULT_CACHE_TTL,
    ) -> None:
        self.base_url = str(base_url or "").strip().rstrip("/")
        if not self.base_url:
            raise ValueError("缺少 BI 元数据接口地址")
        self.timeout = max(1, int(timeout or DEFAULT_TIMEOUT))
        self.schema_hint = str(schema_hint or "").strip()
        self._token = str(token or "").strip()
        self._token_provider = token_provider
        self._fetch_json = fetch_json or _default_fetch_json
        self.cache_ttl = float(cache_ttl)

    def _auth_token(self, refresh: bool = False) -> str:
        if refresh and self._token_provider is not None:
            self._token = str(self._token_provider() or "").strip()
        if not self._token and self._token_provider is not None:
            self._token = str(self._token_provider() or "").strip()
        return self._token

    def _url(self, table_name: str) -> str:
        query = urllib.parse.urlencode({"tableName": table_name})
        return f"{self.base_url}{COLUMNS_PATH}?{query}"

    def _request(self, table_name: str, refresh_token: bool = False) -> list[dict[str, Any]]:
        token = self._auth_token(refresh=refresh_token)
        headers = {"Accept": "application/json"}
        if token:
            headers["Authorization"] = f"Bearer {token}"
        payload = self._fetch_json(self._url(table_name), headers, self.timeout)
        if isinstance(payload, dict) and payload.get("success") is False:
            detail = payload.get("errorDetail") or payload.get("msg") or payload.get("message")
            raise BiMetadataError(str(detail or "BI 元数据接口调用失败"))
        data = payload.get("data") if isinstance(payload, dict) else None
        if isinstance(data, dict):
            # 兼容分页包装（rows/records/...），当前接口是纯数组。
            for key in ("rows", "records", "list", "items"):
                if isinstance(data.get(key), list):
                    data = data[key]
                    break
        if not isinstance(data, list):
            return []
        return [row for row in data if isinstance(row, dict)]

    def _filter_schema(self, rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
        hint = self.schema_hint.lower()
        if not hint:
            return rows
        matched = [row for row in rows if str(row.get("tableSchemaName") or "").strip().lower() == hint]
        # 接口本身按数据源隔离；若 hint 与返回 schema 都不一致，退回全部行，
        # 避免因现场 schema 命名差异（如 odr60/ODR60）导致元数据全丢。
        return matched or rows

    def _parse_rows(self, rows: list[dict[str, Any]]) -> list[ColumnMeta]:
        columns: list[ColumnMeta] = []
        seen: set[str] = set()
        for index, row in enumerate(rows):
            name = str(row.get("columnName") or "").strip()
            if not name or name.upper() in seen:
                continue
            seen.add(name.upper())
            try:
                ordinal = int(row.get("ordinalPosition"))
            except (TypeError, ValueError):
                ordinal = index
            columns.append(
                ColumnMeta(
                    name=name,
                    remarks=str(row.get("remarks") or "").strip(),
                    ordinal=ordinal,
                )
            )
        columns.sort(key=lambda item: item.ordinal)
        return columns

    def columns(self, table_name: str) -> list[ColumnMeta]:
        """按表名取列元数据；表不存在返回空列表。"""
        table = normalize_table_name(table_name)
        if not table:
            return []
        cache_key = (self.base_url, self.schema_hint.lower(), table.lower())
        cached = _cache_get(cache_key, self.cache_ttl)
        if cached is not None:
            return list(cached)
        rows, last_error = self._fetch_rows_with_fallback(table)
        if not rows:
            if last_error is not None:
                raise last_error
            _cache_put(cache_key, [], self.cache_ttl)
            return []
        columns = self._parse_rows(self._filter_schema(rows))
        _cache_put(cache_key, columns, self.cache_ttl)
        return columns

    def _fetch_rows_with_fallback(self, table: str) -> tuple[list[dict[str, Any]], Exception | None]:
        last_error: Exception | None = None
        candidates = list(dict.fromkeys((table, table.lower(), table.upper())))
        for attempt, candidate in enumerate(candidates):
            try:
                rows = self._request(candidate, refresh_token=attempt > 0 and self._token_provider is not None)
            except BiMetadataError as exc:
                last_error = exc
                continue
            if rows:
                return rows, None
        return [], last_error

    def column_names(self, table_name: str) -> list[str]:
        return [column.upper for column in self.columns(table_name)]

    def column_comments(self, table_name: str) -> dict[str, str]:
        return {column.upper: column.remarks for column in self.columns(table_name) if column.remarks}


def client_from_script_config(
    script_config,
    system: str,
    *,
    timeout: int | None = None,
    schema_hint: str = "",
) -> BiMetadataClient:
    """用当前脚本来源配置登录对应系统，返回元数据客户端。

    登录复用画布解析脚本的 execute_query 运行时（与指标定义查询同一套登录）。
    """
    if script_config is None:
        raise ValueError("缺少脚本来源配置，无法登录 BI 接口")
    from .canvas_parser import _login, selected_system_source

    source = selected_system_source(script_config, system)
    _module, token = _login(source)
    request_timeout = int(timeout or min(int(source.get("timeout") or DEFAULT_TIMEOUT), 120))

    def _relogin() -> str:
        _reloaded, refreshed = _login(source)
        return refreshed

    return BiMetadataClient(
        source["base_url"],
        token,
        timeout=max(1, request_timeout),
        schema_hint=schema_hint,
        token_provider=_relogin,
    )


def try_client_from_script_config(
    script_config,
    system: str,
    *,
    timeout: int | None = None,
    schema_hint: str = "",
) -> tuple[BiMetadataClient | None, str]:
    """尽力构造客户端；失败时返回 (None, 错误信息)，由调用方回退数据库。"""
    try:
        return client_from_script_config(script_config, system, timeout=timeout, schema_hint=schema_hint), ""
    except Exception as exc:  # 登录/配置缺失都不应中断已有的数据库路径
        return None, str(exc) or exc.__class__.__name__
