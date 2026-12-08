#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import defaultdict
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from scripts import generate_case_record_validation_data as base


DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-临床检验专业"
OUT_JSON = ROOT / "tmp" / "lab_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "lab_validation_flag_counts.json"

PROFESSION = "检验专业"
CATALOG_PROFESSION = "临床检验"
CANVAS_DIR_NAME = "临床检验专业医疗质量控制指标11_202604.21新"
CANVAS_DISPLAY_NAME = "临床检验专业医疗质量控制指标11（202604.21新）"
CATALOG_ARCHIVE_DIR = "临床检验_24"

OUTPUT_TABLES = [
    "medtech_lis_qctag_sample",
    "medtech_lab_dict_item",
    "medtech_lis_item_measured",
    "medtech_lis_qctag_rpt",
]

ALLOWED_DICTS = ["标准术语字典", "检验项目/分子病理项目规则字典"]

EXTRA_ODS_COMMENTS = {
    "ods_wn_lis.dv_qt_sample_list": "检验标本信息表",
    "ods_wn_lis.dv_qt_report_list": "检验报告信息表",
    "ods_wn_lis.dv_qt_panic_list": "检验危急值信息表",
    "ods_wn_lis.slave": "检验基础字典表",
    "ods_wn_lis.slave_p": "检验字典扩展表",
    "ods_wn_lis.sys_dept": "检验科室信息表",
    "ods_wn_lis.lis_item": "检验项目信息表",
    "ods_wn_lis.lis_institem": "仪器检验项目对照表",
    "ods_wn_lis.lis_instrument": "检验仪器信息表",
    "ods_wn_lis.qc_testtarget": "质控检验项目靶值表",
    "ods_wn_lis.qc_result": "室内质控结果表",
    "ods_wn_lis.lis_result": "检验结果明细表",
}

MANUAL_CODES = {
    "HSI03010611_2",
    "HSI03010612_2",
    "HSI03030459_2",
    "HSI03030460_2",
    "HSI03030423_2",
    "HSI03030424_2",
}

ATOM_TARGETS: dict[str, dict[str, str]] = {
    "HSI03031553_1": {"table": "medtech_lis_qctag_sample", "flag": "speci_type_error_flag"},
    "HSI03031554_1": {"table": "medtech_lis_qctag_sample", "flag": "qt_sample_flag", "measure_field": "barcode", "measure_description": "检验标本记录数"},
    "HSI03031556_1": {"table": "medtech_lis_qctag_sample", "flag": "container_error_flag"},
    "HSI03031558_1": {"table": "medtech_lis_qctag_sample", "flag": "volumn_error_flag"},
    "HSI03031560_1": {"table": "medtech_lis_qctag_sample", "flag": "hemoculture_fail_flag"},
    "HSI03031561_1": {"table": "medtech_lis_qctag_sample", "flag": "hemoculture_flag"},
    "HSI03031563_1": {"table": "medtech_lis_qctag_sample", "flag": "anticoagulant_flag"},
    "HSI03031564_1": {"table": "medtech_lis_qctag_sample", "flag": "anticoagulant_fail_flag"},
    "HSI03031566_1": {"table": "medtech_lab_dict_item", "flag": "iqc_done_flag"},
    "HSI03031567_1": {"table": "medtech_lab_dict_item", "measure_field": "item_no", "measure_description": "检验项目记录数"},
    "HSI03031569_1": {"table": "medtech_lis_qctag_sample", "measure_field": "sampled_at,sign_at", "measure_description": "可计算检验前周转时长的标本记录数"},
    "HSI03031570_1": {"table": "medtech_lis_qctag_sample", "measure_field": "sign_at,publish_at", "measure_description": "可计算实验室内周转时长的标本记录数"},
    "HSI03031571_1": {"table": "medtech_lis_item_measured", "measure_field": "cv_value,target_value", "measure_description": "可计算室内质控项目变异系数的检验项目记录数"},
    "HSI03031572_1": {"table": "medtech_lab_dict_item", "flag": "cv_need_flag"},
    "HSI03031575_1": {"table": "medtech_lis_qctag_rpt", "flag": "incorrect_rpt_flag"},
    "HSI03031576_1": {"table": "medtech_lis_qctag_rpt", "measure_field": "medtech_rpt_id", "measure_description": "检验报告记录数"},
    "HSI03031577_1": {"table": "medtech_lis_qctag_rpt", "flag": "critical_circulate_flag"},
    "HSI03031578_1": {"table": "medtech_lis_qctag_rpt", "flag": "critical_need_circulate_flag"},
    "HSI03031580_1": {"table": "medtech_lis_qctag_rpt", "flag": "cv_report_ontime_item_flag"},
}

TIME_BY_TABLE = {
    "medtech_lis_qctag_sample": "标本签收时间",
    "medtech_lab_dict_item": "检验项目快照时间",
    "medtech_lis_item_measured": "室内质控测量时间",
    "medtech_lis_qctag_rpt": "报告发布时间",
}


def configure_base() -> None:
    base.PROFESSION = PROFESSION
    base.CANVAS_DIR_NAME = CANVAS_DIR_NAME
    base.CANVAS_DISPLAY_NAME = CANVAS_DISPLAY_NAME
    base.CATALOG_ARCHIVE_DIR = CATALOG_ARCHIVE_DIR
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = OUTPUT_TABLES


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def clean(value: Any) -> str:
    return base.clean(value)


def join_unique(values: list[str], sep: str = "；") -> str:
    return base.join_unique(values, sep=sep)


def strip_version(value: str) -> str:
    return base.strip_version(value).replace("（补录）", "").strip() if value else ""


def load_canvas_rows() -> list[dict[str, Any]]:
    return read_json(base.BI_ROOT / "canvas-indicator-statistics" / "output" / CANVAS_DIR_NAME / "画布指标清单.json")


def load_summary_rows() -> list[dict[str, Any]]:
    return read_json(base.BI_ROOT / "indicator-dependency-generator" / "output" / CANVAS_DIR_NAME / "原子指标四层依赖表清单.json")


def load_detail_rows() -> dict[str, list[dict[str, Any]]]:
    rows = read_json(base.BI_ROOT / "indicator-dependency-generator" / "output" / CANVAS_DIR_NAME / "指标四层依赖表字段明细.json")
    detail_map: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        code = clean(row.get("指标代码"))
        if code:
            detail_map[code].append(row)
    return dict(detail_map)


def load_atoms() -> dict[str, dict[str, Any]]:
    atoms: dict[str, dict[str, Any]] = {}
    for row in load_summary_rows():
        code = clean(row.get("指标id"))
        if not code:
            continue
        target = ATOM_TARGETS.get(code, {})
        measure = clean(target.get("flag")) or clean(target.get("measure_field"))
        atoms[code] = {
            "指标id（caliber_code）": code,
            "指标名称（caliber_name）": clean(row.get("指标名称")),
            "指标计算公式(depend_indicator)": "",
            "指标计算sql（sql_middle）": "",
            "_measure_method": "sum",
            "_measure_field": measure,
            "_ods_tables": clean(row.get("ODS表")),
        }
    return atoms


def parse_formula_atoms(formula: str) -> list[str]:
    return re.findall(r"HSI\d+_\d+", formula or "")


def load_profession_records() -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    path = ROOT / "references" / "profession-indicator-catalog" / "profession_indicator_catalog.records.jsonl"
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        if row.get("profession") == CATALOG_PROFESSION or row.get("archive_profession_dir") == CATALOG_ARCHIVE_DIR:
            records.append(row)
    return records


def match_record(records: list[dict[str, Any]], name: str) -> dict[str, Any] | None:
    return base.match_catalog_by_name(records, name)


def business_standard_for(record: dict[str, Any] | None, name: str) -> str:
    if record:
        return base.business_standard(record, name)
    item = strip_version(name)
    return "\n".join(
        [
            f"1、统计对象为{item}。",
            "2、按照指标清单和BI统计链路确定计数口径。",
            "3、统计范围与统计期、机构范围和检验专业质控口径保持一致。",
        ]
    )


def source_system_from_ods(tables: list[str]) -> str:
    if any(table.startswith(("ods_lis.", "ods_wn_lis.")) for table in tables):
        return "临床检验LIS系统"
    return "三方数据源"


def detail_tables_for(table: str, df_sources: dict[str, dict[str, Any]], fallback_ods: str = "") -> tuple[str, str, str]:
    ods_tables: list[str] = []
    item = df_sources.get(table) or {}
    for ods_table in item.get("tables") or []:
        if ods_table.startswith("ods_") and ods_table not in ods_tables:
            ods_tables.append(ods_table)
    if not ods_tables:
        for part in re.split(r"[\n；;]+", fallback_ods or ""):
            part = clean(part).lower()
            if part.startswith("ods_") and part not in ods_tables:
                ods_tables.append(part)
    if not ods_tables:
        return "三方数据源", "未解析到自动抽取ODS来源表", "缺表：未解析到实际ODS来源表"
    comments = dict(base.load_ods_table_comments_cached())
    comments.update(EXTRA_ODS_COMMENTS)
    detail = "；".join(f"{table_name}({comments.get(table_name, '需补充ODS表中文名')})" for table_name in ods_tables)
    return source_system_from_ods(ods_tables), detail, "不缺表：DF专科质控子作业脚本已解析到实际ODS来源表"


def dependency_dict_text(code: str) -> str:
    if code in MANUAL_CODES:
        return ""
    return "\n".join(ALLOWED_DICTS)


def calc_text_for(name: str, formula_atoms: list[str], atoms: dict[str, dict[str, Any]]) -> str:
    if len(formula_atoms) >= 2:
        numerator = strip_version(clean(atoms.get(formula_atoms[0], {}).get("指标名称（caliber_name）")) or formula_atoms[0])
        denominator = strip_version(clean(atoms.get(formula_atoms[1], {}).get("指标名称（caliber_name）")) or formula_atoms[1])
        return f"{numerator} / {denominator} × 100%"
    if "检验前周转时长中位数" in name:
        return "按标本签收时间与采样时间计算检验前周转时长，并取中位数"
    if "实验室内周转时长中位数" in name:
        return "按报告发布时间与标本签收时间计算实验室内周转时长，并取中位数"
    return "按指标清单和BI统计链路计算"


def business_time(table: str) -> str:
    return TIME_BY_TABLE.get(table, "业务时间")


def query_flag_counts(cur, table: str, flag: str) -> dict[str, Any]:
    cur.execute(
        """
        select exists (
          select 1 from information_schema.columns
          where table_schema = 'public' and table_name = %s and lower(column_name) = %s
        )
        """,
        (table, flag),
    )
    if not bool(cur.fetchone()[0]):
        return {"status": "missing_column", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": business_time(table)}
    result = base.query_flag_counts(cur, table, flag)
    result["business_time"] = business_time(table)
    return result


def query_measure_count(cur, table: str, measure_field: str) -> dict[str, Any]:
    if not table:
        return {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": ""}
    cur.execute(
        """
        select array_agg(lower(column_name))
        from information_schema.columns
        where table_schema = 'public' and table_name = %s
        """,
        (table,),
    )
    columns = set(cur.fetchone()[0] or [])
    fields = [field.strip().lower() for field in measure_field.split(",") if field.strip()]
    required = [field for field in fields if field in columns]
    condition = "coalesce(is_del, 0) = 0" if "is_del" in columns else "1 = 1"
    if required:
        condition += "".join(f" and {field} is not null" for field in required)
    sql = f"select count(*) from public.{table} where {condition}"
    cur.execute(sql)
    total = int(cur.fetchone()[0] or 0)
    return {
        "status": "ok",
        "total": total,
        "yes": total,
        "no": 0,
        "other": 0,
        "condition": condition,
        "business_time": business_time(table),
        "measure_field": measure_field,
        "query_kind": "record_count",
    }


def load_counts(require_db: bool) -> tuple[dict[str, dict[str, Any]], list[str]]:
    counts: dict[str, dict[str, Any]] = {}
    errors: list[str] = []
    try:
        conn = base.connect_db()
        conn.set_session(readonly=True, autocommit=True)
        cur = conn.cursor()
        for code, target in ATOM_TARGETS.items():
            table = clean(target.get("table"))
            flag = clean(target.get("flag"))
            measure = clean(target.get("measure_field"))
            if flag:
                count = query_flag_counts(cur, table, flag)
                if count["status"] == "missing_column" and measure:
                    count = query_measure_count(cur, table, measure)
                counts[code] = count
            elif measure:
                counts[code] = query_measure_count(cur, table, measure)
        cur.close()
        conn.close()
    except Exception as exc:
        if require_db:
            raise
        errors.append(f"{type(exc).__name__}: {exc}")
        for code, target in ATOM_TARGETS.items():
            counts[code] = {
                "status": "db_unavailable",
                "total": 0,
                "yes": 0,
                "no": 0,
                "other": 0,
                "business_time": business_time(clean(target.get("table"))),
                "error": errors[0],
            }
    return counts, errors


def output_status(table: str, flag: str, measure: str, count: dict[str, Any]) -> str:
    if not table:
        return "否：未定位现场HDW结果表，不能通过DF自动出数"
    if count.get("status") not in {"ok"}:
        if flag:
            return f"否：HDW表=public.{table}，HDW_FLAG={flag}未在现场库中定位，需补充字段映射后再校验"
        return f"否：HDW表=public.{table}，未完成现场库记录数统计"
    if flag:
        prefix = "是" if int(count.get("yes", 0) or 0) > 0 else "否"
        return (
            f"{prefix}：HDW表=public.{table}，HDW_FLAG={flag}，98175命中数={count.get('yes', 0)}，"
            f"98176未命中数={count.get('no', 0)}，其他非空异常值数={count.get('other', 0)}，"
            f"总记录数={count.get('total', 0)}，业务时间={count.get('business_time')}"
        )
    prefix = "是" if int(count.get("total", 0) or 0) > 0 else "否"
    return (
        f"{prefix}：HDW表=public.{table}，不涉及FLAG字段，度量字段={measure or '记录数'}，"
        f"记录数={count.get('total', 0)}，业务时间={count.get('business_time')}"
    )


def repair_fields(row_kind: str, has_output: bool, flag: str, comment: str, name: str, manual: bool) -> tuple[str, str, str]:
    if row_kind == "复合指标":
        return "", "", ""
    if has_output:
        return "否", "无需改造", "无"
    if manual:
        return "是", "系统功能", f"增加{name}补录台账维护功能"
    label = (comment or name).replace("标志", "").replace("记录数", "")
    if flag:
        return "是", "系统功能", f"增加{label}标签结构化记录"
    return "是", "系统功能", f"增加{name}结构化采集功能"


def row_context(
    *,
    seq: int,
    code: str,
    name: str,
    row_kind: str,
    parent_name: str,
    record: dict[str, Any] | None,
    table: str,
    flag: str,
    measure: str,
    measure_desc: str,
    count: dict[str, Any],
    source_system: str,
    detail_tables: str,
    ods_status: str,
    hdw_comment: str,
    business_norm: str,
    calc_text: str,
) -> dict[str, Any]:
    manual = code in MANUAL_CODES
    manual_chain = manual or (not table and "补录" in name)
    has_output = count.get("status") == "ok" and (int(count.get("yes", 0) or 0) > 0 if flag else int(count.get("total", 0) or 0) > 0)
    reform_system, reform_type, reform_method = repair_fields(row_kind, has_output, flag, hdw_comment, strip_version(name), manual)
    status = output_status(table, flag, measure, count)
    result_suffix = (
        f"按98175=有效命中、98176=否统计，98175命中数={count.get('yes', 0)}，98176未命中数={count.get('no', 0)}，其他非空异常值数={count.get('other', 0)}。"
        if flag and count.get("status") == "ok"
        else f"按可计算记录数统计，记录数={count.get('total', 0)}。"
        if count.get("status") == "ok"
        else "未形成有效现场库出数结果。"
    )
    if parent_name and row_kind == "原子指标":
        result_suffix += f"对应复合指标：{parent_name}。"
    if manual_chain:
        source_system = "三方数据源"
        detail_tables = "室间质评/实验室间比对补录台账或结构化表单"
        ods_status = "不适用：补录类指标无DF自动抽取ODS链路"
        table_text = "补录类指标，无HDW结果表"
        flag_text = "补录类指标，无HDW_FLAG字段"
        comment_text = "补录类指标：无自动抽取HDW字段"
        status = "否：补录类指标未通过DF专科质控子作业自动出数，需由补录台账或结构化表单维护后复核"
        result_suffix = "补录类指标未生成ADS/DWS/HDW/ODS统计链路，需业务确认补录来源。"
    else:
        table_text = f"public.{table}" if table else "未定位HDW结果表"
        flag_text = flag or ("不涉及FLAG字段" if table else "未定位FLAG字段")
        comment_text = hdw_comment or measure_desc or "需补充HDW字段中文注释"
    business_domain = clean((record or {}).get("business_domain_name")) or PROFESSION
    published_name = clean((record or {}).get("published_indicator_name")) or strip_version(name)
    policy_req = clean((record or {}).get("definition_original")) or f"按{CANVAS_DISPLAY_NAME}指标清单统计{strip_version(name)}"
    policy_exp = clean((record or {}).get("explanation_original")) or "指标清单未提供单独政策说明"
    if manual_chain:
        business_domain = PROFESSION
        published_name = strip_version(name)
        policy_req = f"按{CANVAS_DISPLAY_NAME}指标清单统计{strip_version(name)}"
        policy_exp = "指标清单未提供单独政策说明"
    return {
        "序号": seq,
        "专业": PROFESSION,
        "所属业务域": business_domain,
        "指标编码": code,
        "指标名称": strip_version(name),
        "指标类型": row_kind,
        "发文指标名称": published_name,
        "政策要求": policy_req,
        "政策说明": policy_exp,
        "业务规范": business_norm,
        "业务计算标准": calc_text,
        "统计时间": business_time(table),
        "数据来源系统": source_system,
        "数据来源明细表": detail_tables,
        "依赖的数据字典": dependency_dict_text(code),
        "ODS缺表提示": ods_status,
        "HDW表": table_text,
        "HDW_FLAG字段": flag_text,
        "HDW字段中文注释": comment_text,
        "是否出数": status,
        "校验修复结果": f"已校验：使用{CANVAS_DISPLAY_NAME}画布、{CATALOG_PROFESSION}指标清单、医技检验质控子作业脚本和现场库规则。{result_suffix}",
        "修复建议分类": "无需修复" if has_output else "需业务确认",
        "建议或不建议原因": "现场库存在有效出数，可支撑业务校验。" if has_output else "现场库未形成有效出数，需质控科核对该指标是否应在当前统计期出数，并由业务系统补齐采集或由ETL补齐映射。",
        "是否已修复": "不需要修复：该指标已有有效出数" if has_output else "未修复：该指标未形成有效出数，需业务确认是否应在当前统计期出数",
        "业务系统是否需要改造": reform_system,
        "改造类型": reform_type,
        "改造方式": reform_method,
    }


def build_rows(require_db: bool) -> tuple[list[dict[str, Any]], list[str], dict[str, dict[str, Any]]]:
    configure_base()
    canvas_rows = load_canvas_rows()
    atoms = load_atoms()
    detail_map = load_detail_rows()
    records = load_profession_records()
    df_sources = base.parse_df_sources(base.load_ods_table_comments_cached())
    hdw_comments = base.load_hdw_field_comments()
    counts, errors = load_counts(require_db=require_db)

    rows: list[dict[str, Any]] = []
    seq = 1
    for canvas_row in canvas_rows:
        canvas_code = clean(canvas_row.get("指标id（caliber_code）"))
        canvas_name = clean(canvas_row.get("指标名称（caliber_name）"))
        formula = clean(canvas_row.get("指标计算公式(depend_indicator)"))
        formula_atoms = parse_formula_atoms(formula)
        canvas_record = match_record(records, canvas_name)
        is_composite = len(formula_atoms) > 1
        primary_code = formula_atoms[0] if is_composite else canvas_code
        primary = atoms.get(primary_code, {})
        target = ATOM_TARGETS.get(primary_code, {})
        table = clean(target.get("table"))
        flag = clean(target.get("flag"))
        measure = clean(target.get("measure_field"))
        source_system, detail_tables, ods_status = detail_tables_for(table, df_sources, clean(primary.get("_ods_tables")))
        count = counts.get(primary_code, {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": business_time(table)})
        hdw_comment = hdw_comments.get((table, flag), "") if flag else clean(target.get("measure_description"))
        if is_composite:
            norm_lines: list[str] = []
            for idx, atom_code in enumerate(formula_atoms):
                atom = atoms.get(atom_code, {})
                atom_name = clean(atom.get("指标名称（caliber_name）")) or atom_code
                atom_record = match_record(records, atom_name)
                label = "分子" if idx == 0 else "分母" if idx == 1 else f"原子指标{idx + 1}"
                atom_norm = business_standard_for(atom_record, atom_name)
                norm_lines.append(f"{label}：{atom_norm or '按指标清单统计' + atom_name}")
            business_norm = "\n".join(norm_lines)
            calc_text = calc_text_for(canvas_name, formula_atoms, atoms)
            row_kind = "复合指标"
        else:
            business_norm = business_standard_for(canvas_record, canvas_name)
            calc_text = calc_text_for(canvas_name, formula_atoms, atoms)
            row_kind = "原子指标"
        rows.append(
            row_context(
                seq=seq,
                code=canvas_code,
                name=canvas_name,
                row_kind=row_kind,
                parent_name="",
                record=canvas_record,
                table=table,
                flag=flag,
                measure=measure,
                measure_desc=clean(target.get("measure_description")),
                count=count,
                source_system=source_system,
                detail_tables=detail_tables,
                ods_status=ods_status,
                hdw_comment=hdw_comment,
                business_norm=business_norm,
                calc_text=calc_text,
            )
        )
        seq += 1

        for atom_code in formula_atoms:
            atom = atoms.get(atom_code, {})
            atom_name = clean(atom.get("指标名称（caliber_name）")) or atom_code
            atom_record = match_record(records, atom_name)
            target = ATOM_TARGETS.get(atom_code, {})
            table = clean(target.get("table"))
            flag = clean(target.get("flag"))
            measure = clean(target.get("measure_field"))
            source_system, detail_tables, ods_status = detail_tables_for(table, df_sources, clean(atom.get("_ods_tables")))
            count = counts.get(atom_code, {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": business_time(table)})
            hdw_comment = hdw_comments.get((table, flag), "") if flag else clean(target.get("measure_description"))
            rows.append(
                row_context(
                    seq=seq,
                    code=atom_code,
                    name=atom_name,
                    row_kind="原子指标",
                    parent_name=strip_version(canvas_name),
                    record=atom_record,
                    table=table,
                    flag=flag,
                    measure=measure,
                    measure_desc=clean(target.get("measure_description")),
                    count=count,
                    source_system=source_system,
                    detail_tables=detail_tables,
                    ods_status=ods_status,
                    hdw_comment=hdw_comment,
                    business_norm=business_standard_for(atom_record, atom_name),
                    calc_text=calc_text_for(atom_name, [], atoms),
                )
            )
            seq += 1
    return rows, errors, counts


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--allow-db-missing", action="store_true", help="generate a draft JSON when database access is unavailable")
    args = parser.parse_args()
    rows, errors, counts = build_rows(require_db=not args.allow_db_missing)
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps({"headers": base.HEADERS, "rows": rows, "db_errors": errors}, ensure_ascii=False, indent=2), encoding="utf-8")
    FLAG_COUNTS_JSON.write_text(json.dumps(counts, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"output": str(OUT_JSON), "rows": len(rows), "columns": len(base.HEADERS), "db_errors": errors}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
