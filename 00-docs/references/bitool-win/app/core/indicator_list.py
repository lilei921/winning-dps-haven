from __future__ import annotations

import json
import re
from datetime import datetime
from collections.abc import Collection
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from threading import Lock
from urllib.parse import urlencode
from typing import Any, Iterable
from urllib.request import Request, urlopen

from .quality_drilldown_api import (
    DRILLDOWN_HOST_FIELDS,
    DRILLDOWN_PASSWORD_FIELDS,
    DRILLDOWN_SYSTEM_LABELS,
    DRILLDOWN_USERNAME_FIELDS,
    _runtime_execute_module,
)
from .script_generator import (
    ScriptSourceConfig,
    build_bi_execute_query_endpoint,
    embedded_script_runtime_source,
    normalize_system_base_url,
)


# 平台指标清单接口，按系统版本选择：V2604/V2505/V2410 走 V1，其余（V2612）走 V2。
INDICATOR_LIST_PATH_V1 = "/prod-api/appIndicator/queryIndicatorList"
INDICATOR_LIST_PATH_V2 = "/prod-api/appIndicator/v2/queryIndicatorList"
INDICATOR_LIST_V1_VERSIONS = frozenset({"V2604", "V2505", "V2410"})
DRILLDOWN_STATUS_PATH = "/prod-api/appIndicator/appIndicatorDrillDownConfig/getMultiDrillDownConfig"
INDICATOR_LIST_CACHE_FILENAME = "indicator_list.json"
INDICATOR_LIST_FETCH_PAGE_SIZE = 500
INDICATOR_LIST_MAX_PAGES = 200
# 取址顺序按需求固定：运营决策 → 质量指标 → 绩效考核。
INDICATOR_LIST_SYSTEM_ORDER = ("operation", "quality", "performance")
# 业务系统指标库为空时，再回退到当前环境配置的数据平台直连（DV）。
INDICATOR_LIST_MIN_USABLE_COUNT = 2
# 只缓存列表展示与检索用到的字段，避免整份远端响应落盘（万级指标约 5MB）。
INDICATOR_LIST_FIELDS = (
    "indicatorId",
    "indicatorName",
    "indicatorClassificationFullName",
    "businessDomainName",
    "caliberNum",
    "indicatorStatus",
    "indicatorType",
    "updateTime",
)
# indicatorType 值域按平台常规约定映射：0=原子、1=派生、2=复合（字典接口不存在，
# 映射为推断；当前全量数据中未出现 1，不影响既有数据的展示正确性）。
INDICATOR_TYPE_LABELS = {"0": "原子", "1": "派生", "2": "复合"}


def _now() -> str:
    return datetime.now().isoformat(timespec="seconds")


def empty_indicator_list_cache(cache_path: str | Path) -> dict[str, Any]:
    return {
        "exists": False,
        "cache_path": str(cache_path),
        "fetched_at": "",
        "system": "",
        "system_label": "",
        "host": "",
        "count": 0,
        "items": [],
    }


def load_indicator_list_cache(cache_path: str | Path) -> dict[str, Any]:
    path = Path(cache_path)
    if not path.exists():
        return empty_indicator_list_cache(path)
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return empty_indicator_list_cache(path)
    items = data.get("items") if isinstance(data, dict) else []
    if not isinstance(items, list):
        items = []
    attempts = data.get("attempts") if isinstance(data, dict) else None
    if not isinstance(attempts, list):
        attempts = []
    return {
        "exists": True,
        "cache_path": str(path),
        "fetched_at": str(data.get("fetched_at") or ""),
        "system": str(data.get("system") or ""),
        "system_label": str(data.get("system_label") or ""),
        "host": str(data.get("host") or ""),
        "count": len(items),
        "attempts": [str(item) for item in attempts],
        "items": items,
    }


def write_indicator_list_cache(cache_path: str | Path, payload: dict[str, Any]) -> dict[str, Any]:
    path = Path(cache_path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
    return load_indicator_list_cache(path)


def indicator_list_path(version: str) -> str:
    return INDICATOR_LIST_PATH_V1 if str(version or "").strip().upper() in INDICATOR_LIST_V1_VERSIONS else INDICATOR_LIST_PATH_V2


def _system_version(config: ScriptSourceConfig, system: str) -> str:
    field = {"operation": "bi_version", "quality": "quality_version", "performance": "performance_version"}[system]
    return str(getattr(config, field, "") or "").strip().upper() or "V2612"


def _system_credentials(config: ScriptSourceConfig, system: str) -> tuple[str, str, str]:
    host_field = DRILLDOWN_HOST_FIELDS[system]
    username_field = DRILLDOWN_USERNAME_FIELDS[system]
    password_field = DRILLDOWN_PASSWORD_FIELDS[system]
    return (
        str(getattr(config, host_field, "") or "").strip(),
        str(getattr(config, username_field, "") or "").strip(),
        str(getattr(config, password_field, "") or "").strip(),
    )


def _system_candidates(config: ScriptSourceConfig) -> list[tuple[str, str, str, str, str]]:
    candidates: list[tuple[str, str, str, str, str, str]] = []
    for system in INDICATOR_LIST_SYSTEM_ORDER:
        host, username, password = _system_credentials(config, system)
        if host and username and password:
            candidates.append(
                (system, DRILLDOWN_SYSTEM_LABELS.get(system, system), host, username, password, _system_version(config, system))
            )
    return candidates


def _post_indicator_page(
    base_url: str,
    token: str,
    page_num: int,
    page_size: int,
    timeout: int,
    *,
    list_path: str = INDICATOR_LIST_PATH_V2,
) -> dict[str, Any]:
    body = json.dumps({"pageNum": page_num, "pageSize": page_size}, ensure_ascii=False).encode("utf-8")
    authorization = token if str(token).lower().startswith("bearer ") else f"Bearer {token}"
    request = Request(
        f"{base_url}{list_path}",
        data=body,
        headers={
            "Authorization": authorization,
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
        method="POST",
    )
    with urlopen(request, timeout=timeout) as response:
        payload = json.loads(response.read().decode("utf-8", errors="replace"))
    if not isinstance(payload, dict):
        raise RuntimeError("指标清单接口返回格式错误")
    if payload.get("success") is False:
        detail = payload.get("errorDetail") if isinstance(payload.get("errorDetail"), dict) else {}
        message = str(detail.get("message") or payload.get("msg") or payload.get("message") or "指标清单接口调用失败")
        raise RuntimeError(message)
    data = payload.get("data")
    rows = data if isinstance(data, list) else []
    total = payload.get("count")
    return {"rows": rows, "count": int(total) if str(total or "").isdigit() else None}


def _project_row(row: Any) -> dict[str, Any]:
    if not isinstance(row, dict):
        return {}
    return {key: row.get(key) for key in INDICATOR_LIST_FIELDS}


DRILLDOWN_STATUS_CACHE_MAX = 20000
_PLATFORM_STATUS_CACHE: dict[str, dict[str, bool]] = {}
_PLATFORM_STATUS_CACHE_LOCK = Lock()


def maintained_drilldown_codes(environment_root: str | Path) -> set[str]:
    """扫描当前环境 drilldown_sql 目录，返回已维护下钻明细 SQL 的指标编码集合。

    只读文件名不解析内容：文件名为 <指标编码>[_<序号>].json，编码与去掉序号后缀
    的形式都计入，便于画布前缀类编码命中。
    """
    return set(maintained_drilldown_stems(environment_root))


def maintained_drilldown_stems(environment_root: str | Path) -> dict[str, list[str]]:
    """扫描当前环境 drilldown_sql 目录，返回 指标编码 -> [平台 caliberCode 候选] 映射。

    平台查询接口的 caliberCode 是保存时的 indicator_code（通常带 `_序号` 后缀），
    因此候选里先给本地已知的完整文件名形式，再给去序号形式。
    """
    root = Path(environment_root) / "drilldown_sql"
    mapping: dict[str, list[str]] = {}
    if not root.is_dir():
        return mapping
    for path in root.rglob("*.json"):
        if path.name.startswith("."):
            continue
        stem = path.stem.strip()
        if not stem:
            continue
        base = re.sub(r"_\d+$", "", stem) or stem
        candidates = mapping.setdefault(base, [])
        if stem not in candidates:
            candidates.append(stem)
        if base != stem and base not in candidates:
            candidates.append(base)
    return mapping


def _row_maintained_drilldown(indicator_id: Any, maintained: Collection[str] | None) -> bool:
    if not maintained:
        return False
    code = str(indicator_id or "").strip()
    if not code:
        return False
    if code in maintained:
        return True
    tail = code.split("_", 1)[-1]
    return bool(tail) and tail != code and tail in maintained


def indicator_type_label(value: Any) -> str:
    text = "" if value is None else str(value).strip()
    if not text:
        return ""
    return INDICATOR_TYPE_LABELS.get(text, text)


def _fetch_items_from_host(
    runtime,
    host: str,
    username: str,
    password: str,
    timeout: int,
    *,
    list_path: str = INDICATOR_LIST_PATH_V2,
) -> list[dict[str, Any]]:
    base_url = normalize_system_base_url(host)
    token = runtime.request_login_token(
        build_bi_execute_query_endpoint(host),
        {"username": username, "password": password, "loginType": "3"},
        timeout=timeout,
    )
    first = _post_indicator_page(base_url, token, 1, INDICATOR_LIST_FETCH_PAGE_SIZE, timeout, list_path=list_path)
    items: list[dict[str, Any]] = list(first.get("rows") or [])
    if not items:
        return items
    total = first.get("count")
    page = 1
    while True:
        if isinstance(total, int) and len(items) >= total:
            break
        page += 1
        if page > INDICATOR_LIST_MAX_PAGES:
            break
        rows = (
            _post_indicator_page(base_url, token, page, INDICATOR_LIST_FETCH_PAGE_SIZE, timeout, list_path=list_path).get("rows") or []
        )
        if not rows:
            break
        items.extend(rows)
    return items


def fetch_platform_drilldown_status(
    config: ScriptSourceConfig,
    ids: Iterable[str],
    *,
    environment_root: str | Path | None = None,
    timeout: int | None = None,
) -> tuple[dict[str, bool], list[str]]:
    """调平台 getMultiDrillDownConfig 判断指标下钻明细 SQL 维护情况。

    平台仅支持单条查询（indicatorId + caliberCode 必填，逗号分隔不展开），
    因此按页传入 ids 并行查询；caliberCode 依次尝试本地已知形式与常用序号形式。
    返回 (指标编码 -> 是否已维护, 失败原因列表)；接口异常的指标按 False 处理。
    """
    runtime = _runtime_execute_module()
    effective_timeout = int(timeout or getattr(config, "timeout", 600) or 600)
    wanted: list[str] = []
    seen: set[str] = set()
    for raw in ids:
        code = str(raw or "").strip()
        if not code or code in seen:
            continue
        seen.add(code)
        wanted.append(code)
    if not wanted:
        return {}, []

    cache_key = getattr(config, "bi_host", "") or "default"
    with _PLATFORM_STATUS_CACHE_LOCK:
        cache = _PLATFORM_STATUS_CACHE.setdefault(cache_key, {})
    pending = [code for code in wanted if code not in cache]
    if not pending:
        return {code: cache.get(code, False) for code in wanted}, []

    stems = maintained_drilldown_stems(environment_root) if environment_root else {}

    def caliber_candidates(code: str) -> list[str]:
        candidates: list[str] = []
        for candidate in stems.get(code) or []:
            if candidate not in candidates:
                candidates.append(candidate)
        for candidate in (f"{code}_1", f"{code}_2", code):
            if candidate not in candidates:
                candidates.append(candidate)
        return candidates

    errors: list[str] = []
    host_jobs: list[tuple[str, str, str]] = []
    for _system, _label, host, username, password, _version in _system_candidates(config):
        normalized = normalize_system_base_url(host)
        if any(existing[0] == normalized for existing in host_jobs):
            continue
        host_jobs.append((normalized, username, password))
        if len(host_jobs) >= 2:
            break

    maintained: set[str] = set()

    def query_once(base_url: str, token: str, code: str) -> bool:
        for caliber in caliber_candidates(code):
            try:
                payload = _get_platform_json(
                    base_url, token, code, caliber, effective_timeout, runtime=runtime
                )
            except Exception:  # noqa: BLE001 - 单条失败尝试下一个候选
                continue
            data = payload.get("data") if isinstance(payload, dict) else None
            if isinstance(data, dict) and str(data.get("config") or "").strip():
                return True
        return False

    for base_url, username, password in host_jobs:
        remaining = [code for code in pending if code not in maintained]
        if not remaining:
            break
        try:
            token = runtime.request_login_token(
                build_bi_execute_query_endpoint(base_url),
                {"username": username, "password": password, "loginType": "3"},
                timeout=effective_timeout,
            )
        except Exception as exc:  # noqa: BLE001 - 登录失败换下一个系统
            errors.append(f"{base_url} 登录失败：{exc}")
            continue
        workers = min(8, max(1, len(remaining)))
        with ThreadPoolExecutor(max_workers=workers) as executor:
            for code, result in executor.map(lambda code: (code, query_once(base_url, token, code)), remaining):
                if result:
                    maintained.add(code)

    with _PLATFORM_STATUS_CACHE_LOCK:
        cache = _PLATFORM_STATUS_CACHE[cache_key]
        for code in pending:
            if len(cache) < DRILLDOWN_STATUS_CACHE_MAX:
                cache[code] = code in maintained
    return {code: (code in maintained) for code in wanted}, errors


def platform_confirmed_drilldown_codes(bi_host: str = "") -> set[str]:
    """取进程内平台状态缓存中已确认为「已维护」的指标编码集合。

    平台接口只支持单条查询，全量维护状态无法一次拉取；此集合仅包含
    本次进程内已查询并确认的编码，用于列表过滤时与本地生成记录合并。
    """
    cache_key = str(bi_host or "").strip() or "default"
    with _PLATFORM_STATUS_CACHE_LOCK:
        cache = _PLATFORM_STATUS_CACHE.get(cache_key) or {}
        return {code for code, ok in cache.items() if ok}


def _get_platform_json(
    base_url: str,
    token: str,
    indicator_id: str,
    caliber_code: str,
    timeout: int,
    *,
    runtime,
) -> dict[str, Any]:
    query = urlencode(
        {
            "indicatorId": indicator_id,
            "caliberCode": caliber_code,
        }
    )
    request = Request(
        f"{base_url}{DRILLDOWN_STATUS_PATH}?{query}",
        headers={
            "Authorization": runtime.normalize_token(token),
            "Accept": "application/json",
        },
        method="GET",
    )
    with urlopen(request, timeout=timeout) as response:
        return json.loads(response.read().decode("utf-8", errors="replace"))


def _dv_login_config() -> tuple[str, str, str]:
    """读取当前环境数据平台（DV）配置，用于业务系统指标库为空时的兜底。"""
    path = embedded_script_runtime_source() / "config" / "bi_delivery.local.json"
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return "", "", ""
    dv = data.get("dv") if isinstance(data, dict) else None
    if not isinstance(dv, dict):
        return "", "", ""
    login = dv.get("login") if isinstance(dv.get("login"), dict) else {}
    host = normalize_system_base_url(str(dv.get("endpoint") or ""))
    return host, str(login.get("username") or ""), str(login.get("password") or "")


def _dv_fallback_candidates(runtime) -> list[tuple[str, str, str, str]]:
    host, username, password = _dv_login_config()
    if not (username and password):
        return []
    candidates: list[tuple[str, str, str, str]] = []
    if host:
        candidates.append(("数据平台", host, username, password))
    default_host = normalize_system_base_url(str(getattr(runtime, "DEFAULT_ENDPOINT", "") or ""))
    if default_host and all(default_host != item[1] for item in candidates):
        candidates.append(("数据平台", default_host, username, password))
    return candidates


def fetch_indicator_list(config: ScriptSourceConfig, *, timeout: int | None = None) -> dict[str, Any]:
    """按运营决策 → 质量指标 → 绩效考核顺序拉取指标清单。

    取第一个能取到可用数据（至少 2 条）的系统；三个业务系统指标库都为空时，
    回退到当前环境配置的数据平台直连，最终取条数最多的结果。
    """
    runtime = _runtime_execute_module()
    effective_timeout = int(timeout or getattr(config, "timeout", 600) or 600)
    attempts: list[str] = []
    results: list[dict[str, Any]] = []

    def collect(label: str, system: str, host: str, username: str, password: str, version: str = "V2612") -> bool:
        try:
            items = _fetch_items_from_host(
                runtime, host, username, password, effective_timeout, list_path=indicator_list_path(version)
            )
        except Exception as exc:  # noqa: BLE001 - 逐个系统尝试，失败原因汇总后返回
            attempts.append(f"{label}：{exc}")
            return False
        items = [projected for projected in (_project_row(row) for row in items) if projected]
        if not items:
            attempts.append(f"{label}：返回 0 条指标")
            return False
        results.append({"system": system, "system_label": label, "host": host, "items": items})
        if len(items) < INDICATOR_LIST_MIN_USABLE_COUNT:
            attempts.append(f"{label}：仅 {len(items)} 条指标，继续尝试下一系统")
            return False
        return True

    for system, label, host, username, password, version in _system_candidates(config):
        if collect(label, system, host, username, password, version):
            break
    else:
        for label, host, username, password in _dv_fallback_candidates(runtime):
            if collect(label, "dv", host, username, password):
                break

    if not results:
        message = "；".join(attempts) if attempts else "当前环境未配置运营决策、质量指标、绩效考核任一系统账号"
        raise RuntimeError(f"指标清单获取失败：{message}")

    best = max(results, key=lambda item: len(item["items"]))
    return {
        "fetched_at": _now(),
        "system": best["system"],
        "system_label": best["system_label"],
        "host": best["host"],
        "count": len(best["items"]),
        "items": best["items"],
        "attempts": attempts,
    }


def refresh_indicator_list_cache(
    cache_path: str | Path,
    config: ScriptSourceConfig,
    *,
    timeout: int | None = None,
) -> dict[str, Any]:
    data = fetch_indicator_list(config, timeout=timeout)
    payload = {
        "fetched_at": data["fetched_at"],
        "system": data["system"],
        "system_label": data["system_label"],
        "host": data["host"],
        "count": data["count"],
        "attempts": data.get("attempts") or [],
        "items": data["items"],
    }
    return write_indicator_list_cache(cache_path, payload)


def _search_text(item: dict[str, Any]) -> str:
    return " ".join(
        str(item.get(key) or "")
        for key in (
            "indicatorId",
            "indicatorName",
            "indicatorDisplayName",
            "indicatorClassificationFullName",
            "businessDomainName",
            "indicatorCategoryId",
            "indicatorType",
        )
    ).lower() + f" {indicator_type_label(item.get('indicatorType'))}"


def filter_indicator_rows(items: Iterable[Any], keyword: str) -> list[dict[str, Any]]:
    rows = [item for item in items if isinstance(item, dict)]
    text = str(keyword or "").strip().lower()
    if not text:
        return rows
    tokens = [token for token in re.split(r"\s+", text) if token]
    matched = [row for row in rows if all(token in _search_text(row) for token in tokens)]

    def code_rank(row: dict[str, Any]) -> int:
        """编码完全命中 < 编码前缀命中 < 仅关键词包含，便于按编码检索时精确项排前。"""
        code = str(row.get("indicatorId") or "").lower()
        rank = 3
        for token in tokens:
            if code == token:
                return 0
            if code.startswith(token):
                rank = min(rank, 1)
            elif token in code:
                rank = min(rank, 2)
        return rank

    def sort_key(row: dict[str, Any]) -> tuple[int, str]:
        return (code_rank(row), str(row.get("indicatorId") or "").lower())

    return sorted(matched, key=sort_key)


def indicator_list_page(
    cache: dict[str, Any],
    *,
    keyword: str = "",
    page: int = 1,
    page_size: int = 50,
    maintained_drilldown: Collection[str] | None = None,
    indicator_type: str = "",
    drilldown_status: str = "",
) -> dict[str, Any]:
    rows = filter_indicator_rows(cache.get("items") or [], keyword)
    rows = [
        dict(
            row,
            indicatorTypeLabel=indicator_type_label(row.get("indicatorType")),
            drilldownMaintained=_row_maintained_drilldown(row.get("indicatorId"), maintained_drilldown),
        )
        for row in rows
    ]
    type_filter = str(indicator_type or "").strip()
    if type_filter:
        rows = [row for row in rows if row["indicatorTypeLabel"] == type_filter]
    status_filter = str(drilldown_status or "").strip().lower()
    if status_filter in {"maintained", "unmaintained"}:
        # 复合指标不维护下钻明细（显示 -），不参与已/未维护过滤。
        rows = [
            row
            for row in rows
            if row["indicatorTypeLabel"] != "复合"
            and ((row["drilldownMaintained"] if status_filter == "maintained" else not row["drilldownMaintained"]))
        ]
    page_size = max(1, int(page_size or 50))
    total_pages = max(1, -(-len(rows) // page_size))
    page = max(1, min(int(page or 1), total_pages))
    start = (page - 1) * page_size
    return {
        "exists": bool(cache.get("exists")),
        "fetched_at": cache.get("fetched_at") or "",
        "system": cache.get("system") or "",
        "system_label": cache.get("system_label") or "",
        "host": cache.get("host") or "",
        "total": len(cache.get("items") or []),
        "filtered": len(rows),
        "page": page,
        "page_size": page_size,
        "total_pages": total_pages,
        "rows": rows[start : start + page_size],
        "attempts": list(cache.get("attempts") or []),
    }
