"""调用质量指标平台 `/prod-api/dvDataModel/paraCal` 获取补录/复合指标结果。

补录指标没有 ADS 计算脚本，复合指标由平台按配置的计算公式汇总，
两者都应回到平台取数，而不是在本地重写 ADS SQL 或按原子指标拼比率。
本模块只做只读调用，不修改平台配置。
"""
from __future__ import annotations

import json
from typing import Any, Iterable
from urllib.error import HTTPError
from urllib.request import Request, urlopen

from .canvas_parser import selected_system_source
from .quality_drilldown_api import _runtime_execute_module
from .script_generator import ScriptSourceConfig

PARA_CAL_PATH = "/prod-api/dvDataModel/paraCal"
PARA_CAL_BATCH_SIZE = 25
# 报表接口的 system 既可能是系统 key，也可能是界面展示的中文系统名。
SYSTEM_KEY_ALIASES = {"运营决策": "operation", "质量指标": "quality", "绩效考核": "performance"}
# 平台卡片请求里的固定占位值；与平台前端卡片保存的请求体保持一致。
PARA_CAL_ELEMENT_ID = "500047962604374026"


def build_para_cal_params(
    code: str,
    name: str,
    start: str,
    end: str,
    hospital_soids: Iterable[str] = ("-1",),
) -> dict[str, Any]:
    """构造平台卡片的 dataModelCalDto.params（取平台前端卡片请求的最小等价体）。"""
    code = str(code or "").strip()
    name = str(name or "").strip() or code
    indicator_id = code.split("_", 1)[0]
    return {
        "standardId": "",
        "indicatorCaliberCode": code,
        "indicatorGatherIndexId": code,
        "indicatorData": [
            {
                "caliberCode": code,
                "indicatorName": name,
                "matchFlag": "",
                "standardId": "",
                "indicatorId": indicator_id,
                "indicatorStandardName": name,
                "indicatorDesc": "",
                "domainName": "",
                "caliberName": name,
                "dimens": [],
            }
        ],
        "dimXName": "",
        "statisticPeriod": "month",
        "seriesName": "",
        "seriesType": "2",
        "statisticDims": ["全院"],
        "tableShowType": "row",
        "indicatorGatherId": code,
        "indicatorGatherName": "",
        "rsOrders": [],
        "tbIndicatorNames": [],
        "tqIndicatorNames": [],
        "startDateKey": f"{start}",
        "endDateKey": f"{end} 23:59:59",
        "seriesDataFlatMap": False,
        "useIndexAliasName": False,
        "dataShowExt": [],
        "dataShowExtConfig": [],
        "hospitalSoids": [str(item) for item in hospital_soids],
        "comName": "",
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
        "chartType": "1",
        "rsTop": 0,
        "useAreaFlag": False,
        "targetFlag": 0,
        "exceptionFlag": 0,
        "sumFlag": 0,
        "sumAtHeadOrTail": 0,
        "bqtqhqFilter": 0,
        "bqFilter": 0,
        "mendingDataFlag": 0,
        "timeComparisonType": 0,
        "isWholeDay": 0,
        "jgdm": "1",
        "frozen": 0,
        "calcDim": "month",
        "yykey": ["-1"],
        "kskey": ["-1"],
        "elementId": PARA_CAL_ELEMENT_ID,
        "scopeCndExp": {"condition": "AND", "rules": []},
        "filterTimeType": "month",
        "paramList": [],
    }


def build_para_cal_components(
    indicators: Iterable[dict[str, Any]],
    start: str,
    end: str,
    hospital_soids: Iterable[str] = ("-1",),
) -> tuple[list[dict[str, Any]], dict[str, str]]:
    """把指标列表转成 paraCal 批量请求体，返回 (components, componentId -> code)。"""
    components: list[dict[str, Any]] = []
    mapping: dict[str, str] = {}
    for index, item in enumerate(indicators, start=1):
        code = str(item.get("code") or "").strip()
        if not code:
            continue
        component_id = f"metric_{index:04d}"
        params = build_para_cal_params(code, str(item.get("name") or ""), start, end, hospital_soids)
        params["comName"] = component_id
        components.append(
            {
                "componentId": component_id,
                "dataModelCalDto": {"modelId": "0", "editMode": False, "params": params},
            }
        )
        mapping[component_id] = code
    return components, mapping


def _error_message(payload: Any) -> str:
    detail = payload.get("errorDetail") if isinstance(payload, dict) else None
    if isinstance(detail, dict):
        message = detail.get("message") or detail.get("msg")
        if message:
            return str(message)
    if isinstance(payload, dict):
        for key in ("msg", "message", "warnMsg"):
            value = payload.get(key)
            if value:
                return str(value)
    return "平台 paraCal 调用失败"


def parse_para_cal_response(payload: Any, mapping: dict[str, str]) -> dict[str, dict[str, Any]]:
    """解析响应：code -> {value, unit, error}。value 为 None 表示平台无数据。"""
    results: dict[str, dict[str, Any]] = {
        code: {"value": None, "unit": "", "error": ""} for code in mapping.values()
    }
    if not isinstance(payload, dict):
        for code in results:
            results[code]["error"] = "平台 paraCal 返回格式错误"
        return results
    if payload.get("success") is False:
        message = _error_message(payload)
        for code in results:
            results[code]["error"] = message
        return results
    data = payload.get("data")
    if not isinstance(data, dict):
        return results
    for component_id, code in mapping.items():
        entry = data.get(component_id)
        if not isinstance(entry, list) or not entry:
            continue
        first = entry[0] if isinstance(entry[0], dict) else {}
        data_list = first.get("dataList")
        if not isinstance(data_list, list) or not data_list:
            continue
        row = data_list[0] if isinstance(data_list[0], dict) else {}
        raw_value = row.get("value")
        if raw_value is None or str(raw_value).strip() == "":
            continue
        results[code] = {
            "value": str(raw_value).strip(),
            "unit": str(row.get("unit") or "").strip(),
            "error": "",
        }
    return results


def _post_para_cal(url: str, token: str, components: list[dict[str, Any]], timeout: int) -> dict[str, Any]:
    body = json.dumps(components, ensure_ascii=False).encode("utf-8")
    last_error: Exception | None = None
    for attempt in range(1, 3):
        request = Request(
            url,
            data=body,
            headers={
                "Authorization": token if token.lower().startswith("bearer ") else f"Bearer {token}",
                "Content-Type": "application/json",
                "Accept": "application/json",
            },
            method="POST",
        )
        try:
            with urlopen(request, timeout=timeout) as response:
                payload = json.loads(response.read().decode("utf-8", errors="replace"))
            if not isinstance(payload, dict):
                raise RuntimeError("平台 paraCal 返回格式错误")
            return payload
        except Exception as exc:  # noqa: BLE001 - 平台网关偶发断连，重试一次
            last_error = exc
            if attempt >= 2:
                raise
    raise last_error or RuntimeError("平台 paraCal 请求失败")


def fetch_para_cal_values(
    config: ScriptSourceConfig,
    system: str,
    indicators: Iterable[dict[str, Any]],
    start: str,
    end: str,
    *,
    hospital_soids: Iterable[str] = ("-1",),
    batch_size: int = PARA_CAL_BATCH_SIZE,
    timeout: int | None = None,
) -> dict[str, dict[str, Any]]:
    """批量取补录/复合指标结果；单个指标失败不影响其它指标。"""
    items = [item for item in indicators if str(item.get("code") or "").strip()]
    if not items:
        return {}
    system_key = SYSTEM_KEY_ALIASES.get(str(system or "").strip(), str(system or "").strip())
    source = selected_system_source(config, system_key)
    wait = int(timeout or source["timeout"])
    runtime = _runtime_execute_module()
    url = f"{source['base_url']}{PARA_CAL_PATH}"
    token = runtime.request_login_token(
        source["endpoint"],
        {"username": source["username"], "password": source["password"], "loginType": "3"},
        timeout=wait,
    )
    def fetch_chunk(
        chunk: list[dict[str, Any]], depth: int = 0
    ) -> dict[str, dict[str, Any]]:
        components, mapping = build_para_cal_components(chunk, start, end, hospital_soids)
        if not components:
            return {}
        try:
            payload = _post_para_cal(url, token, components, wait)
            return parse_para_cal_response(payload, mapping)
        except HTTPError as exc:
            message = f"平台 paraCal 请求失败 HTTP {exc.code}"
            try:
                detail = exc.read().decode("utf-8", errors="replace").strip()
            except Exception:  # noqa: BLE001 - 读取失败时只保留状态码
                detail = ""
            if detail:
                message = f"{message}: {detail[:200]}"
        except Exception as exc:  # noqa: BLE001 - 网关偶发断连，拆分批次重试
            message = f"平台 paraCal 请求失败: {str(exc)[:200]}"
        if len(chunk) > 1 and depth < 4:
            middle = len(chunk) // 2
            merged = fetch_chunk(chunk[:middle], depth + 1)
            merged.update(fetch_chunk(chunk[middle:], depth + 1))
            return merged
        return {code: {"value": None, "unit": "", "error": message} for code in mapping.values()}

    results: dict[str, dict[str, Any]] = {}
    step = max(1, int(batch_size))
    for offset in range(0, len(items), step):
        chunk = items[offset : offset + step]
        results.update(fetch_chunk(chunk))
    return results
