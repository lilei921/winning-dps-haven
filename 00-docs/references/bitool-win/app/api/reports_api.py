"""统计报表：指标出数率。

数据来源：`runtime_data/env/<env>/output/saved_qc_results/index.json` 里保存的
四维校验结果，以及对应 run 目录下的 `<指标>_layer_values.json`。

口径（v1）：
- 有数：至少一层校验执行成功且返回数值（数值 0 也代表“有数”，因为
  校验 SQL 返回的是聚合值；真实“行数=0”需要校验结果补记 row_count）；
- 零数据：所有层都未成功或没有数值；
- 出数率：有数指标数 / 已纳入统计的指标数；
- 一致性：来自 layer_consistency_results.json 的 check_status。

只读，不修改任何既有数据。
"""
from __future__ import annotations

import json
from datetime import datetime, timedelta
from decimal import Decimal, InvalidOperation
from functools import lru_cache
from pathlib import Path
from typing import Any

QC_SAVED_RESULTS_DIRNAME = "saved_qc_results"
CONSISTENCY_FILENAME = "layer_consistency_results.json"
LAYER_VALUES_SUFFIX = "_layer_values.json"
SUPPLEMENTAL_TRUE_VALUES = frozenset({"是", "1", "true", "t", "yes", "y", "补录"})
SUPPLEMENTAL_FALSE_VALUES = frozenset({"否", "0", "false", "f", "no", "n", "非补录"})


def _menu_order_number(value: Any) -> float:
    text = str(value if value is not None else "").strip()
    if not text:
        return 1e9
    try:
        return float(text)
    except ValueError:
        return 1e9


def _is_nonzero_value(value: Any) -> bool:
    text = str(value if value is not None else "").strip().replace(",", "")
    if not text:
        return False
    try:
        return Decimal(text) != 0
    except InvalidOperation:
        return False


def normalize_supplemental_flag(value: Any) -> str:
    """把 CSV 是否补录类规范成 是/否/空。空值表示历史数据未标记。"""
    text = str(value if value is not None else "").strip()
    lowered = text.lower()
    if text in SUPPLEMENTAL_TRUE_VALUES or lowered in SUPPLEMENTAL_TRUE_VALUES:
        return "是"
    if text in SUPPLEMENTAL_FALSE_VALUES or lowered in SUPPLEMENTAL_FALSE_VALUES:
        return "否"
    return ""



def _read_json(path: Path) -> Any:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return None


def _parse_date(value: str) -> datetime | None:
    text = str(value or "").strip()
    if not text:
        return None
    try:
        return datetime.strptime(text[:10], "%Y-%m-%d")
    except ValueError:
        return None


def _parse_dt(value: str) -> datetime | None:
    text = str(value or "").strip()
    if not text:
        return None
    for fmt in ("%Y-%m-%dT%H:%M:%S", "%Y-%m-%d %H:%M:%S", "%Y-%m-%dT%H:%M:%S.%f"):
        try:
            return datetime.strptime(text[: len(fmt) + 6], fmt)
        except ValueError:
            continue
    try:
        return datetime.fromisoformat(text)
    except ValueError:
        return None


def _indicator_name_from_sql(layers: dict[str, Any]) -> str:
    for value in (layers or {}).values():
        sql = str((value or {}).get("executed_sql") or "")
        for line in sql.splitlines():
            line = line.strip()
            if line.startswith("-- 指标：") and "(" in line and line.endswith(")"):
                return line.rsplit("(", 1)[1].rstrip(")")
            if line.startswith("-- 指标："):
                return line.replace("-- 指标：", "").strip()
    return ""


def _load_run_layers(run_dir: Path) -> tuple[list[dict[str, Any]], dict[str, Any]]:
    indicators: list[dict[str, Any]] = []
    consistency: dict[str, Any] = {}
    consistency_data = _read_json(run_dir / CONSISTENCY_FILENAME)
    if isinstance(consistency_data, list):
        for item in consistency_data:
            if isinstance(item, dict) and item.get("indicator_code"):
                consistency[str(item["indicator_code"])] = item
    if not run_dir.exists():
        return indicators, consistency
    for path in sorted(run_dir.glob(f"*{LAYER_VALUES_SUFFIX}")):
        payload = _read_json(path)
        if not isinstance(payload, dict):
            continue
        code = str(payload.get("indicator_code") or path.name[: -len(LAYER_VALUES_SUFFIX)]).strip()
        layers = payload.get("layers") if isinstance(payload.get("layers"), dict) else {}
        statuses: dict[str, str] = {}
        values: dict[str, str] = {}
        for layer_name, layer in layers.items():
            if not isinstance(layer, dict):
                continue
            status = str(layer.get("status") or "").strip().lower()
            value = str(layer.get("result_value") if layer.get("result_value") is not None else "").strip()
            statuses[str(layer_name)] = status or "unknown"
            if value:
                values[str(layer_name)] = value
        # 出数口径：指标 ADS 层执行成功且返回数值（0 也是数值）。
        ads_status = str(statuses.get("ADS") or "")
        ads_value = str(values.get("ADS") or "")
        has_value = ads_status == "success" and bool(ads_value)
        nonzero = has_value and _is_nonzero_value(ads_value)
        positive = False
        if has_value:
            try:
                positive = float(ads_value) > 0
            except ValueError:
                positive = True
        consistency_item = consistency.get(code) or {}
        indicators.append(
            {
                "code": code,
                "name": _indicator_name_from_sql(layers),
                "layers": statuses,
                "values": values,
                "has_data": has_value,
                "nonzero": nonzero,
                "positive": positive,
                "consistent": str(consistency_item.get("check_status") or "") == "consistent",
                "check_status": str(consistency_item.get("check_status") or ""),
                "reason": str(consistency_item.get("diagnosis_summary") or consistency_item.get("reason") or ""),
            }
        )
    return indicators, consistency


def build_output_rate_report(
    runs_root: str | Path,
    days: int = 30,
    system: str = "quality",
    now: datetime | None = None,
    start: str = "",
    end: str = "",
) -> dict[str, Any]:
    runs_root = Path(runs_root)
    now = now or datetime.now()
    start_dt = _parse_date(start)
    end_dt = _parse_date(end)
    if start_dt or end_dt:
        start_dt = start_dt or (now - timedelta(days=max(1, int(days or 30))))
        end_dt = end_dt or now
        if end_dt < start_dt:
            start_dt, end_dt = end_dt, start_dt
        window_start = start_dt.replace(hour=0, minute=0, second=0, microsecond=0)
        window_end = end_dt.replace(hour=23, minute=59, second=59, microsecond=999999)
    else:
        window_start = now - timedelta(days=max(1, int(days or 30)))
        window_end = now
    index = _read_json(runs_root / QC_SAVED_RESULTS_DIRNAME / "index.json") or {}
    entries = index.get("entries") if isinstance(index, dict) else {}
    entries = entries if isinstance(entries, dict) else {}

    candidates: list[dict[str, Any]] = []
    for entry in entries.values():
        if not isinstance(entry, dict):
            continue
        condition = entry.get("condition") if isinstance(entry.get("condition"), dict) else {}
        if system and str(condition.get("system") or "") != system:
            continue
        saved_at = _parse_dt(str(entry.get("saved_at") or ""))
        if saved_at is not None and not (window_start <= saved_at <= window_end):
            continue
        candidates.append(entry)

    # 每个画布只取最近一次校验
    latest_by_folder: dict[str, dict[str, Any]] = {}
    for entry in candidates:
        folder = str(entry.get("folder_name") or "")
        if not folder:
            continue
        current = latest_by_folder.get(folder)

        def _order(item: dict[str, Any]) -> tuple[str, str]:
            return (str(item.get("saved_at") or ""), str(item.get("run_id") or ""))

        if current is None or _order(entry) > _order(current):
            latest_by_folder[folder] = entry

    details: list[dict[str, Any]] = []
    canvases: list[dict[str, Any]] = []
    trend_map: dict[str, dict[str, int]] = {}
    skipped: list[str] = []
    consistency_total = 0
    consistency_ok = 0

    for folder, entry in sorted(latest_by_folder.items()):
        run_id = str(entry.get("run_id") or "")
        run_dir = runs_root / run_id
        indicators, _consistency = _load_run_layers(run_dir)
        if not indicators:
            skipped.append(folder)
            continue
        has_data = sum(1 for item in indicators if item["has_data"])
        nonzero = sum(1 for item in indicators if item["nonzero"])
        canvases.append(
            {
                "folder_name": folder,
                "run_id": run_id,
                "saved_at": str(entry.get("saved_at") or ""),
                "menu_parent_cdsx": "",
                "menu_cdsx": "",
                "total": len(indicators),
                "has_data": has_data,
                "nonzero": nonzero,
                "rate": round(has_data * 100.0 / len(indicators), 1),
                "nonzero_rate": round(nonzero * 100.0 / len(indicators), 1),
                # 保存的质控结果不包含补录标记，按非补录处理；实时报表会补齐三组统计。
                "supplemental_total": 0,
                "supplemental_has_data": 0,
                "supplemental_nonzero": 0,
                "non_supplemental_total": len(indicators),
                "non_supplemental_has_data": has_data,
                "non_supplemental_nonzero": nonzero,
                "unmarked_total": 0,
            }
        )
        day = str(entry.get("saved_at") or "")[:10]
        if day:
            bucket = trend_map.setdefault(day, {"total": 0, "has_data": 0})
            bucket["total"] += len(indicators)
            bucket["has_data"] += has_data
        for item in indicators:
            if item["check_status"] in {"consistent", "inconsistent"}:
                consistency_total += 1
                if item["consistent"]:
                    consistency_ok += 1
            details.append(
                {
                    **item,
                    "folder_name": folder,
                    "run_id": run_id,
                    "saved_at": str(entry.get("saved_at") or ""),
                    "supplemental": False,
                    "supplemental_flag": "",
                }
            )

    total = len(details)
    has_data_total = sum(1 for item in details if item["has_data"])
    nonzero_total = sum(1 for item in details if item["nonzero"])
    zero_total = total - has_data_total
    trend = [
        {
            "date": day,
            "total": bucket["total"],
            "has_data": bucket["has_data"],
            "rate": round(bucket["has_data"] * 100.0 / bucket["total"], 1) if bucket["total"] else 0,
        }
        for day, bucket in sorted(trend_map.items())
    ]
    zero_by_canvas = {item["folder_name"]: 0 for item in canvases}
    for item in details:
        if not item["has_data"]:
            zero_by_canvas[item["folder_name"]] = zero_by_canvas.get(item["folder_name"], 0) + 1
    for canvas in canvases:
        canvas["zero"] = zero_by_canvas.get(canvas["folder_name"], 0)

    detail_rows = sorted(
        details,
        key=lambda item: (1 if item["has_data"] else 0, item["folder_name"], item["code"]),
    )
    return {
        "scope": {
            "system": system,
            "days": days,
            "window_start": window_start.strftime("%Y-%m-%d"),
            "window_end": window_end.strftime("%Y-%m-%d"),
            "canvas_count": len(canvases),
            "skipped_canvases": skipped,
        },
        "summary": {
            "total": total,
            "has_data": has_data_total,
            "nonzero": nonzero_total,
            "zero": zero_total,
            "rate": round(has_data_total * 100.0 / total, 1) if total else 0.0,
            "nonzero_rate": round(nonzero_total * 100.0 / total, 1) if total else 0.0,
            "consistent": consistency_ok,
            "consistency_total": consistency_total,
            "consistency_rate": round(consistency_ok * 100.0 / consistency_total, 1) if consistency_total else 0.0,
            "supplemental_total": 0,
            "supplemental_has_data": 0,
            "supplemental_nonzero": 0,
            "non_supplemental_total": total,
            "non_supplemental_has_data": has_data_total,
            "non_supplemental_nonzero": nonzero_total,
            "unmarked_total": 0,
        },
        "trend": trend,
        "canvases": sorted(canvases, key=lambda item: (item["rate"], item["folder_name"])),
        "details": detail_rows,
    }


# ===================== 实时查询业务库（ADS 有数据） =====================

import csv
import threading
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import date

TOP_LEVEL_KEYWORDS = ("select", "from", "group by", "having", "order by", "limit")


def _strip_sql_comments(sql: str) -> str:
    return "\n".join(line for line in str(sql or "").splitlines() if not line.strip().startswith("--"))


def _top_level_positions(sql: str) -> dict[str, int]:
    """返回顶层关键字（select/from/group by/having/order by/limit）位置。"""
    positions: dict[str, int] = {}
    depth = 0
    quote = ""
    text = sql
    lowered = text.lower()
    index = 0
    while index < len(text):
        char = text[index]
        if quote:
            if char == quote:
                if index + 1 < len(text) and text[index + 1] == quote:
                    index += 2
                    continue
                quote = ""
            index += 1
            continue
        if char in {"'", '"'}:
            quote = char
            index += 1
            continue
        if char == "(":
            depth += 1
            index += 1
            continue
        if char == ")":
            depth = max(0, depth - 1)
            index += 1
            continue
        if depth == 0:
            for keyword in TOP_LEVEL_KEYWORDS:
                if keyword in positions:
                    continue
                if lowered.startswith(keyword, index):
                    before = text[index - 1] if index > 0 else " "
                    after = text[index + len(keyword)] if index + len(keyword) < len(text) else " "
                    if not before.isalnum() and before != "_" and not after.isalnum() and after != "_":
                        positions[keyword] = index
        index += 1
    return positions


def rewrite_ads_exists_sql(ads_sql: str, start: str, end: str) -> str | None:
    """把 ADS 计算 SQL 改成“是否有数据”的存在性查询。

    例：``select COUNT(DISTINCT barcode) v from ads_x a WHERE time_key between @kssj and @jssj``
    → ``select 1 from ads_x a WHERE time_key between '2026-11-01' and '2026-12-03 23:59:59' limit 1``
    """
    text = _strip_sql_comments(ads_sql).strip().rstrip(";").strip()
    if not text:
        return None
    text = text.replace("@kssj", f"'{start}'").replace("@jssj", f"'{end} 23:59:59'")
    text = text.replace("${kssj}", f"'{start}'").replace("${jssj}", f"'{end} 23:59:59'")
    positions = _top_level_positions(text)
    if "select" not in positions or "from" not in positions:
        return None
    start_from = positions["from"]
    cut = len(text)
    for keyword in ("group by", "having", "order by", "limit"):
        if keyword in positions and positions[keyword] > start_from:
            cut = min(cut, positions[keyword])
    head = text[start_from:cut].rstrip()
    return f"select 1 {head} limit 1"


SYSTEM_INPUT_DIR_NAMES = {"operation": "运营决策", "quality": "质量指标", "performance": "绩效考核"}


def _value_sql(ads_sql: str, start: str, end: str) -> str:
    text = _strip_sql_comments(ads_sql).strip().rstrip(";").strip()
    if not text:
        return ""
    return (
        text.replace("@kssj", f"'{start}'")
        .replace("@jssj", f"'{end} 23:59:59'")
        .replace("${kssj}", f"'{start}'")
        .replace("${jssj}", f"'{end} 23:59:59'")
    )


CANVAS_METADATA_FILENAME = "_canvas_metadata.json"
LAYER_SQL_COLUMNS = ("ADS脚本信息", "DWS脚本信息", "HDW脚本信息", "ODS脚本信息")


def _detail_rows(csv_path: Path) -> list[dict[str, str]]:
    try:
        with csv_path.open(encoding="utf-8-sig", newline="") as handle:
            return [dict(row) for row in csv.DictReader(handle)]
    except OSError:
        return []


def _canvas_detail_preference(candidate: dict[str, Any]) -> tuple[int, int, int]:
    """同一 report_id 多个目录时的取舍：指标行多、已生成脚本多、非 menu_only 优先。"""
    rows = candidate.get("rows") or []
    atomic_count = sum(1 for row in rows if str(row.get("原子指标代码") or "").strip())
    generated_count = sum(
        1 for row in rows if any(str(row.get(column) or "").strip() for column in LAYER_SQL_COLUMNS)
    )
    menu_only = 1 if candidate["metadata"].get("menu_only") is True else 0
    return (atomic_count, generated_count, 1 - menu_only)


def select_canvas_details(root: Path) -> list[tuple[str, dict[str, Any], list[dict[str, str]]]]:
    """选出出数率统计应使用的画布明细，与菜单可见口径保持一致。

    - 跳过 `_canvas_metadata.json` 标记 `menu_visible=false` 的历史画布目录，
      否则隐藏副本会用旧 CSV 把已生成脚本误报成“ADS 脚本未生成”；
    - 同一 `report_id` 只保留一份明细，避免同一画布的历史副本被重复统计。
    """
    candidates: list[dict[str, Any]] = []
    if not root.exists() or not root.is_dir():
        return []
    for folder in sorted(
        (path for path in root.iterdir() if path.is_dir() and not path.name.startswith(".")),
        key=lambda path: path.name,
    ):
        metadata = _read_json(folder / CANVAS_METADATA_FILENAME)
        metadata = metadata if isinstance(metadata, dict) else {}
        if metadata.get("menu_visible") is False:
            continue
        detail_files = sorted(folder.glob("*_指标四层脚本明细.csv"))
        if not detail_files:
            continue
        candidates.append(
            {
                "folder_name": folder.name,
                "metadata": metadata,
                "rows": _detail_rows(detail_files[0]),
            }
        )
    selected: dict[str, dict[str, Any]] = {}
    unkeyed: list[dict[str, Any]] = []
    for candidate in candidates:
        report_id = str(candidate["metadata"].get("report_id") or "").strip()
        if not report_id:
            unkeyed.append(candidate)
            continue
        current = selected.get(report_id)
        if current is None or _canvas_detail_preference(candidate) > _canvas_detail_preference(current):
            selected[report_id] = candidate
    ordered = [*selected.values(), *unkeyed]
    ordered.sort(key=lambda item: item["folder_name"])
    return [(item["folder_name"], item["metadata"], item["rows"]) for item in ordered]


COMPOSITE_SHEET_NAME = "复合指标清单"


@lru_cache(maxsize=128)
def _composite_codes_cached(xlsx_path: str, mtime_ns: int, size: int) -> frozenset[str]:
    import openpyxl

    try:
        workbook = openpyxl.load_workbook(xlsx_path, read_only=True, data_only=True)
    except Exception:  # noqa: BLE001 - 交付清单损坏时按无复合指标处理
        return frozenset()
    try:
        if COMPOSITE_SHEET_NAME not in workbook.sheetnames:
            return frozenset()
        codes: set[str] = set()
        for row in workbook[COMPOSITE_SHEET_NAME].iter_rows(min_row=2, values_only=True):
            if not row:
                continue
            code = str(row[0] or "").strip()
            formula = str(row[2] or "").strip() if len(row) > 2 else ""
            if code and formula:
                codes.add(code)
        return frozenset(codes)
    finally:
        try:
            workbook.close()
        except Exception:  # noqa: BLE001
            pass


def _row_marks_supplemental(row: dict[str, str]) -> bool:
    """历史明细可能漏填“是否补录类”，但生成器会标记“补录指标，无需生成四端脚本”。"""
    error_text = str(row.get("错误信息") or "")
    return "补录指标，无需生成" in error_text


def load_composite_codes(folder: Path) -> frozenset[str]:
    """读取交付清单“复合指标清单”，有计算公式的配置指标即复合指标。"""
    matches = sorted(folder.glob("*交付清单.xlsx"))
    if not matches:
        return frozenset()
    path = matches[0]
    try:
        stat = path.stat()
    except OSError:
        return frozenset()
    return _composite_codes_cached(str(path.resolve()), stat.st_mtime_ns, stat.st_size)


def load_live_indicators(input_root: str | Path, system: str, scope: str = "atomic") -> list[dict[str, Any]]:
    """从画布四层脚本明细 CSV 读取指标与 ADS SQL。

    scope=atomic：按画布 + 原子指标去重；
    scope=canvas：按画布 + 画布配置指标 + 原子指标去重，保留配置指标与原子指标的映射，
    并用交付清单“复合指标清单”标记配置指标是否为复合指标。
    """
    directory = SYSTEM_INPUT_DIR_NAMES.get(str(system or "").strip(), str(system or "").strip())
    root = Path(input_root) / directory
    rows: list[dict[str, Any]] = []
    seen: set[tuple[str, ...]] = set()
    for folder, metadata, detail_rows in select_canvas_details(root):
        composite_codes = load_composite_codes(root / folder) if scope == "canvas" else frozenset()
        menu_name = str(metadata.get("menu_title") or "").strip()
        menu_path = str(metadata.get("menu_path") or "").strip()
        menu_parent_cdsx = str(metadata.get("menu_parent_cdsx") or "").strip()
        menu_cdsx = str(metadata.get("cdsx") or "").strip()
        for row in detail_rows:
            code = str(row.get("原子指标代码") or "").strip()
            ads_sql = str(row.get("ADS脚本信息") or "").strip()
            if not code:
                continue
            config_code = str(row.get("关联画布配置指标代码") or "").strip()
            config_name = str(row.get("关联画布配置指标名称") or "").strip()
            key = (folder, code, config_code) if scope == "canvas" else (folder, code)
            if key in seen:
                continue
            seen.add(key)
            supplemental_flag = normalize_supplemental_flag(row.get("是否补录类"))
            if supplemental_flag != "是" and _row_marks_supplemental(row):
                supplemental_flag = "是"
            rows.append(
                {
                    "folder_name": folder,
                    "menu_name": menu_name or str(row.get("画布名称") or "").strip() or folder,
                    "menu_path": menu_path,
                    "menu_parent_cdsx": menu_parent_cdsx,
                    "menu_cdsx": menu_cdsx,
                    "code": code,
                    "name": str(row.get("原子指标名称") or "").strip(),
                    "ads_sql": ads_sql,
                    "ads_status": str(row.get("ADS状态") or "").strip(),
                    "config_code": config_code,
                    "config_name": config_name,
                    "config_composite": config_code in composite_codes,
                    "supplemental_flag": supplemental_flag,
                    "supplemental": supplemental_flag == "是",
                }
            )
    return rows


def load_canvas_menu_map(input_root: str | Path, system: str) -> dict[str, dict[str, str]]:
    """读取每个画布目录的 _canvas_metadata.json，返回 folder -> 菜单名称/路径。"""
    directory = SYSTEM_INPUT_DIR_NAMES.get(str(system or "").strip(), str(system or "").strip())
    root = Path(input_root) / directory
    mapping: dict[str, dict[str, str]] = {}
    for path in sorted(root.glob("*/_canvas_metadata.json")):
        payload = _read_json(path)
        if not isinstance(payload, dict):
            continue
        folder = path.parent.name
        mapping[folder] = {
            "menu_name": str(payload.get("menu_title") or "").strip() or folder,
            "menu_path": str(payload.get("menu_path") or "").strip(),
        }
    return mapping


def _ratio_numerator_index(atoms: list[dict[str, Any]], name: str) -> int:
    """根据指标名称与原子指标名称的重合度判断分子，避免 CSV 顺序为分母在前。"""
    generic = ("占比", "比例", "率", "比", "患者", "人次", "人数", "例数", "数", "总", "的")

    def grams(text: str) -> set[str]:
        cleaned = text
        for token in generic:
            cleaned = cleaned.replace(token, "")
        return {cleaned[index : index + 2] for index in range(max(0, len(cleaned) - 1))}

    root_grams = grams(name)
    if not root_grams:
        return 0
    best_index = 0
    best_score = -1
    for index, atom in enumerate(atoms):
        score = len(root_grams & grams(str(atom.get("name") or "")))
        if score > best_score:
            best_index = index
            best_score = score
    return best_index


def _config_value_detail(atoms: list[dict[str, Any]], name: str) -> tuple[str, str]:
    values = [str(atom.get("value") or "").strip() for atom in atoms]

    def detail_of(items: list[dict[str, Any]]) -> str:
        return "；".join(
            f"{str(atom.get('name') or atom.get('code') or '').strip()}={str(atom.get('value') or '').strip() or '—'}"
            for atom in items
        )

    detail = detail_of(atoms)
    if len(atoms) == 1:
        return (values[0] if values and values[0] else "—", detail)
    ratio_name = any(marker in name for marker in ("率", "占比", "比例")) or name.endswith("比")
    if len(atoms) == 2 and ratio_name:
        numerator_index = _ratio_numerator_index(atoms, name)
        denominator_index = 1 - numerator_index
        detail = detail_of([atoms[numerator_index], atoms[denominator_index]])
        try:
            numerator = Decimal(values[numerator_index].replace(",", ""))
            denominator = Decimal(values[denominator_index].replace(",", ""))
            if denominator == 0:
                return ("—", detail)
            return (f"{(numerator / denominator * 100):.2f}%", detail)
        except (InvalidOperation, ValueError):
            pass
    return (" / ".join(value or "—" for value in values), detail)


def aggregate_canvas_config_results(results: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """把原子指标检查结果聚合为画布配置指标结果。

    配置指标是否“有数/非零”按严格口径：其展开的全部原子指标都有数/非零才算。
    这样配置指标不会因为某个分子或分母缺失而被误判为已出数。
    """
    groups: dict[tuple[str, str], dict[str, Any]] = {}
    for item in results:
        code = str(item.get("config_code") or item.get("code") or "").strip()
        if not code:
            code = str(item.get("code") or "").strip()
        key = (str(item.get("folder_name") or ""), code)
        group = groups.setdefault(
            key,
            {
                "code": code,
                "name": str(item.get("config_name") or item.get("name") or "").strip(),
                "folder_name": item.get("folder_name", ""),
                "menu_name": item.get("menu_name", ""),
                "menu_path": item.get("menu_path", ""),
                "menu_parent_cdsx": item.get("menu_parent_cdsx", ""),
                "menu_cdsx": item.get("menu_cdsx", ""),
                "atoms": [],
            },
        )
        group["atoms"].append(item)
    aggregated: list[dict[str, Any]] = []
    for group in groups.values():
        atoms = group["atoms"]
        errors = [str(atom.get("error") or "").strip() for atom in atoms if str(atom.get("error") or "").strip()]
        flags = [str(atom.get("supplemental_flag") or "") for atom in atoms]
        if all(flag == "是" for flag in flags):
            supplemental_flag = "是"
        elif all(flag == "" for flag in flags):
            supplemental_flag = ""
        else:
            supplemental_flag = "否"
        if len(atoms) == 1 and atoms[0].get("api_source"):
            value = str(atoms[0].get("value") or "").strip() or "—"
            value_detail = str(atoms[0].get("value_detail") or "").strip() or value
        else:
            value, value_detail = _config_value_detail(atoms, group["name"])
        has_data = all(bool(atom.get("has_data")) for atom in atoms) and value != "—"
        aggregated.append(
            {
                "code": group["code"],
                "name": group["name"],
                "folder_name": group["folder_name"],
                "menu_name": group["menu_name"],
                "menu_path": group["menu_path"],
                "menu_parent_cdsx": group["menu_parent_cdsx"],
                "menu_cdsx": group["menu_cdsx"],
                "has_data": has_data,
                "nonzero": has_data and all(bool(atom.get("nonzero")) for atom in atoms),
                "value": value,
                "value_detail": value_detail,
                "error": errors[0] if errors else "",
                "layers": {},
                "values": {},
                "check_status": "",
                "reason": errors[0] if errors else "",
                "consistent": False,
                "saved_at": "",
                "supplemental": supplemental_flag == "是",
                "supplemental_flag": supplemental_flag,
                "atom_count": sum(int(atom.get("atom_count") or 1) for atom in atoms),
            }
        )
    aggregated.sort(key=lambda item: (1 if item["has_data"] else 0, item["folder_name"], item["code"]))
    return aggregated


def _format_para_cal_value(value: Any, unit: Any) -> str:
    text = str(value or "").strip()
    if not text:
        return ""
    unit_text = str(unit or "").strip()
    if unit_text == "%" and not text.endswith("%"):
        return f"{text}%"
    return text


def _para_cal_targets(
    indicators: list[dict[str, Any]], scope: str
) -> tuple[set[tuple[str, str]] | set[str], list[dict[str, str]]]:
    """返回需要走平台 paraCal 的分组键与取数目标（按指标代码去重）。

    原子维度：补录指标按指标代码走 API；
    菜单维度：补录或复合（有计算公式）的配置指标整组走 API，不再拆原子校验。
    """
    keys: set[tuple[str, str]] | set[str] = set()
    names: dict[str, str] = {}
    if scope == "canvas":
        for item in indicators:
            config_code = str(item.get("config_code") or item["code"]).strip()
            if item.get("supplemental") or item.get("config_composite"):
                keys.add((str(item["folder_name"]), config_code))
        for item in indicators:
            config_code = str(item.get("config_code") or item["code"]).strip()
            if (str(item["folder_name"]), config_code) in keys:
                names.setdefault(config_code, str(item.get("config_name") or item.get("name") or config_code))
    else:
        for item in indicators:
            if item.get("supplemental"):
                keys.add(str(item["code"]))
                names.setdefault(str(item["code"]), str(item.get("name") or item["code"]))
    return keys, [{"code": code, "name": name} for code, name in names.items()]


def _fetch_para_cal_results(fetch, script_source, system, targets, start, end) -> dict[str, dict[str, Any]]:
    def failed(message: str) -> dict[str, dict[str, Any]]:
        return {item["code"]: {"value": None, "unit": "", "error": message} for item in targets}

    if not targets:
        return {}
    if fetch is not None:
        try:
            return fetch(targets, start, end)
        except Exception as exc:  # noqa: BLE001 - 平台接口失败时按指标记错误
            return failed(f"平台 paraCal 查询失败: {str(exc)[:200]}")
    if script_source is None:
        return failed("未配置脚本来源，无法调用平台 paraCal")
    from ..core.para_cal_api import fetch_para_cal_values

    try:
        return fetch_para_cal_values(script_source, system, targets, start, end)
    except Exception as exc:  # noqa: BLE001 - 登录/网络失败时按指标记错误
        return failed(f"平台 paraCal 查询失败: {str(exc)[:200]}")


def build_live_output_rate_report(
    input_root: str | Path,
    system: str,
    start: str,
    end: str,
    connect,
    workers: int = 8,
    statement_timeout_ms: int = 20000,
    scope: str = "atomic",
    script_source=None,
    fetch_para_cal=None,
) -> dict[str, Any]:
    """实时统计出数率：ADS 有数 + 平台 paraCal 结果。

    补录指标没有 ADS 计算脚本、复合指标由平台按配置的公式汇总，这两类统一调用
    平台 `/prod-api/dvDataModel/paraCal` 取值；其余指标仍执行 ADS 存在性查询。
    """
    scope = "canvas" if str(scope or "").strip().lower() == "canvas" else "atomic"
    indicators = load_live_indicators(input_root, system, scope=scope)
    api_keys, api_targets = _para_cal_targets(indicators, scope)
    api_values = _fetch_para_cal_results(fetch_para_cal, script_source, system, api_targets, start, end)

    def is_api_item(item: dict[str, Any]) -> bool:
        if scope == "canvas":
            config_code = str(item.get("config_code") or item["code"]).strip()
            return (str(item["folder_name"]), config_code) in api_keys
        return str(item["code"]) in api_keys

    db_items = [item for item in indicators if not is_api_item(item)]
    local = threading.local()

    def connection():
        conn = getattr(local, "conn", None)
        if conn is None:
            conn = connect()
            cursor = conn.cursor()
            try:
                cursor.execute(f"SET statement_timeout TO {int(statement_timeout_ms)}")
                conn.commit()
            finally:
                cursor.close()
            local.conn = conn
        return conn

    rewrite_cache: dict[tuple[str, str], str | None] = {}
    result_cache: dict[tuple[str, str], tuple[bool, str]] = {}

    def check(code: str, ads_sql: str) -> tuple[bool, str, str]:
        cache_key = (code, ads_sql)
        if cache_key in result_cache:
            return result_cache[cache_key]
        if not ads_sql:
            result = (False, "", "ADS 脚本未生成")
            result_cache[cache_key] = result
            return result
        if cache_key not in rewrite_cache:
            rewrite_cache[cache_key] = rewrite_ads_exists_sql(ads_sql, start, end)
        rewritten = rewrite_cache[cache_key]
        if not rewritten:
            result = (False, "", "无法改写成 ADS 存在性查询")
            result_cache[cache_key] = result
            return result
        try:
            conn = connection()
            cursor = conn.cursor()
            try:
                cursor.execute(rewritten)
                row = cursor.fetchone()
            finally:
                cursor.close()
            if row is None:
                result = (False, "", "")
            else:
                value = ""
                value_sql = _value_sql(ads_sql, start, end)
                if value_sql:
                    try:
                        cursor = conn.cursor()
                        try:
                            cursor.execute(value_sql)
                            value_row = cursor.fetchone()
                            if value_row is not None and value_row[0] is not None:
                                value = str(value_row[0]).strip()
                        finally:
                            cursor.close()
                    except Exception:  # noqa: BLE001 - 取值失败不影响“有数据”判定
                        value = ""
                result = (True, value, "")
        except Exception as exc:  # noqa: BLE001 - 单指标失败不影响整体
            result = (False, "", str(exc)[:300])
            try:
                local.conn.close()
            except Exception:
                pass
            local.conn = None
        result_cache[cache_key] = result
        return result

    results: list[dict[str, Any]] = []
    with ThreadPoolExecutor(max_workers=max(1, workers)) as pool:
        futures = {pool.submit(check, item["code"], item["ads_sql"]): item for item in db_items}
        for future in as_completed(futures):
            item = futures[future]
            try:
                has_data, value, error = future.result()
            except Exception as exc:  # noqa: BLE001
                has_data, value, error = False, "", str(exc)[:300]
            results.append(
                {
                    **item,
                    "has_data": has_data,
                    "nonzero": bool(has_data and _is_nonzero_value(value)),
                    "value": value,
                    "error": error,
                }
            )

    conn = getattr(local, "conn", None)
    if conn is not None:
        try:
            conn.close()
        except Exception:
            pass

    if scope == "canvas":
        grouped: dict[tuple[str, str], list[dict[str, Any]]] = {}
        for item in indicators:
            if not is_api_item(item):
                continue
            key = (str(item["folder_name"]), str(item.get("config_code") or item["code"]).strip())
            grouped.setdefault(key, []).append(item)
        for (folder, config_code), atoms in grouped.items():
            api = api_values.get(config_code) or {"value": None, "unit": "", "error": ""}
            display = _format_para_cal_value(api.get("value"), api.get("unit"))
            flags = [str(atom.get("supplemental_flag") or "") for atom in atoms]
            if all(flag == "是" for flag in flags):
                supplemental_flag = "是"
            elif all(flag == "" for flag in flags):
                supplemental_flag = ""
            else:
                supplemental_flag = "否"
            first = atoms[0]
            results.append(
                {
                    "code": config_code,
                    "name": str(first.get("config_name") or first.get("name") or config_code),
                    "folder_name": folder,
                    "menu_name": first.get("menu_name", ""),
                    "menu_path": first.get("menu_path", ""),
                    "menu_parent_cdsx": first.get("menu_parent_cdsx", ""),
                    "menu_cdsx": first.get("menu_cdsx", ""),
                    "has_data": bool(display),
                    "nonzero": bool(display) and _is_nonzero_value(api.get("value")),
                    "value": display,
                    "error": str(api.get("error") or "").strip(),
                    "config_code": config_code,
                    "config_name": str(first.get("config_name") or ""),
                    "supplemental": supplemental_flag == "是",
                    "supplemental_flag": supplemental_flag,
                    "api_source": True,
                    "value_detail": f"平台 paraCal：{config_code}={display}" if display else "平台 paraCal 无数据",
                    "atom_count": len(atoms),
                }
            )
        results = aggregate_canvas_config_results(results)
    else:
        for item in indicators:
            if not is_api_item(item):
                continue
            api = api_values.get(str(item["code"])) or {"value": None, "unit": "", "error": ""}
            display = _format_para_cal_value(api.get("value"), api.get("unit"))
            results.append(
                {
                    **item,
                    "has_data": bool(display),
                    "nonzero": bool(display) and _is_nonzero_value(api.get("value")),
                    "value": display,
                    "error": str(api.get("error") or "").strip(),
                    "value_detail": f"平台 paraCal：{item['code']}={display}" if display else "平台 paraCal 无数据",
                }
            )

    details = [
        {
            "code": item["code"],
            "name": item["name"],
            "folder_name": item["folder_name"],
            "menu_name": item.get("menu_name", ""),
            "menu_path": item.get("menu_path", ""),
            "has_data": item["has_data"],
            "nonzero": bool(item.get("nonzero")),
            "value": item.get("value", ""),
            "error": item["error"],
            "layers": {},
            "values": {},
            "check_status": "",
            "reason": item["error"],
            "consistent": False,
            "saved_at": "",
            "supplemental": bool(item.get("supplemental")),
            "supplemental_flag": item.get("supplemental_flag", ""),
            "atom_count": item.get("atom_count"),
            "value_detail": item.get("value_detail", ""),
        }
        for item in results
    ]
    details.sort(key=lambda item: (1 if item["has_data"] else 0, item["folder_name"], item["code"]))
    canvases_map: dict[str, dict[str, Any]] = {}
    for item in results:
        bucket = canvases_map.setdefault(
            item["folder_name"],
            {
                "folder_name": item["folder_name"],
                "menu_name": item.get("menu_name", ""),
                "menu_path": item.get("menu_path", ""),
                "menu_parent_cdsx": item.get("menu_parent_cdsx", ""),
                "menu_cdsx": item.get("menu_cdsx", ""),
                "total": 0,
                "has_data": 0,
                "nonzero": 0,
                "supplemental_total": 0,
                "supplemental_has_data": 0,
                "supplemental_nonzero": 0,
                "non_supplemental_total": 0,
                "non_supplemental_has_data": 0,
                "non_supplemental_nonzero": 0,
                "unmarked_total": 0,
            },
        )
        bucket["total"] += 1
        bucket["has_data"] += 1 if item["has_data"] else 0
        bucket["nonzero"] += 1 if item.get("nonzero") else 0
        if item.get("supplemental"):
            bucket["supplemental_total"] += 1
            bucket["supplemental_has_data"] += 1 if item["has_data"] else 0
            bucket["supplemental_nonzero"] += 1 if item.get("nonzero") else 0
        else:
            bucket["non_supplemental_total"] += 1
            bucket["non_supplemental_has_data"] += 1 if item["has_data"] else 0
            bucket["non_supplemental_nonzero"] += 1 if item.get("nonzero") else 0
        if not item.get("supplemental_flag"):
            bucket["unmarked_total"] += 1
    canvases = []
    for bucket in canvases_map.values():
        bucket["rate"] = round(bucket["has_data"] * 100.0 / bucket["total"], 1) if bucket["total"] else 0
        bucket["nonzero_rate"] = round(bucket["nonzero"] * 100.0 / bucket["total"], 1) if bucket["total"] else 0
        bucket["zero"] = bucket["total"] - bucket["has_data"]
        canvases.append(bucket)
    canvases.sort(
        key=lambda item: (
            _menu_order_number(item.get("menu_parent_cdsx")),
            _menu_order_number(item.get("menu_cdsx")),
            item["folder_name"],
        )
    )
    total = len(results)
    has_data_total = sum(1 for item in results if item["has_data"])
    nonzero_total = sum(1 for item in results if item.get("nonzero"))
    supplemental_results = [item for item in results if item.get("supplemental")]
    non_supplemental_results = [item for item in results if not item.get("supplemental")]
    return {
        "scope": {
            "system": system,
            "window_start": start,
            "window_end": end,
            "canvas_count": len(canvases),
            "skipped_canvases": [],
            "mode": "live",
            "granularity": scope,
        },
        "summary": {
            "total": total,
            "has_data": has_data_total,
            "nonzero": nonzero_total,
            "zero": total - has_data_total,
            "rate": round(has_data_total * 100.0 / total, 1) if total else 0.0,
            "nonzero_rate": round(nonzero_total * 100.0 / total, 1) if total else 0.0,
            "consistent": 0,
            "consistency_total": 0,
            "consistency_rate": 0.0,
            "errors": sum(1 for item in results if item["error"]),
            "supplemental_total": len(supplemental_results),
            "supplemental_has_data": sum(1 for item in supplemental_results if item["has_data"]),
            "supplemental_nonzero": sum(1 for item in supplemental_results if item.get("nonzero")),
            "non_supplemental_total": len(non_supplemental_results),
            "non_supplemental_has_data": sum(1 for item in non_supplemental_results if item["has_data"]),
            "non_supplemental_nonzero": sum(1 for item in non_supplemental_results if item.get("nonzero")),
            "unmarked_total": sum(1 for item in results if not item.get("supplemental_flag")),
        },
        "trend": [],
        "canvases": canvases,
        "details": details,
    }
