import json
import re
from collections import defaultdict
from pathlib import Path

import openpyxl
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter


INPUT = Path(r"C:\Users\Administrator\Desktop\肿瘤专业校验结果_标准输出模板_画布编码_含校验修复结果.xlsx")
OUTPUT = Path(r"C:\Users\Administrator\Desktop\肿瘤专业校验结果_标准输出模板_画布编码_含校验修复结果_补充来源系统.xlsx")
SQL_DIR = Path(r"C:\Users\Administrator\Desktop\新版skill\DF作业自动校验更新Skill\runs\肿瘤专业_60_sql_export_onc_output_update_20260616_220000")


DOMAIN_TO_TABLE = {
    "乳腺癌": "ONC_QCTAG_INP_BC",
    "肺癌": "ONC_QCTAG_INP_LC",
    "肝癌": "ONC_QCTAG_INP_HCC",
    "宫颈癌": "ONC_QCTAG_INP_CC",
    "胃癌": "ONC_QCTAG_INP_GC",
    "结直肠癌": "ONC_QCTAG_INP_CRC",
    "食管癌": "ONC_QCTAG_INP_EC",
    "甲状腺癌": "ONC_QCTAG_INP_TC",
    "前列腺癌": "ONC_QCTAG_INP_PC",
    "肾癌": "ONC_QCTAG_INP_RC",
}

SYSTEM_BY_SCHEMA = {
    "ods_win60": "卫宁医院信息系统WIN60（住院就诊、诊断、医嘱、电子病历、病案首页/肿瘤专病信息）",
    "ods_wn_sm": "卫宁手术麻醉系统WN_SM（手术、麻醉记录、手术事件）",
    "public": "HDW公共字典/组织机构维表（value_set、basedata_organization，仅作字典/机构映射）",
}


def norm(value):
    return str(value or "").strip()


def short_table_name(value):
    value = norm(value)
    return value.replace("_60", "").upper()


def business_domain(profession):
    text = norm(profession)
    if "-" in text:
        return text.split("-", 1)[1].strip()
    return text or "肿瘤专业"


def parse_sql_sources(path):
    text = path.read_text(encoding="utf-8", errors="ignore")
    alias_to_table = {}
    table_pattern = re.compile(
        r"\b(?:FROM|JOIN)\s+((?:ods_[a-z0-9_]+|public)\.[a-zA-Z_][\w]*)\s+(?:AS\s+)?([a-zA-Z_][\w]*)",
        re.IGNORECASE,
    )
    for table, alias in table_pattern.findall(text):
        alias_to_table[alias] = table.lower()

    table_fields = defaultdict(set)
    for alias, field in re.findall(r"\b([a-zA-Z_][\w]*)\.([a-zA-Z_][\w]*)\b", text):
        table = alias_to_table.get(alias)
        if table:
            table_fields[table].add(field.lower())

    for table in alias_to_table.values():
        table_fields.setdefault(table, set())
    return table_fields


def collect_sql_sources():
    result = {}
    for path in SQL_DIR.glob("ONC_QCTAG_INP_*_60.sql"):
        table = path.stem.replace("_60", "").upper()
        result[table] = parse_sql_sources(path)
    return result


def format_tables(table_fields):
    tables = []
    for table in sorted(table_fields):
        if table.startswith("public."):
            continue
        tables.append(table)
    return "\n".join(tables)


def format_fields(table_fields, max_fields_per_table=18):
    lines = []
    for table in sorted(table_fields):
        fields = sorted(table_fields[table])
        if fields:
            shown = fields[:max_fields_per_table]
            suffix = f" 等{len(fields)}个字段" if len(fields) > max_fields_per_table else ""
            lines.append(f"{table}: {', '.join(shown)}{suffix}")
        else:
            lines.append(f"{table}: 已作为来源表使用，字段需结合SQL片段继续核对")
    return "\n".join(lines)


def format_systems(table_fields):
    systems = []
    seen = set()
    for table in sorted(table_fields):
        schema = table.split(".", 1)[0]
        system = SYSTEM_BY_SCHEMA.get(schema, f"{schema} 现场ODS/公共来源")
        if system not in seen:
            systems.append(system)
            seen.add(system)
    return "\n".join(systems)


def infer_tables_from_hdw_cell(hdw_cell, domain):
    tables = []
    for part in re.split(r"[\n,;；、 ]+", norm(hdw_cell)):
        part = short_table_name(part)
        if part.startswith("ONC_QCTAG"):
            tables.append(part)
    if not tables:
        table = DOMAIN_TO_TABLE.get(domain)
        if table:
            tables.append(table)
    return sorted(set(tables))


def ensure_column(ws, header, after_header=None):
    headers = [ws.cell(1, c).value for c in range(1, ws.max_column + 1)]
    if header in headers:
        return headers.index(header) + 1
    if after_header and after_header in headers:
        insert_at = headers.index(after_header) + 2
        ws.insert_cols(insert_at)
        ws.cell(1, insert_at).value = header
        return insert_at
    ws.cell(1, ws.max_column + 1).value = header
    return ws.max_column


def main():
    sql_sources = collect_sql_sources()
    wb = openpyxl.load_workbook(INPUT)
    ws = wb["校验结果标准输出"]

    ensure_column(ws, "所属业务域", "专业")
    ensure_column(ws, "数据来源明细表", "数据来源系统")
    ensure_column(ws, "来源确认依据", "数据来源明细字段")

    headers = [ws.cell(1, c).value for c in range(1, ws.max_column + 1)]
    idx = {h: i + 1 for i, h in enumerate(headers)}

    updated = 0
    no_sql_source = []
    for row in range(2, ws.max_row + 1):
        domain = business_domain(ws.cell(row, idx["专业"]).value)
        ws.cell(row, idx["所属业务域"]).value = domain

        hdw_tables = infer_tables_from_hdw_cell(ws.cell(row, idx.get("HDW表", 0)).value if "HDW表" in idx else "", domain)
        merged_sources = defaultdict(set)
        for table in hdw_tables:
            for source_table, fields in sql_sources.get(table, {}).items():
                merged_sources[source_table].update(fields)

        if not merged_sources:
            no_sql_source.append((row, domain, hdw_tables))
            continue

        ws.cell(row, idx["数据来源系统"]).value = format_systems(merged_sources)
        ws.cell(row, idx["数据来源明细表"]).value = format_tables(merged_sources)
        ws.cell(row, idx["数据来源明细字段"]).value = format_fields(merged_sources)
        ws.cell(row, idx["来源确认依据"]).value = (
            "来源取自最新肿瘤专业DF回写脚本："
            + "、".join(f"{table}_60.sql" for table in hdw_tables)
            + "；按 FROM/JOIN 解析 ODS/公共字典表和 alias.field 字段。"
        )
        updated += 1

    header_fill = PatternFill("solid", fgColor="1F4E78")
    for c in range(1, ws.max_column + 1):
        cell = ws.cell(1, c)
        cell.font = Font(name="Microsoft YaHei", bold=True, color="FFFFFF", size=10)
        cell.fill = header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        header = norm(cell.value)
        if header in {"数据来源明细字段", "数据来源明细表", "数据来源系统", "来源确认依据"}:
            ws.column_dimensions[get_column_letter(c)].width = 55
        elif header == "所属业务域":
            ws.column_dimensions[get_column_letter(c)].width = 16

    for row in ws.iter_rows(min_row=2, max_row=ws.max_row):
        for cell in row:
            cell.alignment = Alignment(vertical="top", wrap_text=True)

    wb.save(OUTPUT)

    print(
        json.dumps(
            {
                "output": str(OUTPUT),
                "standard_rows": ws.max_row - 1,
                "standard_cols": ws.max_column,
                "updated_source_rows": updated,
                "no_sql_source_rows": len(no_sql_source),
                "no_sql_source_sample": no_sql_source[:10],
                "parsed_hdw_tables": sorted(sql_sources),
            },
            ensure_ascii=False,
            indent=2,
        )
    )


if __name__ == "__main__":
    main()
