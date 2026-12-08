#!/usr/bin/env python3
from __future__ import annotations

import json
import csv
import re
import difflib
from collections import defaultdict
from functools import lru_cache
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
SCHEMA_PATH = ROOT / "references" / "validation-output-standard-template" / "schema.json"
CATALOG_PATH = ROOT / "references" / "profession-indicator-catalog" / "profession_indicator_catalog.records.jsonl"
BI_SKILLS_ROOT = ROOT.parent / "BI-skills"
HDW_FIELDS_PATH = ROOT / "references" / "hdw-target-table-structure" / "hdw_target_table_structure.fields.jsonl"
TUMOR_VALIDATION_PATH = ROOT / "runs" / "tumor_output_hdw_db_validation_20250101.json"
TUMOR_HDW_VALUES_PATH = ROOT / "runs" / "tumor_canvas_atomic_hdw_values_latest.json"
TUMOR_FLAG_REPAIR_PATHS = [
    ROOT / "runs" / "tumor_all_98176_recommended_calibers_latest.json",
    ROOT / "runs" / "tumor_remaining_98176_recommended_calibers_latest.json",
]
DOLPHIN_TUMOR_REPORT_PATH = ROOT / "runs" / "dolphinscheduler_tumor_20250101_report.utf8.json"
HEADERS = json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))["columns"] if SCHEMA_PATH.exists() else []
PROFESSION_CANVAS_DIR_BY_PREFIX = {
    "临床检验": "临床检验专业医疗质量控制指标11_202604.21新",
    "检验专业": "临床检验专业医疗质量控制指标11_202604.21新",
    "麻醉": "麻醉专业医疗质量控制指标26_260508.16新",
    "手麻专业": "麻醉专业医疗质量控制指标26_260508.16新",
    "重症医学": "重症医学专业医疗质量控制指标20_2024版_2605.08新",
    "重症专业": "重症医学专业医疗质量控制指标20_2024版_2605.08新",
    "门诊管理": "门诊管理医疗质量控制指标24_2025版_skills",
    "门诊管理专业": "门诊管理医疗质量控制指标24_2025版_skills",
    "疼痛专业": "疼痛专业医疗质量控制指标18_2025版_skills",
    "护理": "护理专业医疗质量控制指标19_2605.08新",
    "护理专业": "护理专业医疗质量控制指标19_2605.08新",
    "健康体检与管理": "健康体检与管理专业医疗质量控制指标17_2025版_2605.08新",
    "体检专业": "健康体检与管理专业医疗质量控制指标17_2025版_2605.08新",
    "产科专业": "产科专业医疗质量控制指标16_skills",
    "神经系统": "神经系统疾病医疗质量控制指标17_skills",
    "神经专业": "神经系统疾病医疗质量控制指标17_skills",
    "肾病专业": "肾病专业医疗质量控制指标18_skills",
    "病案管理": "病案管理质量控制指标21_skills",
    "病案专业": "病案管理质量控制指标21_skills",
    "康复医学专业": "康复医学专业医疗质量控制指标24_新20260512",
    "康复专业": "康复医学专业医疗质量控制指标24_新20260512",
    "肿瘤专业": "肿瘤专业医疗质量控制指标15_2025版_skills",
    "感染性疾病": "感染性疾病专业医疗质量控制指标16_2025版_skills",
    "感染性疾病专业": "感染性疾病专业医疗质量控制指标16_2025版_skills",
    "脑损伤评价": "脑损伤评价医疗质量控制指标21_2025版_skills",
    "脑损伤专业": "脑损伤评价医疗质量控制指标21_2025版_skills",
    "心血管内科": "心血管系统疾病相关专业医疗质量控制指标22_skills",
    "心血管专业": "心血管系统疾病相关专业医疗质量控制指标22_skills",
    "资源配置与运行": "部分科室资源配置3_2025版_skills",
    "资源配置与运行数据指标专业": "部分科室资源配置3_2025版_skills",
    "医疗质量安全核心制度": "医疗质量安全核心制度落实情况监测指标_2025版_skills",
    "医疗质量安全核心制度落实情况专业": "医疗质量安全核心制度落实情况监测指标_2025版_skills",
    "医疗服务能力与医院质量安全指标": "医疗服务能力6_skills",
    "医疗服务能力与医院质量安全专业": "医疗服务能力6_skills",
    "放射性粒子植入治疗技术": "放射性粒子植入治疗技术临床应用质量控制指标34_skills",
    "放射性粒子植入治疗技术专业": "放射性粒子植入治疗技术临床应用质量控制指标34_skills",
    "肿瘤消融治疗技术": "肿瘤消融治疗技术临床应用质量控制指标35_skills",
    "肿瘤消融治疗技术专业": "肿瘤消融治疗技术临床应用质量控制指标35_skills",
    "人工智能辅助治疗技术": "新人工智能辅助治疗技术临床应用质量控制指标37_skills",
    "人工智能辅助治疗技术专业": "新人工智能辅助治疗技术临床应用质量控制指标37_skills",
    "人体器官捐献获取与移植技术": "人体器官获取组织质量控制指标42_skills",
    "人体器官捐赠、获取与移植技术专业": "人体器官获取组织质量控制指标42_skills",
}


def clean(value: Any) -> str:
    if value is None:
        return ""
    text = str(value).strip()
    return "" if text in {"", "/"} else text


RENAMED_COLUMN_ALIASES = {
    "ODS缺表提示": "缺表提示",
    "业务系统是否需要改造": "是否需要改造",
}
RENAMED_COLUMN_CANONICAL = {old: new for new, old in RENAMED_COLUMN_ALIASES.items()}


def column_value(row: dict[str, Any], header: str) -> str:
    alias = RENAMED_COLUMN_ALIASES.get(header)
    if alias:
        alias_value = clean(row.get(alias))
        if alias_value:
            return alias_value
    value = clean(row.get(header))
    if value:
        return value
    return ""


def set_column_value(row: dict[str, str], header: str, value: str) -> None:
    row[header] = value
    alias = RENAMED_COLUMN_ALIASES.get(header)
    if alias:
        row[alias] = value
    canonical = RENAMED_COLUMN_CANONICAL.get(header)
    if canonical:
        row[canonical] = value


def sync_renamed_column_values(row: dict[str, Any]) -> dict[str, Any]:
    result = dict(row)
    for new_header, old_header in RENAMED_COLUMN_ALIASES.items():
        new_value = clean(result.get(new_header))
        old_value = clean(result.get(old_header))
        if new_value and not old_value:
            result[old_header] = new_value
        elif old_value and not new_value:
            result[new_header] = old_value
    return result


def output_row_for_headers(row: dict[str, Any], headers: list[str]) -> dict[str, str]:
    row = sync_renamed_column_values(row)
    return {header: column_value(row, header) for header in headers}


def split_list(value: str) -> list[str]:
    return [clean(item) for item in re.split(r"[\n,，;；]+", clean(value)) if clean(item)]


def unique(values: list[str]) -> list[str]:
    result = []
    for value in values:
        text = clean(value)
        if text and text not in result:
            result.append(text)
    return result


def read_csv_dicts(path: Path) -> list[dict[str, str]]:
    if not path.exists():
        return []
    with path.open("r", encoding="utf-8-sig", newline="") as f:
        return [{clean(k): clean(v) for k, v in row.items()} for row in csv.DictReader(f)]


def read_indicator_field_detail_xlsx(path: Path) -> dict[str, dict[str, list[str]]]:
    result: dict[str, dict[str, list[str]]] = defaultdict(lambda: defaultdict(list))
    if not path.exists():
        return result
    try:
        from openpyxl import load_workbook
    except ImportError:
        return result
    workbook = load_workbook(path, read_only=True, data_only=True)
    sheet = workbook["指标四层依赖表字段明细"] if "指标四层依赖表字段明细" in workbook.sheetnames else workbook.active
    rows = sheet.iter_rows(values_only=True)
    headers = [clean(value) for value in next(rows, [])]
    index = {header: i for i, header in enumerate(headers)}

    def cell(row: tuple[Any, ...], name: str) -> str:
        pos = index.get(name)
        if pos is None or pos >= len(row):
            return ""
        return clean(row[pos])

    for row in rows:
        code = cell(row, "指标代码") or cell(row, "指标id") or cell(row, "指标编码")
        if not code:
            continue
        source_layer = cell(row, "来源层级").upper()
        source_table = cell(row, "来源表")
        source_field = cell(row, "来源字段")
        target_layer = cell(row, "目标层级").upper()
        target_table = cell(row, "目标表")
        target_field = cell(row, "目标字段")
        usage = cell(row, "字段用途")
        if source_layer == "ODS" and source_table and source_field and source_table.lower().startswith("ods"):
            result[code]["ods_tables"].append(source_table)
            result[code]["source_fields"].append(f"{source_table}.{source_field}|{usage}")
        if target_layer == "HDW" and target_table and target_field:
            result[code]["hdw_tables"].append(target_table.upper())
            result[code]["hdw_fields"].append(f"{target_table.upper()}.{target_field.upper()}|{usage}")
    workbook.close()
    return {code: {key: unique(values) for key, values in data.items()} for code, data in result.items()}


def is_aggregate_canvas_dir(value: str) -> bool:
    return clean(value) in {"质量指标-2025", "运营管理", "绩效考核2024"}


def should_replace_canvas_record(existing: dict[str, str] | None, profession_key: str) -> bool:
    if not existing:
        return True
    existing_key = clean(existing.get("profession_key"))
    return is_aggregate_canvas_dir(existing_key) and not is_aggregate_canvas_dir(profession_key)


@lru_cache(maxsize=1)
def load_hdw_comment_index() -> dict[str, str]:
    result: dict[str, str] = {}
    if not HDW_FIELDS_PATH.exists():
        return result
    with HDW_FIELDS_PATH.open("r", encoding="utf-8") as f:
        for line in f:
            item = json.loads(line)
            table = clean(item.get("table_name")).upper()
            column = clean(item.get("column_name")).upper()
            if table and column:
                comment = clean(item.get("column_comment")) or clean(item.get("column_description"))
                if comment:
                    result[f"{table}.{column}"] = comment.replace("\n", "；")
    return result


def business_table_cn_name(table: str) -> str:
    text = clean(table)
    lower = text.lower()
    mapping = [
        ("inp_patient_enc_diagnosis", "住院诊断表"),
        ("outp_patient_enc_diagnosis", "门诊诊断表"),
        ("inpatient_encounter", "住院就诊表"),
        ("outpatient_encounter", "门诊就诊表"),
        ("inp_cli_order_item", "住院医嘱明细表"),
        ("outp_cli_order_item", "门诊医嘱明细表"),
        ("inpatient_emr_section", "住院电子病历段落表"),
        ("outpatient_emr_section", "门诊电子病历段落表"),
        ("mahp_dmts_main", "病案首页主表"),
        ("mahp_dmts_tumour", "病案首页肿瘤信息表"),
        ("mahp_dmts_clinical_operation", "病案首页手术操作表"),
        ("th_busi_operation_info", "手麻手术记录表"),
        ("th_busi_evt_opt_opername", "手麻手术事件名称表"),
        ("lis", "检验业务表"),
        ("lab", "检验业务表"),
        ("ris", "检查/影像业务表"),
        ("pis", "病理业务表"),
        ("exam", "检查业务表"),
        ("order", "医嘱明细表"),
        ("drug", "药品治疗明细表"),
        ("follow", "随访记录表"),
        ("employee", "人员信息表"),
        ("organization", "组织机构表"),
    ]
    for key, name in mapping:
        if key in lower:
            return name
    return "业务来源表"


def business_table_cn(table: str) -> str:
    text = clean(table)
    return f"{business_table_cn_name(text)}（{text}）"


def source_detail_table_display(table: str) -> str:
    text = clean(table)
    if not text:
        return ""
    return f"{text}({business_table_cn_name(text)})"


def source_detail_field_display(entry: str) -> str:
    left = clean(entry).split("|", 1)[0]
    if not left:
        return ""
    if "." in left:
        return left
    return left


def source_system_from_table(table: str) -> str:
    lower = clean(table).lower()
    if "ods_win60" in lower or "his" in lower or any(key in lower for key in ["inpatient", "outpatient", "inp_", "outp_"]):
        return "卫宁医院信息系统WIN60"
    if "ods_wn_sm" in lower or "th_busi" in lower or "shouma" in lower:
        return "卫宁手术麻醉系统WN_SM"
    if "lis" in lower or "lab" in lower:
        return "临床检验系统LIS"
    if "ris" in lower or "pacs" in lower:
        return "影像检查系统RIS/PACS"
    if "pis" in lower or "path" in lower:
        return "病理信息系统PIS"
    if "winex" in lower or "pe_" in lower:
        return "卫宁健康体检系统WiNEX"
    if "hai" in lower or "infection" in lower:
        return "院感管理系统"
    if "bld" in lower or "transfusion" in lower:
        return "输血业务系统"
    return source_system_name(table)


def field_cn(field: str) -> str:
    lower = clean(field).lower()
    mapping = [
        ("discharged_at", "出院时间"),
        ("discharge_at", "出院时间"),
        ("admitted_at", "入院时间"),
        ("encounter_id", "就诊标识"),
        ("hospital_soid", "院区标识"),
        ("diagnosis_no", "诊断编码"),
        ("diagnosis_code", "诊断编码"),
        ("diagnosis_desc", "诊断名称"),
        ("operation_no", "手术操作编码"),
        ("operation_name", "手术操作名称"),
        ("designedoptcode", "手术操作编码"),
        ("designedoptname", "手术操作名称"),
        ("opertime", "手术时间"),
        ("order_item_content", "医嘱项目内容"),
        ("order_search_content", "医嘱检索内容"),
        ("goods_name", "药品名称"),
        ("advice", "医嘱内容"),
        ("created_at", "创建时间"),
        ("modified_at", "修改时间"),
        ("lake_modified_at", "湖仓更新时间"),
        ("is_del", "删除标志"),
        ("report", "报告信息"),
        ("rpt", "报告信息"),
        ("sample", "标本信息"),
        ("specimen", "标本信息"),
        ("result", "结果值"),
        ("tnm", "TNM分期"),
        ("stage", "分期"),
        ("flag", "标签标志"),
    ]
    for key, name in mapping:
        if key in lower:
            return name
    return clean(field).upper() if clean(field).isupper() else clean(field)


def detect_dictionary_dependencies(tables: list[str], fields: list[str], existing: str = "") -> str:
    haystack = " ".join(tables + fields + [existing]).lower()
    deps = []
    if any(key in haystack for key in ["diagnosis", "diag", "dx", "icd10", "icd-10", "诊断"]):
        deps.append("ICD-10诊断字典：用于诊断编码、主次诊断和疾病范围判定。")
    if any(key in haystack for key in ["operation", "surg", "oper", "icd9", "icd-9", "手术"]):
        deps.append("ICD-9-CM-3手术操作字典：用于手术/操作编码范围判定。")
    if any(key in haystack for key in ["flag", "value_set", "98175", "98176", "code", "enum"]):
        deps.append("public.value_set标准术语字典：用于98175/98176、枚举值和术语编码映射。")
    if any(key in haystack for key in ["tnm", "stage", "分期", "肿瘤"]):
        deps.append("肿瘤TNM/分期结构化值集：用于TNM分期、临床/病理分期判定。")
    if any(key in haystack for key in ["order", "drug", "med", "advice", "药", "医嘱"]):
        deps.append("医嘱项目/药品治疗规则字典：用于医嘱、药品和治疗项目识别。")
    if any(key in haystack for key in ["exam", "ris", "pacs", "image", "ct", "mri", "检查", "影像"]):
        deps.append("检查项目/影像项目规则字典：用于检查项目、影像项目和报告类型识别。")
    if any(key in haystack for key in ["lab", "lis", "specimen", "sample", "test", "检验", "分子"]):
        deps.append("检验项目/分子病理项目规则字典：用于检验项目、标本和分子病理项目识别。")
    if any(key in haystack for key in ["path", "pis", "pathology", "病理"]):
        deps.append("病理诊断/病理项目规则字典：用于病理诊断和病理项目识别。")
    if any(key in haystack for key in ["discharge", "encounter", "inpatient", "outpatient", "出院", "就诊"]):
        deps.append("住院就诊/出院转归业务字典：用于就诊类型、出院时间和出院转归判定。")
    if deps:
        return "\n".join(unique(deps))
    return "不依赖数据字典：BI依赖清单未识别诊断、手术、术语、医嘱、检查、检验、病理或出院转归类字典。"


def build_bi_evidence_index(root: Path = BI_SKILLS_ROOT) -> dict[str, dict[str, Any]]:
    evidence: dict[str, dict[str, Any]] = {}
    root = Path(root)
    output_dir = root / "output"
    global_indicator_path = root / "indicator-sql-generator" / "scripts" / "indicators-list-all2.json"
    if global_indicator_path.exists():
        try:
            global_items = json.loads(global_indicator_path.read_text(encoding="utf-8-sig"))
        except (json.JSONDecodeError, OSError):
            global_items = []
        if isinstance(global_items, list):
            for item in global_items:
                code = clean(item.get("指标口径代码"))
                name = clean(item.get("指标口径名称"))
                if code.startswith("HSI") and name:
                    evidence.setdefault(code, {
                        "profession_key": "",
                        "indicator_code": code,
                        "indicator_name": name,
                        "canvas": {"name": name},
                        "ods_tables": [],
                        "hdw_tables": [],
                        "dws_tables": [],
                        "ads_tables": [],
                        "all_tables": [],
                        "source_fields": [],
                        "hdw_fields": [],
                        "missing_reason": "",
                    })
    if not output_dir.exists():
        return evidence

    detail_by_profession: dict[str, dict[str, list[dict[str, str]]]] = {}
    xlsx_detail_by_code: dict[str, dict[str, list[str]]] = defaultdict(lambda: defaultdict(list))
    for path in output_dir.glob("*__指标依赖表字段清单.xlsx"):
        for code, data in read_indicator_field_detail_xlsx(path).items():
            for key, values in data.items():
                xlsx_detail_by_code[code][key].extend(values)
    xlsx_detail_by_code = {
        code: {key: unique(values) for key, values in data.items()}
        for code, data in xlsx_detail_by_code.items()
    }

    for path in output_dir.glob("*__每层依赖表汇总.csv"):
        profession_key = path.name.split("__", 1)[0]
        fields_by_table: dict[str, list[dict[str, str]]] = defaultdict(list)
        for row in read_csv_dicts(path):
            table = clean(row.get("表名"))
            if table:
                fields_by_table[table.lower()].append(row)
                fields_by_table[table.upper()].append(row)
        detail_by_profession[profession_key] = fields_by_table

    canvas_name_by_code: dict[str, dict[str, str]] = {}
    canvas_root = root / "canvas-indicator-statistics" / "output"
    if canvas_root.exists():
        for path in canvas_root.rglob("画布指标清单.json"):
            try:
                data = json.loads(path.read_text(encoding="utf-8-sig"))
            except (json.JSONDecodeError, OSError):
                continue
            if isinstance(data, dict):
                records = data.get("画布指标清单", [])
            else:
                records = data
            for item in records:
                code = clean(item.get("指标id（caliber_code）"))
                profession_key = path.parent.name
                if code and should_replace_canvas_record(canvas_name_by_code.get(code), profession_key):
                    canvas_name_by_code[code] = {
                        "name": clean(item.get("指标名称（caliber_name）")),
                        "sql": clean(item.get("指标计算sql（sql_middle）")),
                        "supplement": clean(item.get("是否补录类")),
                        "depend_indicator": clean(item.get("指标计算公式(depend_indicator)")),
                        "profession_key": profession_key,
                    }
        for path in canvas_root.rglob("画布指标清单-原子指标.json"):
            try:
                data = json.loads(path.read_text(encoding="utf-8-sig"))
            except (json.JSONDecodeError, OSError):
                continue
            for item in data.get("原子指标清单", []):
                code = clean(item.get("指标id（caliber_code）"))
                profession_key = path.parent.name
                if code and should_replace_canvas_record(canvas_name_by_code.get(code), profession_key):
                    canvas_name_by_code[code] = {
                        "name": clean(item.get("指标名称（caliber_name）")),
                        "sql": clean(item.get("指标计算sql（sql_middle）")),
                        "supplement": clean(item.get("是否补录类")),
                        "depend_indicator": "",
                        "profession_key": profession_key,
                    }

    for path in output_dir.glob("*__原子指标四层依赖表清单.csv"):
        profession_key = path.name.split("__", 1)[0]
        fields_by_table = detail_by_profession.get(profession_key, {})
        for row in read_csv_dicts(path):
            code = clean(row.get("指标id"))
            if not code:
                continue
            xlsx_detail = xlsx_detail_by_code.get(code, {})
            ods_tables = xlsx_detail.get("ods_tables") or [table for table in split_list(row.get("ODS表", "")) if table.lower().startswith("ods")]
            hdw_tables = xlsx_detail.get("hdw_tables") or split_list(row.get("HDW表", ""))
            dws_tables = split_list(row.get("DWS表", ""))
            ads_tables = split_list(row.get("ADS表", ""))
            all_tables = ods_tables + hdw_tables + dws_tables + ads_tables
            source_fields = xlsx_detail.get("source_fields", [])
            hdw_fields = xlsx_detail.get("hdw_fields", [])
            if not source_fields:
                for table in ods_tables:
                    for field_row in fields_by_table.get(table.lower(), []):
                        if clean(field_row.get("层级")).upper() == "ODS":
                            field = clean(field_row.get("字段名"))
                            if field:
                                source_fields.append(f"{table}.{field}|{clean(field_row.get('字段用途'))}")
            if not hdw_fields:
                for table in hdw_tables:
                    for field_row in fields_by_table.get(table.upper(), []) + fields_by_table.get(table.lower(), []):
                        if clean(field_row.get("层级")).upper() == "HDW":
                            field = clean(field_row.get("字段名")).upper()
                            if field:
                                hdw_fields.append(f"{table.upper()}.{field}|{clean(field_row.get('字段用途'))}")
            evidence[code] = {
                "profession_key": profession_key,
                "indicator_code": code,
                "indicator_name": clean(row.get("指标名称")) or canvas_name_by_code.get(code, {}).get("name", ""),
                "canvas": canvas_name_by_code.get(code, {}),
                "ods_tables": unique(ods_tables),
                "hdw_tables": unique([table.upper() for table in hdw_tables]),
                "dws_tables": unique([table.upper() for table in dws_tables]),
                "ads_tables": unique([table.upper() for table in ads_tables]),
                "all_tables": unique(all_tables),
                "source_fields": unique(source_fields),
                "hdw_fields": unique(hdw_fields),
                "missing_reason": clean(row.get("ODS缺失原因")),
            }
    for code, canvas in canvas_name_by_code.items():
        if code in evidence:
            if not clean(evidence[code].get("profession_key")):
                evidence[code]["profession_key"] = clean(canvas.get("profession_key"))
                evidence[code]["canvas"] = canvas
            continue
        child_codes = re.findall(r"HSI\d+_\d+", clean(canvas.get("depend_indicator")))
        child_items = [evidence[child_code] for child_code in child_codes if child_code in evidence]
        if not child_items:
            evidence[code] = {
                "profession_key": clean(canvas.get("profession_key")),
                "indicator_code": code,
                "indicator_name": clean(canvas.get("name")),
                "canvas": canvas,
                "ods_tables": [],
                "hdw_tables": [],
                "dws_tables": [],
                "ads_tables": [],
                "all_tables": [],
                "source_fields": [],
                "hdw_fields": [],
                "missing_reason": "",
            }
            continue
        evidence[code] = {
            "profession_key": clean(canvas.get("profession_key")),
            "indicator_code": code,
            "indicator_name": clean(canvas.get("name")),
            "canvas": canvas,
            "ods_tables": unique([table for item in child_items for table in item.get("ods_tables", [])]),
            "hdw_tables": unique([table for item in child_items for table in item.get("hdw_tables", [])]),
            "dws_tables": unique([table for item in child_items for table in item.get("dws_tables", [])]),
            "ads_tables": unique([table for item in child_items for table in item.get("ads_tables", [])]),
            "all_tables": unique([table for item in child_items for table in item.get("all_tables", [])]),
            "source_fields": unique([field for item in child_items for field in item.get("source_fields", [])]),
            "hdw_fields": unique([field for item in child_items for field in item.get("hdw_fields", [])]),
            "missing_reason": "；".join(unique([item.get("missing_reason", "") for item in child_items if clean(item.get("missing_reason"))])),
            "child_indicator_codes": child_codes,
        }
    return evidence


def normalize_indicator_name(value: str) -> str:
    text = clean(value)
    text = re.sub(r"[（(].*?[）)]", "", text)
    text = re.sub(r"[\s,，、；;:：/\\|]+", "", text)
    text = re.sub(r"[vV]\d+$", "", text)
    return text


@lru_cache(maxsize=50000)
def indicator_name_aliases(value: str) -> list[str]:
    base = normalize_indicator_name(value)
    if not base:
        return []
    variants = {base}
    transforms = [
        lambda text: text.replace("国家临床检验中心", ""),
        lambda text: text.replace("实验室", ""),
        lambda text: text.replace("同时", ""),
        lambda text: text.replace("同期", ""),
        lambda text: text.replace("总数", "数"),
        lambda text: text.replace("总套数", "数"),
        lambda text: text.replace("套数", "数"),
        lambda text: text.replace("的", ""),
        lambda text: text.replace("检验", ""),
        lambda text: text.replace("项目", ""),
        lambda text: text.replace("标本", ""),
        lambda text: text.replace("需要", ""),
        lambda text: text.replace("需", ""),
        lambda text: text.replace("通报时间符合规定", "符合规定时间通报"),
        lambda text: text.replace("通报", ""),
    ]
    for _ in range(5):
        before_count = len(variants)
        for text in list(variants):
            for transform in transforms:
                alias = transform(text)
                if alias:
                    variants.add(alias)
        if len(variants) == before_count:
            break
    return unique(list(variants))


def build_bi_evidence_name_index(evidence: dict[str, dict[str, Any]]) -> dict[str, list[dict[str, Any]]]:
    index: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for item in evidence.values():
        for name in [
            clean(item.get("indicator_name")),
            clean(item.get("canvas", {}).get("name")),
        ]:
            for key in indicator_name_aliases(name):
                if key and item not in index[key]:
                    index[key].append(item)
    return dict(index)


def target_canvas_key_for_row(row: dict[str, str]) -> str:
    profession = clean(row.get("专业")).split("-", 1)[0]
    if profession in PROFESSION_CANVAS_DIR_BY_PREFIX:
        return PROFESSION_CANVAS_DIR_BY_PREFIX[profession]
    normalized_profession = normalize_indicator_name(profession)
    for key, canvas in PROFESSION_CANVAS_DIR_BY_PREFIX.items():
        normalized_key = normalize_indicator_name(key)
        if normalized_key and (normalized_key in normalized_profession or normalized_profession in normalized_key):
            return canvas
    return ""


def filter_evidence_by_profession(row: dict[str, str], candidates: list[dict[str, Any]]) -> list[dict[str, Any]]:
    target_canvas = normalize_indicator_name(target_canvas_key_for_row(row))
    if target_canvas:
        target_matched = [
            item for item in candidates
            if normalize_indicator_name(clean(item.get("profession_key"))) == target_canvas
        ]
        if target_matched:
            return target_matched

    profession = normalize_indicator_name(clean(row.get("专业")).split("-", 1)[0])
    if not profession:
        return candidates
    concrete_matched = []
    fallback_matched = []
    for item in candidates:
        profession_key = normalize_indicator_name(clean(item.get("profession_key")))
        if profession_key and (profession in profession_key or profession_key in profession):
            concrete_matched.append(item)
        elif not profession_key:
            fallback_matched.append(item)
    return concrete_matched or fallback_matched or candidates


def unique_evidence_items(candidates: list[dict[str, Any]]) -> list[dict[str, Any]]:
    result = []
    seen = set()
    for item in candidates:
        key = clean(item.get("indicator_code")) or id(item)
        if key not in seen:
            seen.add(key)
            result.append(item)
    return result


def choose_best_evidence(candidates: list[dict[str, Any]]) -> dict[str, Any]:
    candidates = unique_evidence_items(candidates)
    if len(candidates) == 1:
        return candidates[0]
    scored = []
    for item in candidates:
        code = clean(item.get("indicator_code"))
        name = clean(item.get("indicator_name")) + clean(item.get("canvas", {}).get("name"))
        score = 0
        if clean(item.get("profession_key")) and not is_aggregate_canvas_dir(clean(item.get("profession_key"))):
            score += 8
        if "补录" not in name:
            score += 4
        if code.endswith("_1"):
            score += 2
        scored.append((score, code, item))
    scored.sort(key=lambda item: (item[0], item[1]), reverse=True)
    if scored and (len(scored) == 1 or scored[0][0] > scored[1][0]):
        return scored[0][2]
    return {}


def evidence_has_exact_name(item: dict[str, Any], name_key: str) -> bool:
    return any(
        normalize_indicator_name(name) == name_key
        for name in [
            clean(item.get("indicator_name")),
            clean(item.get("canvas", {}).get("name")),
        ]
    )


def resolve_bi_evidence_for_row(
    row: dict[str, str],
    evidence: dict[str, dict[str, Any]],
    name_index: dict[str, list[dict[str, Any]]],
) -> dict[str, Any]:
    code = clean(row.get("指标编码"))
    if code in evidence:
        return evidence[code]

    query_names = unique([
        clean(row.get("指标名称")),
        clean(row.get("发文指标名称")),
    ])
    for query_name in query_names:
        exact_key = normalize_indicator_name(query_name)
        exact_candidates = filter_evidence_by_profession(row, name_index.get(exact_key, []))
        exact_candidates = [item for item in exact_candidates if evidence_has_exact_name(item, exact_key)]
        selected = choose_best_evidence(exact_candidates)
        if selected:
            return selected

        query_keys = indicator_name_aliases(query_name)
        for query_key in query_keys:
            candidates = filter_evidence_by_profession(row, name_index.get(query_key, []))
            selected = choose_best_evidence(candidates)
            if selected:
                return selected

        fuzzy_candidates = []
        for canvas_key, items in name_index.items():
            for query_key in query_keys:
                if canvas_key == query_key:
                    continue
                if canvas_key.endswith(query_key) or query_key.endswith(canvas_key):
                    fuzzy_candidates.extend(items)
        fuzzy_candidates = filter_evidence_by_profession(row, unique_evidence_items(fuzzy_candidates))
        selected = choose_best_evidence(fuzzy_candidates)
        if selected:
            return selected
    return {}


def resolve_best_effort_hsi_for_row(
    row: dict[str, str],
    evidence: dict[str, dict[str, Any]],
) -> dict[str, Any]:
    query_keys = []
    for name in unique([clean(row.get("指标名称")), clean(row.get("发文指标名称"))]):
        query_keys.extend(indicator_name_aliases(name))
    query_keys = unique(query_keys)
    if not query_keys:
        return {}

    candidates = [
        item for item in evidence.values()
        if clean(item.get("indicator_code")).startswith("HSI") and clean(item.get("indicator_name"))
    ]
    target_canvas = normalize_indicator_name(target_canvas_key_for_row(row))
    target_candidates = [
        item for item in candidates
        if target_canvas and normalize_indicator_name(clean(item.get("profession_key"))) == target_canvas
    ]
    if target_candidates:
        candidates = target_candidates

    scored = []
    for item in candidates:
        name_keys = indicator_name_aliases(clean(item.get("indicator_name")) or clean(item.get("canvas", {}).get("name")))
        if not name_keys:
            continue
        ratio = max(
            difflib.SequenceMatcher(None, query_key, name_key).ratio()
            for query_key in query_keys
            for name_key in name_keys
        )
        if any(query_key and name_key and (query_key in name_key or name_key in query_key) for query_key in query_keys for name_key in name_keys):
            ratio += 0.15
        code = clean(item.get("indicator_code"))
        name = clean(item.get("indicator_name")) + clean(item.get("canvas", {}).get("name"))
        if "补录" not in name:
            ratio += 0.04
        if code.endswith("_1"):
            ratio += 0.02
        if clean(item.get("profession_key")) and not is_aggregate_canvas_dir(clean(item.get("profession_key"))):
            ratio += 0.03
        scored.append((ratio, code, item))
    if not scored:
        return {}
    scored.sort(key=lambda item: (item[0], item[1]), reverse=True)
    result = dict(scored[0][2])
    result["best_effort_hsi_match"] = "是"
    return result


def apply_bi_evidence_to_output(row: dict[str, str], evidence: dict[str, Any], headers: list[str]) -> dict[str, str]:
    result = {header: clean(row.get(header)) for header in headers}
    if not evidence:
        code = clean(result.get("指标编码"))
        if code and not code.startswith("HSI"):
            result["校验修复结果"] = (
                clean(result.get("校验修复结果"))
                + f"；缺少画布解析证据：未在BI-skills画布原子指标清单中匹配到原始编码{code}，需重新执行画布解析后补齐。"
            ).strip("；")
        return enforce_binary_conclusions(result)

    code = clean(evidence.get("indicator_code"))
    if code:
        result["指标编码"] = code
    name = clean(evidence.get("indicator_name")) or clean(evidence.get("canvas", {}).get("name"))
    if name:
        result["指标名称"] = name

    ods_tables = [table for table in evidence.get("ods_tables", []) if clean(table).lower().startswith("ods")]
    _existing_ods_tables, _existing_source_fields, existing_public_tables = extract_existing_table_field_evidence(result)
    existing_hdw_value = clean(result.get("HDW表"))
    existing_flag_value = clean(result.get("HDW_FLAG字段"))
    existing_comment_value = clean(result.get("HDW字段中文注释"))
    hdw_tables = []
    for table in evidence.get("hdw_tables", []):
        table_name = clean(table).split(".")[-1].upper()
        if table_name and not table_name.startswith(("DIM_", "BASEDATA_")):
            hdw_tables.append(table_name)
    source_field_entries = [entry for entry in evidence.get("source_fields", []) if entry.split(".", 1)[0].lower().startswith("ods")]
    hdw_field_entries = evidence.get("hdw_fields") or []

    if ods_tables:
        result["数据来源系统"] = "；".join(unique([source_system_from_table(table) for table in ods_tables]))
        result["数据来源明细表"] = "；".join(unique([source_detail_table_display(table) for table in ods_tables]))

    source_field_texts = []
    raw_source_fields = []
    for entry in source_field_entries:
        left = entry.split("|", 1)[0]
        if "." in left:
            table, field = left.rsplit(".", 1)
            raw_source_fields.append(field)
            source_field_texts.append(source_detail_field_display(entry))
    if source_field_texts:
        result["数据来源明细字段"] = "\n".join(source_field_texts[:60])
    elif not source_field_entries:
        result["数据来源明细字段"] = "需要补充字段级来源：未从HDW-ETL脚本解析到实际使用的ODS来源表字段。"

    result["依赖的数据字典"] = detect_dictionary_dependencies(
        ods_tables + hdw_tables,
        raw_source_fields + [entry.split("|", 1)[0].rsplit(".", 1)[-1] for entry in hdw_field_entries],
        result.get("依赖的数据字典", ""),
    )

    missing_reason = clean(evidence.get("missing_reason"))
    if missing_reason:
        missing_tables = "；".join([business_table_cn(table) for table in ods_tables]) if ods_tables else "BI依赖清单未返回ODS表名"
        result["缺表提示"] = f"缺表：{missing_tables}；缺失原因：{missing_reason}"
    elif ods_tables:
        result["缺表提示"] = "不缺表：现场ODS依赖表已覆盖该指标所需来源表。"

    if not hdw_tables and existing_public_tables:
        hdw_tables = [table.upper() for table in existing_public_tables]
    if hdw_tables and (
        not existing_hdw_value
        or existing_hdw_value.startswith("需要补充")
        or any("QCTAG" in table.upper() for table in hdw_tables)
    ):
        result["HDW表"] = "；".join(unique(hdw_tables))

    flags = []
    hdw_field_names = []
    for entry in hdw_field_entries:
        left = entry.split("|", 1)[0]
        if "." in left:
            table, field = left.rsplit(".", 1)
            table_name = table.split(".")[-1].upper()
            if table_name.startswith(("DIM_", "BASEDATA_")):
                continue
            hdw_field_names.append((table_name, field.upper()))
            if field.upper().endswith("_FLAG") or field.upper() == "HDW_FLAG":
                flags.append(field.upper())
    if flags:
        result["HDW_FLAG字段"] = "；".join(unique(flags))
    elif not existing_flag_value or existing_flag_value.startswith("需要补充"):
        result["HDW_FLAG字段"] = "不涉及FLAG字段"

    comments = []
    comment_index = load_hdw_comment_index()
    for table, field in hdw_field_names:
        comment = comment_index.get(f"{table}.{field}") or f"{field_cn(field)}（{table}.{field}）"
        comments.append(f"{table}.{field}：{comment}")
    if comments and (
        not existing_comment_value
        or existing_comment_value.startswith("需要补充")
        or any("QCTAG" in comment.upper() for comment in comments)
    ):
        result["HDW字段中文注释"] = "\n".join(unique(comments[:60]))

    if clean(evidence.get("missing_reason")):
        result["是否出数"] = "否：BI依赖清单提示存在ODS缺表，暂无法完成HDW_FLAG现场数据库出数查询；接入缺失源表后必须按HDW表和HDW_FLAG字段连库统计命中数。"
        result["修复建议分类"] = "数据源接入"
        result["是否已修复"] = "否：未修复，需先补齐缺失ODS来源表。"
        result["是否需要改造"] = "是：需要改造，缺失ODS来源表需接入或补充上游采集。"
        result["改造类型"] = "数据源接入"
        result["改造方式"] = f"增加数据源接入：补齐{result['缺表提示']}。"
    elif hdw_tables:
        result["是否出数"] = result.get("是否出数") if result.get("是否出数", "").startswith("是：") else "否：未完成现场数据库HDW_FLAG出数查询；BI依赖和HDW目标表已解析，需按HDW表和HDW_FLAG字段连库统计98175命中数、98176未命中数和其他非空异常值数；只有98175计为命中。"
        if not clean(result.get("校验修复结果")) or "未形成修复闭环" in result.get("校验修复结果", ""):
            result["校验修复结果"] = "未修复：本轮仅完成BI画布与依赖链路解析，尚未执行该专业DF脚本修复和回读验证。"
        if clean(result.get("修复建议分类")) in {"需现场校验", "需业务确认"}:
            result["修复建议分类"] = "无需修复" if ods_tables else "数据源接入"
        if not clean(result.get("建议或不建议原因")) or "当前仅有指标清单基线" in result.get("建议或不建议原因", ""):
            result["建议或不建议原因"] = "不建议直接改造：BI依赖清单已解析到ODS来源表和HDW目标表，下一步应先执行现场出数校验；只有校验发现缺字段或缺表时再改造。"
        result["是否已修复"] = "否：未修复，本轮未执行该专业DF脚本修复。"
        result["是否需要改造"] = "否：暂不需要改造，BI依赖清单未提示缺表；需先完成现场出数校验。"
        result["改造类型"] = "不涉及改造"
        result["改造方式"] = "不涉及改造：现有BI依赖清单已解析到ODS和HDW链路，先进行现场出数校验。"

    result["业务规范"] = merge_business_rule_from_output_row(result)
    return enforce_binary_conclusions(result)


def normalize_reform_columns(row: dict[str, str]) -> dict[str, str]:
    result = sync_renamed_column_values(row)
    output_text = clean(result.get("是否出数"))
    missing_prompt = column_value(result, "ODS缺表提示")
    evidence_text = " ".join([
        clean(result.get("数据来源系统")),
        clean(result.get("数据来源明细表")),
        clean(result.get("数据来源明细字段")),
        clean(result.get("校验修复结果")),
        clean(result.get("建议或不建议原因")),
        "" if missing_prompt.startswith("不缺表") else missing_prompt,
    ])
    unverified_output = any(marker in output_text for marker in [
        "未完成现场数据库",
        "需按HDW表",
        "需按 HDW 表",
        "尚未执行",
        "需要按专业触发",
    ])
    no_data = (not unverified_output) and (
        output_text.startswith("否")
        or "未出数" in output_text
        or "命中数=0" in output_text
        or "命中数为0" in output_text
        or "聚合值为0" in output_text
        or "无数据" in output_text
    )
    has_data = (
        output_text.startswith("是")
        or ("已出数" in output_text and "未出数" not in output_text)
        or ("命中数=" in output_text and "命中数=0" not in output_text)
    )
    source_unavailable = any(marker in evidence_text for marker in [
        "取不到",
        "需要补充",
        "未解析",
        "未提供",
        "缺少",
        "缺表",
        "缺字段",
        "无法",
        "无数据",
    ])
    need_reform = (no_data and source_unavailable) or (no_data and not has_data)
    if has_data and not source_unavailable:
        need_reform = False

    if need_reform:
        set_column_value(result, "业务系统是否需要改造", "是")
        if any(marker in evidence_text for marker in ["评估", "评定", "量表", "表单", "assessment"]):
            result["改造类型"] = "评估表单"
            result["改造方式"] = "增加评估表单"
        elif any(marker in evidence_text for marker in ["病历", "电子病历", "EMR", "文书", "病程", "模版", "模板"]):
            result["改造类型"] = "病历模版"
            result["改造方式"] = "增加病历模版节点"
        else:
            result["改造类型"] = "系统功能"
            result["改造方式"] = "增加系统功能"
    else:
        set_column_value(result, "业务系统是否需要改造", "否")
        result["改造类型"] = "无需改造"
        result["改造方式"] = "无"
    return result


def enforce_binary_conclusions(row: dict[str, str]) -> dict[str, str]:
    result = sync_renamed_column_values(row)
    missing_prompt = column_value(result, "ODS缺表提示")
    has_missing_table = missing_prompt.startswith("缺表") or missing_prompt.startswith("缺少") or "缺失原因" in missing_prompt
    output = clean(result.get("是否出数"))
    if output and not output.startswith(("是", "否")):
        if output.startswith("已出数") or "正常有值" in output:
            result["是否出数"] = "是：" + output
        elif output.startswith("不涉及出数"):
            result["是否出数"] = "否：" + output
        else:
            result["是否出数"] = "否：" + output
    remodel = column_value(result, "业务系统是否需要改造")
    if remodel and not remodel.startswith(("是", "否")):
        if remodel.startswith("不需要改造") or remodel.startswith("不涉及") or "不需要改造" in remodel:
            set_column_value(result, "业务系统是否需要改造", "否：" + remodel)
        elif remodel.startswith("需业务确认后判断"):
            if has_missing_table:
                set_column_value(result, "业务系统是否需要改造", "是：需要改造，当前缺少支撑指标的ODS来源表或字段证据。")
            else:
                set_column_value(result, "业务系统是否需要改造", "否：当前证据未证明必须新增业务采集项；先完成画布解析、源表覆盖和现场出数校验。")
        else:
            set_column_value(result, "业务系统是否需要改造", "是：" + remodel)
    if clean(result.get("改造类型")).startswith("需业务确认"):
        if has_missing_table:
            result["改造类型"] = "数据源接入"
        else:
            result["改造类型"] = "不涉及改造"
    if clean(result.get("改造方式")).startswith("先"):
        if has_missing_table:
            result["改造方式"] = f"增加数据源接入：{column_value(result, 'ODS缺表提示')}"
        else:
            result["改造方式"] = "不涉及改造：当前未发现必须新增病历模板、系统功能或评估表单的证据，先完成现场出数校验。"
    return normalize_reform_columns(result)


def extract_existing_table_field_evidence(row: dict[str, str]) -> tuple[list[str], list[str], list[str]]:
    text = clean(row.get("数据来源明细字段"))
    ods_tables = []
    source_fields = []
    public_tables = []
    for raw_line in text.splitlines():
        line = clean(raw_line)
        if not line:
            continue
        match = re.match(r"(?P<table>ods_[A-Za-z0-9_]+\.[A-Za-z0-9_]+)\s*[:：]\s*(?P<fields>.+)$", line)
        if match:
            table = match.group("table")
            ods_tables.append(table)
            for field in re.split(r"[,，、\s]+", match.group("fields")):
                field = clean(field)
                if re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", field):
                    source_fields.append(f"{table}.{field}|字段明细")
        public_match = re.match(r"public\.(?P<table>[A-Za-z0-9_]+)\s*[:：]", line)
        if public_match:
            table = public_match.group("table").upper()
            if "QCTAG" in table:
                public_tables.append(table)
    return unique(ods_tables), unique(source_fields), unique(public_tables)


def sanitize_source_detail_table(value: str) -> str:
    text = clean(value)
    if not text:
        return ""
    lines: list[str] = []
    for raw_line in re.split(r"[\n;；]+", text):
        line = clean(raw_line)
        if not line:
            continue
        line = re.sub(r"[（(][^）)]*[A-Za-z_][^）)]*[）)]", "", line)
        line = re.sub(r"[:：]\s*[A-Za-z0-9_.]+.*$", "", line)
        line = re.sub(r"\b[A-Za-z][A-Za-z0-9_.]*\b", "", line)
        line = re.sub(r"\s+", "", line)
        line = line.strip("：:，,；;、")
        if line:
            lines.append(line)
    result: list[str] = []
    for line in lines:
        line = line.replace("WIN60", "\u536b\u5b81\u533b\u9662\u4fe1\u606f\u7cfb\u7edf")
        line = line.replace("ODS", "\u73b0\u573a\u843d\u5730")
        if line not in result:
            result.append(line)
    return "；".join(result)


def finalize_standard_row(row: dict[str, str], headers: list[str]) -> dict[str, str]:
    result = output_row_for_headers(row, headers)
    fallback_by_header = {
        "专业": "需要补充专业名称：指标清单或画布导出结果未提供专业字段。",
        "所属业务域": "需要补充指标清单：缺少业务域/业务场景字段。",
        "指标编码": "缺少画布编码映射：需从画布导出结果补齐指标编码。",
        "指标名称": "需要补充指标名称：指标清单和画布结果未提供中文名称。",
        "指标类型": "需要补充指标清单：缺少原子/派生/复合类型。",
        "发文指标名称": "未单独发文命名：沿用指标名称。",
        "政策要求": "需要补充政策依据：指标清单未提供定义原文或政策计算公式。",
        "政策说明": "需要补充政策说明：指标清单未提供说明原文或指标意义。",
        "业务规范": "需要补充业务规范：需按分子/分母拆分，并补充分子、分母各自的判断对象、标签/纳入规则、排除条件和数据证据。",
        "业务计算标准": "需要补充业务计算标准：指标清单未提供业务口径计算方式。",
        "统计时间": "需要补充统计时间：指标清单未提供统计事件时间字段。",
        "数据来源系统": "需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名。",
        "数据来源明细表": "需要补充数据来源明细表：需从HDW-ETL脚本解析实际使用的ODS来源表。",
        "数据来源明细字段": "需要补充字段级来源：未从HDW-ETL脚本解析到实际使用的ODS来源表字段。",
        "依赖的数据字典": "不依赖数据字典：指标清单未列出字典/术语依赖；如DF脚本使用枚举或术语编码，需补充public.value_set或业务系统字典映射。",
        "ODS缺表提示": "缺少来源映射证据：需从业务系统字典、ODS表清单和DF脚本确认是否缺表。",
        "HDW表": "需要补充HDW映射：需从画布SQL或DF子转换确认目标HDW表。",
        "HDW_FLAG字段": "需要补充HDW_FLAG映射：如指标不涉及FLAG，需由画布SQL证明。",
        "HDW字段中文注释": "需要补充HDW元数据：缺少目标HDW字段中文注释或FLAG原子语义映射。",
        "是否出数": "否：未完成现场数据库HDW_FLAG出数查询；本次缺少该指标ADS/DWS/HDW/ODS连库校验证据，需按HDW表和HDW_FLAG字段统计命中数。",
        "校验修复结果": "未形成修复闭环：缺少现场连库校验结果、DF脚本修复记录和回读验证证据。",
        "修复建议分类": "需现场校验",
        "建议或不建议原因": "当前缺少现场数据命中、缺表、字段字典和DF脚本执行证据，不能直接建议自动修复或业务改造。",
        "是否已修复": "未修复：未发现本指标本轮校验修复闭环记录。",
        "业务系统是否需要改造": "需业务确认后判断：缺少现场数据质量结果和来源表覆盖证据。",
        "改造类型": "需业务确认后判断：先完成源表覆盖、字段字典和出数校验，再判定改造类型。",
        "改造方式": "先执行源表覆盖和HDW出数校验；若缺字段或缺表，再明确接入源表、补充字典对照或增加业务采集项。",
    }
    for header, fallback in fallback_by_header.items():
        if header in result and not clean(result.get(header)):
            result[header] = fallback
    table_header = "数据来源明细表"
    sanitized_table = sanitize_source_detail_table(result.get(table_header, ""))
    result[table_header] = sanitized_table or fallback_by_header[table_header]
    result["业务规范"] = merge_business_rule_from_output_row(result)
    return enforce_binary_conclusions(result)


def join_nonempty(values: list[str], sep: str = "\n") -> str:
    return sep.join([item for item in values if clean(item)])


def source_system_name(entry: str) -> str:
    upper = entry.upper()
    mapping = [
        ("LIS", "临床检验系统LIS"),
        ("RIS", "影像检查系统RIS"),
        ("PACS", "医学影像系统PACS"),
        ("WINEX", "卫宁健康体检系统WiNEX"),
        ("PE", "健康体检系统"),
        ("WN_SM", "卫宁手术麻醉系统WN_SM"),
        ("SM", "卫宁手术麻醉系统"),
        ("BLD", "输血业务系统"),
        ("TRANS", "输血业务系统"),
        ("HAI", "院感管理系统"),
        ("NIS", "护理业务系统"),
        ("EMR", "电子病历系统"),
        ("MAHP", "病案首页系统"),
        ("HIS", "卫宁医院信息系统WIN60"),
        ("WIN60", "卫宁医院信息系统WIN60"),
        ("ODS_WIN60", "卫宁医院信息系统WIN60"),
    ]
    for key, name in mapping:
        if key in upper:
            return name
    if "." in entry:
        return f"{entry.split('.', 1)[0]}业务系统"
    return "指标清单来源系统"


def source_table_name(entry: str) -> str:
    upper = entry.upper()
    topic = entry.split(".", 1)[1] if "." in entry else entry
    table_mapping = [
        ("IP_DISCHARGE", "住院出院记录表"),
        ("IP_VISIT", "住院就诊记录表"),
        ("OP_VISIT", "门诊就诊记录表"),
        ("IP_DIAG", "住院诊断表"),
        ("OP_DIAG", "门诊诊断表"),
        ("IP_ORDER", "住院医嘱明细表"),
        ("OP_ORDER", "门诊医嘱明细表"),
        ("IP_OPERATION", "住院手术记录表"),
        ("IP_EMR", "住院电子病历表"),
        ("SPECIMEN", "标本明细表"),
        ("SAMPLE", "标本明细表"),
        ("REPORT", "报告明细表"),
        ("RPT", "报告明细表"),
        ("ENCOUNTER", "就诊明细表"),
        ("ENC", "就诊明细表"),
        ("DIAG", "诊断明细表"),
        ("DX", "诊断明细表"),
        ("ORDER", "医嘱明细表"),
        ("OPER", "手术记录表"),
        ("SURG", "手术记录表"),
        ("FOLLOW", "随访记录表"),
        ("FU", "随访记录表"),
        ("PLAN", "计划明细表"),
        ("DRUG", "药品/用药明细表"),
        ("MED", "用药明细表"),
        ("EXAM", "检查明细表"),
        ("LAB", "检验明细表"),
        ("PAT", "患者信息表"),
        ("HRC", "人力资源/人员信息表"),
        ("AE", "不良事件记录表"),
    ]
    for key, name in table_mapping:
        if key in upper:
            return f"{name}（{entry}）"
    return f"业务主题表（{topic}）"


def business_domain(row: dict[str, Any]) -> str:
    domain = clean(row.get("business_domain_name"))
    scenario = clean(row.get("business_scenario_name"))
    if domain and scenario:
        return f"{domain}/{scenario}"
    if domain:
        return domain
    if scenario:
        return scenario
    return "需要补充指标清单：缺少业务域/业务场景字段，需由指标解析清单补齐。"


def policy_requirement(row: dict[str, Any]) -> str:
    definition = clean(row.get("definition_original"))
    formula = clean(row.get("formula_original"))
    if definition and formula:
        return f"{definition}\n政策计算公式：{formula}"
    if definition:
        return definition
    if formula:
        return f"政策计算公式：{formula}"
    return "需要补充政策依据：指标清单未提供定义原文或计算公式，需从政策文件补齐。"


def policy_explanation(row: dict[str, Any]) -> str:
    explanation = clean(row.get("explanation_original"))
    if explanation and explanation != "/":
        return explanation
    if explanation == "/":
        return "指标清单政策说明为“/”：政策文件未提供单独政策说明。"
    return "需要补充政策说明：指标清单未提供说明原文。"


def indicator_catalog_reference(row: dict[str, Any]) -> str:
    profession = clean(row.get("profession")) or clean(row.get("specialty")) or clean(row.get("archive_profession_dir"))
    source = clean(row.get("source_file"))
    source_name = Path(source).name if source else ""
    source_row = clean(row.get("source_row"))
    code = clean(row.get("indicator_code"))
    indicator_type = clean(row.get("indicator_type"))
    pieces = [profession or "需补充专业名称"]
    if source_name:
        pieces.append(f"{source_name}{'第' + source_row + '行' if source_row else ''}")
    if code:
        pieces.append(f"指标编码={code}")
    if indicator_type:
        pieces.append(f"指标类型={indicator_type}")
    return "指标清单依据：" + "，".join(pieces)


def business_rule(row: dict[str, Any]) -> str:
    parts = []
    policy = policy_requirement(row)
    explanation = policy_explanation(row)
    calculation = clean(row.get("biz_calculation")) or clean(row.get("formula_original"))
    filters = clean(row.get("biz_filter_condition"))
    tag = clean(row.get("tag_requirement")) or clean(row.get("biz_logic"))
    dict_basis = join_nonempty([
        clean(row.get("dependent_dicts")),
        clean(row.get("dependent_terms")),
    ], "；")
    numerator, denominator = split_numerator_denominator(calculation or clean(row.get("definition_original")))
    evidence = "来自对应专业指标清单的定义原文、计算公式、业务逻辑、业务筛选条件、标签需求、术语和字典依赖；落地核对时再结合DF脚本实际ODS字段。"
    parts.append(indicator_catalog_reference(row))
    if clean(policy):
        parts.append(f"政策要求：{policy}")
    if clean(explanation):
        parts.append(f"政策说明：{explanation}")
    if clean(row.get("biz_logic")):
        parts.append(f"业务逻辑：{clean(row.get('biz_logic'))}")
    if filters:
        parts.append(f"业务筛选条件：{filters}")
    if dict_basis:
        parts.append(f"业务字典依据：{dict_basis}")
    if tag:
        parts.append(f"标签判定要求：{tag}")
    if calculation:
        parts.append(f"业务计算规则：{calculation}")
    parts.append(format_tag_rule_block("分子规则", numerator, filters, tag, evidence))
    parts.append(format_tag_rule_block("分母规则", denominator, filters, tag, evidence))
    return join_nonempty(parts, "\n") or "需要补充业务规则：需补充政策要求、政策说明、业务字典、业务筛选条件和标签判定要求后，才能形成可核对规则。"


def split_numerator_denominator(calculation: str) -> tuple[str, str]:
    text = clean(calculation)
    if not text:
        return "需要补充分子口径：业务计算标准未提供分子定义。", "需要补充分母口径：业务计算标准未提供分母定义。"
    if "/" in text:
        numerator, denominator = text.split("/", 1)
        if "=" in numerator:
            numerator = numerator.rsplit("=", 1)[1]
        denominator = re.split(r"[×*xX]\s*100|百分比|比例", denominator, maxsplit=1)[0]
        return clean(numerator), clean(denominator)
    if "占" in text:
        numerator, denominator = text.split("占", 1)
        denominator = re.split(r"的比例|比例|率", denominator, maxsplit=1)[0]
        return clean(numerator), clean(denominator)
    return f"指标统计对象：{text}", "不涉及分母：该指标按计数、求和、中位数或单项统计口径输出。"


def format_tag_rule_block(title: str, subject: str, filters: str, tag: str, evidence: str) -> str:
    subject_text = clean(subject) or f"需要补充{title}判断对象：业务计算标准未明确。"
    filter_text = clean(filters) or "不额外筛选：按指标统计对象全量计算。"
    tag_text = clean(tag) or "按业务计算标准和画布标签口径执行；如涉及FLAG，需核对HDW_FLAG原子语义。"
    evidence_text = clean(evidence) or "数据证据需结合数据来源明细字段、ODS字段字典、HDW标签表和画布SQL核对。"
    return "\n".join([
        f"{title}：",
        f"1. 判断对象：{subject_text}",
        f"2. 标签/纳入规则：{tag_text}",
        f"3. 排除条件：{filter_text}",
        f"4. 数据证据：{evidence_text}",
    ])


def merge_business_rule_from_output_row(row: dict[str, str], tag_requirement: str = "") -> str:
    parts = []
    policy = clean(row.get("政策要求"))
    explanation = clean(row.get("政策说明"))
    filters = clean(row.get("业务筛选条件"))
    dicts = clean(row.get("依赖的数据字典"))
    calculation = clean(row.get("业务计算标准"))
    existing = clean(row.get("业务规范"))
    tag = clean(tag_requirement)
    numerator, denominator = split_numerator_denominator(calculation)
    evidence = join_nonempty([
        clean(row.get("数据来源明细字段")),
        clean(row.get("HDW表")),
        clean(row.get("HDW_FLAG字段")),
    ], "；")
    if policy:
        parts.append(f"政策要求：{policy}")
    if explanation:
        parts.append(f"政策说明：{explanation}")
    if dicts:
        parts.append(f"业务字典依据：{dicts}")
    if calculation:
        parts.append(f"业务计算规则：{calculation}")
    tag_rule = tag or clean(row.get("HDW_FLAG字段"))
    parts.append(format_tag_rule_block("分子规则", numerator, filters, tag_rule, evidence))
    parts.append(format_tag_rule_block("分母规则", denominator, filters, tag_rule, evidence))
    duplicate_prefixes = (
        "政策要求：",
        "政策说明：",
        "政策计算公式：",
        "业务字典依据：",
        "业务筛选条件：",
        "分子规则：",
        "分母规则：",
        "筛选条件：",
        "标签判定要求：",
        "字典依据：",
        "术语依据：",
        "业务计算规则：",
        "计算规则：",
    )
    if (
        existing
        and "分子规则：" not in existing
        and "分母规则：" not in existing
        and not existing.startswith("待")
        and existing not in {"需要补充业务规范：需质控科确认判定对象、判定条件、数据证据和排除条件。"}
    ):
        for line in existing.splitlines():
            line = clean(line)
            if not line or line.startswith(duplicate_prefixes):
                continue
            if line.startswith("标签需求："):
                line = "标签判定要求：" + line.split("：", 1)[1]
            parts.append(line)
    return "\n".join(parts) or "需要补充业务规则：需补充政策要求、政策说明、业务字典、业务筛选条件和标签判定要求后，才能形成可核对规则。"


def source_fields(row: dict[str, Any]) -> str:
    return "需要补充字段级来源：未从HDW-ETL脚本解析到实际使用的ODS来源表字段。"


def dependent_dict(row: dict[str, Any]) -> str:
    dicts = [clean(item) for item in row.get("dependent_dict_entries") or [] if clean(item)]
    terms = [clean(item) for item in row.get("dependent_term_entries") or [] if clean(item)]
    parts = []
    if terms:
        parts.append("标准术语：" + "；".join(terms))
    if dicts:
        parts.append("数据字典：" + "；".join(dicts))
    if parts:
        return "\n".join(parts)
    return "不依赖数据字典：指标清单未列出字典/术语依赖；如DF脚本使用枚举或术语编码，需要补充public.value_set或业务系统字典映射。"


def missing_table_prompt(row: dict[str, Any]) -> str:
    entries = [clean(item) for item in row.get("source_entries") or [] if clean(item)]
    gap = clean(row.get("gap_flag"))
    if entries:
        return f"不缺表：指标清单已提供源主题表 {', '.join(entries)}；仍需用现场ODS落地表核对实际表名和字段是否存在。"
    if gap:
        return f"缺少来源映射证据：指标清单标记 {gap}，未提供源系统/源主题表；需接入或确认支撑该指标口径的业务来源表。"
    return "缺少来源映射证据：暂未解析到实际ODS来源表；需从业务系统字典、ODS表清单和DF脚本确认是否缺表。"


def load_tumor_hdw_values() -> dict[str, dict[str, Any]]:
    if not TUMOR_HDW_VALUES_PATH.exists():
        return {}
    data = json.loads(TUMOR_HDW_VALUES_PATH.read_text(encoding="utf-8"))
    return {clean(item.get("indicator_code")): item for item in data.get("rows", []) if clean(item.get("indicator_code"))}


def load_tumor_repair_map() -> dict[str, list[dict[str, Any]]]:
    result: dict[str, list[dict[str, Any]]] = {}
    for path in TUMOR_FLAG_REPAIR_PATHS:
        if not path.exists():
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        for item in data.get("rows", []):
            codes = re.split(r"[；;,\s]+", clean(item.get("affected_indicator_codes")))
            for code in [code for code in codes if code]:
                result.setdefault(code, []).append(item)
    return result


def load_tumor_dolphin_summary() -> str:
    if not DOLPHIN_TUMOR_REPORT_PATH.exists():
        return "海豚调度结果未纳入：未发现肿瘤专业DWS/ADS重跑报告文件。"
    data = json.loads(DOLPHIN_TUMOR_REPORT_PATH.read_text(encoding="utf-8-sig"))
    failed = data.get("failedTasks") or []
    params = data.get("parameters") or {}
    total = len(data.get("successTasks") or []) + len(failed)
    if failed:
        return f"海豚调度已执行：dt={params.get('dt')}, flag={params.get('flag')}，共{total}个任务，失败{len(failed)}个：{', '.join(failed)}。"
    return f"海豚调度已执行：dt={params.get('dt')}, flag={params.get('flag')}，DWS/ADS共{total}个任务全部成功。"


def normalize_tumor_row(
    row: dict[str, Any],
    headers: list[str],
    hdw_values: dict[str, dict[str, Any]],
    repair_map: dict[str, list[dict[str, Any]]],
    dolphin_summary: str,
) -> dict[str, str]:
    out = sync_renamed_column_values(output_row_for_headers(row, headers))
    code = clean(row.get("指标编码"))
    hdw = hdw_values.get(code)
    repairs = repair_map.get(code, [])

    if clean(out.get("业务规范")) in {"待质控科结合医院业务流程确认", "待确认"}:
        out["业务规范"] = "按政策要求、业务计算标准和肿瘤专病标签判定患者、治疗、分期、随访等事件；需质控科对院内肿瘤诊疗流程和排除条件进行业务复核。"
    if clean(out.get("依赖的数据字典")) in {"待确认", ""}:
        out["依赖的数据字典"] = "public.value_set及HDW_FLAG原子语义：98175=是、98176=否；肿瘤TNM/治疗方式等编码需结合病案首页、电子病历和业务字典复核。"
    if clean(out.get("缺表提示")) in {"", "指标清单未指定额外源主题表；按当前 DF/ODS 来源表判断暂无缺表。"}:
        out["缺表提示"] = "不缺表：当前肿瘤DF已使用WIN60住院、诊断、医嘱、病案首页、电子病历及WN_SM手术麻醉来源；缺失字段需按具体指标继续核对。"
    if hdw:
        tables = [item.upper() for item in hdw.get("hdw_tables") or []]
        table_cn = hdw.get("hdw_table_cn") or []
        flags = hdw.get("hdw_flag_fields") or []
        out["HDW表"] = "；".join(tables) if tables else "未识别HDW表：画布SQL未解析出目标表。"
        out["HDW_FLAG字段"] = "；".join(flags) if flags else "不涉及FLAG字段：画布SQL未引用HDW_FLAG字段。"
        out["HDW字段中文注释"] = "；".join(table_cn) if table_cn else "需要补充HDW元数据：目标表中文注释未在画布校验结果中返回。"
        state = clean(hdw.get("output_state"))
        aggregate = clean(hdw.get("aggregate_value"))
        if state == "正常有值":
            out["是否出数"] = f"是：HDW_FLAG数据库查询已出数，HDW聚合值={aggregate}，统计期={clean(hdw.get('period'))}。"
        elif aggregate == "0" or state == "0":
            out["是否出数"] = f"否：HDW_FLAG数据库查询未出数，HDW聚合值为0，统计期={clean(hdw.get('period'))}。"
        elif state:
            out["是否出数"] = f"否：HDW_FLAG数据库查询未出数，HDW输出状态为{state}，原因={clean(hdw.get('reason')) or '画布校验未返回详细原因'}。"
        else:
            out["是否出数"] = "否：画布HDW校验未返回有效状态；最终标准输出仍需按HDW表和HDW_FLAG字段连库统计命中数。"
    else:
        out["HDW表"] = clean(out.get("HDW表")) or "需要补充HDW映射：该行未在本次肿瘤画布原子HDW结果中出现，需拆解到分子/分母或派生指标复核。"
        out["HDW_FLAG字段"] = clean(out.get("HDW_FLAG字段")) or "需要补充HDW_FLAG映射：该行未在画布原子HDW结果中出现。"
        out["HDW字段中文注释"] = clean(out.get("HDW字段中文注释")) or "需要补充HDW元数据：缺少画布原子指标到HDW字段的映射。"
        out["是否出数"] = "否：未完成现场数据库HDW_FLAG出数查询；该指标未匹配到本次画布原子HDW校验结果，需按复合指标分子/分母拆解后连库复核。"

    if repairs:
        detail = "；".join(
            f"{clean(item.get('hdw_table'))}.{clean(item.get('hdw_flag_field'))}按{clean(item.get('recommended_candidate_field'))}推荐口径修复"
            for item in repairs[:5]
        )
        out["校验修复结果"] = f"已修复：{detail}；DF肿瘤10个子转换已覆盖更新并并行执行成功；{dolphin_summary}"
        out["修复建议分类"] = "ETL脚本修复"
        out["建议或不建议原因"] = "建议修复：现场HDW_FLAG存在全部98176导致指标为0，已找到同范围有98175命中的候选口径并更新DF。"
        out["是否已修复"] = "已修复"
        out["是否需要改造"] = "不需要改造"
        out["改造类型"] = "不涉及改造"
        out["改造方式"] = "不涉及改造：本轮通过DF脚本口径修复，未发现必须新增业务采集项的证据。"
    elif out.get("是否出数", "").startswith("已出数"):
        out["校验修复结果"] = f"无需修复：画布HDW校验已正常出数；{dolphin_summary}"
        out["修复建议分类"] = "无需修复"
        out["建议或不建议原因"] = "不建议修复：当前HDW聚合已有值，未命中本轮全部98176修复清单。"
        out["是否已修复"] = "不需修复：HDW已出数"
        out["是否需要改造"] = "不需要改造"
        out["改造类型"] = "不涉及改造"
        out["改造方式"] = "不涉及改造：当前结构化数据可支撑出数。"
    else:
        out["校验修复结果"] = f"未形成自动修复闭环：本轮未命中有数据推荐口径修复清单；{dolphin_summary}"
        out["修复建议分类"] = "需业务确认"
        out["建议或不建议原因"] = "需要继续复核：当前缺少可直接替代的有数据FLAG口径或该行为复合指标，需拆解分子/分母并核对源表字段。"
        out["是否已修复"] = "未修复：未命中本轮DF自动修复清单"
        out["是否需要改造"] = "需业务确认后判断：需要结合源表字段覆盖和业务采集流程判断是否改造。"
        out["改造类型"] = "需业务确认后判断：可能为数据源接入、字典对照、病历模板或系统功能改造。"
        out["改造方式"] = "先完成源字段和DF口径复核；若缺少结构化采集项，再明确新增模板节点、评估表单或系统功能。"

    if not clean(out.get("业务筛选条件")):
        out["业务筛选条件"] = "不额外筛选：指标清单未提供专门筛选条件，按统计对象全量计算。"
    out["业务规范"] = merge_business_rule_from_output_row(out, clean(row.get("标签需求")))
    return output_row_for_headers(out, headers)


def catalog_row_to_output(row: dict[str, Any], headers: list[str]) -> dict[str, str]:
    entries = [clean(item) for item in row.get("source_entries") or [] if clean(item)]
    systems = sorted({source_system_name(item) for item in entries})
    tables = [source_table_name(item) for item in entries]
    calc = clean(row.get("biz_calculation")) or clean(row.get("formula_original"))
    filters = clean(row.get("biz_filter_condition")) or "不额外筛选：指标清单未提供专门筛选条件，按统计对象全量计算。"
    result = {
        "序号": "",
        "专业": clean(row.get("profession")) or clean(row.get("specialty")) or "需要补充专业名称：指标清单缺少专业字段。",
        "所属业务域": business_domain(row),
        "指标编码": clean(row.get("indicator_code")) or "缺少画布编码映射：指标清单未提供指标编码，需从画布导出结果补齐。",
        "指标名称": clean(row.get("indicator_name")) or clean(row.get("published_indicator_name")) or "需要补充指标名称：指标清单缺少中文名。",
        "指标类型": clean(row.get("indicator_type")) or "需要补充指标清单：缺少指标类型。",
        "发文指标名称": clean(row.get("published_indicator_name")) or clean(row.get("indicator_name")) or "未单独发文命名：沿用指标名称。",
        "政策要求": policy_requirement(row),
        "政策说明": policy_explanation(row),
        "业务规范": business_rule(row),
        "业务计算标准": calc or "需要补充业务计算标准：指标清单未提供业务口径计算方式。",
        "业务筛选条件": filters,
        "统计时间": clean(row.get("biz_stat_time")) or clean(row.get("event_time_field")) or "需要补充统计时间：指标清单未提供统计时间字段。",
        "数据来源系统": "；".join(systems) if systems else "需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名。",
        "数据来源明细表": "需要补充数据来源明细表：需从HDW-ETL脚本解析实际使用的ODS来源表。",
        "数据来源明细字段": source_fields(row),
        "依赖的数据字典": dependent_dict(row),
        "缺表提示": missing_table_prompt(row),
        "HDW表": "需要补充HDW映射：指标清单未提供画布指标到HDW结果表关系，需从画布SQL或DF子转换确认。",
        "HDW_FLAG字段": "需要补充HDW_FLAG映射：指标清单未提供FLAG字段；如指标不涉及FLAG，需由画布SQL证明。",
        "HDW字段中文注释": "需要补充HDW元数据：缺少目标HDW字段中文注释或FLAG原子语义映射。",
        "是否出数": "否：未完成现场数据库HDW_FLAG出数查询；本次未执行该专业ADS/DWS/HDW/ODS连库校验，需要按专业触发DF或海豚调度后复核HDW结果表和HDW_FLAG命中数。",
        "校验修复结果": "未形成修复闭环：缺少该专业现场连库校验结果、DF脚本修复记录和回读验证证据；下一步需导出该专业DF脚本、执行分层校验并回写本模板。",
        "修复建议分类": "需现场校验",
        "建议或不建议原因": "当前仅有指标清单基线，缺少现场数据命中、缺表、字段字典和DF脚本执行证据，不能直接建议自动修复或业务改造。",
        "是否已修复": "未修复：未发现本专业本轮校验修复闭环记录。",
        "是否需要改造": "需业务确认后判断：缺少现场数据质量结果和来源表覆盖证据，不能直接判定是否需要系统改造。",
        "改造类型": "需业务确认后判断：先完成源表覆盖、字段字典和出数校验，再判定为不涉及改造或数据源接入/字典对照/模板表单/系统功能改造。",
        "改造方式": "先执行源表覆盖和HDW出数校验；若缺字段或缺表，再明确接入源表、补充字典对照或增加业务采集项。",
    }
    return output_row_for_headers(result, headers)


def backfill_composite_hdw_from_children(rows: list[dict[str, str]], bi_evidence: dict[str, dict[str, Any]]) -> None:
    by_code = {clean(row.get("指标编码")): row for row in rows}
    for row in rows:
        code = clean(row.get("指标编码"))
        child_codes = bi_evidence.get(code, {}).get("child_indicator_codes") or []
        if not child_codes:
            continue
        child_rows = [by_code[child_code] for child_code in child_codes if child_code in by_code]
        if not child_rows:
            continue
        hdw_tables = unique([
            item
            for child in child_rows
            for item in split_list(clean(child.get("HDW表")))
            if item and not item.startswith("需要补充")
        ])
        flags = unique([
            item
            for child in child_rows
            for item in split_list(clean(child.get("HDW_FLAG字段")))
            if item and not item.startswith("需要补充")
        ])
        comments = unique([
            item
            for child in child_rows
            for item in clean(child.get("HDW字段中文注释")).splitlines()
            if clean(item) and not clean(item).startswith("需要补充")
        ])
        if hdw_tables and clean(row.get("HDW表")).startswith("需要补充"):
            row["HDW表"] = "；".join(hdw_tables)
        current_flag = clean(row.get("HDW_FLAG字段"))
        if flags and (
            current_flag.startswith("需要补充")
            or current_flag == "不涉及FLAG字段"
            or not current_flag
        ):
            row["HDW_FLAG字段"] = "；".join(flags)
        if comments and clean(row.get("HDW字段中文注释")).startswith("需要补充"):
            row["HDW字段中文注释"] = "\n".join(comments[:60])


def main() -> None:
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("--output", required=True)
    parser.add_argument("--bi-skills-root", default=str(BI_SKILLS_ROOT))
    args = parser.parse_args()

    schema = json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))
    headers = schema["columns"]
    tumor_hdw = load_tumor_hdw_values()
    tumor_repairs = load_tumor_repair_map()
    dolphin_summary = load_tumor_dolphin_summary()
    bi_evidence = build_bi_evidence_index(Path(args.bi_skills_root))
    bi_evidence_name_index = build_bi_evidence_name_index(bi_evidence)

    rows: list[dict[str, str]] = []
    tumor_profession = "\u80bf\u7624\u4e13\u4e1a"
    if TUMOR_VALIDATION_PATH.exists():
        tumor_data = json.loads(TUMOR_VALIDATION_PATH.read_text(encoding="utf-8"))
        for item in tumor_data.get("rows", []):
            normalized = normalize_tumor_row(item, headers, tumor_hdw, tumor_repairs, dolphin_summary)
            evidence_item = resolve_bi_evidence_for_row(normalized, bi_evidence, bi_evidence_name_index)
            if not evidence_item:
                evidence_item = resolve_best_effort_hsi_for_row(normalized, bi_evidence)
            rows.append(apply_bi_evidence_to_output(
                normalized,
                evidence_item,
                headers,
            ))

    with CATALOG_PATH.open("r", encoding="utf-8") as f:
        for line in f:
            item = json.loads(line)
            if clean(item.get("profession")) == tumor_profession:
                continue
            output_row = catalog_row_to_output(item, headers)
            evidence_item = resolve_bi_evidence_for_row(output_row, bi_evidence, bi_evidence_name_index)
            if not evidence_item:
                evidence_item = resolve_best_effort_hsi_for_row(output_row, bi_evidence)
            rows.append(apply_bi_evidence_to_output(
                output_row,
                evidence_item,
                headers,
            ))

    backfill_composite_hdw_from_children(rows, bi_evidence)
    rows = [finalize_standard_row(item, headers) for item in rows]
    for index, item in enumerate(rows, start=1):
        item[headers[0]] = str(index)

    output = {
        "headers": headers,
        "rows": rows,
        "summary": {
            "row_count": len(rows),
            "profession_count": len({row["专业"].split("-", 1)[0] for row in rows}),
            "tumor_rows": sum(1 for row in rows if row["专业"].startswith(tumor_profession)),
            "source_catalog": str(CATALOG_PATH),
            "standard_template_schema": str(SCHEMA_PATH),
            "bi_evidence_root": str(Path(args.bi_skills_root)),
            "bi_evidence_indicator_count": len(bi_evidence),
        },
    }
    out_path = Path(args.output)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(output, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(output["summary"], ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
