#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from scripts import generate_case_record_validation_data as base


DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-医疗质量安全核心制度"
OUT_JSON = ROOT / "tmp" / "resource_config_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "resource_config_validation_flag_counts.json"

ORIGINAL_SOURCE_EVIDENCE_FOR_TABLES = base.source_evidence_for_tables
ORIGINAL_BUSINESS_TIME_FOR_TABLE = base.business_time_for_table

RESOURCE_OUTPUT_TABLES = [
    "hrp_empl",
    "bi_his_inbed_daily",
    "dict_surg_room",
    "dict_hospital",
    "fin_qctag_cost_acct",
    "ssr_qctag_proj_trans",
    "oper_exec_qctag_rpt",
    "inp_qctag_encounter",
]

THIRD_PARTY_SOURCE_META = {
    "hrp_empl": ("人力资源管理系统", "三方业务源：职工信息表"),
    "dict_surg_room": ("手麻/手术管理系统", "三方业务源：手术间字典"),
    "oper_exec_qctag_rpt": ("手麻/手术管理系统", "三方业务源：手术执行统计记录"),
    "dict_hospital": ("医院组织机构基础数据", "三方业务源：医院字典"),
    "fin_qctag_cost_acct": ("财务成本核算系统", "三方业务源：成本核算事实表"),
    "ssr_qctag_proj_trans": ("科研成果转化管理系统", "三方业务源：科技成果转化合同事实表"),
}

DWS_FIELD_TO_HDW_TARGET = {
    "open_bed_flag": ("bi_his_inbed_daily", "bed_open_flag"),
    "intensive_medicine_bed_flag": ("bi_his_inbed_daily", "bed_icu_flag"),
    "tcm_bed_flag": ("bi_his_inbed_daily", "bed_tcm_flag"),
    "rehabilitation_bed_flag": ("bi_his_inbed_daily", "bed_rehab_flag"),
    "infectious_diseases_bed_flag": ("bi_his_inbed_daily", "bed_infect_flag"),
    "convert_infect_disease_bed_flag": ("bi_his_inbed_daily", "bed_infect_conv_flag"),
    "open_surg_room_flag": ("dict_surg_room", "or_enable_flag"),
    "general_anes_flag": ("oper_exec_qctag_rpt", "general_anes_flag"),
    "dept_anesthesiology_doctor_flag": ("hrp_empl", "anes_doc_flag"),
    "emergency_fixation_doctor_flag": ("hrp_empl", "emergency_staff_flag"),
    "emergency_fixation_nurse_flag": ("hrp_empl", "emergency_staff_flag"),
}

ADS_TABLE_TO_RECORD_TARGET = {
    "ads_hrp_empl_d": ("hrp_empl", "empl_id", "职工代码"),
    "ads_inp_bed_service_d": ("bi_his_inbed_daily", "bed_service_id", "床位服务标识"),
    "ads_oper_surg_room_d": ("dict_surg_room", "surg_room_id", "手术间ID"),
    "ads_oper_exec_proc_d": ("oper_exec_qctag_rpt", "oper_exec_qctag_rpt_id", "手术报告质量管理标签ID"),
}


def configure() -> None:
    base.PROFESSION = "资源配置与运行"
    base.CANVAS_DIR_NAME = "部分科室资源配置3_2025版_skills"
    base.CANVAS_DISPLAY_NAME = "部分科室资源配置3（2025年版）-skills"
    base.CATALOG_ARCHIVE_DIR = "资源配置与运行_00"
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = RESOURCE_OUTPUT_TABLES
    base.resolve_atom_target = resolve_resource_atom_target
    base.source_evidence_for_tables = resource_source_evidence_for_tables
    base.business_time_for_table = resource_business_time_for_table


def atom_sql(atom_row: dict[str, Any]) -> str:
    for key, value in atom_row.items():
        if "sql" in str(key).lower():
            return base.clean(value)
    return ""


def atom_ads_table(atom_row: dict[str, Any]) -> str:
    match = re.search(r"\bfrom\s+([a-zA-Z_][\w]*)", atom_sql(atom_row), flags=re.IGNORECASE)
    return match.group(1).lower() if match else ""


def detail_dws_fields(details: list[dict[str, Any]]) -> list[str]:
    fields: list[str] = []
    for row in details:
        source_layer = base.clean(row.get("来源层级")).upper()
        source_field = base.clean(row.get("来源字段")).lower()
        if source_layer == "DWS" and source_field and source_field not in fields:
            fields.append(source_field)
    return fields


def resolve_resource_atom_target(
    atom_code: str,
    atom_row: dict[str, Any],
    details: list[dict[str, Any]],
    table_columns: dict[str, set[str]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    for field in detail_dws_fields(details):
        mapped = DWS_FIELD_TO_HDW_TARGET.get(field)
        if mapped:
            table, hdw_field = mapped
            return {
                "table": table,
                "flag": hdw_field,
                "measure_field": "",
                "measure_description": "",
                "query_kind": "flag",
            }

    ads_table = atom_ads_table(atom_row)
    record_target = ADS_TABLE_TO_RECORD_TARGET.get(ads_table)
    if record_target:
        table, measure_field, description = record_target
        return {
            "table": table,
            "flag": "",
            "measure_field": measure_field,
            "measure_description": description,
            "query_kind": "record_count",
        }

    return {"table": "", "flag": "", "measure_field": "", "measure_description": "", "query_kind": ""}


def resource_source_evidence_for_tables(
    hdw_tables: list[str],
    df_sources: dict[str, dict[str, Any]],
    fallback_ods_tables: list[str] | None = None,
) -> tuple[str, str, str]:
    tables = [base.clean(table).lower() for table in hdw_tables if base.clean(table)]
    if any(table == "inp_qctag_encounter" for table in tables):
        return ORIGINAL_SOURCE_EVIDENCE_FOR_TABLES(["inp_qctag_encounter"], df_sources, fallback_ods_tables)

    systems: list[str] = []
    details: list[str] = []
    for table in tables:
        meta = THIRD_PARTY_SOURCE_META.get(table)
        if not meta:
            continue
        system, detail = meta
        if system not in systems:
            systems.append(system)
        if detail not in details:
            details.append(detail)
    if systems or details:
        return base.join_unique(systems), base.join_unique(details), "BI-skills DWS统计链路解析为三方业务源"

    return ORIGINAL_SOURCE_EVIDENCE_FOR_TABLES(hdw_tables, df_sources, fallback_ods_tables)


def resource_business_time_for_table(table: str) -> str:
    mapping = {
        "hrp_empl": "统计日期",
        "bi_his_inbed_daily": "床位统计日期",
        "dict_surg_room": "统计日期",
        "dict_hospital": "统计日期",
        "fin_qctag_cost_acct": "会计期间",
        "ssr_qctag_proj_trans": "合同日期",
        "oper_exec_qctag_rpt": "手术开始时间",
        "inp_qctag_encounter": "出院时间",
    }
    return mapping.get(table, ORIGINAL_BUSINESS_TIME_FOR_TABLE(table))


def normalize_resource_rows(rows: list[dict[str, Any]]) -> None:
    for row in rows:
        detail = base.clean(row.get("数据来源明细表"))
        if detail.startswith("三方业务源："):
            row["ODS缺表提示"] = "不适用：该指标来源为三方业务数据源，按 DWS 统计链路使用对应 HDW 业务表，不套用 INP_QCTAG_ENCOUNTER 的 ODS 来源。"
        if "未单独发文命名" in base.clean(row.get("发文指标名称")):
            row["发文指标名称"] = ""
        if base.clean(row.get("依赖的数据字典")):
            row["依赖的数据字典"] = "标准术语字典"


def main() -> None:
    configure()
    parser = argparse.ArgumentParser()
    parser.add_argument("--allow-db-missing", action="store_true", help="generate a draft JSON when database access is unavailable")
    args = parser.parse_args()
    rows, errors, flag_counts = base.build_rows(require_db=not args.allow_db_missing)
    normalize_resource_rows(rows)
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps({"headers": base.HEADERS, "rows": rows, "db_errors": errors}, ensure_ascii=False, indent=2), encoding="utf-8")
    FLAG_COUNTS_JSON.write_text(json.dumps(flag_counts, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"output": str(OUT_JSON), "rows": len(rows), "columns": len(base.HEADERS), "db_errors": errors}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
