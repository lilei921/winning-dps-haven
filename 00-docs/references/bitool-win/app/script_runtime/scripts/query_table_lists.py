#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Fetch ADS/DWS/DIM table lists from appIndicator queryTablelist APIs."""

import argparse
import csv
import json
import os
import re
import sys
import time
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode, urljoin, urlsplit, urlunsplit
from urllib.request import Request, urlopen


DEFAULT_BASE_URL = "http://127.0.0.1:18737"
DEFAULT_CONFIG_PATH = Path(__file__).resolve().parents[1] / "config" / "bi_delivery.json"
LEGACY_CONFIG_PATH = Path(__file__).resolve().parents[1] / "config" / "app_indicator_table_list.json"
SCRIPT_DIR = Path(__file__).resolve().parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))

import bi_delivery_config
import execute_query as dv_execute_query

DEFAULT_TIMEOUT = 60
MAX_INHERITED_DV_TIMEOUT = 60
DEFAULT_PATHS = {
    "ADS": "/prod-api/appIndicator/adsHandler/queryTablelist",
    "DWS": "/prod-api/appIndicator/dwsHandler/queryTablelist",
    "DIM": "/prod-api/appIndicator/dimHandler/queryTablelist",
}
DEFAULT_PREVIEW_PATHS = {
    "ADS": "/prod-api/appIndicator/adsHandler/previewChildItemSql",
    "DWS": "/prod-api/appIndicator/dwsHandler/previewChildItemSql",
    "DIM": "/prod-api/appIndicator/dimHandler/previewChildItemSql",
}
DEFAULT_CHILD_PATHS = {
    "ADS": "/prod-api/appIndicator/adsHandler/queryAdsTableChild",
    "DWS": "/prod-api/appIndicator/dwsHandler/queryDwsTableChild",
    "DIM": "/prod-api/appIndicator/dimHandler/queryDimTableChild",
}
ROW_LIST_KEYS = ("records", "rows", "list", "tableList", "tablelist", "tables", "items", "dataList", "resultList")
CONTAINER_KEYS = ("data", "result", "resultData", "payload")
TABLE_NAME_KEYS = (
    "tableName",
    "table_name",
    "tableCode",
    "table_code",
    "name",
    "value",
    "label",
)
TABLE_ID_KEYS = ("id", "tableId", "table_id", "tableCode", "table_code")
SQL_KEYS = ("sql", "previewSql", "preview_sql", "childItemSql", "child_item_sql", "itemSql", "item_sql", "data")
NODE_SQL_KEYS = ("allDataSql", "tableDataSql", "incrementSql", "dataInsertSql", "tempGroupSql", "dataSelectSql")
TABLE_LOGIC_SQL_KEYS = ("allDataSql",)
# 「口径前置」节点的变体后缀（如 _F5）。本体以「口径前置」结尾，变体在其后还有字符。
CALIBER_PREFIX_KEYWORD = "口径前置"
ERROR_MESSAGE_KEYS = ("msg", "message", "error", "errorMessage", "warnMsg")
TOKEN_EXPIRED_MARKERS = ("token已经过期", "token 已经过期", "token过期", "token expired")
TOKEN_UPDATE_HINT = (
    "请检查当前工具脚本来源配置中的 DV 登录或 Token 配置，"
    "或临时设置 DV_API_TOKEN / BI_TABLE_LIST_TOKEN / --token 后重跑。"
)
# 批量拉取时 BI 服务偶发直接断开连接；这些状态码与网络异常按瞬时错误重试。
TRANSIENT_HTTP_STATUSES = frozenset({408, 425, 429, 500, 502, 503, 504})
REQUEST_RETRY_ATTEMPTS = 3
REQUEST_RETRY_BACKOFF_SECONDS = 0.8
DEFAULT_TABLE_LIST_PAYLOAD = {"pageNum": 1, "pageSize": 1000}
PAGE_NUMBER_KEYS = ("pageNum", "page_num", "pageNo", "page_no", "page", "current")
PAGE_SIZE_KEYS = ("pageSize", "page_size", "limit", "size")
TOTAL_COUNT_KEYS = ("total", "totalCount", "total_count", "recordCount", "record_count")
TOTAL_CONTAINER_KEYS = CONTAINER_KEYS + ("page", "pagination", "pageInfo")
MAX_TABLE_LIST_PAGE_REQUESTS = 1000


class TableListError(RuntimeError):
    """Raised when queryTablelist API returns an error."""


def load_config(config_path=None):
    path = Path(config_path) if config_path else DEFAULT_CONFIG_PATH
    legacy_path = path.with_name(LEGACY_CONFIG_PATH.name) if path.name == DEFAULT_CONFIG_PATH.name else LEGACY_CONFIG_PATH
    return bi_delivery_config.load_legacy_or_section(
        path,
        default_legacy_path=legacy_path,
        section="app_indicator",
    )


def config_candidate_paths(path):
    path = Path(path)
    if path.name != DEFAULT_CONFIG_PATH.name:
        return [path]
    return [
        path.with_name(f"{path.stem}.example{path.suffix}"),
        path,
        path.with_name(f"{path.stem}.local{path.suffix}"),
    ]


def deep_merge_dicts(base, override):
    merged = dict(base or {})
    for key, value in (override or {}).items():
        if isinstance(value, dict) and isinstance(merged.get(key), dict):
            merged[key] = deep_merge_dicts(merged[key], value)
        else:
            merged[key] = value
    return merged


def first_present(*values):
    for value in values:
        if value is not None and value != "":
            return value
    return None


def normalize_token(token):
    token = str(token or "").strip()
    if not token:
        raise ValueError(
            "缺少 API token，请配置 config/bi_delivery.local.json 的 dv.token/dv.login，"
            "或设置 DV_API_TOKEN / BI_TABLE_LIST_TOKEN / --token"
        )
    return token if token.lower().startswith("bearer ") else f"Bearer {token}"


def dv_config_path_for_app_config(config_path=None):
    if not config_path:
        return DEFAULT_CONFIG_PATH
    path = Path(config_path)
    if path.name == DEFAULT_CONFIG_PATH.name:
        return path
    if path.name == LEGACY_CONFIG_PATH.name:
        return path.with_name(DEFAULT_CONFIG_PATH.name)
    return path


def base_url_from_dv_endpoint(endpoint):
    parts = urlsplit(str(endpoint or ""))
    if not parts.scheme or not parts.netloc:
        raise ValueError("DV endpoint 必须包含协议、IP 和端口，才能推导 appIndicator API 基础地址")
    return urlunsplit((parts.scheme, parts.netloc, "", "", ""))


def resolve_app_indicator_timeout(args, app_config, dv_config):
    explicit_timeout = first_present(
        getattr(args, "timeout", None),
        app_config.get("app_indicator_timeout"),
        app_config.get("table_list_timeout"),
        app_config.get("preview_timeout"),
    )
    if explicit_timeout is not None:
        return max(1, int(explicit_timeout))
    inherited_timeout = int(first_present(app_config.get("timeout"), dv_config.get("timeout"), DEFAULT_TIMEOUT))
    return max(1, min(inherited_timeout, MAX_INHERITED_DV_TIMEOUT))


def resolve_api_endpoint_context(args, app_config, environ=None):
    """解析基础地址与超时，不触发登录。"""
    environ = os.environ if environ is None else environ
    dv_config_path = dv_config_path_for_app_config(args.config)
    dv_config = dv_execute_query.load_config(dv_config_path)
    endpoint = first_present(
        environ.get("DV_EXECUTE_QUERY_URL"),
        dv_config.get("endpoint"),
        dv_config.get("url"),
        dv_execute_query.DEFAULT_ENDPOINT,
    )
    base_url = first_present(
        args.base_url,
        environ.get("BI_TABLE_LIST_BASE_URL"),
        base_url_from_dv_endpoint(endpoint),
        DEFAULT_BASE_URL,
    )
    timeout = resolve_app_indicator_timeout(args, app_config, dv_config)
    return base_url, timeout, dv_config, dv_config_path, endpoint


def resolve_api_token(args, app_config, environ=None, login_token_func=None, context=None):
    """解析访问 token；批量拉取时只需解析一次，避免每张表都登录。"""
    environ = os.environ if environ is None else environ
    base_url, timeout, dv_config, dv_config_path, endpoint = context or resolve_api_endpoint_context(
        args, app_config, environ=environ
    )
    token = first_present(args.token, environ.get("BI_TABLE_LIST_TOKEN"))
    if not token:
        token = dv_execute_query.resolve_auth_token(
            dv_config,
            endpoint,
            timeout,
            environ=environ,
            login_token_func=login_token_func,
            config_path=dv_config_path,
        )
    return token


def resolve_api_base_url_and_token(args, app_config, environ=None, login_token_func=None):
    environ = os.environ if environ is None else environ
    context = resolve_api_endpoint_context(args, app_config, environ=environ)
    base_url, timeout = context[0], context[1]
    token = resolve_api_token(args, app_config, environ=environ, login_token_func=login_token_func, context=context)
    return base_url, token, timeout


def resolve_app_indicator_token(args, environ=None, login_token_func=None):
    """只解析 appIndicator 访问 token（批量任务在开始时调用一次）。"""
    environ = os.environ if environ is None else environ
    config = load_config(args.config)
    return resolve_api_token(args, config, environ=environ, login_token_func=login_token_func)


def parse_json_value(value):
    value = str(value).strip()
    try:
        return json.loads(value)
    except json.JSONDecodeError:
        return value


def parse_extra_fields(values):
    extra = {}
    for value in values or []:
        if "=" not in value:
            raise ValueError(f"--extra 必须使用 key=value 格式: {value}")
        key, raw = value.split("=", 1)
        key = key.strip()
        if not key:
            raise ValueError(f"--extra 的 key 不能为空: {value}")
        extra[key] = parse_json_value(raw)
    return extra


def load_extra_json(extra_json=None, extra_json_file=None):
    if extra_json and extra_json_file:
        raise ValueError("--extra-json 和 --extra-json-file 只能使用一个")
    if extra_json_file:
        text = Path(extra_json_file).read_text(encoding="utf-8")
    elif extra_json:
        text = extra_json
    else:
        return {}
    data = json.loads(text)
    if not isinstance(data, dict):
        raise ValueError("extra JSON 必须是对象")
    return data


def parse_layers(value):
    raw_layers = [item.strip().upper() for item in str(value or "").split(",") if item.strip()]
    layers = []
    for layer in raw_layers:
        if layer not in DEFAULT_PATHS:
            raise ValueError(f"不支持的层级：{layer}，仅支持 ADS、DWS、DIM")
        if layer not in layers:
            layers.append(layer)
    if not layers:
        raise ValueError("层级列表不能为空")
    return layers


def parse_layer(value):
    layer = str(value or "").strip().upper()
    if layer not in DEFAULT_PATHS:
        raise ValueError(f"不支持的层级：{layer}，仅支持 ADS、DWS、DIM")
    return layer


def normalize_paths(config):
    paths = dict(DEFAULT_PATHS)
    configured = config.get("paths") or config.get("endpoints") or {}
    if not isinstance(configured, dict):
        raise ValueError("paths/endpoints 必须是 JSON 对象")
    for key, value in configured.items():
        layer = str(key).strip().upper()
        if layer in DEFAULT_PATHS and value:
            paths[layer] = str(value)
    return paths


def normalize_preview_paths(config):
    paths = dict(DEFAULT_PREVIEW_PATHS)
    configured = config.get("preview_paths") or config.get("previewPaths") or {}
    if not isinstance(configured, dict):
        raise ValueError("preview_paths/previewPaths 必须是 JSON 对象")
    for key, value in configured.items():
        layer = str(key).strip().upper()
        if layer in DEFAULT_PREVIEW_PATHS and value:
            paths[layer] = str(value)
    return paths


def normalize_child_paths(config):
    paths = dict(DEFAULT_CHILD_PATHS)
    configured = config.get("child_paths") or config.get("childPaths") or {}
    if not isinstance(configured, dict):
        raise ValueError("child_paths/childPaths 必须是 JSON 对象")
    for key, value in configured.items():
        layer = str(key).strip().upper()
        if layer in DEFAULT_CHILD_PATHS and value:
            paths[layer] = str(value)
    return paths


def build_endpoint(base_url, path):
    path = str(path).strip()
    if path.startswith("http://") or path.startswith("https://"):
        return path
    base = str(base_url).rstrip("/") + "/"
    return urljoin(base, path.lstrip("/"))


def build_preview_endpoint(base_url, path, table_id):
    endpoint = build_endpoint(base_url, path)
    return build_node_preview_endpoint(endpoint, table_id)


def build_node_preview_endpoint(endpoint, table_id):
    separator = "&" if "?" in endpoint else "?"
    return f"{endpoint}{separator}{urlencode({'tableId': str(table_id).strip()})}"


def build_table_child_endpoint(base_url, path, table_name):
    endpoint = build_endpoint(base_url, path)
    separator = "&" if "?" in endpoint else "?"
    return f"{endpoint}{separator}{urlencode({'tableName': str(table_name).strip()})}"


def resolve_inputs(args, environ=None, login_token_func=None):
    environ = os.environ if environ is None else environ
    config = load_config(args.config)
    layers = parse_layers(args.layers)
    paths = normalize_paths(config)
    base_url, token, timeout = resolve_api_base_url_and_token(
        args,
        config,
        environ=environ,
        login_token_func=login_token_func,
    )
    payload = dict(DEFAULT_TABLE_LIST_PAYLOAD)
    payload.update(config.get("payload") or {})
    payload.update(load_extra_json(args.extra_json, args.extra_json_file))
    payload.update(parse_extra_fields(args.extra))
    endpoints = {layer: build_endpoint(base_url, paths[layer]) for layer in layers}
    return {
        "base_url": base_url,
        "endpoints": endpoints,
        "token": token,
        "timeout": timeout,
        "payload": payload,
    }


def resolve_table_child_inputs(args, environ=None, login_token_func=None, token=None):
    environ = os.environ if environ is None else environ
    config = load_config(args.config)
    layer = parse_layer(args.layer)
    table_name = str(args.table_name or "").strip()
    if not table_name:
        raise ValueError("table-child 必须提供 --table-name")
    paths = normalize_child_paths(config)
    preview_paths = normalize_preview_paths(config)
    if token:
        # 批量任务复用同一个 token，避免每张表都走一次登录。
        base_url, timeout = resolve_api_endpoint_context(args, config, environ=environ)[:2]
    else:
        base_url, token, timeout = resolve_api_base_url_and_token(
            args,
            config,
            environ=environ,
            login_token_func=login_token_func,
        )
    return {
        "layer": layer,
        "table_name": table_name,
        "endpoint": build_table_child_endpoint(base_url, paths[layer], table_name),
        "preview_endpoint": build_endpoint(base_url, preview_paths[layer]),
        "token": token,
        "timeout": timeout,
    }


def resolve_preview_inputs(args, environ=None, login_token_func=None):
    environ = os.environ if environ is None else environ
    config = load_config(args.config)
    layer = parse_layer(args.layer)
    table_id = str(args.table_id or "").strip()
    if not table_id:
        raise ValueError("preview-sql 必须提供 --table-id")
    paths = normalize_preview_paths(config)
    base_url, token, timeout = resolve_api_base_url_and_token(
        args,
        config,
        environ=environ,
        login_token_func=login_token_func,
    )
    return {
        "layer": layer,
        "table_id": table_id,
        "endpoint": build_preview_endpoint(base_url, paths[layer], table_id),
        "token": token,
        "timeout": timeout,
    }


def is_transient_network_error(error):
    """判断异常是否为可重试的瞬时网络错误。

    BI 服务在批量拉取时偶发直接断开连接（RemoteDisconnected / ConnectionReset /
    超时），这类错误与表和 SQL 无关，重试即可成功；HTTP 401/403 等鉴权错误不在此列。
    """
    if isinstance(error, HTTPError):
        return int(getattr(error, "code", 0) or 0) in TRANSIENT_HTTP_STATUSES
    return isinstance(error, OSError)


def read_request_body(request, timeout=DEFAULT_TIMEOUT, action="queryTablelist", attempts=None):
    """读取 URL 响应；瞬时网络错误按指数退避自动重试。"""
    max_attempts = max(1, int(attempts or REQUEST_RETRY_ATTEMPTS))
    last_error = None
    for attempt in range(1, max_attempts + 1):
        try:
            with dv_execute_query.open_request(request, timeout=timeout) as response:
                return response.read().decode("utf-8")
        except HTTPError as exc:
            response_body = exc.read().decode("utf-8", errors="replace")
            message = f"HTTP {exc.code}: {response_body}"
            if (exc.code == 401 or is_token_expired_text(message)) and TOKEN_UPDATE_HINT not in message:
                message = f"{message}。{TOKEN_UPDATE_HINT}"
            error = TableListError(message)
            error.http_status = int(exc.code or 0)
            last_error = error
            if not is_transient_network_error(exc) or attempt >= max_attempts:
                raise error from exc
        except URLError as exc:
            last_error = TableListError(f"请求 {action} 接口失败: {exc.reason}")
            if attempt >= max_attempts:
                raise last_error from exc
        except OSError as exc:
            last_error = TableListError(f"请求 {action} 接口失败: {exc}")
            if attempt >= max_attempts:
                raise last_error from exc
        time.sleep(REQUEST_RETRY_BACKOFF_SECONDS * attempt)
    raise last_error if last_error else TableListError(f"请求 {action} 接口失败")


def post_json(endpoint, token, payload=None, timeout=DEFAULT_TIMEOUT):
    body = json.dumps(payload or {}, ensure_ascii=False).encode("utf-8")
    request = Request(
        endpoint,
        data=body,
        headers={
            "Authorization": normalize_token(token),
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
        method="POST",
    )
    response_body = read_request_body(request, timeout=timeout, action="queryTablelist")
    try:
        return json.loads(response_body)
    except json.JSONDecodeError as exc:
        raise TableListError(f"接口返回的不是合法 JSON: {response_body[:500]}") from exc


def get_json(endpoint, token, timeout=DEFAULT_TIMEOUT):
    request = Request(
        endpoint,
        headers={
            "Authorization": normalize_token(token),
            "Accept": "application/json",
        },
        method="GET",
    )
    response_body = read_request_body(request, timeout=timeout, action="previewChildItemSql")
    try:
        return json.loads(response_body)
    except json.JSONDecodeError as exc:
        raise TableListError(f"接口返回的不是合法 JSON: {response_body[:500]}") from exc


def first_existing_key(mapping, keys):
    for key in keys:
        if key in mapping:
            return key
    return ""


def int_or_none(value):
    if value in (None, ""):
        return None
    try:
        return int(str(value).strip())
    except (TypeError, ValueError):
        return None


def table_list_page_controls(payload):
    if not isinstance(payload, dict):
        return "", "", 1, DEFAULT_TABLE_LIST_PAYLOAD["pageSize"]
    page_number_key = first_existing_key(payload, PAGE_NUMBER_KEYS)
    page_size_key = first_existing_key(payload, PAGE_SIZE_KEYS)
    page_number = int_or_none(payload.get(page_number_key)) or 1
    page_size = int_or_none(payload.get(page_size_key)) or DEFAULT_TABLE_LIST_PAYLOAD["pageSize"]
    return page_number_key, page_size_key, max(1, page_number), max(1, page_size)


def find_total_count(value):
    if not isinstance(value, dict):
        return None
    for key in TOTAL_COUNT_KEYS:
        total = int_or_none(value.get(key))
        if total is not None and total >= 0:
            return total
    for key in TOTAL_CONTAINER_KEYS:
        nested = value.get(key)
        if isinstance(nested, dict):
            total = find_total_count(nested)
            if total is not None:
                return total
    return None


def rows_signature(rows):
    try:
        return json.dumps(rows, ensure_ascii=False, sort_keys=True, default=str)
    except TypeError:
        return repr(rows)


def fetch_table_list_pages(endpoint, token, payload, timeout, post_json_func):
    base_payload = dict(payload or {})
    page_number_key, page_size_key, page_number, page_size = table_list_page_controls(base_payload)
    if not page_number_key or not page_size_key:
        raw_payload = post_json_func(endpoint, token, base_payload, timeout=timeout)
        return [raw_payload], parse_response_rows(raw_payload)

    raw_pages = []
    rows = []
    seen_page_signatures = set()
    for _index in range(MAX_TABLE_LIST_PAGE_REQUESTS):
        request_payload = dict(base_payload)
        request_payload[page_number_key] = page_number
        request_payload[page_size_key] = page_size
        raw_payload = post_json_func(endpoint, token, request_payload, timeout=timeout)
        page_rows = parse_response_rows(raw_payload)
        if page_rows:
            signature = rows_signature(page_rows)
            if signature in seen_page_signatures:
                break
            seen_page_signatures.add(signature)

        raw_pages.append(raw_payload)
        rows.extend(page_rows)
        total = find_total_count(raw_payload)
        if total is not None and len(rows) >= total:
            break
        if not page_rows or len(page_rows) < page_size:
            break
        page_number += 1
    else:
        raise TableListError(f"queryTablelist 分页超过 {MAX_TABLE_LIST_PAGE_REQUESTS} 页，已停止以避免无限请求")
    return raw_pages, rows


def fetch_table_lists(endpoints, token, payload=None, timeout=DEFAULT_TIMEOUT, post_json_func=None):
    post_json_func = post_json_func or post_json
    tables = []
    raw_by_layer = {}
    layer_counts = {}
    for layer, endpoint in endpoints.items():
        raw_pages, rows = fetch_table_list_pages(endpoint, token, payload or {}, timeout, post_json_func)
        raw_by_layer[layer] = raw_pages[0] if len(raw_pages) == 1 else raw_pages
        normalized_rows = [normalize_table_record(layer, row) for row in rows]
        tables.extend(normalized_rows)
        layer_counts[layer] = len(normalized_rows)
    return {
        "layer_counts": layer_counts,
        "tables": tables,
        "raw": raw_by_layer,
    }


def fetch_preview_sql(layer, table_id, endpoint, token, timeout=DEFAULT_TIMEOUT, get_json_func=None):
    get_json_func = get_json_func or get_json
    raw_payload = get_json_func(endpoint, token, timeout=timeout)
    sql = parse_preview_sql(raw_payload)
    return {
        "layer": layer,
        "table_id": str(table_id),
        "sql": sql,
        "sql_length": len(sql),
        "raw": raw_payload,
    }


def fetch_table_child_nodes(layer, table_name, endpoint, token, timeout=DEFAULT_TIMEOUT, get_json_func=None):
    get_json_func = get_json_func or get_json
    raw_payload = get_json_func(endpoint, token, timeout=timeout)
    rows = parse_response_rows(raw_payload)
    nodes = [normalize_child_node(row) for row in rows]
    return {
        "layer": layer,
        "table_name": str(table_name),
        "node_count": len(nodes),
        "nodes": nodes,
        "raw": raw_payload,
    }


def is_caliber_prefix_node(item_name):
    """判断节点是否为「口径前置」节点。

    口径前置是取数口径的主节点；同表还常挂着 _F5 等变体节点或不同源层
    （SQL_DWS_ / SQL_HDW_ / 可视化_）节点，合并会导致多段 INSERT 拼接到同一张表。
    """
    return CALIBER_PREFIX_KEYWORD in str(item_name or "")


def is_caliber_prefix_variant(item_name):
    """「口径前置」节点的变体：口径前置之后还带后缀（如 _F5）。

    本体（以「口径前置」结尾）优先于变体；两者在清单中的先后顺序并不固定，
    不能靠顺序决胜。
    """
    name = str(item_name or "").strip()
    index = name.find(CALIBER_PREFIX_KEYWORD)
    if index < 0:
        return False
    return bool(name[index + len(CALIBER_PREFIX_KEYWORD):].strip())


def select_primary_logic_node(nodes):
    """从多个启用节点中选出唯一下钻主节点。

    优先级：口径前置 > SQL_SKILL_ > SQL_DWS_ > SQL_HDW_ > 可视化_ > 其它。
    口径前置内部再分两级：优先「口径前置」本体，_F5 等变体次之
    （两者清单顺序不稳定，不能靠顺序决胜）。
    同级别取 seqNo 靠前者。始终只返回一个节点。
    """
    if not nodes:
        return None

    def sort_key(node):
        item_name = str(node.get("item_name") or "").strip()
        if is_caliber_prefix_node(item_name):
            # 口径前置本体优先于 _F5 等变体
            tier = 0 if not is_caliber_prefix_variant(item_name) else 1
        elif item_name.startswith("SQL_SKILL_"):
            tier = 2
        elif item_name.startswith("SQL_DWS_"):
            tier = 3
        elif item_name.startswith("SQL_HDW_"):
            tier = 4
        elif item_name.startswith("可视化_"):
            tier = 5
        else:
            tier = 6
        try:
            seq = int(str(node.get("seq_no") or 0).strip())
        except (TypeError, ValueError):
            seq = 0
        return (tier, seq, item_name)

    return sorted(nodes, key=sort_key)[0]


def fetch_table_logic(
    layer,
    table_name,
    endpoint,
    preview_endpoint,
    token,
    timeout=DEFAULT_TIMEOUT,
    include_disabled=False,
    get_json_func=None,
):
    get_json_func = get_json_func or get_json
    raw_payload = get_json_func(endpoint, token, timeout=timeout)
    rows = parse_response_rows(raw_payload)
    nodes = [normalize_child_node(row) for row in rows]
    logic_nodes = [node for node in nodes if include_disabled or node["enabled"]]
    # 同一张表下多个启用节点只取一个：口径前置优先，其余按源层优先级择一。
    # 否则各节点 SQL 会拼成多段 INSERT INTO 同表，导致字段集与口径相互污染。
    selected_node = select_primary_logic_node(logic_nodes)
    if selected_node is None:
        return {"allDataSql": "", "node_names": []}
    logic_nodes = [selected_node]
    node_names = []
    seen_node_names = set()
    for node in logic_nodes:
        node_name = str(node.get("item_name") or "").strip()
        if node_name and node_name not in seen_node_names:
            seen_node_names.add(node_name)
            node_names.append(node_name)
    all_data_sql_values = []
    for node in logic_nodes:
        node_id = str(node.get("node_id") or "").strip()
        if not node_id:
            continue
        preview_node_endpoint = build_node_preview_endpoint(preview_endpoint, node_id)
        preview_payload = get_json_func(preview_node_endpoint, token, timeout=timeout)
        sql = parse_preview_sql(preview_payload)
        if is_usable_sql(sql):
            all_data_sql_values.append(sql)
    return {
        "allDataSql": "\n\n".join(all_data_sql_values),
        "node_names": node_names,
    }


def parse_response_rows(payload):
    if isinstance(payload, list):
        return normalize_row_list(payload)
    if not isinstance(payload, dict):
        raise TableListError(f"无法解析接口返回类型: {type(payload).__name__}")
    ensure_success(payload)
    rows_source = find_rows_source(payload)
    return normalize_rows(rows_source)


def parse_preview_sql(payload):
    if isinstance(payload, str):
        return payload
    if not isinstance(payload, dict):
        raise TableListError(f"无法解析 previewChildItemSql 返回类型: {type(payload).__name__}")
    ensure_success(payload)
    sql = find_sql_value(payload)
    if sql is None:
        raise TableListError("previewChildItemSql 响应中未找到 SQL 字段")
    return str(sql)


def ensure_success(payload):
    success = payload.get("success")
    if success is False:
        raise TableListError(extract_error_message(payload))
    if success is True:
        return
    code = payload.get("code")
    if code not in (None, 0, "0", 200, "200"):
        raise TableListError(extract_error_message(payload))


def extract_error_message(payload):
    message = find_error_message(payload)
    if not message:
        message = json.dumps(payload, ensure_ascii=False)[:500]
    if is_token_expired_text(f"{message} {json.dumps(payload, ensure_ascii=False, default=str)}"):
        if TOKEN_UPDATE_HINT not in message:
            message = f"{message}。{TOKEN_UPDATE_HINT}"
    return message


def find_error_message(value):
    if isinstance(value, dict):
        for key in ERROR_MESSAGE_KEYS:
            message = value.get(key)
            if message:
                return str(message)
        for nested_value in value.values():
            message = find_error_message(nested_value)
            if message:
                return message
    elif isinstance(value, list):
        for item in value:
            message = find_error_message(item)
            if message:
                return message
    return ""


def is_token_expired_text(text):
    lowered = str(text or "").lower()
    return any(marker in lowered for marker in TOKEN_EXPIRED_MARKERS)


def find_rows_source(payload):
    for key in ROW_LIST_KEYS:
        if key in payload:
            return payload
    for key in CONTAINER_KEYS:
        value = payload.get(key)
        if isinstance(value, list):
            return value
        if isinstance(value, dict):
            nested = find_rows_source(value)
            if nested is not None:
                return nested
    return payload.get("data", payload)


def normalize_rows(source):
    if source is None:
        return []
    if isinstance(source, list):
        return normalize_row_list(source)
    if isinstance(source, dict):
        if has_columns_and_rows(source):
            return rows_from_columns(source)
        for key in ROW_LIST_KEYS:
            value = source.get(key)
            if isinstance(value, list):
                return normalize_row_list(value)
        return [source]
    raise TableListError(f"无法解析结果行类型: {type(source).__name__}")


def normalize_row_list(rows):
    if not rows:
        return []
    if all(isinstance(row, dict) for row in rows):
        return rows
    if all(not isinstance(row, (dict, list, tuple)) for row in rows):
        return [{"value": row} for row in rows]
    raise TableListError("结果行不是对象；请确认接口是否返回 columns + rows 结构")


def has_columns_and_rows(source):
    return "columns" in source and "rows" in source and isinstance(source["rows"], list)


def rows_from_columns(source):
    columns = normalize_columns(source["columns"])
    rows = []
    for row in source["rows"]:
        if isinstance(row, dict):
            rows.append(row)
            continue
        if not isinstance(row, (list, tuple)):
            raise TableListError("columns + rows 结构中的行不是数组")
        rows.append({columns[index]: row[index] if index < len(row) else None for index in range(len(columns))})
    return rows


def normalize_columns(columns):
    result = []
    for index, column in enumerate(columns):
        if isinstance(column, dict):
            name = column.get("name") or column.get("field") or column.get("key") or column.get("title")
        else:
            name = column
        result.append(str(name or f"column_{index + 1}"))
    return result


def normalize_table_record(layer, row):
    if not isinstance(row, dict):
        row = {"value": row}
    table_name = extract_table_name(row)
    return {
        "layer": layer,
        "table_id": extract_table_id(row),
        "table_name": table_name,
        "raw": row,
    }


def normalize_child_node(row):
    if not isinstance(row, dict):
        row = {"value": row}
    is_del = normalize_flag_value(row.get("isDel"))
    is_enable = normalize_flag_value(row.get("isEnable"))
    return {
        "node_id": str(first_present(row.get("id"), row.get("nodeId"), row.get("node_id"), "")),
        "seq_no": first_present(row.get("seqNo"), row.get("seq_no"), row.get("sequence"), ""),
        "item_name": str(first_present(row.get("itemName"), row.get("item_name"), row.get("name"), "")),
        "table_name": str(first_present(row.get("tableName"), row.get("table_name"), "")),
        "table_type": str(first_present(row.get("tableType"), row.get("table_type"), "")),
        "is_del": is_del,
        "is_enable": is_enable,
        "enabled": is_del == 0 and is_enable == 0,
        "has_sql": child_node_has_sql(row),
        "raw": row,
    }


def normalize_flag_value(value):
    if value in (None, ""):
        return None
    if isinstance(value, bool):
        return int(value)
    try:
        return int(str(value).strip())
    except (TypeError, ValueError):
        return value


def child_node_has_sql(row):
    for key in NODE_SQL_KEYS:
        value = row.get(key)
        if isinstance(value, str) and value.strip():
            return True
    return False


def is_usable_sql(sql):
    if not isinstance(sql, str):
        return False
    stripped = sql.strip()
    if not stripped:
        return False
    compact = re.sub(r"[\s;]+", " ", stripped).strip().upper()
    return bool(compact) and not all(part == "NULL" for part in compact.split())


def extract_child_node_scripts(node):
    raw = node.get("raw") or {}
    scripts = []
    for key in TABLE_LOGIC_SQL_KEYS:
        sql = raw.get(key)
        if not isinstance(sql, str) or not sql.strip():
            continue
        scripts.append({
            "node_id": node.get("node_id", ""),
            "seq_no": node.get("seq_no", ""),
            "item_name": node.get("item_name", ""),
            "table_name": node.get("table_name", ""),
            "table_type": node.get("table_type", ""),
            "enabled": node.get("enabled", False),
            "is_del": node.get("is_del"),
            "is_enable": node.get("is_enable"),
            "sql_key": key,
            "sql": sql,
            "sql_length": len(sql),
            "raw": raw,
        })
    return scripts


def extract_table_id(row):
    for key in TABLE_ID_KEYS:
        value = row.get(key)
        if value not in (None, ""):
            return str(value).strip()
    return ""


def extract_table_name(row):
    for key in TABLE_NAME_KEYS:
        value = row.get(key)
        if value not in (None, ""):
            return str(value).strip()
    for value in row.values():
        if isinstance(value, str) and value.strip():
            return value.strip()
    return json.dumps(row, ensure_ascii=False, default=str)


def find_sql_value(value):
    if isinstance(value, dict):
        for key in SQL_KEYS:
            sql = value.get(key)
            if isinstance(sql, str) and sql.strip():
                return sql
        for nested_value in value.values():
            sql = find_sql_value(nested_value)
            if sql is not None:
                return sql
    elif isinstance(value, list):
        for item in value:
            sql = find_sql_value(item)
            if sql is not None:
                return sql
    return None


def write_result(result, output_path=None, output_format="json"):
    text = render_result(result, output_format)
    if output_path:
        path = Path(output_path)
        path.parent.mkdir(parents=True, exist_ok=True)
        if output_format == "csv":
            with path.open("w", encoding="utf-8-sig", newline="") as f:
                writer = csv.writer(f)
                write_csv_rows(writer, result)
            return path
        path.write_text(text, encoding="utf-8")
        return path
    sys.stdout.write(text)
    if not text.endswith("\n"):
        sys.stdout.write("\n")
    return None


def render_result(result, output_format="json"):
    if output_format == "json":
        return json.dumps(result, ensure_ascii=False, indent=2, default=str)
    if output_format == "csv":
        lines = csv_rows(result)
        return "\n".join(",".join(csv_escape(cell) for cell in line) for line in lines)
    if output_format == "md":
        if is_preview_result(result):
            return render_preview_markdown(result)
        if is_table_logic_result(result):
            return render_table_logic_markdown(result)
        if is_table_child_result(result):
            return render_table_child_markdown(result)
        lines = ["| 层级 | 表名 |", "| --- | --- |"]
        for row in result.get("tables", []):
            lines.append(f"| {escape_md(row.get('layer', ''))} | {escape_md(row.get('table_name', ''))} |")
        return "\n".join(lines)
    raise ValueError(f"不支持的输出格式：{output_format}")


def is_preview_result(result):
    return isinstance(result, dict) and "sql" in result and "table_id" in result


def is_table_child_result(result):
    return isinstance(result, dict) and "nodes" in result and "node_count" in result


def is_table_logic_result(result):
    return isinstance(result, dict) and set(result.keys()) == {"allDataSql"}


def csv_rows(result):
    if is_preview_result(result):
        return [
            ["layer", "table_id", "sql", "raw"],
            [
                result.get("layer", ""),
                result.get("table_id", ""),
                result.get("sql", ""),
                json.dumps(result.get("raw", {}), ensure_ascii=False, default=str),
            ],
        ]
    if is_table_logic_result(result):
        return [["allDataSql"], [result.get("allDataSql", "")]]
    if is_table_child_result(result):
        lines = [["layer", "table_name", "node_id", "seq_no", "item_name", "enabled", "has_sql", "raw"]]
        for row in result.get("nodes", []):
            lines.append([
                result.get("layer", ""),
                result.get("table_name", ""),
                row.get("node_id", ""),
                row.get("seq_no", ""),
                row.get("item_name", ""),
                "true" if row.get("enabled") else "false",
                "true" if row.get("has_sql") else "false",
                json.dumps(row.get("raw", {}), ensure_ascii=False, default=str),
            ])
        return lines
    lines = [["layer", "table_name", "raw"]]
    for row in result.get("tables", []):
        lines.append([
            row.get("layer", ""),
            row.get("table_name", ""),
            json.dumps(row.get("raw", {}), ensure_ascii=False, default=str),
        ])
    return lines


def write_csv_rows(writer, result):
    for row in csv_rows(result):
        writer.writerow(row)


def render_preview_markdown(result):
    return "\n".join([
        f"层级：{result.get('layer', '')}",
        f"表节点 ID：{result.get('table_id', '')}",
        "",
        "```sql",
        str(result.get("sql", "")),
        "```",
    ])


def render_table_child_markdown(result):
    lines = [
        f"层级：{result.get('layer', '')}",
        f"表名：{result.get('table_name', '')}",
        f"节点数：{result.get('node_count', 0)}",
        "",
        "| 节点 ID | 顺序 | 节点名称 | 是否启用 | 是否包含 SQL |",
        "| --- | --- | --- | --- | --- |",
    ]
    for row in result.get("nodes", []):
        lines.append(
            "| "
            + " | ".join([
                escape_md(row.get("node_id", "")),
                escape_md(row.get("seq_no", "")),
                escape_md(row.get("item_name", "")),
                "是" if row.get("enabled") else "否",
                "是" if row.get("has_sql") else "否",
            ])
            + " |"
        )
    return "\n".join(lines)


def render_table_logic_markdown(result):
    return str(result.get("allDataSql", ""))


def csv_escape(value):
    value = str(value)
    if any(ch in value for ch in [",", "\"", "\n", "\r"]):
        return "\"" + value.replace("\"", "\"\"") + "\""
    return value


def escape_md(value):
    return str(value).replace("|", "\\|").replace("\n", "<br>")


def build_arg_parser():
    parser = argparse.ArgumentParser(description="通过 appIndicator API 获取 ADS/DWS/DIM 表列表")
    parser.add_argument("--action", choices=("list", "preview-sql", "table-child", "table-logic"), default="list", help="执行动作：list 获取表清单；preview-sql 获取指定表节点抽取 SQL；table-child 获取单表作业节点；table-logic 获取单表抽取逻辑")
    parser.add_argument("--config", default=str(DEFAULT_CONFIG_PATH), help="配置文件路径")
    parser.add_argument("--base-url", help="临时覆盖 appIndicator API base URL；默认从 dv.endpoint 推导")
    parser.add_argument("--token", help="临时覆盖 appIndicator API token；默认复用 DV token/登录配置")
    parser.add_argument("--layers", default="ads,dws,dim", help="要查询的层级，逗号分隔：ads,dws,dim")
    parser.add_argument("--layer", help="preview-sql/table-child 使用的单个层级：ads、dws、dim")
    parser.add_argument("--table-id", help="preview-sql 使用的表节点 ID")
    parser.add_argument("--table-name", help="table-child 使用的表名")
    parser.add_argument("--timeout", type=int, help="请求超时时间，单位秒")
    parser.add_argument("--extra", action="append", default=[], help="追加请求体字段，格式 key=value")
    parser.add_argument("--extra-json", help="追加请求体 JSON 对象")
    parser.add_argument("--extra-json-file", help="从文件读取追加请求体 JSON 对象")
    parser.add_argument("--include-disabled", action="store_true", help="table-logic 同时返回非启用节点脚本；默认只返回 isDel=0 且 isEnable=0 的启用节点脚本")
    parser.add_argument("--format", choices=("json", "csv", "md"), default="json", help="输出格式")
    parser.add_argument("--output", help="输出文件路径；不传则输出到 stdout")
    return parser


def main(argv=None):
    parser = build_arg_parser()
    args = parser.parse_args(argv)
    if args.action == "preview-sql":
        resolved = resolve_preview_inputs(args)
        result = fetch_preview_sql(
            resolved["layer"],
            resolved["table_id"],
            resolved["endpoint"],
            resolved["token"],
            timeout=resolved["timeout"],
        )
    elif args.action == "table-child":
        resolved = resolve_table_child_inputs(args)
        result = fetch_table_child_nodes(
            resolved["layer"],
            resolved["table_name"],
            resolved["endpoint"],
            resolved["token"],
            timeout=resolved["timeout"],
        )
    elif args.action == "table-logic":
        resolved = resolve_table_child_inputs(args)
        result = fetch_table_logic(
            resolved["layer"],
            resolved["table_name"],
            resolved["endpoint"],
            resolved["preview_endpoint"],
            resolved["token"],
            timeout=resolved["timeout"],
            include_disabled=args.include_disabled,
        )
    else:
        resolved = resolve_inputs(args)
        result = fetch_table_lists(
            resolved["endpoints"],
            token=resolved["token"],
            payload=resolved["payload"],
            timeout=resolved["timeout"],
        )
    write_result(result, args.output, args.format)
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (TableListError, ValueError) as exc:
        print(f"错误: {exc}", file=sys.stderr)
        raise SystemExit(1)
