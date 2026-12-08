#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
通过 appIndicator API 查询指标口径定义，并输出画布指标清单。
"""

import argparse
import json
import os
import re
import sys
import time
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import parse_qsl, urlencode, urljoin, urlsplit, urlunsplit
from urllib.request import Request, urlopen


RUNTIME_ROOT = Path(__file__).resolve().parents[1]
DV_EXECUTOR_SCRIPTS = RUNTIME_ROOT / "scripts"
if str(DV_EXECUTOR_SCRIPTS) not in sys.path:
    sys.path.insert(0, str(DV_EXECUTOR_SCRIPTS))

import execute_query as dv_execute_query


INDICATOR_CODE_PATTERN = re.compile(r"[A-Z]{2,5}\d{6,12}(?:_\d+)?")
CALIBER_SUFFIX_PATTERN = re.compile(r"^([A-Z]{2,5}\d{6,12})_\d+$", re.IGNORECASE)
DV_CONFIG_PATH = RUNTIME_ROOT / "config" / "bi_delivery.json"
DEFAULT_DETAIL_PATH = "/prod-api/indicator/caliber/getIndicatorCaliberDefinition"
DEFAULT_PREVIEW_SQL_PATH = "/prod-api/appIndicator/previewSql"
DEFAULT_INDICATOR_INFO_PATH = "/prod-api/appIndicator/getIndicatorDetail"
DEFAULT_CALIBER_DETAILS_PATH = "/prod-api/appIndicator/getCaliberDetails"
DEFAULT_TIMEOUT = dv_execute_query.DEFAULT_TIMEOUT
ERROR_MESSAGE_KEYS = ("msg", "message", "error", "errorMessage", "warnMsg")
SQL_TEXT_KEYS = ("sql", "previewSql", "preview_sql", "sqlMiddle", "sql_middle", "data")
DETAIL_CODE_KEYS = ("caliberCode", "caliber_code", "indicatorCaliberCode", "indicator_caliber_code")
CHILD_CALIBER_LIST_KEYS = ("dependCalibers", "childCaliberList", "childCalibers", "children", "indicators")
CHILD_CALIBER_OBJECT_KEYS = ("fzIndicator", "fmIndicator", "moleculeIndicator", "denominatorIndicator")
INDICATOR_TYPE_LABELS = {
    "0": "原子指标",
    "1": "派生指标",
    "2": "复合指标",
}
TOKEN_EXPIRED_MARKERS = ("token已经过期", "token 已经过期", "token过期", "token expired")
TOKEN_UPDATE_HINT = (
    "请检查当前工具脚本来源配置中的 DV 登录或 Token 配置，"
    "或临时设置 DV_API_TOKEN / --token 后重跑。"
)


class IndicatorDefinitionError(RuntimeError):
    """appIndicator 指标定义接口返回错误时抛出。"""


def parse_indicator_ids(text):
    result = []
    seen = set()
    for match in INDICATOR_CODE_PATTERN.findall(str(text or "").upper()):
        if match not in seen:
            seen.add(match)
            result.append(match)
    return result


def load_indicator_ids(ids_file):
    path = Path(ids_file)
    if path.suffix.lower() == ".json":
        data = json.loads(path.read_text(encoding="utf-8"))
        return parse_indicator_ids(",".join(str(item) for item in data))
    return parse_indicator_ids(path.read_text(encoding="utf-8"))


def resolve_indicator_ids(indicator_id=None, ids_file=None):
    if indicator_id:
        indicator_ids = parse_indicator_ids(indicator_id)
        if not indicator_ids:
            raise ValueError(f"指标口径 ID 不合法：{indicator_id}")
        return indicator_ids
    if ids_file:
        return load_indicator_ids(ids_file)
    raise ValueError("请通过 --indicator-id 或 --ids-file 提供指标口径 ID")


def load_named_db_config(config_path, source_name):
    """保留旧入口签名；API 查询不再使用 ODR 表配置。"""
    with open(config_path, "r", encoding="utf-8") as f:
        config = json.load(f)

    if "data_sources" not in config:
        db_config = config.get("database", config)
        schema = db_config.get("schema", "public")
        return {key: value for key, value in db_config.items() if key not in {"type", "schema"}}, schema

    source = config["data_sources"].get(source_name)
    if not source:
        raise ValueError(f"config.json 中缺少 data_sources.{source_name} 配置")
    schema = source.get("schema", "public")
    db_config = {key: value for key, value in source.items() if key not in {"type", "schema"}}
    return db_config, schema


def first_present(*values):
    return dv_execute_query.first_present(*values)


def normalize_text(value):
    if value is None:
        return ""
    return str(value).strip()


def normalize_token(token):
    token = normalize_text(token)
    if not token:
        raise ValueError("缺少 API token，请配置 DV 登录账号密码，或设置 DV_API_TOKEN / --token")
    return token if token.lower().startswith("bearer ") else f"Bearer {token}"


def strip_caliber_suffix(indicator_id):
    match = CALIBER_SUFFIX_PATTERN.match(normalize_text(indicator_id))
    return match.group(1).upper() if match else normalize_text(indicator_id)


def indicator_id_candidates(indicator_id):
    requested = normalize_text(indicator_id)
    base = strip_caliber_suffix(requested)
    values = [requested]
    if base and base.upper() != requested.upper():
        values.append(base)
    return [value for value in values if value]


def build_endpoint(base_url, path):
    path = normalize_text(path) or DEFAULT_DETAIL_PATH
    if path.startswith(("http://", "https://")):
        return path
    if not base_url:
        raise ValueError("缺少 appIndicator API 基础地址，无法拼接接口地址")
    base = normalize_text(base_url).rstrip("/") + "/"
    return urljoin(base, path.lstrip("/"))


def base_url_from_dv_endpoint(endpoint):
    parts = urlsplit(str(endpoint or ""))
    if not parts.scheme or not parts.netloc:
        raise ValueError("DV endpoint 必须包含协议、IP 和端口，才能推导 appIndicator API 基础地址")
    return urlunsplit((parts.scheme, parts.netloc, "", "", ""))


def build_detail_url(base_url, path, indicator_id):
    return build_query_url(base_url, path, "indicatorId", indicator_id)


def build_query_url(base_url, path, param_name, param_value):
    param_value = normalize_text(param_value)
    if not param_value:
        raise ValueError(f"缺少 {param_name} 参数")

    endpoint = build_endpoint(base_url, path)
    parts = urlsplit(endpoint)
    if not parts.scheme or not parts.netloc:
        raise ValueError(f"指标详情接口地址不合法: {endpoint}")
    query_items = [
        (key, value)
        for key, value in parse_qsl(parts.query, keep_blank_values=True)
        if key != param_name
    ]
    query_items.append((param_name, param_value))
    return urlunsplit(
        (
            parts.scheme,
            parts.netloc,
            parts.path,
            urlencode(query_items),
            parts.fragment,
        )
    )


def is_caliber_definition_post_path(path):
    return "/indicator/caliber/getindicatorcaliberdefinition" in normalize_text(path).lower()


def build_detail_payload(indicator_id):
    indicator_id = normalize_text(indicator_id)
    if not indicator_id:
        raise ValueError("缺少指标口径 ID")
    return {
        "indicatorId": strip_caliber_suffix(indicator_id),
        "indicatorCaliberCode": indicator_id,
        "indicatorGatherIndexId": indicator_id,
        "standardId": "",
        "dimXName": "",
        "statisticPeriod": "month",
        "seriesName": "",
        "seriesType": "2",
        "statisticDims": ["全院"],
        "tableShowType": "row",
        "indicatorGatherId": indicator_id,
        "indicatorGatherName": "",
        "rsOrders": [],
        "tbIndicatorNames": [],
        "tqIndicatorNames": [],
        "startDateKey": "2025-03-01",
        "endDateKey": "2025-03-01 23:59:59",
        "seriesDataFlatMap": False,
        "useIndexAliasName": False,
        "dataShowExt": [],
        "dataShowExtConfig": [],
        "hospitalSoids": [-1],
        "comName": "card1_npDKOSjdO",
        "sameTimeForRequest": False,
        "cardNoDataIsRepair": False,
        "indicatorOrder": "",
        "compositeGroup": False,
        "xDateSupplement": False,
        "tqFlag": 1,
        "hqFlag": 1,
        "logic": [],
        "timKeyShowNum": 6,
        "tableTotal": False,
        "fixedTimeKeyAttr": False,
        "targetFlag": 0,
        "exceptionFlag": 0,
    }


def load_api_config(config_path=None):
    return dv_execute_query.load_config(config_path or DV_CONFIG_PATH)


def resolve_api_inputs(
    config_path=None,
    base_url=None,
    token=None,
    detail_path=None,
    preview_sql_path=None,
    timeout=None,
    environ=None,
    login_token_func=None,
):
    environ = os.environ if environ is None else environ
    config = load_api_config(config_path)
    endpoint = first_present(
        environ.get("DV_EXECUTE_QUERY_URL"),
        config.get("endpoint"),
        config.get("url"),
        dv_execute_query.DEFAULT_ENDPOINT,
    )
    resolved_base_url = first_present(
        base_url,
        environ.get("BI_INDICATOR_DETAIL_BASE_URL"),
        config.get("app_indicator_base_url"),
        config.get("appIndicatorBaseUrl"),
        base_url_from_dv_endpoint(endpoint),
    )
    resolved_detail_path = first_present(
        detail_path,
        config.get("detail_path"),
        config.get("detailPath"),
        config.get("indicator_detail_path"),
        DEFAULT_DETAIL_PATH,
    )
    resolved_preview_sql_path = first_present(
        preview_sql_path,
        config.get("preview_sql_path"),
        config.get("previewSqlPath"),
        DEFAULT_PREVIEW_SQL_PATH,
    )
    resolved_indicator_info_path = first_present(
        config.get("indicator_info_path"),
        config.get("indicatorInfoPath"),
        DEFAULT_INDICATOR_INFO_PATH,
    )
    resolved_caliber_details_path = first_present(
        config.get("caliber_details_path"),
        config.get("caliberDetailsPath"),
        DEFAULT_CALIBER_DETAILS_PATH,
    )
    resolved_timeout = int(first_present(timeout, config.get("timeout"), DEFAULT_TIMEOUT))
    resolved_token = dv_execute_query.resolve_auth_token(
        config,
        endpoint,
        resolved_timeout,
        explicit_token=token,
        environ=environ,
        login_token_func=login_token_func,
        config_path=config_path or DV_CONFIG_PATH,
    )
    return {
        "base_url": resolved_base_url,
        "detail_path": resolved_detail_path,
        "indicator_info_path": resolved_indicator_info_path,
        "caliber_details_path": resolved_caliber_details_path,
        "preview_sql_url": build_endpoint(resolved_base_url, resolved_preview_sql_path),
        "token": resolved_token,
        "timeout": resolved_timeout,
    }


def parse_response_body(body):
    if not body:
        return None
    try:
        return json.loads(body)
    except json.JSONDecodeError as exc:
        raise IndicatorDefinitionError(f"接口返回的不是合法 JSON: {body[:500]}") from exc


def is_token_expired_text(text):
    lowered = str(text or "").lower()
    return any(marker in lowered for marker in TOKEN_EXPIRED_MARKERS)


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


def extract_error_message(payload):
    message = find_error_message(payload)
    if not message:
        message = json.dumps(payload, ensure_ascii=False, default=str)[:500]
    if is_token_expired_text(f"{message} {json.dumps(payload, ensure_ascii=False, default=str)}"):
        if TOKEN_UPDATE_HINT not in message:
            message = f"{message}。{TOKEN_UPDATE_HINT}"
    return message


def ensure_success(payload):
    if not isinstance(payload, dict):
        return
    if payload.get("success") is False:
        raise IndicatorDefinitionError(extract_error_message(payload))
    code = payload.get("code")
    if code not in (None, 0, "0", 200, "200"):
        raise IndicatorDefinitionError(extract_error_message(payload))


def extract_detail_data(payload):
    if isinstance(payload, dict) and "data" in payload:
        return payload.get("data")
    return payload


def get_json(url, token, timeout=DEFAULT_TIMEOUT):
    request = Request(
        url,
        headers={
            "Authorization": normalize_token(token),
            "Accept": "application/json",
        },
        method="GET",
    )
    try:
        with dv_execute_query.open_request(request, timeout=timeout) as response:
            body = response.read().decode("utf-8", errors="replace")
            status_code = response.status
    except HTTPError as exc:
        body = exc.read().decode("utf-8", errors="replace")
        message = f"HTTP {exc.code}: {body}"
        if (exc.code == 401 or is_token_expired_text(message)) and TOKEN_UPDATE_HINT not in message:
            message = f"{message}。{TOKEN_UPDATE_HINT}"
        raise IndicatorDefinitionError(message) from exc
    except URLError as exc:
        raise IndicatorDefinitionError(f"请求指标详情接口失败: {exc.reason}") from exc
    except TimeoutError as exc:
        raise IndicatorDefinitionError(f"请求指标详情接口超时: {exc}") from exc
    return status_code, parse_response_body(body)


def post_json(url, token, payload, timeout=DEFAULT_TIMEOUT):
    body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    request = Request(
        url,
        data=body,
        headers={
            "Authorization": normalize_token(token),
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
        method="POST",
    )
    try:
        with dv_execute_query.open_request(request, timeout=timeout) as response:
            response_body = response.read().decode("utf-8", errors="replace")
            status_code = response.status
    except HTTPError as exc:
        response_body = exc.read().decode("utf-8", errors="replace")
        message = f"HTTP {exc.code}: {response_body}"
        if (exc.code == 401 or is_token_expired_text(message)) and TOKEN_UPDATE_HINT not in message:
            message = f"{message}。{TOKEN_UPDATE_HINT}"
        raise IndicatorDefinitionError(message) from exc
    except URLError as exc:
        raise IndicatorDefinitionError(f"请求指标详情接口失败: {exc.reason}") from exc
    except TimeoutError as exc:
        raise IndicatorDefinitionError(f"请求指标详情接口超时: {exc}") from exc
    return status_code, parse_response_body(response_body)


def extract_sql_text(value):
    if isinstance(value, str):
        return value.strip()
    if isinstance(value, dict):
        for key in SQL_TEXT_KEYS:
            text = extract_sql_text(value.get(key))
            if text:
                return text
        for nested in value.values():
            text = extract_sql_text(nested)
            if text:
                return text
    if isinstance(value, list):
        for item in value:
            text = extract_sql_text(item)
            if text:
                return text
    return ""


def post_preview_sql(url, token, payload, timeout=DEFAULT_TIMEOUT):
    body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    request = Request(
        url,
        data=body,
        headers={
            "Authorization": normalize_token(token),
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
        method="POST",
    )
    try:
        with dv_execute_query.open_request(request, timeout=timeout) as response:
            response_body = response.read().decode("utf-8", errors="replace")
    except HTTPError as exc:
        response_body = exc.read().decode("utf-8", errors="replace")
        message = f"HTTP {exc.code}: {response_body}"
        if (exc.code == 401 or is_token_expired_text(message)) and TOKEN_UPDATE_HINT not in message:
            message = f"{message}。{TOKEN_UPDATE_HINT}"
        raise IndicatorDefinitionError(message) from exc
    except URLError as exc:
        raise IndicatorDefinitionError(f"请求指标口径计算 SQL 预览接口失败: {exc.reason}") from exc
    except TimeoutError as exc:
        raise IndicatorDefinitionError(f"请求指标口径计算 SQL 预览接口超时: {exc}") from exc

    payload = parse_response_body(response_body)
    ensure_success(payload)
    return extract_sql_text(extract_detail_data(payload))


def get_first(mapping, *keys):
    if not isinstance(mapping, dict):
        return None
    for key in keys:
        value = mapping.get(key)
        if value is not None and value != "":
            return value
    return None


def detail_candidates(detail):
    if not isinstance(detail, dict):
        return []
    candidates = [detail]
    for key in (
        "caliber",
        "caliberInfo",
        "indicatorCaliber",
        "indicatorCaliberDetail",
        "appIndicatorCaliber",
        "detail",
    ):
        value = detail.get(key)
        if isinstance(value, dict):
            candidates.append(value)
    for key in ("caliberDetailList", "detailList", "details"):
        value = detail.get(key)
        if isinstance(value, list):
            candidates.extend(item for item in value if isinstance(item, dict))
    return candidates


def get_first_from_detail(detail, *keys):
    for candidate in detail_candidates(detail):
        value = get_first(candidate, *keys)
        if value is not None and value != "":
            return value
    return None


def select_detail_record(detail, requested_indicator_id):
    if isinstance(detail, list):
        if not detail:
            return None
        requested = normalize_text(requested_indicator_id).upper()
        for item in detail:
            if not isinstance(item, dict):
                continue
            code = normalize_text(get_first_from_detail(item, *DETAIL_CODE_KEYS)).upper()
            if code == requested:
                return item
        return next((item for item in detail if isinstance(item, dict)), detail[0])
    return detail


def normalize_indicator_type(value, formula=""):
    text = normalize_text(value).lower()
    if text in ("0", "0.0", "atomic", "原子", "原子指标"):
        return "atomic", "0"
    if text in ("1", "1.0", "derived", "derive", "衍生", "派生", "衍生指标", "派生指标"):
        return "derived", "1"
    if text in ("2", "2.0", "composite", "复合", "复合指标"):
        return "composite", "2"
    return "", ""


def display_indicator_type(value):
    _indicator_type, indicator_type_code = normalize_indicator_type(value)
    return INDICATOR_TYPE_LABELS.get(indicator_type_code, "")


def normalize_supplement_flag(value):
    text = normalize_text(value).lower()
    if text in ("1", "true", "t", "yes", "y", "是", "补录"):
        return True, "是"
    if text in ("0", "false", "f", "no", "n", "否", "非补录"):
        return False, "否"
    return None, ""


def supplement_from_detail(detail):
    value = get_first_from_detail(
        detail,
        "isSupplement",
        "is_supplement",
        "supplement",
        "supplementFlag",
        "isSupplementRule",
    )
    is_supplement, label = normalize_supplement_flag(value)
    if is_supplement is not None:
        return is_supplement, label

    rule_value = get_first_from_detail(detail, "supplementRuleValue", "supplement_rule_value")
    if normalize_text(rule_value):
        return True, "是"
    return None, ""


def preview_value(value):
    return "" if value is None else value


def preview_payload_indicator_id(detail, summary):
    return preview_value(
        first_present(
            get_first_from_detail(detail, "indicatorId", "indicator_id"),
            strip_caliber_suffix(summary.get("caliberCode") or summary.get("indicatorId")),
        )
    )


def preview_sql_payload(detail, summary):
    is_supplement = summary.get("isSupplement")
    is_supplement_value = 1 if is_supplement is True else 0 if is_supplement is False else ""
    return {
        "businessDomainId": preview_value(get_first_from_detail(detail, "businessDomainId", "business_domain_id")),
        "indicatorId": preview_payload_indicator_id(detail, summary),
        "type": preview_value(first_present(get_first_from_detail(detail, "configMode", "config_mode"), get_first_from_detail(detail, "type"), 0)),
        "calculationType": preview_value(get_first_from_detail(detail, "calculationType", "calculation_type")),
        "factTable": preview_value(get_first_from_detail(detail, "factTable", "fact_table")),
        "dimension": preview_value(get_first_from_detail(detail, "dimension")),
        "factMeasure": preview_value(get_first_from_detail(detail, "factMeasure", "fact_measure")),
        "sqlWhere": preview_value(get_first_from_detail(detail, "condition", "sqlWhere", "sql_where")),
        "dependIndex": preview_value(get_first_from_detail(detail, "dependIndex", "depend_indicator", "dependIndicator")),
        "isSupplement": is_supplement_value,
        "hospitalKeys": preview_value(get_first_from_detail(detail, "hospitalKeys", "hospitalKey", "hospital_key")),
        "caliberStartTime": preview_value(get_first_from_detail(detail, "caliberStartTime", "caliber_start_time")),
        "caliberEndTime": preview_value(get_first_from_detail(detail, "caliberEndTime", "caliber_end_time")),
        "pubCaliberPhaseFlag": preview_value(get_first_from_detail(detail, "pubCaliberPhaseFlag", "pub_caliber_phase_flag")),
        "dimKeyMap": preview_value(get_first_from_detail(detail, "dimKeyMap", "dim_key_map")),
        "dimKey": preview_value(get_first_from_detail(detail, "dimKey", "dim_key")),
        "dimFilterType": preview_value(get_first_from_detail(detail, "dimFilterType", "dim_filter_type")),
        "dimTableKj": preview_value(get_first_from_detail(detail, "dimTableKj", "dim_table_kj")),
        "dimTableName": preview_value(get_first_from_detail(detail, "dimTableName", "dim_table_name")),
        "sm": preview_value(get_first_from_detail(detail, "sm")),
    }


def parse_json_list(value):
    if isinstance(value, list):
        return value
    if isinstance(value, str) and value.strip():
        try:
            parsed = json.loads(value)
        except json.JSONDecodeError:
            return []
        return parsed if isinstance(parsed, list) else []
    return []


def preview_join(values):
    normalized = []
    for value in values:
        if isinstance(value, list):
            normalized.append(",".join(str(item) for item in value))
        elif value is None:
            normalized.append("")
        else:
            normalized.append(str(value))
    return "@".join(normalized)


def condition_caliber_value(condition):
    relation = normalize_text(condition.get("relation"))
    value = condition.get("caliber")
    if relation in ("0", "1") and isinstance(value, str):
        return value.split(",")
    return value


def preview_condition_parts(detail_row):
    parts = {
        "dimKeyMap": [],
        "dimKey": [],
        "dimFilterType": [],
        "dimTableKj": [],
        "dimTableName": [],
        "sm": [],
        "sqlWhere": [],
    }
    for condition in parse_json_list(detail_row.get("conditionJson")):
        if not isinstance(condition, dict):
            continue
        dim_key = condition.get("dim_key", "")
        sql_where = condition.get("relation", "")
        dim_filter_type = condition.get("dimFilterType", "")
        if dim_key == "" or sql_where == "" or dim_filter_type == "":
            continue
        parts["dimKeyMap"].append(dim_key)
        parts["dimKey"].append(dim_key)
        parts["dimFilterType"].append(dim_filter_type)
        parts["dimTableKj"].append(condition_caliber_value(condition))
        parts["dimTableName"].append(condition.get("dim_table", ""))
        parts["sm"].append(condition.get("sm", ""))
        parts["sqlWhere"].append(sql_where)
    for condition in parse_json_list(detail_row.get("pubConditionJson")):
        if not isinstance(condition, dict):
            continue
        dim_key = condition.get("dim_key", "")
        sql_where = condition.get("relation", "")
        if dim_key == "" or sql_where == "":
            continue
        parts["dimKeyMap"].append(condition.get("dimKeyMap", ""))
        parts["dimKey"].append(dim_key)
        parts["dimFilterType"].append(condition.get("dimFilterType") or 0)
        parts["dimTableKj"].append(condition.get("caliber", ""))
        parts["dimTableName"].append(condition.get("dim_table", ""))
        parts["sm"].append(condition.get("sm", ""))
        parts["sqlWhere"].append(sql_where)
    return {key: preview_join(value) for key, value in parts.items()}


def select_caliber_record(records, caliber_code):
    requested = normalize_text(caliber_code).upper()
    if isinstance(records, dict):
        code = normalize_text(records.get("caliberCode") or records.get("caliber_code")).upper()
        return records if not requested or code == requested else {}
    if not isinstance(records, list):
        return {}
    for record in records:
        if not isinstance(record, dict):
            continue
        code = normalize_text(record.get("caliberCode") or record.get("caliber_code")).upper()
        if code == requested:
            return record
    return {}


def select_preview_detail_row(caliber_record):
    rows = caliber_record.get("caliberDetailList") if isinstance(caliber_record, dict) else None
    if not isinstance(rows, list):
        return {}
    for row in rows:
        if isinstance(row, dict) and normalize_text(row.get("isSupplement")) in ("0", "False", "false", ""):
            return row
    return next((row for row in rows if isinstance(row, dict)), {})


def fetch_caliber_record(summary, api_inputs, get_json_func):
    path = api_inputs.get("caliber_details_path")
    if not path:
        return {}
    indicator_id = summary.get("indicatorId") or strip_caliber_suffix(summary.get("caliberCode"))
    url = build_detail_url(api_inputs["base_url"], path, indicator_id)
    _status_code, payload = get_json_func(url, api_inputs["token"], timeout=api_inputs["timeout"])
    ensure_success(payload)
    return select_caliber_record(extract_detail_data(payload), summary.get("caliberCode"))


def merge_detail_with_caliber_record(detail, caliber_record):
    if not isinstance(caliber_record, dict) or not caliber_record:
        return detail
    merged = dict(caliber_record)
    if isinstance(detail, dict):
        merged.update(detail)
        for key in ("businessDomainId", "businessDomainFullPathName", "caliberDetailList"):
            if key in caliber_record:
                merged[key] = caliber_record[key]
    return merged


def preview_sql_payload_from_caliber_record(detail, summary, caliber_record, api_inputs, get_json_func):
    detail_row = select_preview_detail_row(caliber_record)
    if not detail_row:
        return {}
    payload = preview_sql_payload(detail, summary)
    condition_parts = preview_condition_parts(detail_row)
    payload.update(
        {
            "businessDomainId": preview_value(
                first_present(
                    caliber_record.get("businessDomainId"),
                    resolve_business_domain_id(detail, summary, api_inputs, get_json_func),
                )
            ),
            "calculationType": preview_value(detail_row.get("calculationType")),
            "dependIndex": preview_value(detail_row.get("dependIndex")),
            "dimension": preview_value(detail_row.get("dimension")),
            "factMeasure": preview_value(detail_row.get("factMeasure")),
            "factTable": preview_value(detail_row.get("factTable")),
            "isSupplement": preview_value(detail_row.get("isSupplement")),
            "type": preview_value(detail_row.get("configMode")),
            "hospitalKeys": preview_value(detail_row.get("hospitalKey")),
            "caliberStartTime": preview_value(detail_row.get("caliberStartTime")),
            "caliberEndTime": preview_value(detail_row.get("caliberEndTime")),
            **condition_parts,
        }
    )
    return payload


def fetch_indicator_info(indicator_id, api_inputs, get_json_func):
    path = api_inputs.get("indicator_info_path")
    if not path:
        return {}
    for candidate in indicator_id_candidates(indicator_id):
        url = build_detail_url(api_inputs["base_url"], path, candidate)
        status_code, payload = get_json_func(url, api_inputs["token"], timeout=api_inputs["timeout"])
        ensure_success(payload)
        detail = extract_detail_data(payload)
        if isinstance(detail, dict) and detail:
            return detail
    return {}


def resolve_business_domain_id(detail, summary, api_inputs, get_json_func):
    business_domain_id = preview_value(
        get_first_from_detail(
            detail,
            "businessDomainId",
            "business_domain_id",
            "indicatorClassificationId",
            "indicator_classification_id",
        )
    )
    if business_domain_id:
        return business_domain_id
    indicator_id = preview_payload_indicator_id(detail, summary)
    try:
        info = fetch_indicator_info(indicator_id, api_inputs, get_json_func)
    except IndicatorDefinitionError:
        return ""
    return preview_value(
        get_first_from_detail(
            info,
            "businessDomainId",
            "business_domain_id",
            "indicatorClassificationId",
            "indicator_classification_id",
        )
    )


def preview_sql_payload_with_context(detail, summary, api_inputs, get_json_func, caliber_record=None):
    if caliber_record:
        payload = preview_sql_payload_from_caliber_record(detail, summary, caliber_record, api_inputs, get_json_func)
        if payload:
            return payload
    payload = preview_sql_payload(detail, summary)
    payload["businessDomainId"] = resolve_business_domain_id(detail, summary, api_inputs, get_json_func)
    return payload


def append_unique_indicator_code(target, value):
    for code in parse_indicator_ids(value):
        if "_" in code and code not in target:
            target.append(code)


def collect_child_caliber_codes(value, target):
    if isinstance(value, dict):
        append_unique_indicator_code(target, get_first(value, *DETAIL_CODE_KEYS))
    elif isinstance(value, list):
        for item in value:
            collect_child_caliber_codes(item, target)
    elif isinstance(value, str):
        append_unique_indicator_code(target, value)


def child_caliber_formula_from_detail(detail):
    codes = []
    if not isinstance(detail, dict):
        return ""
    for candidate in detail_candidates(detail):
        for key in CHILD_CALIBER_LIST_KEYS:
            collect_child_caliber_codes(candidate.get(key), codes)
        for key in CHILD_CALIBER_OBJECT_KEYS:
            collect_child_caliber_codes(candidate.get(key), codes)
    return "/".join(codes)


def indicator_summary_from_detail(detail, requested_indicator_id):
    detail = detail if isinstance(detail, dict) else {}
    formula = normalize_text(
        first_present(
            get_first_from_detail(detail, "calExpression", "cal_expression"),
            get_first_from_detail(detail, "measureExpression", "measure_expression"),
            get_first_from_detail(detail, "dependIndicator", "depend_indicator"),
            get_first_from_detail(detail, "dependIndex"),
            get_first_from_detail(detail, "formula", "calculationFormula"),
        )
    )
    child_formula = child_caliber_formula_from_detail(detail)
    if child_formula and not parse_indicator_ids(formula):
        formula = child_formula
    indicator_type, indicator_type_code = normalize_indicator_type(
        get_first_from_detail(
            detail,
            "indicator_type",
            "indicatorType",
            "indicatorCaliberType",
            "indicator_caliber_type",
            "caliberType",
            "caliber_type",
            "level",
        ),
        formula=formula,
    )
    is_supplement, supplement_label = supplement_from_detail(detail)
    caliber_code = normalize_text(
        first_present(
            get_first_from_detail(detail, "caliberCode", "caliber_code", "indicatorCaliberCode", "indicator_caliber_code"),
            requested_indicator_id,
        )
    )
    indicator_id = normalize_text(
        first_present(
            get_first_from_detail(detail, "indicatorId", "indicator_id", "id"),
            strip_caliber_suffix(caliber_code),
        )
    )
    caliber_name = normalize_text(
        first_present(
            get_first_from_detail(detail, "caliberName", "caliber_name"),
            get_first_from_detail(detail, "indicatorName", "indicator_name", "name", "chName", "indicatorStandardName"),
        )
    )
    return {
        "indicatorId": indicator_id,
        "indicatorName": normalize_text(get_first_from_detail(detail, "indicatorName", "indicator_name", "name", "chName", "indicatorStandardName")),
        "caliberCode": caliber_code,
        "caliberName": caliber_name,
        "indicatorType": indicator_type,
        "indicatorTypeCode": indicator_type_code,
        "isSupplement": is_supplement,
        "supplementLabel": supplement_label,
        "calculationSql": "",
        "formula": formula if indicator_type != "atomic" else "",
        "raw": detail,
    }


def should_preview_calculation_sql(summary):
    # 原子和派生指标都有可直接生成的 SQL；只有复合指标依赖下级指标。
    return summary.get("indicatorType") in {"atomic", "derived"} and summary.get("isSupplement") is not True


def fetch_detail_with_retry(indicator_id, api_inputs, get_json_func, post_json_func=None):
    if is_caliber_definition_post_path(api_inputs["detail_path"]):
        url = build_endpoint(api_inputs["base_url"], api_inputs["detail_path"])
        payload = build_detail_payload(indicator_id)
        status_code, response = (post_json_func or post_json)(
            url,
            api_inputs["token"],
            payload,
            timeout=api_inputs["timeout"],
        )
        ensure_success(response)
        detail = select_detail_record(extract_detail_data(response), indicator_id)
        return detail, url, status_code

    last_url = ""
    last_payload = None
    for candidate in indicator_id_candidates(indicator_id):
        url = build_detail_url(api_inputs["base_url"], api_inputs["detail_path"], candidate)
        last_url = url
        status_code, payload = get_json_func(url, api_inputs["token"], timeout=api_inputs["timeout"])
        ensure_success(payload)
        detail = select_detail_record(extract_detail_data(payload), indicator_id)
        if detail:
            return detail, url, status_code
        last_payload = payload
    return None, last_url, 200 if isinstance(last_payload, dict) else None


def fetch_indicator_definition(indicator_id, api_inputs, get_json_func=None, post_json_func=None, preview_sql_func=None):
    get_json_func = get_json_func or get_json
    preview_sql_func = preview_sql_func or post_preview_sql
    caliber_record = {}
    seed_summary = {
        "indicatorId": strip_caliber_suffix(indicator_id),
        "caliberCode": normalize_text(indicator_id),
    }
    try:
        caliber_record = fetch_caliber_record(seed_summary, api_inputs, get_json_func)
    except IndicatorDefinitionError:
        caliber_record = {}

    if caliber_record:
        detail = caliber_record
        summary = indicator_summary_from_detail(caliber_record, indicator_id)
    else:
        detail, _url, _status_code = fetch_detail_with_retry(
            indicator_id,
            api_inputs,
            get_json_func,
            post_json_func=post_json_func,
        )
        summary = indicator_summary_from_detail(detail or {}, indicator_id)
        if detail and should_preview_calculation_sql(summary):
            try:
                caliber_record = fetch_caliber_record(summary, api_inputs, get_json_func)
            except IndicatorDefinitionError:
                caliber_record = {}
            if caliber_record:
                summary["raw"] = merge_detail_with_caliber_record(summary.get("raw"), caliber_record)
    if detail and should_preview_calculation_sql(summary):
        try:
            summary["calculationSql"] = preview_sql_func(
                api_inputs["preview_sql_url"],
                api_inputs["token"],
                preview_sql_payload_with_context(detail, summary, api_inputs, get_json_func, caliber_record=caliber_record),
                timeout=api_inputs["timeout"],
            )
        except IndicatorDefinitionError as exc:
            summary["previewSqlError"] = str(exc)
    return summary


def summary_to_record(summary, requested_indicator_id):
    return {
        "指标id（caliber_code）": normalize_text(summary.get("caliberCode")) or normalize_text(requested_indicator_id),
        "指标名称（caliber_name）": normalize_text(summary.get("caliberName") or summary.get("indicatorName")),
        "是否补录类": normalize_text(summary.get("supplementLabel")),
        "指标类型(indicator_type)": display_indicator_type(summary.get("indicatorTypeCode")),
        "指标计算sql（sql_middle）": normalize_text(summary.get("calculationSql")),
        "指标计算公式(depend_indicator)": normalize_text(summary.get("formula")),
    }


def query_indicator_definitions(
    db_config,
    schema,
    indicator_ids,
    config_path=None,
    base_url=None,
    token=None,
    detail_path=None,
    preview_sql_path=None,
    timeout=None,
    get_json_func=None,
    post_json_func=None,
    preview_sql_func=None,
    environ=None,
    login_token_func=None,
    max_attempts=3,
):
    _ = (db_config, schema)
    api_inputs = resolve_api_inputs(
        config_path=config_path,
        base_url=base_url,
        token=token,
        detail_path=detail_path,
        preview_sql_path=preview_sql_path,
        timeout=timeout,
        environ=environ,
        login_token_func=login_token_func,
    )
    records = []
    total = len(indicator_ids)
    for index, indicator_id in enumerate(indicator_ids, 1):
        print(f"  [{index}/{total}] 通过 appIndicator API 查询指标定义：{indicator_id}", flush=True)
        summary = execute_with_retry(
            lambda: fetch_indicator_definition(
                indicator_id,
                api_inputs,
                get_json_func=get_json_func,
                post_json_func=post_json_func,
                preview_sql_func=preview_sql_func,
            ),
            label=indicator_id,
            max_attempts=max_attempts,
        )
        records.append(summary_to_record(summary, indicator_id))
    return records


def execute_with_retry(action, label, max_attempts=3):
    last_error = None
    for attempt in range(1, max_attempts + 1):
        try:
            return action()
        except Exception as exc:
            last_error = exc
            if attempt >= max_attempts:
                break
            print(f"  ⚠️  {label} API 查询失败，重试 {attempt}/{max_attempts - 1}: {exc}", flush=True)
            time.sleep(attempt)
    raise last_error


def save_definition_outputs(records, output_dir):
    import pandas as pd
    from openpyxl import load_workbook
    from openpyxl.styles import Alignment, Font, PatternFill
    from openpyxl.utils import get_column_letter

    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    xlsx_path = output_dir / "画布指标清单.xlsx"
    json_path = output_dir / "画布指标清单.json"
    md_path = output_dir / "画布指标清单.md"

    df = pd.DataFrame(records, columns=[
        "指标id（caliber_code）",
        "指标名称（caliber_name）",
        "是否补录类",
        "指标类型(indicator_type)",
        "指标计算sql（sql_middle）",
        "指标计算公式(depend_indicator)",
    ])
    df.to_excel(xlsx_path, sheet_name="画布指标清单", index=False, engine="openpyxl")

    wb = load_workbook(xlsx_path)
    ws = wb["画布指标清单"]
    ws.freeze_panes = "A2"
    ws.auto_filter.ref = ws.dimensions
    header_fill = PatternFill("solid", fgColor="D9EAF7")
    for cell in ws[1]:
        cell.font = Font(bold=True)
        cell.fill = header_fill
        cell.alignment = Alignment(vertical="top")
    widths = [24, 36, 14, 18, 100, 80]
    for idx, width in enumerate(widths, 1):
        ws.column_dimensions[get_column_letter(idx)].width = width
    for row in ws.iter_rows(min_row=2):
        for cell in row:
            cell.alignment = Alignment(vertical="top", wrap_text=True)
    wb.save(xlsx_path)

    json_path.write_text(json.dumps(records, ensure_ascii=False, indent=2), encoding="utf-8")
    missing_count = sum(1 for record in records if not record["指标名称（caliber_name）"])
    lines = [
        "# 画布指标清单",
        "",
        f"- 指标数量：{len(records)}",
        f"- 未通过 API 查到定义数量：{missing_count}",
        "- 指标名称、是否补录、指标类型、计算 SQL 和计算公式均来自 appIndicator API；不查询 ODR 表。",
        "- `指标类型(indicator_type)` 固定落地 `/prod-api/indicator/caliber/getIndicatorCaliberDefinition` 返回的 `indicatorType`（2612+ 对应 `odr60.app_indicator.indicator_type`）：0=原子、1=派生、2=复合。",
        "- `指标计算sql（sql_middle）` 为兼容历史下游保留列名，内容来自 `/prod-api/appIndicator/previewSql`。",
        "",
        f"Excel：{xlsx_path}",
        f"JSON：{json_path}",
    ]
    md_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return xlsx_path, json_path, md_path


def main():
    parser = argparse.ArgumentParser(description="通过 appIndicator API 查询指标定义")
    parser.add_argument("--config", required=True, help="画布配置库路由配置文件；保留用于兼容旧命令")
    parser.add_argument("--ids-file", help="指标ID字符串或JSON清单文件")
    parser.add_argument("--indicator-id", help="单个指标口径 ID；用于单指标详情查询场景")
    parser.add_argument("--output-dir", default="output", help="输出目录")
    parser.add_argument("--source", default="odr", help="兼容旧参数；API 查询不使用 ODR 数据源")
    parser.add_argument("--api-config", default=str(DV_CONFIG_PATH), help="DV executeQuery 配置文件，默认 config/bi_delivery.json")
    parser.add_argument("--base-url", help="临时覆盖 appIndicator API 基础地址；默认从 DV endpoint 推导")
    parser.add_argument("--token", help="临时覆盖 Authorization token；默认复用 DV 登录配置获取")
    parser.add_argument("--detail-path", help="临时覆盖指标详情接口 path")
    parser.add_argument("--preview-sql-path", help="临时覆盖指标口径计算 SQL 预览接口 path")
    parser.add_argument("--timeout", type=int, help="请求超时秒数")
    args = parser.parse_args()

    _ = (args.config, args.source)
    try:
        indicator_ids = resolve_indicator_ids(args.indicator_id, args.ids_file)
    except ValueError as exc:
        parser.exit(1, f"error: {exc}\n")
    records = query_indicator_definitions(
        {},
        "",
        indicator_ids,
        config_path=args.api_config,
        base_url=args.base_url,
        token=args.token,
        detail_path=args.detail_path,
        preview_sql_path=args.preview_sql_path,
        timeout=args.timeout,
    )
    xlsx_path, json_path, md_path = save_definition_outputs(records, args.output_dir)

    missing_count = sum(1 for record in records if not record["指标名称（caliber_name）"])
    print("查询完成")
    print(f"指标ID数量: {len(indicator_ids)}")
    print(f"输出记录数: {len(records)}")
    print(f"未通过 API 查到定义数量: {missing_count}")
    print(f"Excel: {xlsx_path}")
    print(f"JSON: {json_path}")
    print(f"Markdown: {md_path}")


if __name__ == "__main__":
    main()
