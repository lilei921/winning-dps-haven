import json
from collections import defaultdict
from pathlib import Path

import openpyxl
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter


workbook_path = Path(r"C:\Users\Administrator\Desktop\肿瘤专业校验结果_标准输出模板_画布编码.xlsx")
output_path = Path(r"C:\Users\Administrator\Desktop\肿瘤专业校验结果_标准输出模板_画布编码_含校验修复结果.xlsx")
canvas_dir = Path(r"C:\Users\Administrator\Desktop\新版skill\BI-skills\canvas-indicator-statistics\output\肿瘤专业医疗质量控制指标15_2025版_skills")
execution_path = Path(
    r"C:\Users\Administrator\Desktop\新版skill\BI-skills\output\goal_sql_generation_logs\execution_validation_ads_dws_hdw_after_token_refresh\肿瘤专业医疗质量控制指标15_2025版_skills_ADS_DWS_HDW_execution_validation.xlsx"
)


def norm(value):
    return str(value or "").strip()


def split_formula(value):
    formula = norm(value)
    for ch in ["+", "-", "*", "/", "(", ")", " "]:
        formula = formula.replace(ch, ",")
    return [p for p in formula.split(",") if p.startswith("HSI")]


def append_unique(target, value):
    value = norm(value)
    if value and value not in target:
        target.append(value)


def join_values(values, limit=None):
    if not values:
        return ""
    if limit and len(values) > limit:
        return "\n".join(values[:limit]) + f"\n...共{len(values)}项"
    return "\n".join(values)


canvas_configured = json.loads((canvas_dir / "画布指标清单.json").read_text(encoding="utf-8"))
canvas_atomic = json.loads((canvas_dir / "画布指标清单-原子指标.json").read_text(encoding="utf-8"))

code_to_atomic = defaultdict(list)
for row in canvas_atomic.get("展开明细", []):
    source = norm(row.get("来源指标id（caliber_code）"))
    atomic = norm(row.get("原子指标id（caliber_code）"))
    if source and atomic and atomic not in code_to_atomic[source]:
        code_to_atomic[source].append(atomic)
for row in canvas_atomic.get("原子指标清单", []):
    code = norm(row.get("指标id（caliber_code）"))
    if code and code not in code_to_atomic[code]:
        code_to_atomic[code].append(code)
for row in canvas_configured:
    source = norm(row.get("指标id（caliber_code）"))
    for atomic in split_formula(row.get("指标计算公式(depend_indicator)")):
        if atomic not in code_to_atomic[source]:
            code_to_atomic[source].append(atomic)

wb = openpyxl.load_workbook(workbook_path)
std = wb["校验结果标准输出"]
detail = wb["肿瘤专业_三层均为0原子指标_HDW_FLAG字段明细_981"]

std_headers = [std.cell(1, c).value for c in range(1, std.max_column + 1)]
std_idx = {h: i + 1 for i, h in enumerate(std_headers)}
detail_headers = [detail.cell(1, c).value for c in range(1, detail.max_column + 1)]
detail_idx = {h: i + 1 for i, h in enumerate(detail_headers)}

execution_status = defaultdict(dict)
if execution_path.exists():
    ew = openpyxl.load_workbook(execution_path, data_only=True)
    es = ew.active
    eh = [es.cell(1, c).value for c in range(1, es.max_column + 1)]
    ei = {h: i + 1 for i, h in enumerate(eh)}
    for r in range(2, es.max_row + 1):
        code = norm(es.cell(r, ei["指标口径代码"]).value)
        layer = norm(es.cell(r, ei["层级"]).value)
        status = norm(es.cell(r, ei["状态"]).value)
        error = norm(es.cell(r, ei["错误信息"]).value)
        if code and layer:
            execution_status[code][layer] = status if not error else f"{status}: {error}"

evidence_by_code = {}
for r in range(2, detail.max_row + 1):
    code = norm(detail.cell(r, detail_idx["指标代码"]).value)
    if not code:
        continue
    item = evidence_by_code.setdefault(
        code,
        {
            "HDW表": [],
            "HDW_FLAG字段": [],
            "HDW字段中文注释": [],
            "SQL片段": [],
            "修复建议分类": [],
            "建议或不建议原因": [],
            "是否已修复": [],
            "修复状态说明": [],
            "ADS结果": [],
            "DWS结果": [],
            "HDW结果": [],
            "当前库98175命中数_全表_复核": 0,
            "当前库98175命中数_IS_DEL0_复核": 0,
            "detail_rows": 0,
            "suggest_repair": 0,
            "fixed": 0,
            "not_fixed": 0,
        },
    )
    item["detail_rows"] += 1
    for col in ["HDW表", "HDW_FLAG字段", "HDW字段中文注释", "SQL片段", "修复建议分类", "建议或不建议原因", "是否已修复", "修复状态说明", "ADS结果", "DWS结果", "HDW结果"]:
        append_unique(item[col], detail.cell(r, detail_idx[col]).value)
    for col in ["当前库98175命中数_全表_复核", "当前库98175命中数_IS_DEL0_复核"]:
        val = detail.cell(r, detail_idx[col]).value
        if isinstance(val, (int, float)):
            item[col] += int(val)
    if norm(detail.cell(r, detail_idx["修复建议分类"]).value) == "建议修复":
        item["suggest_repair"] += 1
    if norm(detail.cell(r, detail_idx["是否已修复"]).value) == "是":
        item["fixed"] += 1
    if norm(detail.cell(r, detail_idx["是否已修复"]).value) == "否":
        item["not_fixed"] += 1

new_columns = [
    "HDW表",
    "HDW_FLAG字段",
    "HDW字段中文注释",
    "SQL片段",
    "修复建议分类",
    "建议或不建议原因",
    "是否已修复",
    "修复状态说明",
    "当前库98175命中数_全表_复核",
    "当前库98175命中数_IS_DEL0_复核",
    "ADS校验状态",
    "DWS校验状态",
    "HDW校验状态",
    "校验修复结果",
]

for col in new_columns:
    if col not in std_idx:
        std.cell(1, std.max_column + 1).value = col
        std_headers = [std.cell(1, c).value for c in range(1, std.max_column + 1)]
        std_idx = {h: i + 1 for i, h in enumerate(std_headers)}

enriched = 0
direct_or_dependency_codes = set()
for r in range(2, std.max_row + 1):
    code = norm(std.cell(r, std_idx["指标编码"]).value)
    if not code:
        std.cell(r, std_idx["校验修复结果"]).value = "画布未匹配，未执行修复结果合并"
        continue
    related_codes = code_to_atomic.get(code) or [code]
    matched_items = [evidence_by_code[c] for c in related_codes if c in evidence_by_code]
    direct_or_dependency_codes.update(c for c in related_codes if c in evidence_by_code)

    layer_values = {"ADS": [], "DWS": [], "HDW": []}
    for c in related_codes:
        for layer in layer_values:
            append_unique(layer_values[layer], execution_status.get(c, {}).get(layer))

    std.cell(r, std_idx["ADS校验状态"]).value = join_values(layer_values["ADS"]) or "未找到执行校验记录"
    std.cell(r, std_idx["DWS校验状态"]).value = join_values(layer_values["DWS"]) or "未找到执行校验记录"
    std.cell(r, std_idx["HDW校验状态"]).value = join_values(layer_values["HDW"]) or "未找到执行校验记录"

    if not matched_items:
        std.cell(r, std_idx["校验修复结果"]).value = "未在HDW_FLAG问题明细中命中，保留待后续分层结果校验"
        continue

    merged = {
        "HDW表": [],
        "HDW_FLAG字段": [],
        "HDW字段中文注释": [],
        "SQL片段": [],
        "修复建议分类": [],
        "建议或不建议原因": [],
        "是否已修复": [],
        "修复状态说明": [],
        "当前库98175命中数_全表_复核": 0,
        "当前库98175命中数_IS_DEL0_复核": 0,
        "detail_rows": 0,
        "suggest_repair": 0,
        "fixed": 0,
        "not_fixed": 0,
    }
    for item in matched_items:
        for col in ["HDW表", "HDW_FLAG字段", "HDW字段中文注释", "SQL片段", "修复建议分类", "建议或不建议原因", "是否已修复", "修复状态说明"]:
            for val in item[col]:
                append_unique(merged[col], val)
        for col in ["当前库98175命中数_全表_复核", "当前库98175命中数_IS_DEL0_复核", "detail_rows", "suggest_repair", "fixed", "not_fixed"]:
            merged[col] += item[col]

    for col in ["HDW表", "HDW_FLAG字段", "HDW字段中文注释", "修复建议分类", "建议或不建议原因", "是否已修复", "修复状态说明"]:
        std.cell(r, std_idx[col]).value = join_values(merged[col])
    std.cell(r, std_idx["SQL片段"]).value = join_values(merged["SQL片段"], limit=5)
    std.cell(r, std_idx["当前库98175命中数_全表_复核"]).value = merged["当前库98175命中数_全表_复核"]
    std.cell(r, std_idx["当前库98175命中数_IS_DEL0_复核"]).value = merged["当前库98175命中数_IS_DEL0_复核"]

    old_ads = join_values([v for item in matched_items for v in item["ADS结果"]])
    old_dws = join_values([v for item in matched_items for v in item["DWS结果"]])
    old_hdw = join_values([v for item in matched_items for v in item["HDW结果"]])
    if old_ads:
        std.cell(r, std_idx["ADS结果"]).value = old_ads
    if old_dws:
        std.cell(r, std_idx["DWS结果"]).value = old_dws
    if old_hdw:
        std.cell(r, std_idx["HDW结果"]).value = old_hdw

    if merged["当前库98175命中数_全表_复核"] > 0:
        std.cell(r, std_idx["是否出数"]).value = "是"
    else:
        std.cell(r, std_idx["是否出数"]).value = "否"

    if merged["suggest_repair"] == 0:
        std.cell(r, std_idx["是否需要改造"]).value = "否"
        std.cell(r, std_idx["改造类型"]).value = "无需改造"
        std.cell(r, std_idx["改造方式"]).value = "当前HDW_FLAG命中正常或非本轮问题字段，保留原口径"
        result = f"已校验：命中HDW_FLAG明细{merged['detail_rows']}条，无需修复；当前库98175命中数={merged['当前库98175命中数_全表_复核']}。"
    elif merged["not_fixed"] > 0:
        std.cell(r, std_idx["是否需要改造"]).value = "是"
        std.cell(r, std_idx["改造类型"]).value = "ETL/标签逻辑修复或业务系统改造待确认"
        std.cell(r, std_idx["改造方式"]).value = "优先复核修复状态说明；若HDW仍无命中，联合质控科/医务科确认结构化字段、病历模板、评估表单或字典对照"
        result = f"已校验：命中HDW_FLAG明细{merged['detail_rows']}条，建议修复{merged['suggest_repair']}条，仍有{merged['not_fixed']}条未修复；当前库98175命中数={merged['当前库98175命中数_全表_复核']}。"
    else:
        std.cell(r, std_idx["是否需要改造"]).value = "否"
        std.cell(r, std_idx["改造类型"]).value = "ETL/标签逻辑已修复"
        std.cell(r, std_idx["改造方式"]).value = "已按HDW_FLAG修复建议完成脚本/标签逻辑修复，并用当前库98175命中数复核"
        result = f"已校验修复：命中HDW_FLAG明细{merged['detail_rows']}条，建议修复{merged['suggest_repair']}条，已修复{merged['fixed']}条；当前库98175命中数={merged['当前库98175命中数_全表_复核']}。"

    std.cell(r, std_idx["数据质量问题"]).value = result
    std.cell(r, std_idx["校验修复结果"]).value = result
    enriched += 1

header_fill = PatternFill("solid", fgColor="1F4E78")
for c in range(1, std.max_column + 1):
    cell = std.cell(1, c)
    cell.font = Font(name="Microsoft YaHei", bold=True, color="FFFFFF", size=10)
    cell.fill = header_fill
    cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    width = 18
    if cell.value in ["SQL片段", "建议或不建议原因", "修复状态说明", "校验修复结果", "数据质量问题"]:
        width = 48
    elif cell.value in ["HDW字段中文注释", "HDW_FLAG字段", "HDW表"]:
        width = 28
    std.column_dimensions[get_column_letter(c)].width = width

for row in std.iter_rows(min_row=2, max_row=std.max_row):
    for cell in row:
        cell.alignment = Alignment(vertical="top", wrap_text=True)

wb.save(output_path)

unmatched_problem_codes = sorted(set(evidence_by_code) - direct_or_dependency_codes)
print(
    json.dumps(
        {
            "output": str(output_path),
            "standard_rows": std.max_row - 1,
            "standard_cols": std.max_column,
            "enriched_rows": enriched,
            "problem_indicator_count": len(evidence_by_code),
            "problem_codes_not_used": len(unmatched_problem_codes),
            "problem_codes_not_used_sample": unmatched_problem_codes[:20],
        },
        ensure_ascii=False,
        indent=2,
    )
)
