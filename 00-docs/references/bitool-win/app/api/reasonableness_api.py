"""统计报表：指标数据合理性分析（只读）。

在“出数率”实时查询结果之上，按三层规则做值级校验：

- L0 结构约束：非负、整数、构成比分子 ≤ 分母、率 ∈ [0,100%]；
- L1 政策锚定：政策明文阈值、评审目标值、行业标杆（见 config/reasonableness_rules.json）；
- L2 统计区间：v1 暂不启用，返回 pending，待历史基线接入。

不修改任何既有数据；实时查询复用 reports_api.build_live_output_rate_report 的
ADS 取值结果，本模块只做公式计算与规则判断。
"""
from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

import openpyxl

from .reports_api import SYSTEM_INPUT_DIR_NAMES

FORMULA_CODE = re.compile(r"HSI\w+")
NON_PROPORTION_KEYWORDS = (
    "每百", "每千", "每万", "千日", "百人天", "使用强度", "DDDs",
    "台均", "人均", "床均", "每床日", "每住院患者", "每名", "每例", "每张", "床位使用率",
)
COUNT_SUFFIXES = ("人次", "例数", "人数", "次数", "台次", "床日", "天数", "日数", "份数", "例次", "术数", "种数", "数", "例")


# ===================== 规则与公式加载 =====================

def load_rules(path: str | Path) -> dict[str, Any]:
    """读取区间规则 JSON；文件不存在或格式错误时返回空规则。"""
    try:
        payload = json.loads(Path(path).read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return {"constants": {}, "policy_anchors": []}
    if not isinstance(payload, dict):
        return {"constants": {}, "policy_anchors": []}
    anchors = payload.get("policy_anchors")
    if not isinstance(anchors, list):
        anchors = []
    payload["policy_anchors"] = [item for item in anchors if isinstance(item, dict) and item.get("code")]
    constants = payload.get("constants")
    payload["constants"] = constants if isinstance(constants, dict) else {}
    return payload


def load_parent_formulas(input_root: str | Path, system: str = "quality") -> dict[str, dict[str, dict[str, str]]]:
    """读取各画布交付清单的“复合指标清单”，返回 folder -> code -> {name, formula}。"""
    directory = SYSTEM_INPUT_DIR_NAMES.get(str(system or "").strip(), str(system or "").strip())
    root = Path(input_root) / directory
    result: dict[str, dict[str, dict[str, str]]] = {}
    if not root.is_dir():
        return result
    for xlsx_path in sorted(root.glob("*/*交付清单.xlsx")):
        folder = xlsx_path.parent.name
        try:
            workbook = openpyxl.load_workbook(xlsx_path, read_only=True, data_only=True)
        except Exception:
            continue
        try:
            if "复合指标清单" not in workbook.sheetnames:
                continue
            sheet = workbook["复合指标清单"]
            bucket = result.setdefault(folder, {})
            for row in sheet.iter_rows(min_row=2, values_only=True):
                if not row:
                    continue
                code = str(row[0] or "").strip()
                if not code:
                    continue
                name = str(row[1] or "").strip()
                formula = str(row[2] or "").strip()
                if code not in bucket:
                    bucket[code] = {"name": name, "formula": formula}
        finally:
            workbook.close()
    return result


# ===================== 公式解析与计算 =====================

def classify_value_type(name: str) -> str:
    text = str(name or "").strip()
    if not text:
        return "unknown"
    if text.endswith("率") or text.endswith("比例") or text.endswith("占比") or "发生率" in text or "使用率" in text:
        return "rate"
    if text.endswith("比") or "之比" in text:
        return "ratio"
    if "平均" in text or text.endswith("均"):
        return "mean"
    if "指数" in text:
        return "index"
    if "得分" in text or "评分" in text:
        return "score"
    if any(keyword in text for keyword in ("小时", "时长", "时间", "月数", "天数", "床日", "日数")):
        return "duration"
    if text.endswith(COUNT_SUFFIXES):
        return "count"
    return "other"


def is_proportion(name: str) -> bool:
    return classify_value_type(name) == "rate" and not any(keyword in str(name or "") for keyword in NON_PROPORTION_KEYWORDS)


def parse_formula(formula: str) -> dict[str, Any] | None:
    """解析交付清单里的简单公式：a/b、(a+b)/(c+d)、a+b、a/b*常量。"""
    text = re.sub(r"\s+", "", str(formula or ""))
    if not text:
        return None
    mult = None
    matched = re.fullmatch(r"(.+?)\*(HSI\w+)", text)
    if matched and "/" in matched.group(1):
        text = matched.group(1)
        mult = matched.group(2)
    if "/" in text:
        matched = re.fullmatch(r"\(([^()]+)\)/\(([^()]+)\)", text)
        if matched:
            return {
                "kind": "ratio",
                "num": FORMULA_CODE.findall(matched.group(1)),
                "den": FORMULA_CODE.findall(matched.group(2)),
                "mult": mult,
            }
        left, right = text.split("/", 1)
        return {
            "kind": "ratio",
            "num": FORMULA_CODE.findall(left),
            "den": FORMULA_CODE.findall(right),
            "mult": mult,
        }
    if "+" in text:
        return {"kind": "sum", "num": FORMULA_CODE.findall(text), "den": [], "mult": None}
    return None


def _to_float(value: Any) -> float | None:
    text = str(value if value is not None else "").strip()
    if not text:
        return None
    try:
        number = float(text)
    except (TypeError, ValueError):
        return None
    if number != number or number in (float("inf"), float("-inf")):
        return None
    return number


def _format_value(value: float | None, unit: str | None) -> str:
    if value is None:
        return "—"
    if unit == "%":
        return f"{value:.1f}%"
    if unit == "ratio":
        return f"{value:.2f}"
    if unit == "DDDs/百床日":
        return f"{value:.1f}"
    if unit == "minutes":
        return f"{value:.0f}分钟"
    if unit == "hours":
        return f"{value:.1f}小时"
    if abs(value - round(value)) < 1e-9:
        return str(int(round(value)))
    return f"{value:.2f}"


def evaluate_formula(parsed: dict[str, Any], values: dict[str, float | None], constants: dict[str, float]) -> tuple[float | None, str]:
    def lookup(code: str) -> float | None:
        value = values.get(code)
        if value is not None:
            return value
        constant = constants.get(code)
        try:
            return float(constant) if constant is not None else None
        except (TypeError, ValueError):
            return None

    num_values = [lookup(code) for code in parsed.get("num") or []]
    if not num_values or any(value is None for value in num_values):
        return None, "分子缺值"
    if parsed.get("kind") == "sum":
        return float(sum(value for value in num_values if value is not None)), ""
    den_values = [lookup(code) for code in parsed.get("den") or []]
    if not den_values or any(value is None for value in den_values):
        return None, "分母缺值"
    denominator = float(sum(value for value in den_values if value is not None))
    if denominator == 0:
        return None, "分母为 0"
    raw = float(sum(value for value in num_values if value is not None)) / denominator
    if parsed.get("mult"):
        multiplier = lookup(str(parsed["mult"]))
        if multiplier is None:
            return None, "乘数缺值"
        raw *= multiplier
    return raw, ""


# ===================== 值级校验 =====================

def _component_status(
    code: str,
    name: str,
    role: str,
    parent_name: str,
    value: float | None,
    denominator_value: float | None,
) -> tuple[str, str]:
    if value is None:
        return "gray", "无数据"
    if value < 0:
        return "red", "出现负值"
    value_type = classify_value_type(name)
    if value_type == "count" and abs(value - round(value)) > 1e-6:
        return "red", "计数指标应为整数"
    if value_type == "rate" and not (0 <= value <= 100):
        return "red", "率超出 0–100%"
    if role == "num" and is_proportion(parent_name) and denominator_value is not None and denominator_value > 0 and value > denominator_value + 1e-9:
        return "red", "分子大于分母"
    return "ok", ""


def _policy_outcome(rule: dict[str, Any], raw: float) -> tuple[str, str, str]:
    """返回 (status, status_text, reason)。"""
    kind = str(rule.get("kind") or "direction")
    minimum = rule.get("min")
    maximum = rule.get("max")
    # 仅方向规则默认不做数值判断；一旦编辑了上下限，就按压阈值执行，
    # 保证“编辑规则”里配置的阈值真正生效。
    if kind == "direction" and minimum is None and maximum is None:
        return "direction", "方向性", str(rule.get("range_text") or "仅方向性要求")
    unit = rule.get("unit")
    try:
        scale = float(rule.get("scale") or (100 if unit in ("%", "DDDs/百床日") else 1))
    except (TypeError, ValueError):
        scale = 1.0
    value = raw * scale
    below = minimum is not None and value < float(minimum) - 1e-9
    above = maximum is not None and value > float(maximum) + 1e-9
    if not below and not above:
        return "ok", "合理", ""
    status = "benchmark" if kind == "benchmark" else "policy"
    status_text = "偏离标杆" if status == "benchmark" else "政策超限"
    range_text = str(rule.get("range_text") or "")
    return status, status_text, f"当前值 {_format_value(value, unit)}，{range_text}"


def _default_range_text(value_type: str) -> str:
    if value_type == "rate":
        return "0–100%（仅定义域；统计基线待接入）"
    if value_type == "ratio":
        return ">0（按业务/统计）"
    if value_type == "mean":
        return ">0（按业务/统计）"
    if value_type == "count":
        return "≥0（按规模/统计）"
    return "按定义域/统计"


def _sort_key(item: dict[str, Any]) -> tuple[int, str, str]:
    order = {"structure": 0, "policy": 1, "benchmark": 1, "gray": 2, "direction": 3, "ok": 4}
    return (order.get(str(item.get("status")), 5), str(item.get("menu_name") or item.get("folder_name") or ""), str(item.get("name") or ""))


# ===================== 报表构建 =====================

def build_reasonableness_report(
    atom_details: list[dict[str, Any]],
    parent_formulas: dict[str, dict[str, dict[str, str]]],
    rules: dict[str, Any],
    *,
    system: str,
    start: str,
    end: str,
    canvas_count: int = 0,
    parent_values: dict[tuple[str, str], dict[str, Any]] | None = None,
) -> dict[str, Any]:
    """把 ADS/平台 paraCal 取值结果 + 公式 + 规则，整理成指标合理性报表。

    复合指标（有计算公式的配置指标）优先使用平台 paraCal 返回值判定，
    平台无值时回退到按原子值计算公式。
    """
    constants = rules.get("constants") if isinstance(rules.get("constants"), dict) else {}
    rule_by_code = {
        str(item.get("code")): item
        for item in rules.get("policy_anchors") or []
        if isinstance(item, dict) and item.get("code") and item.get("enabled", True) is not False
    }
    # 规则按指标代码全局生效；不同环境同一指标可能使用不同 code，
    # 因此 code 未命中时按指标名称精确回退，保证“同一指标适用所有环境”。
    rule_by_name = {
        str(item.get("name") or "").strip().lower(): item
        for item in rule_by_code.values()
        if str(item.get("name") or "").strip()
    }
    atom_map: dict[tuple[str, str], dict[str, Any]] = {}
    menu_by_folder: dict[str, dict[str, str]] = {}
    for item in atom_details or []:
        folder = str(item.get("folder_name") or "")
        code = str(item.get("code") or "")
        if not folder or not code:
            continue
        atom_map[(folder, code)] = item
        menu_by_folder.setdefault(
            folder,
            {
                "menu_name": str(item.get("menu_name") or folder),
                "menu_path": str(item.get("menu_path") or ""),
            },
        )

    details: list[dict[str, Any]] = []
    matched_rule_codes: set[str] = set()
    bounded_atoms: set[tuple[str, str]] = set()
    atom_checked: set[tuple[str, str]] = set()
    atom_red: set[tuple[str, str]] = set()

    for folder, parents in sorted(parent_formulas.items()):
        menu = menu_by_folder.get(folder, {"menu_name": folder, "menu_path": ""})
        for code, parent in sorted(parents.items()):
            formula = str(parent.get("formula") or "").strip()
            name = str(parent.get("name") or "").strip() or code
            if not formula:
                continue
            parsed = parse_formula(formula)
            if not parsed:
                continue
            rule = rule_by_code.get(code) or rule_by_name.get(str(name).strip().lower())
            if rule and str(rule.get("level") or "parent") == "atom":
                continue
            if rule:
                matched_rule_codes.add(str(rule.get("code") or code))
            values: dict[str, float | None] = {}
            for atom_code in {*parsed.get("num", []), *parsed.get("den", [])}:
                item = atom_map.get((folder, atom_code)) or {}
                values[atom_code] = _to_float(item.get("value"))
            denominator_value = None
            if parsed.get("kind") == "ratio":
                den_values = [values.get(atom_code) for atom_code in parsed.get("den") or []]
                if den_values and all(value is not None for value in den_values):
                    denominator_value = float(sum(value for value in den_values if value is not None))
            components: list[dict[str, Any]] = []
            structural_reasons: list[str] = []
            for role, codes in (("num", parsed.get("num") or []), ("den", parsed.get("den") or [])):
                for atom_code in codes:
                    atom = atom_map.get((folder, atom_code)) or {}
                    atom_name = str(atom.get("name") or atom_code)
                    value = values.get(atom_code)
                    status, reason = _component_status(atom_code, atom_name, role, name, value, denominator_value)
                    if status != "gray":
                        atom_checked.add((folder, atom_code))
                    if status == "red":
                        atom_red.add((folder, atom_code))
                        structural_reasons.append(f"{'分子' if role == 'num' else '分母'}「{atom_name}」{reason}")
                    if role == "num" and is_proportion(name):
                        bounded_atoms.add((folder, atom_code))
                    components.append(
                        {
                            "code": atom_code,
                            "name": atom_name,
                            "role": role,
                            "value": atom.get("value") or "",
                            "value_text": _format_value(value, None),
                            "status": status,
                            "reason": reason,
                        }
                    )
            raw, error = evaluate_formula(parsed, values, constants)
            value_type = classify_value_type(name)
            unit = None
            if rule:
                unit = rule.get("unit")
                if not unit and value_type == "rate" and is_proportion(name):
                    unit = "%"
            elif value_type == "rate":
                unit = "%"
            platform = (parent_values or {}).get((folder, code)) or {}
            platform_value = _to_float(platform.get("value"))
            if platform_value is not None:
                # 平台 paraCal 已按展示单位返回（率类为百分数）；换算回公式口径
                # 供 _policy_outcome 统一按 scale 比较，展示值直接用平台值。
                try:
                    display_scale = float(rule.get("scale") or (100 if unit in ("%", "DDDs/百床日") else 1)) if rule else (100 if unit in ("%", "DDDs/百床日") else 1)
                except (TypeError, ValueError):
                    display_scale = 1.0
                raw = platform_value / display_scale
                error = None
                structural_reasons = []
                display_value = platform_value
            elif raw is not None and unit == "%":
                display_value = raw * 100
            elif raw is not None and unit == "DDDs/百床日":
                display_value = raw * 100
            else:
                display_value = raw
            value_text = _format_value(display_value, unit)
            range_text = str(rule.get("range_text")) if rule and rule.get("range_text") else _default_range_text(value_type)
            if structural_reasons:
                status, status_text, reason = "structure", "结构异常", "；".join(structural_reasons)
            elif raw is None:
                status, status_text, reason = "gray", "数据不足", error or "分子/分母缺值"
            elif rule:
                status, status_text, reason = _policy_outcome(rule, raw)
            else:
                status, status_text, reason = "ok", "合理", "默认规则；校验通过"
            details.append(
                {
                    "level": "indicator",
                    "code": code,
                    "name": name,
                    "menu_name": menu["menu_name"],
                    "menu_path": menu["menu_path"],
                    "folder_name": folder,
                    "formula": formula,
                    "value": value_text,
                    "value_text": value_text,
                    "value_type": value_type,
                    "range_text": range_text,
                    "status": status,
                    "status_text": status_text,
                    "reason": reason,
                    "value_source": "平台 paraCal" if platform_value is not None else "公式计算",
                    "policy": rule,
                    "components": components,
                }
            )

    # 无公式的政策锚点（时间中位数等）按原子值直接校验
    for code, rule in rule_by_code.items():
        if str(rule.get("level") or "parent") != "atom":
            continue
        for (folder, atom_code), atom in atom_map.items():
            if atom_code != code:
                continue
            matched_rule_codes.add(code)
            raw = _to_float(atom.get("value"))
            value_type = classify_value_type(str(atom.get("name") or code))
            unit = rule.get("unit")
            status, status_text, reason = _policy_outcome(rule, raw) if raw is not None else ("gray", "数据不足", "无数据")
            if raw is not None:
                atom_checked.add((folder, atom_code))
                if status == "structure":
                    atom_red.add((folder, atom_code))
            details.append(
                {
                    "level": "atom",
                    "code": code,
                    "name": str(atom.get("name") or rule.get("name") or code),
                    "menu_name": str(atom.get("menu_name") or folder),
                    "menu_path": str(atom.get("menu_path") or ""),
                    "folder_name": folder,
                    "formula": "",
                    "value": _format_value(raw, unit),
                    "value_text": _format_value(raw, unit),
                    "value_type": value_type,
                    "range_text": str(rule.get("range_text") or ""),
                    "status": status,
                    "status_text": status_text,
                    "reason": reason,
                    "policy": rule,
                    "components": [],
                }
            )

    details.sort(key=_sort_key)
    summary = {
        "total": len(details),
        "checked": sum(1 for item in details if item["status"] != "gray"),
        "ok": sum(1 for item in details if item["status"] in ("ok", "direction")),
        "policy": sum(1 for item in details if item["status"] in ("policy", "benchmark")),
        "structure": sum(1 for item in details if item["status"] == "structure"),
        "gray": sum(1 for item in details if item["status"] == "gray"),
        "direction": sum(1 for item in details if item["status"] == "direction"),
        "atoms_total": len(atom_map),
        "atoms_checked": len(atom_checked),
        "atoms_red": len(atom_red),
        "rules_total": len(rule_by_code),
        "rules_matched": len(matched_rule_codes),
    }
    checked = summary["checked"]
    summary["rate"] = round(summary["ok"] * 100.0 / checked, 1) if checked else 0.0

    canvases: dict[str, dict[str, Any]] = {}
    for item in details:
        bucket = canvases.setdefault(
            item["folder_name"],
            {
                "folder_name": item["folder_name"],
                "menu_name": item["menu_name"],
                "menu_path": item["menu_path"],
                "total": 0,
                "checked": 0,
                "ok": 0,
                "policy": 0,
                "structure": 0,
                "gray": 0,
            },
        )
        bucket["total"] += 1
        if item["status"] != "gray":
            bucket["checked"] += 1
        if item["status"] in ("ok", "direction"):
            bucket["ok"] += 1
        if item["status"] in ("policy", "benchmark"):
            bucket["policy"] += 1
        if item["status"] == "structure":
            bucket["structure"] += 1
        if item["status"] == "gray":
            bucket["gray"] += 1
    for bucket in canvases.values():
        bucket["rate"] = round(bucket["ok"] * 100.0 / bucket["checked"], 1) if bucket["checked"] else 0.0
        bucket["problem"] = bucket["policy"] + bucket["structure"]

    return {
        "scope": {
            "system": system,
            "window_start": start,
            "window_end": end,
            "canvas_count": canvas_count or len(canvases),
            "mode": "live",
        },
        "summary": summary,
        "coverage": {
            "l0": {"total": len(atom_map), "bounded": len(bounded_atoms), "red": len(atom_red)},
            "l1": {"total": len(rule_by_code), "matched": len(matched_rule_codes)},
            "l2": {"status": "pending", "total": 0},
        },
        "canvases": sorted(canvases.values(), key=lambda item: (-item["problem"], -item["total"], item["folder_name"])),
        "details": details,
    }
