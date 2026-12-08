from __future__ import annotations

import csv
import importlib.util
import json
import os
import re
import ssl
import sys
import tempfile
import time
from collections.abc import Callable, Iterable
from concurrent.futures import ThreadPoolExecutor
from http.client import RemoteDisconnected
from decimal import Decimal, InvalidOperation
from itertools import chain
from pathlib import Path
from types import ModuleType
from typing import Any
from urllib.parse import urljoin, urlsplit
from urllib.request import Request, urlopen

from ..infra.write_guard import WriteGuard
from .script_generator import (
    DEFAULT_DV_DATA_SOURCES,
    DETAIL_COLUMNS,
    ScriptSourceConfig,
    build_bi_execute_query_endpoint,
    embedded_script_runtime_source,
    find_summary_markdown,
    normalize_folder_name,
    normalize_system_base_url,
    rewrite_summary_markdown_from_detail,
)


SYSTEM_SOURCES = {
    "operation": ("运营决策", "bi_host", "bi_username", "bi_password", "data_visual"),
    "quality": ("质量指标", "quality_host", "quality_username", "quality_password", "data_visual_zlzb"),
    "performance": ("绩效考核", "performance_host", "performance_username", "performance_password", "data_visual_jxkh"),
}
SYSTEM_ROUTER_ROOT_TITLES = {
    "operation": "运营管理",
    "performance": "绩效考核2025",
}
ROUTER_PATH = "/prod-api/auth/getRouters"
MENU_CONFIG_PATH = "/prod-api/sysBdReportConfig/queryMenuList"
CANVAS_METADATA_FILENAME = "_canvas_metadata.json"
REPORT_DETAIL_PATH = "/prod-api/report/get/{report_id}"
SCREEN_INDICATOR_PATH = "/prod-api/odr/indicator/getIndicatorOnScreen"
REPORT_PATH_PATTERN = re.compile(r"/report/container/show/(\d+)(?:/|$|[?#])", re.I)
INDICATOR_CODE_PATTERN = re.compile(r"(?:[A-Z]{2,12}_)?[A-Z]{2,5}\d{6,12}(?:_\d+)?", re.I)

CODE_COL = "指标id（caliber_code）"
NAME_COL = "指标名称（caliber_name）"
SUPPLEMENT_COL = "是否补录类"
TYPE_COL = "指标类型(indicator_type)"
SQL_COL = "指标计算sql（sql_middle）"
FORMULA_COL = "指标计算公式(depend_indicator)"


def _load_runtime_module(path: Path, module_name: str) -> ModuleType:
    spec = importlib.util.spec_from_file_location(module_name, path)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"无法加载画布解析脚本: {path}")
    module = importlib.util.module_from_spec(spec)
    parent = str(path.parent)
    added = parent not in sys.path
    if added:
        sys.path.insert(0, parent)
    try:
        spec.loader.exec_module(module)
    finally:
        if added:
            sys.path.remove(parent)
    return module


def selected_system_source(config: ScriptSourceConfig, system: str) -> dict[str, Any]:
    key = str(system or "").strip()
    if key not in SYSTEM_SOURCES:
        raise ValueError(f"不支持的系统: {system}")
    name, host_field, username_field, password_field, source_alias = SYSTEM_SOURCES[key]
    host = str(getattr(config, host_field) or "").strip()
    username = str(getattr(config, username_field) or "").strip()
    password = str(getattr(config, password_field) or "").strip()
    missing = [label for label, value in (("访问地址", host), ("账号", username), ("密码", password)) if not value]
    if missing:
        raise ValueError(f"{name}脚本来源配置缺少{'、'.join(missing)}")
    return {
        "key": key,
        "name": name,
        "base_url": normalize_system_base_url(host),
        "endpoint": build_bi_execute_query_endpoint(host),
        "username": username,
        "password": password,
        "source_alias": source_alias,
        "database_name": DEFAULT_DV_DATA_SOURCES[source_alias],
        "timeout": int(config.timeout),
    }


LOCAL_HTTPS_HOSTS = {"127.0.0.1", "localhost", "::1"}


# 现场网关（如本地 5397 代理）偶发直接断开连接或读超时；画布解析的接口都是
# 只读调用，遇到这类瞬时网络错误重试 3 次，避免整次重解析失败。
TRANSIENT_CONNECTION_ERRORS = (RemoteDisconnected, ConnectionResetError, TimeoutError)


def _open_request(request: Request, timeout: int, opener=None):
    if opener is not None:
        return opener(request, timeout=timeout)
    parts = urlsplit(request.full_url)
    if parts.scheme.lower() == "https" and (parts.hostname or "").lower() in LOCAL_HTTPS_HOSTS:
        return urlopen(request, timeout=timeout, context=ssl._create_unverified_context())
    return urlopen(request, timeout=timeout)


def _read_json_response(request: Request, timeout: int, opener=None) -> Any:
    """打开请求并解析 JSON；瞬时断连/超时重试，HTTP 错误照常抛出。"""
    last_error = None
    for attempt in range(1, 4):
        try:
            with _open_request(request, timeout=timeout, opener=opener) as response:
                return json.loads(response.read().decode("utf-8", errors="replace"))
        except TRANSIENT_CONNECTION_ERRORS as exc:
            last_error = exc
            if attempt >= 3:
                raise
            time.sleep(0.4 * attempt)
    if last_error is not None:
        raise last_error
    raise RuntimeError("请求未执行")


def fetch_router_tree(base_url: str, token: str, timeout: int = 60, opener=None) -> list[dict[str, Any]]:
    endpoint = urljoin(base_url.rstrip("/") + "/", ROUTER_PATH.lstrip("/"))
    authorization = token if str(token).lower().startswith("bearer ") else f"Bearer {token}"
    request = Request(endpoint, headers={"Authorization": authorization, "Accept": "application/json"}, method="GET")
    payload = _read_json_response(request, timeout=timeout, opener=opener)
    if not isinstance(payload, dict):
        raise RuntimeError("getRouters 返回格式错误")
    if payload.get("code") not in (None, 0, 200, "0", "200"):
        raise RuntimeError(str(payload.get("msg") or payload.get("message") or "getRouters 调用失败"))
    data = payload.get("data")
    if not isinstance(data, list):
        raise RuntimeError("getRouters 未返回路由清单")
    return data


def _fetch_api_json(base_url: str, path: str, token: str, timeout: int, opener=None) -> dict[str, Any]:
    endpoint = urljoin(base_url.rstrip("/") + "/", path.lstrip("/"))
    authorization = token if str(token).lower().startswith("bearer ") else f"Bearer {token}"
    request = Request(endpoint, headers={"Authorization": authorization, "Accept": "application/json"}, method="GET")
    payload = _read_json_response(request, timeout=timeout, opener=opener)
    if not isinstance(payload, dict):
        raise RuntimeError(f"接口返回格式错误: {path}")
    code = payload.get("code")
    if payload.get("success") is False or code not in (None, 0, 200, "0", "200"):
        raise RuntimeError(str(payload.get("msg") or payload.get("message") or f"接口调用失败: {path}"))
    return payload


def _report_id_from_route(node: dict[str, Any]) -> str:
    match = REPORT_PATH_PATTERN.search(str(node.get("path") or ""))
    return match.group(1) if match else ""


def _cdsx_sort_key(value: Any) -> tuple[int, Decimal]:
    text = str(value if value is not None else "").strip()
    if not text:
        return (1, Decimal(0))
    try:
        return (0, Decimal(text))
    except InvalidOperation:
        return (1, Decimal(0))


def extract_router_canvases(
    routes: Iterable[dict[str, Any]], *, first_level_title: str | None = None
) -> list[dict[str, str]]:
    canvases: list[dict[str, str]] = []
    seen: set[str] = set()

    def visit(nodes: Iterable[dict[str, Any]], parents: list[str], parent_sorts: list[str]) -> None:
        for node in nodes or []:
            if not isinstance(node, dict):
                continue
            meta = node.get("meta") if isinstance(node.get("meta"), dict) else {}
            title = str(meta.get("title") or node.get("name") or "").strip()
            path_titles = parents + ([title] if title else [])
            node_cdsx = str(
                node.get("cdsx")
                if node.get("cdsx") is not None
                else meta.get("cdsx") or ""
            ).strip()
            report_id = _report_id_from_route(node)
            if report_id and report_id not in seen:
                seen.add(report_id)
                canvases.append(
                    {
                        "report_id": report_id,
                        "menu_title": title or f"画布_{report_id}",
                        "menu_path": " / ".join(path_titles),
                        "menu_parent_cdsx": parent_sorts[-1] if parent_sorts else "",
                        "route_path": str(node.get("path") or ""),
                        "cdsx": node_cdsx,
                    }
                )
            children = node.get("children")
            if isinstance(children, list):
                visit(children, path_titles, parent_sorts + [node_cdsx])

    selected_routes = list(routes or [])
    if first_level_title:
        filtered = []
        for node in selected_routes:
            if not isinstance(node, dict):
                continue
            meta = node.get("meta") if isinstance(node.get("meta"), dict) else {}
            if str(meta.get("title") or node.get("name") or "").strip() == first_level_title:
                filtered.append(node)
        selected_routes = filtered
    visit(selected_routes, [], [])
    return sorted(canvases, key=lambda item: _cdsx_sort_key(item.get("cdsx")))


def _menu_config_nodes_to_routes(nodes: Iterable[dict[str, Any]]) -> list[dict[str, Any]]:
    """把 sysBdReportConfig 菜单树转换成与 getRouters 同构的路由节点。

    画布路径在 componentPath（形如 /report/container/show/<report_id>），
    菜单名在 menuName，排序号在 seqNo（现场常为空，为空时保持树原始顺序）。
    """
    routes: list[dict[str, Any]] = []
    for node in nodes or []:
        if not isinstance(node, dict):
            continue
        title = str(node.get("menuName") or "").strip()
        seq_no = node.get("seqNo")
        routes.append(
            {
                "path": str(node.get("componentPath") or "").strip(),
                "name": title,
                "meta": {"title": title},
                "cdsx": "" if seq_no is None else str(seq_no).strip(),
                "children": _menu_config_nodes_to_routes(node.get("children") or []),
            }
        )
    return routes


def fetch_menu_config_routes(
    base_url: str, token: str, timeout: int = 60, opener=None
) -> list[dict[str, Any]]:
    """getRouters 空清单时的备用画布菜单来源。

    部分现场（如禄丰-生产）账号的 getRouters 返回 success=true 但 data=[]，
    而 sysBdReportConfig/queryMenuList 仍能返回完整的质量指标菜单树。
    该接口不可用或没有画布节点时返回空列表，不影响原有行为。
    """
    try:
        payload = _fetch_api_json(base_url, MENU_CONFIG_PATH, token, timeout, opener=opener)
    except Exception:
        return []
    data = payload.get("data")
    if not isinstance(data, list):
        return []
    routes = _menu_config_nodes_to_routes(data)
    return routes if extract_router_canvases(routes) else []


def fetch_canvas_routes(
    base_url: str, token: str, timeout: int = 60, opener=None
) -> list[dict[str, Any]]:
    """获取画布路由，优先 getRouters，空清单时回退菜单配置树。"""
    routes = fetch_router_tree(base_url, token, timeout, opener=opener)
    if routes:
        return routes
    fallback = fetch_menu_config_routes(base_url, token, timeout, opener=opener)
    if fallback:
        return fallback
    raise RuntimeError(
        "getRouters 返回空路由清单，菜单配置接口也未返回画布；"
        "请确认该账号在系统中的菜单权限，或检查系统是否已配置画布菜单"
    )


def _login(source: dict[str, Any]) -> tuple[ModuleType, str]:
    scripts = embedded_script_runtime_source() / "scripts"
    execute_query = _load_runtime_module(scripts / "execute_query.py", "bi_canvas_parser_execute_query")
    token = execute_query.request_login_token(
        source["endpoint"],
        {"username": source["username"], "password": source["password"], "loginType": "3"},
        timeout=source["timeout"],
    )
    return execute_query, token


def _query_canvas_rows(execute_query: ModuleType, source: dict[str, Any], token: str, canvases: list[dict[str, str]]) -> list[dict[str, str]]:
    config = {"data_sources": {source["source_alias"]: source["database_name"]}}
    data_source_id = execute_query.resolve_data_source_id_with_discovery(
        config, source["source_alias"], source["endpoint"], token, timeout=source["timeout"]
    )
    if not str(data_source_id or "").strip().isdigit():
        # 平台没有该别名对应的数据源（如现场只部署了 NEW_DATA_VISUAL），
        # executeQuery 会直接报“未经处理的异常”。直接走只读画布指标接口，
        # 避免在无效 dsId 上白等到超时。
        return _query_canvas_rows_via_api(source, token, canvases)
    # 画布配置查询是辅助链路：限时 60 秒，查不到就回退接口，不能拖住整次解析。
    sql_timeout = min(60, max(1, int(source["timeout"] or 60)))
    connection = execute_query.DvConnection(data_source_id, source["endpoint"], token, timeout=sql_timeout)
    by_report = {item["report_id"]: item for item in canvases}
    report_ids = list(by_report)
    if not report_ids:
        return []
    quoted = ",".join(execute_query.sql_literal(item) for item in report_ids)
    sql = f"""
SELECT DISTINCT CAST(c.report_id AS TEXT) AS report_id,
       CAST(a.screen_id AS TEXT) AS screen_id,
       a.screen_name,
       regexp_replace(
         UNNEST(regexp_matches(CAST(a.config AS TEXT), '"indicatorCaliberCode":\\s*"[^"]*"', 'g')),
         '"indicatorCaliberCode":|"', '', 'g') AS indicator_code
FROM dv_screen a
INNER JOIN dv_report c
        ON CAST(c.screen_ids AS TEXT) ~
           ('(^|[^0-9])' || CAST(a.screen_id AS TEXT) || '([^0-9]|$)')
WHERE a.is_del = 0 AND a.is_template = 0
  AND CAST(c.report_id AS varchar) IN ({quoted})
ORDER BY 1, 2, 4
"""
    cursor = connection.cursor()
    try:
        cursor.execute(sql)
    except Exception as sql_exc:
        connection.close()
        try:
            return _query_canvas_rows_via_api(source, token, canvases)
        except Exception as api_exc:
            raise RuntimeError(
                f"读取画布配置失败：executeQuery={sql_exc}；备用画布指标接口={api_exc}"
            ) from api_exc
    columns = [str(item[0]) for item in (cursor.description or [])]
    rows = []
    for values in cursor.fetchall():
        row = {key: str(value or "").strip() for key, value in zip(columns, values)}
        report = by_report.get(row.get("report_id", ""), {})
        row["menu_title"] = report.get("menu_title", "")
        row["menu_path"] = report.get("menu_path", "")
        if row.get("indicator_code"):
            rows.append(row)
    connection.close()
    rows = _split_canvas_indicator_rows(rows)
    returned_report_ids = {str(row.get("report_id") or "").strip() for row in rows}
    missing_canvases = [
        canvas
        for canvas in canvases
        if str(canvas.get("report_id") or "").strip() not in returned_report_ids
    ]
    if missing_canvases:
        try:
            fallback_rows = _query_canvas_rows_via_api(source, token, missing_canvases)
        except Exception as api_exc:
            # 单个空画布的备用接口异常不能中断其他画布的批量解析；
            # executeQuery 已返回的有效画布结果仍应正常落盘。
            if not rows:
                raise RuntimeError(f"executeQuery 未返回画布指标，备用画布指标接口失败：{api_exc}") from api_exc
        else:
            if not fallback_rows and not rows:
                missing_ids = ", ".join(str(item.get("report_id") or "") for item in missing_canvases)
                raise RuntimeError(f"SQL及备用接口均未返回画布指标：{missing_ids}")
            rows.extend(fallback_rows)
    deduped = []
    seen: set[tuple[str, str, str]] = set()
    for row in rows:
        key = (
            str(row.get("report_id") or "").strip(),
            str(row.get("screen_id") or "").strip(),
            str(row.get("indicator_code") or "").strip().upper(),
        )
        if not key[2] or key in seen:
            continue
        seen.add(key)
        deduped.append(row)
    return deduped


def _query_canvas_rows_via_api(
    source: dict[str, Any], token: str, canvases: list[dict[str, str]], opener=None
) -> list[dict[str, str]]:
    indicator_payload = _fetch_api_json(
        source["base_url"], SCREEN_INDICATOR_PATH, token, source["timeout"], opener=opener
    )
    indicator_rows = _extract_api_rows(indicator_payload.get("data"))
    if not indicator_rows:
        raise RuntimeError("画布指标接口未返回清单")
    indicators_by_screen: dict[str, list[dict[str, Any]]] = {}
    for row in indicator_rows:
        if not isinstance(row, dict):
            continue
        screen_id = str(
            row.get("screen_id")
            or row.get("screenId")
            or row.get("screenID")
            or row.get("screenid")
            or ""
        ).strip()
        if screen_id:
            indicators_by_screen.setdefault(screen_id, []).append(row)

    result: list[dict[str, str]] = []
    for canvas in canvases:
        report_path = REPORT_DETAIL_PATH.format(report_id=canvas["report_id"])
        try:
            report_payload = _fetch_api_json(
                source["base_url"], report_path, token, source["timeout"], opener=opener
            )
        except RuntimeError:
            continue
        report = report_payload.get("data")
        if not isinstance(report, dict):
            continue
        screen_ids = _extract_screen_ids(report)
        for screen_id in screen_ids:
            if not screen_id:
                continue
            for indicator in indicators_by_screen.get(screen_id, []):
                screen_name = str(indicator.get("screen_name") or indicator.get("screenName") or "").strip()
                code_text = str(
                    indicator.get("zbid")
                    or indicator.get("indicatorCode")
                    or indicator.get("indicator_code")
                    or indicator.get("indicatorCaliberCode")
                    or indicator.get("indicator_caliber_code")
                    or indicator.get("caliberCode")
                    or indicator.get("caliber_code")
                    or ""
                )
                for indicator_code in _parse_codes(code_text):
                    result.append(
                        {
                            "report_id": canvas["report_id"],
                            "screen_id": screen_id,
                            "screen_name": screen_name or canvas["menu_title"],
                            "indicator_code": indicator_code,
                            "menu_title": canvas["menu_title"],
                            "menu_path": canvas["menu_path"],
                        }
                    )
    return result


def _extract_api_rows(value: Any) -> list[dict[str, Any]]:
    """兼容接口直接数组和常见分页对象，返回实际数据行。"""
    if isinstance(value, list):
        return [item for item in value if isinstance(item, dict)]
    if not isinstance(value, dict):
        return []
    for key in ("rows", "records", "list", "items", "content", "data"):
        rows = _extract_api_rows(value.get(key))
        if rows:
            return rows
    return []


def _extract_screen_ids(report: dict[str, Any]) -> list[str]:
    raw = report.get("screenIds") or report.get("screen_ids") or report.get("screenId") or report.get("screen_id")
    values = raw if isinstance(raw, list) else str(raw or "").split(",")
    screen_ids = []
    for value in values:
        if isinstance(value, dict):
            value = value.get("screenId") or value.get("screen_id") or value.get("id") or ""
        text = str(value or "").strip()
        if text and text not in screen_ids:
            screen_ids.append(text)
    if screen_ids:
        return screen_ids
    for key in ("screens", "screenList", "screen_list"):
        for item in _extract_api_rows(report.get(key)):
            text = str(item.get("screenId") or item.get("screen_id") or item.get("id") or "").strip()
            if text and text not in screen_ids:
                screen_ids.append(text)
    return screen_ids


def _normalize_definition(record: dict[str, Any]) -> dict[str, str]:
    return {key: str(record.get(key) or "").strip() for key in (CODE_COL, NAME_COL, SUPPLEMENT_COL, TYPE_COL, SQL_COL, FORMULA_COL)}


def _parse_codes(text: str) -> list[str]:
    return list(dict.fromkeys(match.upper() for match in INDICATOR_CODE_PATTERN.findall(str(text or ""))))


def _split_canvas_indicator_rows(rows: Iterable[dict[str, str]]) -> list[dict[str, str]]:
    expanded: list[dict[str, str]] = []
    for row in rows:
        for indicator_code in _parse_codes(row.get("indicator_code", "")):
            expanded.append({**row, "indicator_code": indicator_code})
    return expanded


def _fetch_definitions(
    source: dict[str, Any],
    token: str,
    root_codes: list[str],
    *,
    progress: Callable[[int, int], None] | None = None,
) -> dict[str, dict[str, str]]:
    module = _load_runtime_module(
        embedded_script_runtime_source() / "scripts" / "query_indicator_definitions.py",
        "bi_canvas_parser_indicator_definitions",
    )
    records: dict[str, dict[str, str]] = {}
    pending = list(dict.fromkeys(code.upper() for code in root_codes))
    while pending:
        before = len(records)
        current = list(pending)

        def fetch_one(requested_code: str) -> tuple[str, list[dict[str, Any]] | None, Exception | None]:
            try:
                fetched = module.query_indicator_definitions(
                    {},
                    "",
                    [requested_code],
                    base_url=source["base_url"],
                    token=token,
                    timeout=source["timeout"],
                    max_attempts=1,
                )
            except Exception as exc:
                return requested_code, None, exc
            return requested_code, fetched, None

        first_code, first_fetched, first_exc = fetch_one(current[0])
        if first_exc is not None and "用户未设置院区" in str(first_exc):
            error = str(first_exc).strip() or first_exc.__class__.__name__
            for requested_code in current:
                records[requested_code] = _definition_error_record(requested_code, error)
            if progress:
                progress(len(current), len(current))
            return records
        prefetched = [(first_code, first_fetched, first_exc)]
        remaining = current[1:]
        with ThreadPoolExecutor(max_workers=min(8, len(current))) as executor:
            fetched_results = chain(prefetched, executor.map(fetch_one, remaining))
            for index, (requested_code, fetched, exc) in enumerate(fetched_results, 1):
                if progress:
                    progress(index, len(current))
                if exc is not None:
                    error = str(exc).strip() or exc.__class__.__name__
                    if error == "未经处理的异常":
                        records[requested_code] = _definition_error_record(
                            requested_code,
                            error,
                            status="指标获取定义失败",
                        )
                        continue
                    records[requested_code] = _definition_error_record(requested_code, error)
                    if "用户未设置院区" in error:
                        for remaining_code in current[index:]:
                            records.setdefault(remaining_code, _definition_error_record(remaining_code, error))
                        return records
                    continue
                assert fetched is not None
                for raw in fetched:
                    record = _normalize_definition(raw)
                    if record[CODE_COL]:
                        records.setdefault(record[CODE_COL].upper(), record)
                if requested_code not in records:
                    records[requested_code] = _definition_error_record(requested_code, "未查到定义")
        pending = []
        for record in list(records.values()):
            pending.extend(code for code in _parse_codes(record[FORMULA_COL]) if code not in records)
        pending = list(dict.fromkeys(pending))
        if pending and len(records) == before:
            break
    return records


def _definition_error_record(code: str, error: str, *, status: str = "指标定义查询失败") -> dict[str, str]:
    return {
        CODE_COL: code.upper(),
        NAME_COL: "",
        SUPPLEMENT_COL: "",
        TYPE_COL: "",
        SQL_COL: "",
        FORMULA_COL: "",
        "定义查询错误": f"{status}：{error}",
    }


def _expand_atomic(root_code: str, definitions: dict[str, dict[str, str]], path: tuple[str, ...] = ()) -> list[dict[str, str]]:
    code = root_code.upper()
    if code in path:
        return [{CODE_COL: code, NAME_COL: "", SUPPLEMENT_COL: "", TYPE_COL: "", "状态": "循环依赖"}]
    record = definitions.get(code)
    if not record:
        return [{CODE_COL: code, NAME_COL: "", SUPPLEMENT_COL: "", TYPE_COL: "", "状态": "未查到定义"}]
    if record.get("定义查询错误"):
        return [{**record, "状态": record["定义查询错误"]}]
    indicator_type = record.get(TYPE_COL, "")
    formula = record.get(FORMULA_COL, "")
    if indicator_type in ("原子指标", "0", "派生指标", "1") or (not indicator_type and not formula):
        return [{**record, "状态": "原子指标"}]
    children = _parse_codes(formula)
    if not children:
        return [{**record, "状态": "非原子指标缺少依赖公式"}]
    result: list[dict[str, str]] = []
    for child in children:
        result.extend(_expand_atomic(child, definitions, path + (code,)))
    return result


def _read_existing_rows(folder: Path) -> dict[tuple[str, str], dict[str, str]]:
    matches = sorted(folder.glob("*_指标四层脚本明细.csv"))
    if not matches:
        return {}
    with matches[0].open("r", encoding="utf-8-sig", newline="") as handle:
        return {
            (row.get("关联画布配置指标代码", ""), row.get("原子指标代码", "")): row
            for row in csv.DictReader(handle)
        }


def _filter_canvases_for_folder(
    canvases: list[dict[str, str]], input_root: Path, folder_name: str
) -> list[dict[str, str]]:
    folder_name = str(folder_name or "").strip()
    if not folder_name:
        return canvases
    if Path(folder_name).name != folder_name or folder_name in {".", ".."}:
        raise ValueError("当前画布文件夹名称不合法")
    folder = next(
        (path for path in input_root.iterdir() if path.is_dir() and not path.name.startswith(".") and path.name == folder_name),
        None,
    ) if input_root.exists() else None
    if folder is None:
        raise FileNotFoundError(f"未找到当前画布文件夹: {folder_name}")

    metadata: dict[str, Any] = {}
    metadata_path = folder / CANVAS_METADATA_FILENAME
    if metadata_path.is_file() and not metadata_path.is_symlink():
        try:
            loaded = json.loads(metadata_path.read_text(encoding="utf-8"))
            if isinstance(loaded, dict):
                metadata = loaded
        except (OSError, ValueError):
            pass

    report_ids = [str(metadata.get("report_id") or "").strip()]
    for detail_path in sorted(folder.glob("*_指标四层脚本明细.csv")):
        try:
            with detail_path.open("r", encoding="utf-8-sig", newline="") as handle:
                report_ids.extend(str(row.get("画布ID") or "").strip() for row in csv.DictReader(handle))
        except OSError:
            continue
    report_ids = list(dict.fromkeys(report_id for report_id in report_ids if report_id))

    matched = []
    for report_id in report_ids:
        matched = [canvas for canvas in canvases if str(canvas.get("report_id") or "").strip() == report_id]
        if matched:
            break
    if not matched:
        title_candidates = [str(metadata.get("menu_title") or "").strip(), folder_name]
        normalized_titles = {
            normalize_folder_name(title) for title in title_candidates if title
        }
        matched = [
            canvas
            for canvas in canvases
            if normalize_folder_name(canvas.get("menu_title", "")) in normalized_titles
        ]
        if len(matched) > 1:
            raise RuntimeError(f"getRouters 中当前画布名称不唯一: {folder_name}")
    if not matched:
        raise RuntimeError(f"getRouters 中未找到当前画布: {folder_name}")
    return matched[:1]


def _atomic_write_csv(path: Path, rows: list[dict[str, str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temp_name = tempfile.mkstemp(prefix=f".{path.name}.", suffix=".tmp", dir=path.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8-sig", newline="") as handle:
            writer = csv.DictWriter(handle, fieldnames=DETAIL_COLUMNS)
            writer.writeheader()
            writer.writerows({column: row.get(column, "") for column in DETAIL_COLUMNS} for row in rows)
        os.replace(temp_name, path)
    except Exception:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise


def _write_canvas_metadata(folder: Path, canvas: dict[str, str]) -> None:
    payload = {
        "report_id": str(canvas.get("report_id") or ""),
        "menu_title": str(canvas.get("menu_title") or ""),
        "menu_path": str(canvas.get("menu_path") or ""),
        "menu_parent_cdsx": str(canvas.get("menu_parent_cdsx") or ""),
        "cdsx": str(canvas.get("cdsx") or ""),
    }
    if canvas.get("menu_only"):
        payload["menu_only"] = True
    if "menu_visible" in canvas:
        payload["menu_visible"] = canvas.get("menu_visible") is not False
    fd, temp_name = tempfile.mkstemp(prefix=f".{CANVAS_METADATA_FILENAME}.", suffix=".tmp", dir=folder)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            json.dump(payload, handle, ensure_ascii=False, indent=2)
            handle.write("\n")
        os.replace(temp_name, folder / CANVAS_METADATA_FILENAME)
    except Exception:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise


def _folder_report_id(folder: Path) -> str:
    metadata_path = folder / CANVAS_METADATA_FILENAME
    if metadata_path.is_file() and not metadata_path.is_symlink():
        try:
            metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
            if isinstance(metadata, dict):
                report_id = str(metadata.get("report_id") or "").strip()
                if report_id:
                    return report_id
        except (OSError, ValueError):
            pass
    for detail_path in sorted(folder.glob("*_指标四层脚本明细.csv")):
        try:
            with detail_path.open("r", encoding="utf-8-sig", newline="") as handle:
                for row in csv.DictReader(handle):
                    report_id = str(row.get("画布ID") or "").strip()
                    if report_id:
                        return report_id
        except OSError:
            continue
    return ""


def _menu_folder_preference(folder: Path) -> tuple[int, int, str]:
    """同一 report_id 存在多个历史目录时，优先保留有指标明细且非 menu_only 的目录。"""
    has_detail = any(folder.glob("*_指标四层脚本明细.csv"))
    menu_only = False
    metadata_path = folder / CANVAS_METADATA_FILENAME
    if metadata_path.is_file() and not metadata_path.is_symlink():
        try:
            metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
            menu_only = isinstance(metadata, dict) and metadata.get("menu_only") is True
        except (OSError, ValueError):
            pass
    return (1 if has_detail else 0, 0 if menu_only else 1, folder.name)


def refresh_system_canvas_menu(
    system: str,
    config: ScriptSourceConfig,
    input_root: str | Path,
    *,
    progress: Callable[[int, str], None] | None = None,
) -> dict[str, Any]:
    notify = progress or (lambda _percent, _step: None)
    source = selected_system_source(config, system)
    notify(5, f"正在登录{source['name']}")
    _execute_query, token = _login(source)
    notify(20, "正在获取菜单画布清单")
    routes = fetch_canvas_routes(source["base_url"], token, source["timeout"])
    canvases = extract_router_canvases(routes, first_level_title=SYSTEM_ROUTER_ROOT_TITLES.get(source["key"]))
    if not canvases:
        raise RuntimeError(f"{source['name']} getRouters 未解析到画布路由")

    target_root = Path(input_root)
    target_root.mkdir(parents=True, exist_ok=True)
    existing_folders = [
        path
        for path in target_root.iterdir()
        if path.is_dir() and not path.is_symlink() and not path.name.startswith(".")
    ]
    report_candidates: dict[str, list[Path]] = {}
    for folder in existing_folders:
        report_id = _folder_report_id(folder)
        if report_id:
            report_candidates.setdefault(report_id, []).append(folder)
    folders_by_report = {
        report_id: max(candidates, key=_menu_folder_preference)
        for report_id, candidates in report_candidates.items()
    }
    folders_by_name = {folder.name: folder for folder in existing_folders}
    created_count = 0
    updated_count = 0
    refreshed = []
    visible_folders: set[Path] = set()
    assigned_report_ids: dict[Path, str] = {}
    for index, canvas in enumerate(canvases, 1):
        canvas = {**canvas, "menu_only": True, "menu_visible": True}
        report_id = str(canvas.get("report_id") or "").strip()
        folder_name = normalize_folder_name(canvas.get("menu_title") or f"画布_{report_id}")
        folder = folders_by_report.get(report_id) or folders_by_name.get(folder_name)
        # 菜单名相同但 report_id 不同时不能复用同一目录，否则后写的 metadata 会覆盖前一个画布
        if folder is not None and assigned_report_ids.get(folder, report_id) != report_id:
            folder = None
        created = folder is None
        if folder is None:
            candidate_name = folder_name
            if candidate_name in folders_by_name:
                candidate_name = normalize_folder_name(f"{folder_name}_{report_id}")
            suffix = 2
            while candidate_name in folders_by_name:
                candidate_name = normalize_folder_name(f"{folder_name}_{report_id}_{suffix}")
                suffix += 1
            folder = target_root / candidate_name
            folder.mkdir(parents=True, exist_ok=False)
            folders_by_name[candidate_name] = folder
            if report_id:
                folders_by_report[report_id] = folder
            created_count += 1
        else:
            updated_count += 1
        canvas["menu_only"] = not any(folder.glob("*_指标四层脚本明细.csv"))
        _write_canvas_metadata(folder, canvas)
        if report_id:
            assigned_report_ids[folder] = report_id
        visible_folders.add(folder)
        notify(20 + int(75 * index / max(1, len(canvases))), f"正在刷新菜单 {index}/{len(canvases)}：{canvas['menu_title']}")
        refreshed.append(
            {
                "folder_name": folder.name,
                "report_id": report_id,
                "cdsx": str(canvas.get("cdsx") or ""),
                "created": created,
            }
        )
    hidden_count = 0
    for folder in existing_folders:
        if folder in visible_folders:
            continue
        metadata: dict[str, Any] = {}
        metadata_path = folder / CANVAS_METADATA_FILENAME
        if metadata_path.is_file() and not metadata_path.is_symlink():
            try:
                loaded = json.loads(metadata_path.read_text(encoding="utf-8"))
                if isinstance(loaded, dict):
                    metadata = loaded
            except (OSError, ValueError):
                pass
        metadata.setdefault("report_id", _folder_report_id(folder))
        metadata.setdefault("menu_title", folder.name)
        metadata["menu_visible"] = False
        _write_canvas_metadata(folder, metadata)
        hidden_count += 1
    return {
        "operation": "canvas_menu_reparse",
        "system": source["key"],
        "system_name": source["name"],
        "router_canvas_count": len(canvases),
        "parsed_canvas_count": len(refreshed),
        "created_canvas_count": created_count,
        "updated_canvas_count": updated_count,
        "hidden_canvas_count": hidden_count,
        "canvases": refreshed,
    }


def _write_workbook(path: Path, detail_rows: list[dict[str, str]], definitions: dict[str, dict[str, str]]) -> None:
    from openpyxl import Workbook
    from openpyxl.styles import Font, PatternFill

    workbook = Workbook()
    workbook.remove(workbook.active)

    def add_sheet(name: str, headers: list[str], rows: Iterable[Iterable[Any]]) -> None:
        sheet = workbook.create_sheet(name)
        sheet.append(headers)
        for row in rows:
            sheet.append(list(row))
        sheet.freeze_panes = "A2"
        sheet.auto_filter.ref = sheet.dimensions
        for cell in sheet[1]:
            cell.font = Font(bold=True)
            cell.fill = PatternFill("solid", fgColor="D9EAF7")

    atomic_codes = list(dict.fromkeys(row["原子指标代码"] for row in detail_rows if row.get("原子指标代码")))
    config_codes = list(dict.fromkeys(row["关联画布配置指标代码"] for row in detail_rows if row.get("关联画布配置指标代码")))
    add_sheet("汇总", ["项目", "数量", "说明"], [("画布配置指标", len(config_codes), "重新解析画布"), ("原子指标", len(atomic_codes), "递归展开去重")])
    add_sheet(
        "四端脚本生成状态",
        ["指标代码", "指标名称", "是否补录类", "输出文件", "ADS", "DWS", "HDW", "ODS", "错误信息"],
        ((r["原子指标代码"], r["原子指标名称"], r["是否补录类"], r["脚本文件"], r["ADS状态"], r["DWS状态"], r["HDW状态"], r["ODS状态"], r["错误信息"]) for r in detail_rows),
    )
    add_sheet(
        "复合指标清单",
        ["画布配置指标代码", "画布配置指标名称", "计算公式"],
        ((code, definitions.get(code, {}).get(NAME_COL, ""), definitions.get(code, {}).get(FORMULA_COL, "")) for code in config_codes),
    )
    by_atomic = {row["原子指标代码"]: row for row in detail_rows if row.get("原子指标代码")}
    add_sheet(
        "原子指标清单",
        ["指标id（caliber_code）", "指标名称（caliber_name）", "是否补录类", "指标类型", "ADS层计算脚本", "DWS层计算脚本", "HDW层计算脚本", "ODS层计算脚本", "错误信息"],
        ((code, row["原子指标名称"], row["是否补录类"], row["指标类型"], row["ADS脚本信息"], row["DWS脚本信息"], row["HDW脚本信息"], row["ODS脚本信息"], row["错误信息"]) for code, row in by_atomic.items()),
    )
    fd, temp_name = tempfile.mkstemp(prefix=f".{path.name}.", suffix=".xlsx", dir=path.parent)
    os.close(fd)
    try:
        workbook.save(temp_name)
        os.replace(temp_name, path)
    finally:
        if os.path.exists(temp_name):
            os.unlink(temp_name)


def _write_rules(path: Path, source: dict[str, Any]) -> None:
    path.write_text(
        "\n".join(
            [
                "# 生成规则说明",
                "",
                f"- 系统：{source['name']}",
                f"- 画布清单来源：`{ROUTER_PATH}`",
                "- 画布排序号来源：`getRouters` 节点字段 `cdsx`，画布列表按该字段数值升序展示。",
                "- 画布配置指标来源：`dv_screen.config` 中的 `indicatorCaliberCode`。",
                "- 复合指标通过 appIndicator 接口递归展开为原子/派生指标；派生指标直接生成四端脚本。",
                "- 重新解析按“画布配置指标代码 + 原子指标代码”保留已有四层脚本与状态。",
                "- 新发现的原子指标初始状态为“未生成”，可使用四端计算脚本生成功能继续处理。",
                "- 不自动删除本次路由中未出现的旧画布目录。",
                "",
            ]
        ),
        encoding="utf-8",
    )


def _materialize_canvas(
    input_root: Path,
    canvas: dict[str, str],
    canvas_rows: list[dict[str, str]],
    definitions: dict[str, dict[str, str]],
    source: dict[str, Any],
    target_folder_name: str = "",
) -> tuple[str, int]:
    first_canvas_row = canvas_rows[0] if canvas_rows else {}
    display_name = str(first_canvas_row.get("screen_name") or canvas.get("menu_title") or f"画布_{canvas['report_id']}").strip()
    folder_name = target_folder_name or normalize_folder_name(display_name)
    folder = input_root / folder_name
    folder.mkdir(parents=True, exist_ok=True)
    old_rows = _read_existing_rows(folder)
    new_rows: list[dict[str, str]] = []
    seen: set[tuple[str, str]] = set()
    for canvas_row in canvas_rows:
        root_code = canvas_row["indicator_code"].upper()
        root_definition = definitions.get(root_code, {})
        for atomic in _expand_atomic(root_code, definitions):
            atomic_code = atomic.get(CODE_COL, "").upper()
            key = (root_code, atomic_code)
            if not atomic_code or key in seen:
                continue
            seen.add(key)
            row = {column: "" for column in DETAIL_COLUMNS}
            row.update(old_rows.get(key, {}))
            row.update(
                {
                    "画布名称": display_name,
                    "画布ID": canvas["report_id"],
                    "screen_id": canvas_row.get("screen_id", ""),
                    "关联画布配置指标代码": root_code,
                    "原子指标代码": atomic_code,
                }
            )
            definition_values = {
                "关联画布配置指标名称": root_definition.get(NAME_COL, ""),
                "原子指标名称": atomic.get(NAME_COL, ""),
                "是否补录类": atomic.get(SUPPLEMENT_COL, ""),
                "指标类型": atomic.get(TYPE_COL, ""),
            }
            for column, value in definition_values.items():
                if value or not row.get(column):
                    row[column] = value
            if key not in old_rows:
                for layer in ("ADS", "DWS", "HDW", "ODS"):
                    row[f"{layer}状态"] = "未生成"
            if atomic.get("状态") not in ("", "原子指标"):
                row["错误信息"] = atomic["状态"]
            new_rows.append(row)
    detail_path = folder / f"{folder_name}_指标四层脚本明细.csv"
    summary_path = find_summary_markdown(folder, folder_name)
    workbook_path = folder / f"{folder_name}_交付清单.xlsx"
    rules_path = folder / f"{folder_name}_生成规则说明.md"
    targets = [
        folder / CANVAS_METADATA_FILENAME,
        detail_path,
        summary_path,
        workbook_path,
        rules_path,
    ]
    with WriteGuard([folder]).transaction(targets, label="reparse-canvas"):
        _write_canvas_metadata(folder, canvas)
        _atomic_write_csv(detail_path, new_rows)
        rewrite_summary_markdown_from_detail(detail_path, folder, folder_name)
        _write_workbook(workbook_path, new_rows, definitions)
        _write_rules(rules_path, source)
    return folder_name, len(new_rows)


def reparse_system_canvases(
    system: str,
    config: ScriptSourceConfig,
    input_root: str | Path,
    *,
    progress: Callable[[int, str], None] | None = None,
    folder_name: str = "",
) -> dict[str, Any]:
    notify = progress or (lambda _percent, _step: None)
    source = selected_system_source(config, system)
    notify(5, f"正在登录{source['name']}")
    execute_query, token = _login(source)
    notify(15, "正在获取画布清单")
    routes = fetch_canvas_routes(source["base_url"], token, source["timeout"])
    canvases = extract_router_canvases(routes, first_level_title=SYSTEM_ROUTER_ROOT_TITLES.get(source["key"]))
    if not canvases:
        raise RuntimeError(f"{source['name']} getRouters 未解析到画布路由")
    target_root = Path(input_root)
    canvases = _filter_canvases_for_folder(canvases, target_root, folder_name)
    notify(25, f"已获取 {len(canvases)} 个画布路由，正在读取画布配置")
    canvas_rows = _query_canvas_rows(execute_query, source, token, canvases)
    rows_by_report: dict[str, list[dict[str, str]]] = {}
    for row in canvas_rows:
        rows_by_report.setdefault(row["report_id"], []).append(row)
    root_codes = list(dict.fromkeys(row["indicator_code"].upper() for row in canvas_rows))
    notify(40, f"正在查询并展开 {len(root_codes)} 个画布配置指标")
    definitions = _fetch_definitions(
        source,
        token,
        root_codes,
        progress=lambda done, total: notify(
            40 + int(14 * done / max(1, total)),
            f"正在查询并展开画布配置指标 {done}/{total}",
        ),
    )
    target_root.mkdir(parents=True, exist_ok=True)
    parsed = []
    for index, canvas in enumerate(canvases, 1):
        percent = 55 + int(40 * index / max(1, len(canvases)))
        notify(percent, f"正在写入画布 {index}/{len(canvases)}：{canvas['menu_title']}")
        written_folder_name, indicator_count = _materialize_canvas(
            target_root,
            canvas,
            rows_by_report.get(canvas["report_id"], []),
            definitions,
            source,
            target_folder_name=folder_name,
        )
        parsed.append(
            {
                "folder_name": written_folder_name,
                "report_id": canvas["report_id"],
                "cdsx": canvas.get("cdsx", ""),
                "indicator_count": indicator_count,
            }
        )
    return {
        "operation": "single_canvas_reparse" if folder_name else "canvas_reparse",
        "folder_name": folder_name,
        "system": source["key"],
        "system_name": source["name"],
        "router_canvas_count": len(canvases),
        "parsed_canvas_count": len(parsed),
        "canvas_indicator_count": len(root_codes),
        "atomic_relation_count": sum(item["indicator_count"] for item in parsed),
        "canvases": parsed,
    }
