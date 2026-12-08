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


DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-健康体检与管理专业"
OUT_JSON = ROOT / "tmp" / "health_exam_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "health_exam_validation_flag_counts.json"

ORIGINAL_RESOLVE_ATOM_TARGET = base.resolve_atom_target
ORIGINAL_SOURCE_SYSTEM_FROM_ODS = base.source_system_from_ods
ORIGINAL_LOAD_CANVAS_DATA = base.load_canvas_data
ORIGINAL_BUSINESS_TIME_FOR_TABLE = base.business_time_for_table

HEALTH_EXAM_OUTPUT_TABLES = [
    "pe_qctag_encounter",
    "pe_qctag_report",
    "pe_qctag_rpt_ris",
    "pe_qctag_hrc",
]

DWS_TO_HDW_FLAG = {
    "dws_pe_report_d": {
        "report_issued_flag": ("pe_qctag_report", "report_deliver_flag"),
        "highdoc_sign_flag": ("pe_qctag_report", "highdoc_sign_flag"),
    },
    "dws_pe_encounter_d": {
        "questionnaire_complete_flag": ("pe_qctag_encounter", "questionnaire_complete_flag"),
        "stool_test_flag": ("pe_qctag_encounter", "stool_test_flag"),
        "stool_specimen_flag": ("pe_qctag_encounter", "stool_specimen_flag"),
        "high_risk_abnormal_flag": ("pe_qctag_encounter", "high_risk_abnormal_flag"),
        "high_risk_abnormal_notice_flag": ("pe_qctag_encounter", "high_risk_abnormal_notice_flag"),
        "important_abnormal_flag": ("pe_qctag_encounter", "important_abnormal_flag"),
        "followup_flag": ("pe_qctag_encounter", "followup_flag"),
    },
    "dws_pe_miis_d": {
        "ultrasound_exam_flag": ("pe_qctag_rpt_ris", "ultrasound_exam_flag"),
    },
}

ATOM_TARGET_OVERRIDES = {
    "HSI03032321_1": {
        "table": "pe_qctag_encounter",
        "flag": "pe_count_flag",
        "measure_field": "",
        "measure_description": "",
        "query_kind": "flag",
    },
    "HSI03032325_1": {
        "table": "pe_qctag_report",
        "flag": "",
        "measure_field": "pe_completion_days",
        "measure_description": "报告完成天数",
        "query_kind": "record_count",
    },
    "HSI03032335_1": {
        "table": "pe_qctag_hrc",
        "flag": "",
        "measure_field": "work_days",
        "measure_description": "统计区间工作天数",
        "query_kind": "record_count",
    },
    "HSI03031515_1": {
        "table": "pe_qctag_hrc",
        "flag": "ultrasound_doctor_flag",
        "measure_field": "",
        "measure_description": "",
        "query_kind": "flag",
    },
    "HSI03012540_2": {
        "table": "pe_qctag_hrc",
        "flag": "",
        "measure_field": "work_days",
        "measure_description": "统计区间工作天数",
        "query_kind": "record_count",
    },
}

BASE_OR_SCOPE_FLAGS = {
    "report_issued_flag",
    "stool_test_flag",
    "high_risk_abnormal_flag",
    "important_abnormal_flag",
}


def configure() -> None:
    base.PROFESSION = "健康体检与管理"
    base.CANVAS_DIR_NAME = "健康体检与管理专业医疗质量控制指标17_2025版_2605.08新"
    base.CANVAS_DISPLAY_NAME = "健康体检与管理专业医疗质量控制指标17（2025年版）2605.08新"
    base.CATALOG_ARCHIVE_DIR = "健康体检与管理_30"
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = HEALTH_EXAM_OUTPUT_TABLES
    base.load_canvas_data = load_health_exam_canvas_data
    base.business_time_for_table = health_exam_business_time_for_table
    base.resolve_atom_target = resolve_health_exam_atom_target
    base.source_system_from_ods = health_exam_source_system_from_ods


def load_health_exam_canvas_data() -> tuple[list[dict[str, Any]], dict[str, dict[str, Any]], dict[str, list[str]]]:
    canvas_rows, atoms, expansion_map = ORIGINAL_LOAD_CANVAS_DATA()
    if "HSI03032335_1" not in atoms:
        atoms["HSI03032335_1"] = {
            "指标id（caliber_code）": "HSI03032335_1",
            "指标名称（caliber_name）": "超声医师实际工作人日数",
            "指标计算公式(depend_indicator)": "HSI03031515_1*HSI03012540_2",
            "_measure_method": "count",
            "_measure_field": "work_days",
        }
    return canvas_rows, atoms, expansion_map


def health_exam_business_time_for_table(table: str) -> str:
    mapping = {
        "pe_qctag_encounter": "体检登记日期时间",
        "pe_qctag_report": "报告发放时间",
        "pe_qctag_rpt_ris": "检查完成时间",
        "pe_qctag_hrc": "报告统计日期",
    }
    return mapping.get(table, ORIGINAL_BUSINESS_TIME_FOR_TABLE(table))


def atom_sql(atom_row: dict[str, Any]) -> str:
    for key, value in atom_row.items():
        if "sql" in str(key).lower():
            return base.clean(value)
    return ""


def atom_ads_table(atom_row: dict[str, Any]) -> str:
    match = re.search(r"\bfrom\s+([a-zA-Z_][\w]*)", atom_sql(atom_row), flags=re.IGNORECASE)
    return match.group(1).lower() if match else ""


def detail_dws_flags(measure: str, details: list[dict[str, Any]]) -> list[tuple[str, str]]:
    rows: list[tuple[str, str]] = []
    for row in details:
        target_field = base.clean(row.get("目标字段")).lower()
        source_layer = base.clean(row.get("来源层级")).upper()
        source_table = base.clean(row.get("来源表")).lower()
        source_field = base.clean(row.get("来源字段")).lower()
        if target_field == measure and source_layer == "DWS" and source_field.endswith("_flag"):
            rows.append((source_table, source_field))
    return rows


def choose_primary_flag(flags: list[str]) -> str:
    unique_flags: list[str] = []
    for flag in flags:
        if flag and flag not in unique_flags:
            unique_flags.append(flag)
    if not unique_flags:
        return ""
    specific = [flag for flag in unique_flags if flag not in BASE_OR_SCOPE_FLAGS]
    return (specific or unique_flags)[-1]


def resolve_health_exam_atom_target(
    atom_code: str,
    atom_row: dict[str, Any],
    details: list[dict[str, Any]],
    table_columns: dict[str, set[str]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    if atom_code in ATOM_TARGET_OVERRIDES:
        return ATOM_TARGET_OVERRIDES[atom_code]

    measure = base.clean(atom_row.get("_measure_field")).lower()
    candidates = detail_dws_flags(measure, details) if measure else []
    grouped: dict[str, list[str]] = {}
    for dws_table, flag in candidates:
        grouped.setdefault(dws_table, []).append(flag)

    for dws_table, flags in grouped.items():
        flag = choose_primary_flag(flags)
        mapped = DWS_TO_HDW_FLAG.get(dws_table, {}).get(flag)
        if not mapped:
            continue
        table, hdw_field = mapped
        if table in table_columns or table in available_public_tables or table in HEALTH_EXAM_OUTPUT_TABLES:
            return {
                "table": table,
                "flag": hdw_field,
                "measure_field": "",
                "measure_description": "",
                "query_kind": "flag",
            }

    ads_table = atom_ads_table(atom_row)
    if ads_table == "ads_pe_miis_d":
        return {
            "table": "pe_qctag_rpt_ris",
            "flag": "ultrasound_exam_flag",
            "measure_field": "",
            "measure_description": "",
            "query_kind": "flag",
        }

    return ORIGINAL_RESOLVE_ATOM_TARGET(
        atom_code,
        atom_row,
        details,
        table_columns,
        available_public_tables,
        indicator_hdw_targets,
        dws_hdw_tables,
    )


def health_exam_source_system_from_ods(tables: list[str]) -> str:
    systems: list[str] = []
    if any(table.startswith("ods_win60.pe_") for table in tables):
        systems.append("WiNEX体检中心")
    if any(table.startswith("ods_win60.") and not table.startswith("ods_win60.pe_") for table in tables):
        systems.append("卫宁WIN60医院信息系统")
    if any(table.startswith("ods_wn_sm.") for table in tables):
        systems.append("卫宁手麻系统")
    return base.join_unique(systems) if systems else ORIGINAL_SOURCE_SYSTEM_FROM_ODS(tables)


def main() -> None:
    configure()
    parser = argparse.ArgumentParser()
    parser.add_argument("--allow-db-missing", action="store_true", help="generate a draft JSON when database access is unavailable")
    args = parser.parse_args()
    rows, errors, flag_counts = base.build_rows(require_db=not args.allow_db_missing)
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps({"headers": base.HEADERS, "rows": rows, "db_errors": errors}, ensure_ascii=False, indent=2), encoding="utf-8")
    FLAG_COUNTS_JSON.write_text(json.dumps(flag_counts, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"output": str(OUT_JSON), "rows": len(rows), "columns": len(base.HEADERS), "db_errors": errors}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
