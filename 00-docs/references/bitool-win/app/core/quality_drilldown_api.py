from __future__ import annotations

import importlib.util
import json
import re
from pathlib import Path
from types import ModuleType
from typing import Any
from urllib.parse import quote
from urllib.request import Request, urlopen

from .script_generator import ScriptSourceConfig, build_bi_execute_query_endpoint, embedded_script_runtime_source, normalize_system_base_url


# BI Server 的转发入口。源码内部映射为 /api/v1/drillDown/...，当前质量系统
# 网关以 /prod-api 代理该API 根路径。
SIMPLIFY_DRILLDOWN_SAVE_PATH = "/prod-api/drillDown/simplifyDrillDownSave"
LEGACY_DRILLDOWN_SAVE_PATH = "/prod-api/appIndicator/appIndicatorDrillDownConfig/saveDrillDownConfig"
QUALITY_DRILLDOWN_DATASOURCE = "odr60"
# 维度显示名固定为「院区名称 / 科室」：平台「下钻明细字段配置」的维度映射
# 值要写成「<维度名>.<字段>」，医院维度统一用院区键 hospital_key。此前改成
# 医院名称.hosp_scope_key 时，平台配置界面的“值”匹配不到维度，会显示为空。
DIMENSION_DISPLAY_NAMES = {"time_key": "时间", "hospital_key": "院区名称", "hosp_scope_key": "院区名称", "dept_key": "科室"}

# 下钻 SQL 里 DIM_HOSPITAL 的 JOIN 别名；用它取院区键 HOSPITAL_KEY。
_HOSPITAL_JOIN_PATTERN = re.compile(
    r"\bJOIN\s+(?P<table>(?:[\w\"]+\.)?DIM_HOSPITAL)\b"
    r"(?:\s+(?:AS\s+)?(?P<alias>(?!ON\b|WHERE\b|LEFT\b|RIGHT\b|INNER\b|JOIN\b|GROUP\b|ORDER\b|HAVING\b|LIMIT\b)[\w\"]+))?",
    re.IGNORECASE,
)
_HOSPITAL_KEY_PATTERN = re.compile(r"\b(?P<field>(?:[\w\"]+\.)?HOSPITAL_KEY)\b", re.IGNORECASE)


def _unquote_identifier(value: str) -> str:
    return str(value or "").strip().strip('"').strip("`").strip("[]")


def _normalized_dimension_hints(dimension_columns: dict[str, str] | None) -> dict[str, str]:
    return {
        str(key or "").strip().lower(): str(value or "").strip()
        for key, value in (dimension_columns or {}).items()
        if str(key or "").strip() and str(value or "").strip()
    }


def hospital_key_dimension_column(
    sql: str,
    dimension_columns: dict[str, str] | None = None,
) -> str:
    """返回下钻 SQL 里可用于「院区名称」过滤的 hospital_key 列表达式。

    取值优先级：
    1. 生成阶段确认过的主表键（dimension_columns 的 hospital_key）；
    2. SQL 里 DIM_HOSPITAL JOIN 的别名 → ``<alias>.HOSPITAL_KEY``；
    3. SQL 中已出现的 ``HOSPITAL_KEY`` 字段。

    找不到时返回空字符串，调用方跳过医院维度，避免给出平台无法映射的值。
    """
    hints = _normalized_dimension_hints(dimension_columns)
    value = hints.get("hospital_key")
    if value:
        return value

    text = str(sql or "")
    matched = _HOSPITAL_JOIN_PATTERN.search(text)
    if matched:
        table = _unquote_identifier(matched.group("table"))
        alias = _unquote_identifier(matched.group("alias") or "")
        schema, separator, _table = table.rpartition(".")
        prefix = f"{schema}." if separator and schema else ""
        if alias:
            return f"{alias}.HOSPITAL_KEY"
        return f"{prefix}DIM_HOSPITAL.HOSPITAL_KEY"

    matched = _HOSPITAL_KEY_PATTERN.search(text)
    if matched:
        return matched.group("field")
    return ""


# 下钻保存的取址原则：优先使用当前所选系统（左上角下拉）对应卡片的地址与账号，
# 该地址登录不通时回退到运营决策卡片。运营决策卡片对应 bi_host 字段。
DRILLDOWN_HOST_FIELDS: dict[str, str] = {
    "operation": "bi_host",
    "quality": "quality_host",
    "performance": "performance_host",
}
DRILLDOWN_USERNAME_FIELDS: dict[str, str] = {
    "operation": "bi_username",
    "quality": "quality_username",
    "performance": "performance_username",
}
DRILLDOWN_PASSWORD_FIELDS: dict[str, str] = {
    "operation": "bi_password",
    "quality": "quality_password",
    "performance": "performance_password",
}
DRILLDOWN_SYSTEM_LABELS = {"operation": "运营决策", "quality": "质量指标", "performance": "绩效考核"}
DRILLDOWN_FALLBACK_SYSTEM = "operation"


def _runtime_execute_module() -> ModuleType:
    path = embedded_script_runtime_source() / "scripts" / "execute_query.py"
    spec = importlib.util.spec_from_file_location("bi_canvas_quality_drilldown_execute_query", path)
    if spec is None or spec.loader is None:
        raise RuntimeError("无法加载质量指标系统登录组件")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def _system_login_fields(system: str) -> tuple[str, str, str]:
    """返回该系统对应的地址/账号/密码配置字段名。"""
    key = str(system or "").strip()
    if key not in DRILLDOWN_HOST_FIELDS:
        raise ValueError(f"不支持的系统: {system}")
    return (
        DRILLDOWN_HOST_FIELDS[key],
        DRILLDOWN_USERNAME_FIELDS[key],
        DRILLDOWN_PASSWORD_FIELDS[key],
    )


def _system_credentials(config: ScriptSourceConfig, system: str) -> tuple[str, str, str]:
    host_field, username_field, password_field = _system_login_fields(system)
    host = str(getattr(config, host_field, "") or "").strip()
    username = str(getattr(config, username_field, "") or "").strip()
    password = str(getattr(config, password_field, "") or "").strip()
    return host, username, password


def resolve_drilldown_target(
    config: ScriptSourceConfig,
    system: str,
    runtime: ModuleType,
) -> tuple[str, str, str, str]:
    """决定下钻保存实际使用的系统。

    取址原则：优先使用当前所选系统卡片；该系统登录不通时回退到运营决策卡片。
    返回 (系统 key, 地址, 账号, 密码)。登录不通指取token 失败（网络异常、
    账号密码错误、接口不可达等），以此作为切换依据。
    """
    candidates: list[str] = []
    primary = str(system or "").strip()
    # 先试当前系统；若本身就是运营决策，就不需要再兜底一次。
    if primary in DRILLDOWN_HOST_FIELDS:
        candidates.append(primary)
    if DRILLDOWN_FALLBACK_SYSTEM not in candidates:
        candidates.append(DRILLDOWN_FALLBACK_SYSTEM)

    attempted: list[str] = []
    for key in candidates:
        host, username, password = _system_credentials(config, key)
        label = DRILLDOWN_SYSTEM_LABELS.get(key, key)
        if not (host and username and password):
            attempted.append(f"{label}：地址/账号/密码未配置完整")
            continue
        try:
            runtime.request_login_token(
                build_bi_execute_query_endpoint(host),
                {"username": username, "password": password, "loginType": "3"},
                timeout=config.timeout,
            )
        except Exception as exc:
            attempted.append(f"{label}：{exc}")
            continue
        return key, host, username, password

    raise ValueError("下钻明细 SQL 保存失败，当前系统与运营决策均无法登录 —— " + "；".join(attempted))


def simplify_drilldown_save_url(bi_host: str) -> str:
    base_url = normalize_system_base_url(bi_host)
    return f"{base_url}{SIMPLIFY_DRILLDOWN_SAVE_PATH}" if base_url else ""


def indicator_id_from_caliber_code(caliber_code: str) -> str:
    """HSI03000001_1 这类原子口径码对应的指标 ID 为 HSI03000001。"""
    code = str(caliber_code or "").strip()
    prefix, separator, suffix = code.rpartition("_")
    return prefix if separator and prefix and suffix else code


def remove_top_level_order_by(sql: str) -> str:
    """移除最外层尾部 ORDER BY，保留子查询和窗口函数内部的排序。"""
    text = str(sql or "")
    masked = list(text)
    depth = 0
    index = 0
    quote = ""
    while index < len(text):
        char = text[index]
        next_char = text[index + 1] if index + 1 < len(text) else ""
        if quote:
            masked[index] = " "
            if char == quote:
                if next_char == quote:
                    masked[index + 1] = " "
                    index += 2
                    continue
                quote = ""
            index += 1
            continue
        if char in {"'", '"'}:
            quote = char
            masked[index] = " "
        elif char == "(":
            depth += 1
            masked[index] = " "
        elif char == ")":
            masked[index] = " "
            depth = max(0, depth - 1)
        elif depth:
            masked[index] = " "
        index += 1
    top_level = "".join(masked)
    matches = list(re.finditer(r"\bORDER\s+BY\b", top_level, flags=re.IGNORECASE))
    if not matches:
        return text.strip()
    return text[: matches[-1].start()].rstrip()


def normalize_simplify_drilldown_sql(sql: str) -> str:
    """把工具生成的日期参数转换为 BI Server 字段同步接口支持的格式。"""
    normalized = str(sql or "")
    # 下钻配置只保存可执行 SQL，不携带脚本生成过程中的说明注释。
    normalized = re.sub(r"(?m)^\s*--[^\r\n]*(?:\r?\n|$)", "", normalized).strip()
    # DWS 明细预览为避免全表读取会追加末尾 LIMIT；简化保存接口会把时间、
    # 医院、科室条件直接追加在 SQL 尾部，因此保存时必须去掉该 LIMIT。
    normalized = re.sub(r"\s+LIMIT\s+\d+\s*;?\s*$", "", normalized, flags=re.IGNORECASE)
    normalized = re.sub(r"(?<!')@kssj(?!')", "'${kssj}'", normalized, flags=re.IGNORECASE)
    normalized = re.sub(r"(?<!')@jssj(?!')", "'${jssj}'", normalized, flags=re.IGNORECASE)
    # BI Server 会把维度过滤条件直接以 AND 追加到保存 SQL 末尾。预览查询
    # 可以保留 ORDER BY，但保存 SQL 必须移除最外层排序，避免形成
    # ORDER BY <字段> AND <维度条件> 的非法语法。子查询和窗口函数排序保留。
    normalized = remove_top_level_order_by(normalized)
    # BI Server 当前实现以大小写敏感的 contains("where") 判断是否已有条件。
    # 将首个 WHERE 统一为小写，防止其错误再拼接一个 where。
    return re.sub(r"\bWHERE\b", "where", normalized, count=1, flags=re.IGNORECASE).strip()


_TIME_BETWEEN_PATTERN = re.compile(r"\bBETWEEN\s+'\$\{kssj\}'\s+AND\s+'\$\{jssj\}'", re.IGNORECASE)


def _time_condition_span(sql: str, matched: re.Match[str]) -> tuple[str, int, int]:
    """返回某个 BETWEEN '${kssj}' AND '${jssj}' 条件的表达式及起止位置。"""
    end = matched.end()
    text = sql[: matched.start()].rstrip()
    depth = 0
    index = len(text) - 1
    while index >= 0:
        char = text[index]
        if char == ")":
            depth += 1
        elif char == "(":
            depth -= 1
            if depth < 0:
                break
        elif depth == 0 and (char.isspace() or char in ",;"):
            break
        index -= 1
    start = index + 1
    return text[start:].strip(), start, end


def _time_condition_expression(sql: str) -> tuple[str, int, int]:
    """返回时间条件左侧表达式及其在 SQL 中的起止位置。

    表达式可能是裸字段，也可能是任意嵌套函数，例如
    ``WNBI_DATE(COALESCE(A, B, C))``；正则无法可靠匹配嵌套括号，这里从
    BETWEEN 向前按括号深度扫描。找不到时间条件时返回空表达式。
    """
    matched = _TIME_BETWEEN_PATTERN.search(sql)
    if not matched:
        return "", -1, -1
    return _time_condition_span(sql, matched)


def time_condition_expression(sql: str) -> str:
    """返回 SQL 中时间过滤左侧的完整表达式；没有时间条件时返回空串。"""
    expression, _start, _end = _time_condition_expression(sql)
    return expression


def _remove_time_condition(sql: str, matched: re.Match[str]) -> str:
    """移除一个时间条件，兼容条件位于 WHERE 后第一个、或由 AND 连接两种形态。

    历史保存链路只处理了 ``AND <时间条件>``，当时间条件直接跟在 ``WHERE``
    后面时不会被移除，平台再追加一次就形成两个时间条件（库里有 84 条这种
    配置）。这里统一处理：
    - ``... AND <时间>`` → 删除 AND 和时间条件；
    - ``WHERE <时间> AND <其它>`` → 删除时间条件和后面的 AND；
    - ``WHERE <时间>`` 且没有其它条件 → 用 ``WHERE 1=1`` 占位。
    """
    expression, start, end = _time_condition_span(sql, matched)
    if not expression:
        return sql
    prefix = sql[:start]
    and_match = re.search(r"(?is)\bAND\s+$", prefix)
    if and_match:
        return (sql[: and_match.start()] + sql[end:]).strip()
    where_match = re.search(r"(?is)\bWHERE\s+$", prefix)
    if where_match:
        remainder = sql[end:]
        next_and = re.match(r"(?is)\s+AND\s+", remainder)
        if next_and:
            remainder = remainder[next_and.end():]
        elif re.match(r"(?is)^\s*(GROUP\s+BY|ORDER\s+BY|HAVING|LIMIT|$|\))", remainder):
            remainder = "1=1 " + remainder
        return (sql[:start] + remainder).strip()
    return sql


def remove_time_predicate(sql: str, params: list[dict[str, str]]) -> str:
    time_column = next((item["dimCol"] for item in params if item.get("dimName") == "时间"), "")
    if not time_column:
        return sql
    # 时间条件可能位于 WHERE 后第一位，也可能由 AND 连接；平台上历史保存产生
    # 过重复时间条件（同一 SQL 两个 BETWEEN），这里一次性全部移除，保存时
    # 再由平台统一追加一条。
    result = sql
    while True:
        matched = _TIME_BETWEEN_PATTERN.search(result)
        if not matched:
            break
        candidate = _remove_time_condition(result, matched)
        if candidate == result:
            break
        result = candidate
    return result


def simplify_drilldown_dimensions(
    sql: str,
    dimensions: list[str],
    dimension_columns: dict[str, str] | None = None,
) -> list[dict[str, str]]:
    """从已支持的指标定义维度及 DWS SQL 真实字段中构建 BI Server 参数。

    时间维度是硬依赖：提取不到就无法生成时间过滤，必须报错。
    医院维度按平台维度模型用院区键（院区名称 / hospital_key），保证平台
    「下钻明细字段配置」的维度映射-值能匹配到维度。
    科室维度优先按 SQL 里出现的字段匹配；生成阶段已知主表键
    （dimension_columns）时直接使用，避免只选了描述字段的下钻 SQL
    出现“维度映射为空”。
    """
    result: list[dict[str, str]] = []
    hints = _normalized_dimension_hints(dimension_columns)
    normalized_dimensions = [str(item or "").strip().lower() for item in dimensions]
    ordered_dimensions = sorted(enumerate(normalized_dimensions), key=lambda item: (0 if item[1] == "time_key" else 1, item[0]))
    hospital_processed = False
    for _, key in ordered_dimensions:
        dim_name = DIMENSION_DISPLAY_NAMES.get(key)
        if not dim_name:
            continue
        if key == "time_key":
            # 时间条件可能是裸字段，也可能包在函数里（如 WNBI_DATE(COALESCE(...))）；
            # 维度参数必须保留完整表达式，否则平台回填的时间过滤口径会变。
            dim_col, _start, _end = _time_condition_expression(sql)
            if not dim_col:
                raise ValueError("指标定义维度 time_key 未能从 DWS SQL 的时间条件中提取字段")
        elif key in {"hospital_key", "hosp_scope_key"}:
            # 医院键可能同时出现在 dimension 里（hospital_key + hosp_scope_key），
            # 只生成一个「院区名称」维度，避免平台收到重复医院过滤。
            if hospital_processed:
                continue
            hospital_processed = True
            dim_col = hospital_key_dimension_column(sql, hints)
            if not dim_col:
                # 找不到 hospital_key 时宁可不加医院过滤，也不写平台无法映射的值。
                continue
        else:
            matched = re.search(
                rf"\b(?P<field>(?:[\w\"]+\.)?{re.escape(key)})\b",
                sql,
                flags=re.IGNORECASE,
            )
            if not matched:
                # 可选维度：优先用生成阶段确认过的主表维度键，其次跳过。
                dim_col = hints.get(key, "")
                if not dim_col:
                    continue
            else:
                dim_col = matched.group("field")
        result.append({"dimCol": dim_col, "dimName": dim_name})
    return result


def build_simplify_drilldown_payload(
    indicator_code: str,
    drilldown_sql: str,
    dimensions: list[str],
    fact_table: str = "",
    dimension_columns: dict[str, str] | None = None,
) -> dict[str, Any]:
    """构造 BI Server 简化下钻保存接口所需的原始 SQL 请求。"""
    normalized_sql = normalize_simplify_drilldown_sql(drilldown_sql)
    params = simplify_drilldown_dimensions(normalized_sql, dimensions, dimension_columns)
    return {
        "caliberCode": indicator_code,
        "sql": remove_time_predicate(normalized_sql, params),
        "params": params,
        "dataSourceName": QUALITY_DRILLDOWN_DATASOURCE,
    }


def _query_caliber_define_detail(
    base_url: str,
    token: str,
    caliber_code: str,
    runtime: ModuleType,
    timeout: int,
) -> list[str]:
    """调 getCaliberDefineDetail，返回该口径代码配置的维度列表（可能为空）。"""
    url = (
        f"{base_url}/prod-api/appIndicator/getCaliberDefineDetail"
        f"?caliberCode={quote(caliber_code, safe='')}"
    )
    request = Request(url, headers={"Authorization": runtime.normalize_token(token), "Accept": "application/json"}, method="GET")
    with urlopen(request, timeout=timeout) as response:
        payload = json.loads(response.read().decode("utf-8"))
    runtime.ensure_success(payload)
    return [item.strip() for item in str((payload.get("data") or {}).get("dimension") or "").split(",") if item.strip()]


def resolve_caliber_code_and_dimensions(
    config: ScriptSourceConfig,
    indicator_code: str,
    runtime: ModuleType,
    host: str = "",
    username: str = "",
) -> tuple[str, list[str]]:
    """解析实际口径代码与维度。

    指标清单等来源的编码可能无序号后缀（如 HSI08081136），而平台口径定义
    以带后缀代码为准（如 HSI08081136_1），因此依次尝试原编码与 _1/_2 后缀，
    取第一个配置了维度的口径；全部未命中才报未配置维度。
    """
    base_url = normalize_system_base_url(host or config.quality_host)
    login_user = username or config.quality_username
    token = runtime.request_login_token(
        build_bi_execute_query_endpoint(host or config.quality_host),
        {"username": login_user, "password": config.quality_password, "loginType": "3"},
        timeout=config.timeout,
    )
    code = str(indicator_code or "").strip()
    candidates = [code]
    if "_" not in code:
        candidates.extend([f"{code}_1", f"{code}_2"])
    tried: list[str] = []
    for candidate in candidates:
        if not candidate or candidate in tried:
            continue
        tried.append(candidate)
        try:
            dimensions = _query_caliber_define_detail(base_url, token, candidate, runtime, config.timeout)
        except Exception:  # noqa: BLE001 - 单个候选查询失败继续下一个
            continue
        if dimensions:
            return candidate, dimensions
    raise ValueError(f"{indicator_code} 的指标定义未配置维度（已尝试候选口径：{'、'.join(tried)}）")


def fetch_caliber_dimensions(
    config: ScriptSourceConfig,
    indicator_code: str,
    runtime: ModuleType,
    host: str = "",
    username: str = "",
) -> list[str]:
    """取指标定义维度。未显式指定时沿用质量指标系统地址。"""
    _code, dimensions = resolve_caliber_code_and_dimensions(config, indicator_code, runtime, host=host, username=username)
    return dimensions


def save_simplified_drilldown_legacy(
    config: ScriptSourceConfig,
    indicator_code: str,
    payload: dict[str, Any],
    fact_table: str,
    runtime: ModuleType,
    host: str = "",
    username: str = "",
) -> dict[str, Any]:
    """兼容未部署simplifyDrillDownSave 的旧版指标服务。"""
    target_host = host or config.bi_host
    login_user = username or config.bi_username
    bi_endpoint = build_bi_execute_query_endpoint(target_host)
    bi_token = runtime.request_login_token(
        bi_endpoint,
        {"username": login_user, "password": config.bi_password, "loginType": "3"},
        timeout=config.timeout,
    )
    data_source_id = runtime.resolve_data_source_id_with_discovery(
        {"data_sources": {}}, QUALITY_DRILLDOWN_DATASOURCE, bi_endpoint, bi_token, timeout=config.timeout
    )
    sql = str(payload.get("sql") or "")
    config_params: list[dict[str, str]] = []
    for item in payload.get("params") or []:
        dim_col = str(item.get("dimCol") or "")
        dim_name = str(item.get("dimName") or "")
        if dim_name == "时间":
            sql += f" and {dim_col} between '${{kssj}}' and '${{jssj}}'"
            continue
        dim_key = "hospital_key" if dim_name not in {"科室"} else "dept_key"
        # 医院/院区维度统一用 hospital_key 字段，值写成「维度名.hospital_key」，
        # 平台配置界面的维度映射才能匹配到对应维度。
        sql += f" and ({dim_col} in (${{{dim_key}}}) or -1 in (${{{dim_key}}}))"
        config_params.append({"key": dim_key, "value": f"{dim_name}.{dim_key}"})
    entity = {
        "indicatorId": indicator_id_from_caliber_code(indicator_code),
        "caliberCode": indicator_code,
        "adsTableName": fact_table,
        "configType": 1,
        "config": json.dumps(
            {"dsId": str(data_source_id), "sql": sql, "fields": [], "params": config_params},
            ensure_ascii=False,
        ),
    }
    quality_endpoint = build_bi_execute_query_endpoint(target_host)
    quality_token = runtime.request_login_token(
        quality_endpoint,
        {"username": login_user, "password": config.bi_password, "loginType": "3"},
        timeout=config.timeout,
    )
    target_url = f"{normalize_system_base_url(target_host)}{LEGACY_DRILLDOWN_SAVE_PATH}"
    response = runtime.post_json(target_url, quality_token, entity, timeout=config.timeout)
    runtime.ensure_success(response)
    return {"endpoint": target_url, "payload": entity, "response": response, "legacy_fallback": True}


def save_simplified_drilldown(
    config: ScriptSourceConfig,
    indicator_code: str,
    drilldown_sql: str,
    fact_table: str,
    system: str = "",
    dimension_columns: dict[str, str] | None = None,
) -> dict[str, Any]:
    """保存下钻明细 SQL。

    取址原则：优先当前所选系统卡片，登录不通时回退运营决策卡片。
    """
    runtime = _runtime_execute_module()
    target_system, host, username, _password = resolve_drilldown_target(config, system, runtime)
    endpoint = build_bi_execute_query_endpoint(host)
    target_url = simplify_drilldown_save_url(host)
    token = runtime.request_login_token(
        endpoint,
        {"username": username, "password": _password, "loginType": "3"},
        timeout=config.timeout,
    )
    try:
        caliber_code, dimensions = resolve_caliber_code_and_dimensions(
            config, indicator_code, runtime, host=host, username=username
        )
    except ValueError as exc:
        # 平台指标定义未配置维度时回退标准维度：下钻明细 SQL 必含
        # hospital_key/time_key/dept_key 三列（大神 2026-11-13 确认回退方案）。
        if "未配置维度" not in str(exc):
            raise
        caliber_code = indicator_code
        dimensions = ["hospital_key", "time_key", "dept_key"]
        fallback_dimensions = True
    else:
        fallback_dimensions = False
    payload = build_simplify_drilldown_payload(
        caliber_code,
        drilldown_sql,
        dimensions,
        fact_table,
        dimension_columns=dimension_columns,
    )
    response = runtime.post_json(target_url, token, payload, timeout=config.timeout)
    try:
        runtime.ensure_success(response)
    except Exception as exc:
        error_detail = response.get("errorDetail") if isinstance(response, dict) else {}
        if str((error_detail or {}).get("code") or "") == "ES0099404":
            return save_simplified_drilldown_legacy(
                config, indicator_code, payload, fact_table, runtime, host=host, username=username
            )
        raise exc
    return {
        "endpoint": target_url,
        "payload": payload,
        "response": response,
        "target_system": target_system,
        "target_system_label": DRILLDOWN_SYSTEM_LABELS.get(target_system, target_system),
        "target_host": host,
        "fallback_used": target_system != str(system or "").strip(),
        "dimensions_fallback": fallback_dimensions,
    }
