import json
import shutil
from pathlib import Path

import openpyxl


canvas_dir = Path(r"C:\Users\Administrator\Desktop\新版skill\BI-skills\canvas-indicator-statistics\output\肿瘤专业医疗质量控制指标15_2025版_skills")
workbook_path = Path(r"C:\Users\Administrator\Desktop\肿瘤专业校验结果_标准输出模板.xlsx")
backup_path = workbook_path.with_name("肿瘤专业校验结果_标准输出模板_更新前备份.xlsx")
output_path = workbook_path.with_name("肿瘤专业校验结果_标准输出模板_画布编码.xlsx")


def norm(value):
    return str(value or "").strip()


def canonical(value):
    text = norm(value)
    text = text.replace("_", "/")
    text = text.replace("HER!2", "HER-2")
    if text.endswith("v2"):
        text = text[:-2]
    return text


configured = json.loads((canvas_dir / "画布指标清单.json").read_text(encoding="utf-8"))
atomic = json.loads((canvas_dir / "画布指标清单-原子指标.json").read_text(encoding="utf-8"))["原子指标清单"]

atomic_name_to_code = {}
for row in atomic:
    name = norm(row.get("指标名称（caliber_name）"))
    code = norm(row.get("指标id（caliber_code）"))
    if name and code:
        atomic_name_to_code.setdefault(name, code)
        atomic_name_to_code.setdefault(canonical(name), code)

configured_name_to_code = {}
for row in configured:
    name = norm(row.get("指标名称（caliber_name）"))
    code = norm(row.get("指标id（caliber_code）"))
    if name and code:
        configured_name_to_code.setdefault(name, code)
        configured_name_to_code.setdefault(canonical(name), code)

if not backup_path.exists():
    shutil.copy2(workbook_path, backup_path)

wb = openpyxl.load_workbook(workbook_path)
ws = wb["校验结果标准输出"]
headers = [ws.cell(1, c).value for c in range(1, ws.max_column + 1)]
idx = {h: i + 1 for i, h in enumerate(headers)}

if "指标清单编码" not in idx:
    insert_at = idx["指标编码"] + 1
    ws.insert_cols(insert_at)
    ws.cell(1, insert_at).value = "指标清单编码"
    headers = [ws.cell(1, c).value for c in range(1, ws.max_column + 1)]
    idx = {h: i + 1 for i, h in enumerate(headers)}
else:
    insert_at = idx["指标清单编码"]

if "画布编码匹配状态" not in idx:
    ws.insert_cols(idx["指标清单编码"] + 1, 2)
    ws.cell(1, idx["指标清单编码"] + 1).value = "画布编码匹配状态"
    ws.cell(1, idx["指标清单编码"] + 2).value = "画布编码匹配说明"
    headers = [ws.cell(1, c).value for c in range(1, ws.max_column + 1)]
    idx = {h: i + 1 for i, h in enumerate(headers)}

updated = 0
unmatched = []

for row_number in range(2, ws.max_row + 1):
    old_code = norm(ws.cell(row_number, idx["指标编码"]).value)
    if not norm(ws.cell(row_number, idx["指标清单编码"]).value):
        ws.cell(row_number, idx["指标清单编码"]).value = old_code

    indicator_type = norm(ws.cell(row_number, idx["指标类型"]).value)
    indicator_name = norm(ws.cell(row_number, idx["指标名称"]).value)
    published_name = norm(ws.cell(row_number, idx["发文指标名称"]).value)

    new_code = ""
    if indicator_type == "复合":
        new_code = (
            configured_name_to_code.get(indicator_name)
            or configured_name_to_code.get(published_name)
            or configured_name_to_code.get(canonical(indicator_name))
            or configured_name_to_code.get(canonical(published_name))
        )
    else:
        new_code = (
            atomic_name_to_code.get(indicator_name)
            or atomic_name_to_code.get(published_name)
            or atomic_name_to_code.get(canonical(indicator_name))
            or atomic_name_to_code.get(canonical(published_name))
        )
        if not new_code:
            alias_name = indicator_name.replace("接受首次非手术治疗", "接受非手术治疗")
            alias_published = published_name.replace("接受首次非手术治疗", "接受非手术治疗")
            new_code = atomic_name_to_code.get(alias_name) or atomic_name_to_code.get(alias_published)

    if new_code:
        ws.cell(row_number, idx["指标编码"]).value = new_code
        ws.cell(row_number, idx["画布编码匹配状态"]).value = "已匹配"
        ws.cell(row_number, idx["画布编码匹配说明"]).value = "指标编码已替换为画布指标编码"
        updated += 1
    else:
        ws.cell(row_number, idx["指标编码"]).value = ""
        ws.cell(row_number, idx["画布编码匹配状态"]).value = "画布未匹配"
        ws.cell(row_number, idx["画布编码匹配说明"]).value = "画布指标清单/原子指标清单未找到对应编码，未强行映射；原指标清单编码见“指标清单编码”"
        unmatched.append(
            {
                "row": row_number,
                "indicator_name": indicator_name,
                "published_name": published_name,
                "old_code": old_code,
                "indicator_type": indicator_type,
            }
        )

for cell in ws[1]:
    cell.font = openpyxl.styles.Font(name="Microsoft YaHei", bold=True, color="FFFFFF", size=10)
    cell.fill = openpyxl.styles.PatternFill("solid", fgColor="1F4E78")
    cell.alignment = openpyxl.styles.Alignment(horizontal="center", vertical="center", wrap_text=True)

for col in range(1, ws.max_column + 1):
    ws.column_dimensions[openpyxl.utils.get_column_letter(col)].width = min(max(ws.column_dimensions[openpyxl.utils.get_column_letter(col)].width or 14, 14), 60)
ws.column_dimensions[openpyxl.utils.get_column_letter(idx["指标编码"])].width = 22
ws.column_dimensions[openpyxl.utils.get_column_letter(idx["指标清单编码"])].width = 28

wb.save(output_path)

print(
    json.dumps(
        {
            "source_workbook": str(workbook_path),
            "workbook": str(output_path),
            "backup": str(backup_path),
            "rows": ws.max_row - 1,
            "updated": updated,
            "unmatched": len(unmatched),
            "unmatched_sample": unmatched[:20],
        },
        ensure_ascii=False,
        indent=2,
    )
)
