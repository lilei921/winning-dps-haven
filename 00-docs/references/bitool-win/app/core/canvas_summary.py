from __future__ import annotations

import ast
import csv
import json
import re
from decimal import Decimal, DivisionByZero, InvalidOperation
from pathlib import Path
from typing import Any

from .project_paths import resolve_project_path
from .scope_resolver import extract_formula_refs, first_non_empty, read_rows


LAYERS = ("ADS", "DWS", "HDW", "ODS")
SUMMARY_COLUMNS = [
    "画布ID",
    "画布名称",
    "配置指标代码",
    "配置指标名称",
    "配置指标公式",
    "结果值",
    "结果状态",
    "是否异常",
    "问题原子指标代码",
    "问题原子指标名称",
    "原因层级",
    "原因类型",
    "原因表",
    "原因字段",
    "诊断依据",
    "异常原因",
    "异常层计算SQL",
]


class FormulaEvaluationError(Exception):
    def __init__(self, reason_type: str, message: str, implicated_codes=None):
        super().__init__(message)
        self.reason_type = reason_type
        self.implicated_codes = implicated_codes or []


def to_decimal(value: Any) -> Decimal | None:
    if value is None:
        return None
    text = str(value).strip()
    if not text:
        return None
    try:
        return Decimal(text)
    except (InvalidOperation, ValueError):
        return None


def format_decimal(value: Decimal | None) -> str:
    if value is None:
        return ""
    normalized = value.normalize()
    if normalized == normalized.to_integral():
        return str(normalized.quantize(Decimal(1)))
    return format(normalized, "f")


def is_empty_or_zero(value: Any) -> bool:
    text = str(value or "").strip()
    if not text:
        return True
    decimal_value = to_decimal(text)
    return decimal_value == 0 if decimal_value is not None else False


def refs_in_node(node) -> list[str]:
    refs = []
    for child in ast.walk(node):
        if isinstance(child, ast.Name) and child.id not in refs:
            refs.append(child.id)
    return refs


def evaluate_formula(formula: str, values_by_code: dict[str, Any]) -> Decimal:
    formula = str(formula or "").strip()
    if not formula:
        raise FormulaEvaluationError("empty_formula", "公式为空")
    try:
        tree = ast.parse(formula, mode="eval")
    except SyntaxError as exc:
        raise FormulaEvaluationError("unsupported_formula", f"公式不可解析: {exc}") from exc
    allowed_refs = set(extract_formula_refs(formula))

    def eval_node(node):
        if isinstance(node, ast.Expression):
            return eval_node(node.body)
        if isinstance(node, ast.BinOp):
            left = eval_node(node.left)
            right = eval_node(node.right)
            if isinstance(node.op, ast.Add):
                return left + right
            if isinstance(node.op, ast.Sub):
                return left - right
            if isinstance(node.op, ast.Mult):
                return left * right
            if isinstance(node.op, ast.Div):
                if right == 0:
                    raise FormulaEvaluationError("denominator_zero", "公式分母为 0", refs_in_node(node.right))
                try:
                    return left / right
                except DivisionByZero as exc:
                    raise FormulaEvaluationError("denominator_zero", "公式分母为 0", refs_in_node(node.right)) from exc
            raise FormulaEvaluationError("unsupported_formula", "公式包含不支持的运算符")
        if isinstance(node, ast.UnaryOp):
            value = eval_node(node.operand)
            if isinstance(node.op, ast.UAdd):
                return value
            if isinstance(node.op, ast.USub):
                return -value
            raise FormulaEvaluationError("unsupported_formula", "公式包含不支持的一元运算符")
        if isinstance(node, ast.Name):
            if node.id not in allowed_refs:
                raise FormulaEvaluationError("unsupported_formula", f"公式包含非法变量: {node.id}")
            value = to_decimal(values_by_code.get(node.id))
            if value is None:
                raise FormulaEvaluationError("missing_result", f"{node.id} 无结果值", [node.id])
            return value
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return Decimal(str(node.value))
        raise FormulaEvaluationError("unsupported_formula", "公式包含不支持的语法")

    return eval_node(tree)


def indicator_row(row: dict[str, Any]) -> dict[str, str]:
    return {
        "canvas_id": first_non_empty(row, ("画布ID", "canvas_id", "canvasId", "report_id", "screen_id")),
        "canvas_name": first_non_empty(row, ("画布名称", "canvas_name", "canvasName", "report_name", "screen_name")),
        "code": first_non_empty(row, ("指标代码", "配置指标代码", "indicator_code", "indicatorCode", "code")),
        "name": first_non_empty(row, ("指标名称", "配置指标名称", "indicator_name", "indicatorName", "name")),
        "formula": first_non_empty(row, ("指标公式", "配置指标公式", "formula", "expression", "caliber")),
    }


def load_definitions(path, project_root: str | Path | None = None) -> dict[str, dict[str, str]]:
    result = {}
    for row in read_rows(path, project_root=project_root):
        item = indicator_row(row)
        if item["code"]:
            result[item["code"]] = item
    return result


def load_expansion(path, project_root: str | Path | None = None) -> dict[str, list[dict[str, str]]]:
    result: dict[str, list[dict[str, str]]] = {}
    for row in read_rows(path, project_root=project_root):
        config_code = first_non_empty(row, ("配置指标代码", "父指标代码", "indicator_code", "parent_code", "config_code"))
        atomic_code = first_non_empty(row, ("原子指标代码", "来源指标代码", "source_indicator_code", "atomic_code"))
        if not config_code or not atomic_code:
            continue
        result.setdefault(config_code, []).append(
            {
                "code": atomic_code,
                "name": first_non_empty(row, ("原子指标名称", "来源指标名称", "source_indicator_name", "atomic_name")),
            }
        )
    return result


def load_dependency_index(path, project_root: str | Path | None = None) -> dict[tuple[str, str], dict[str, str]]:
    index = {}
    for row in read_rows(path, project_root=project_root):
        code = first_non_empty(row, ("指标代码", "indicator_code", "code"))
        layer = first_non_empty(row, ("层级", "layer")).upper() or "ADS"
        if not code:
            continue
        index[(code, layer)] = {
            "table": first_non_empty(row, ("依赖表", "原因表", "table", "table_name")),
            "fields": first_non_empty(row, ("依赖字段", "原因字段", "field", "fields", "field_name")),
        }
    return index


def normalize_layer_results(path, project_root: str | Path | None = None) -> dict[str, dict[str, dict[str, Any]]]:
    data = json.loads(resolve_project_path(path, project_root).read_text(encoding="utf-8"))
    rows = data
    if isinstance(data, dict):
        if "layers" in data and "indicator_code" in data:
            rows = []
            for layer, row in data["layers"].items():
                rows.append({**row, "indicator_code": data["indicator_code"], "layer": layer})
        else:
            rows = data.get("results") or data.get("rows") or []
    index: dict[str, dict[str, dict[str, Any]]] = {}
    for row in rows or []:
        code = str(row.get("indicator_code") or row.get("指标代码") or "").strip()
        layer = str(row.get("layer") or row.get("层级") or "ADS").upper()
        if code:
            index.setdefault(code, {})[layer] = row
    return index


def value_for_code(code: str, layer_index: dict[str, dict[str, dict[str, Any]]]) -> str:
    layers = layer_index.get(code) or {}
    row = layers.get("ADS") or next(iter(layers.values()), {})
    return str(row.get("result_value") or row.get("结果值") or "").strip()


def choose_problem_code(refs: list[str], layer_index: dict[str, dict[str, dict[str, Any]]], fallback_codes=None) -> str:
    for code in refs:
        if is_empty_or_zero(value_for_code(code, layer_index)):
            return code
    for code in fallback_codes or []:
        return code
    return refs[0] if refs else ""


def diagnose_problem(code: str, reason_type: str, layer_index: dict[str, dict[str, dict[str, Any]]], dependency_index):
    layers = layer_index.get(code) or {}
    selected_layer = "ADS"
    selected_row = layers.get("ADS") or {}
    for layer in ("ODS", "HDW", "DWS", "ADS"):
        row = layers.get(layer)
        if not row:
            continue
        status = str(row.get("status") or "").strip()
        value = row.get("result_value")
        if status != "success" or is_empty_or_zero(value):
            selected_layer = layer
            selected_row = row
            break
    dep = dependency_index.get((code, selected_layer)) or dependency_index.get((code, "ADS")) or {"table": "", "fields": ""}
    if reason_type == "denominator_zero":
        reason = "公式分母为0"
    elif reason_type == "missing_result":
        reason = "原子指标未出数"
    elif reason_type == "zero_value":
        reason = "原子指标结果为0"
    else:
        reason = reason_type or "结果异常"
    return {
        "layer": selected_layer,
        "reason": reason,
        "table": dep.get("table", ""),
        "fields": dep.get("fields", ""),
        "basis": selected_row.get("error") or f"{code} {selected_layer} 结果值为 {selected_row.get('result_value', '')}",
        "sql": selected_row.get("executed_sql") or "",
    }


def write_csv(path: Path, rows: list[dict[str, str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=SUMMARY_COLUMNS)
        writer.writeheader()
        writer.writerows(rows)


def build_canvas_value_summary(
    canvas_indicators_path,
    indicator_definitions_path,
    atomic_expansion_path,
    layer_results_path,
    output_dir,
    dependency_fields_path=None,
    project_root: str | Path | None = None,
):
    definitions = load_definitions(indicator_definitions_path, project_root=project_root)
    expansion = load_expansion(atomic_expansion_path, project_root=project_root)
    dependency_index = load_dependency_index(dependency_fields_path, project_root=project_root)
    layer_index = normalize_layer_results(layer_results_path, project_root=project_root)
    rows = []

    for raw in read_rows(canvas_indicators_path, project_root=project_root):
        item = indicator_row(raw)
        definition = definitions.get(item["code"], {})
        formula = item["formula"] or definition.get("formula", "")
        refs = extract_formula_refs(formula) or [atom["code"] for atom in expansion.get(item["code"], [])]
        values = {code: value_for_code(code, layer_index) for code in refs}
        result_value = ""
        status = "success"
        problem_code = ""
        problem_reason = ""
        try:
            result_value = format_decimal(evaluate_formula(formula, values)) if formula else value_for_code(item["code"], layer_index)
            if is_empty_or_zero(result_value):
                status = "zero_or_empty"
                problem_code = choose_problem_code(refs, layer_index)
                problem_reason = "zero_value"
        except FormulaEvaluationError as exc:
            status = exc.reason_type
            problem_code = choose_problem_code(refs, layer_index, fallback_codes=exc.implicated_codes)
            problem_reason = exc.reason_type

        abnormal = "是" if status != "success" or is_empty_or_zero(result_value) else "否"
        diagnosis = diagnose_problem(problem_code, problem_reason, layer_index, dependency_index) if abnormal == "是" else {}
        problem_name = definitions.get(problem_code, {}).get("name", "")
        if not problem_name:
            for atom in expansion.get(item["code"], []):
                if atom["code"] == problem_code:
                    problem_name = atom.get("name", "")
                    break
        rows.append(
            {
                "画布ID": item["canvas_id"],
                "画布名称": item["canvas_name"],
                "配置指标代码": item["code"],
                "配置指标名称": item["name"] or definition.get("name", ""),
                "配置指标公式": formula,
                "结果值": result_value,
                "结果状态": status,
                "是否异常": abnormal,
                "问题原子指标代码": problem_code if abnormal == "是" else "",
                "问题原子指标名称": problem_name if abnormal == "是" else "",
                "原因层级": diagnosis.get("layer", ""),
                "原因类型": diagnosis.get("reason", ""),
                "原因表": diagnosis.get("table", ""),
                "原因字段": diagnosis.get("fields", ""),
                "诊断依据": diagnosis.get("basis", ""),
                "异常原因": diagnosis.get("reason", ""),
                "异常层计算SQL": diagnosis.get("sql", ""),
            }
        )

    out = resolve_project_path(output_dir, project_root)
    summary_path = out / "画布指标结果值统计.csv"
    abnormal_path = out / "画布指标结果值异常.csv"
    abnormal_rows = [row for row in rows if row["是否异常"] == "是"]
    write_csv(summary_path, rows)
    write_csv(abnormal_path, abnormal_rows)
    return {
        "summary_path": str(summary_path),
        "abnormal_path": str(abnormal_path),
        "summary_count": len(rows),
        "abnormal_count": len(abnormal_rows),
    }
