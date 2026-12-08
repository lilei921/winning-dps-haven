import json
from pathlib import Path

import openpyxl


canvas_dir = Path(r"C:\Users\Administrator\Desktop\新版skill\BI-skills\canvas-indicator-statistics\output\肿瘤专业医疗质量控制指标15_2025版_skills")
workbook_path = Path(r"C:\Users\Administrator\Desktop\肿瘤专业校验结果_标准输出模板.xlsx")

configured = json.loads((canvas_dir / "画布指标清单.json").read_text(encoding="utf-8"))
atomic = json.loads((canvas_dir / "画布指标清单-原子指标.json").read_text(encoding="utf-8"))["原子指标清单"]

name_to_code = {}
for row in configured:
    name = (row.get("指标名称（caliber_name）") or "").strip()
    code = (row.get("指标id（caliber_code）") or "").strip()
    if name and code:
        name_to_code.setdefault(name, code)
for row in atomic:
    name = (row.get("指标名称（caliber_name）") or "").strip()
    code = (row.get("指标id（caliber_code）") or "").strip()
    if name and code:
        name_to_code.setdefault(name, code)

wb = openpyxl.load_workbook(workbook_path, data_only=True)
ws = wb["校验结果标准输出"]
headers = [ws.cell(1, c).value for c in range(1, ws.max_column + 1)]
idx = {h: i + 1 for i, h in enumerate(headers)}

matched = []
unmatched = []
for row_number in range(2, ws.max_row + 1):
    name = (ws.cell(row_number, idx["指标名称"]).value or "").strip()
    published = (ws.cell(row_number, idx["发文指标名称"]).value or "").strip()
    code = name_to_code.get(name) or name_to_code.get(published)
    if code:
        matched.append((row_number, name, code))
    else:
        unmatched.append((row_number, name, published))

print(
    json.dumps(
        {
            "total": ws.max_row - 1,
            "configured_count": len(configured),
            "atomic_count": len(atomic),
            "matched": len(matched),
            "unmatched": len(unmatched),
            "unmatched_sample": unmatched[:30],
        },
        ensure_ascii=False,
        indent=2,
    )
)
