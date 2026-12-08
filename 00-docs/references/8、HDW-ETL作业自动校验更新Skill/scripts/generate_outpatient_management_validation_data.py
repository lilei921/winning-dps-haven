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


DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-门诊管理专业"
OUT_JSON = ROOT / "tmp" / "outpatient_management_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "outpatient_management_validation_flag_counts.json"

ORIGINAL_PARSE_DF_SOURCES = base.parse_df_sources
ORIGINAL_SOURCE_SYSTEM_FROM_ODS = base.source_system_from_ods
ORIGINAL_LOAD_ODS_TABLE_COMMENTS = base.load_ods_table_comments
ORIGINAL_BUSINESS_TIME_FOR_TABLE = base.business_time_for_table

OUTPUT_TABLES = [
    "outp_qctag_enc",
    "outp_qctag_shift_rec",
    "outp_qctag_chemo_rec",
    "crv_qctag_rpt",
    "medtech_lis_qctag_sample",
    "outp_qctag_oper_rec",
    "outp_qctag_ae_rpt",
]

ATOM_TARGET_OVERRIDES = {
    "HSI03032837_1": ("outp_qctag_enc", "emr_record_flag", "", ""),
    "HSI03032838_1": ("outp_qctag_enc", "", "encounter_id", "门诊就诊记录数"),
    "HSI03032839_1": ("outp_qctag_enc", "std_dx_flag", "", ""),
    "HSI03032840_1": ("outp_qctag_shift_rec", "ontime_flag", "", ""),
    "HSI03032841_1": ("outp_qctag_shift_rec", "actual_visit_flag", "", ""),
    "HSI03032842_1": ("outp_qctag_shift_rec", "stop_flag", "", ""),
    "HSI03032843_1": ("outp_qctag_shift_rec", "scheduled_flag", "", ""),
    "HSI03032844_1": ("outp_qctag_chemo_rec", "chemo_cmp_flag", "", ""),
    "HSI03032845_1": ("outp_qctag_chemo_rec", "chemo_flag", "", ""),
    "HSI03032846_1": ("outp_qctag_chemo_rec", "chemo_sae_flag", "", ""),
    "HSI03032847_1": ("outp_qctag_chemo_rec", "iv_adr_flag", "", ""),
    "HSI03032848_1": ("outp_qctag_chemo_rec", "iv_treatment_flag", "", ""),
    "HSI03032849_1": ("crv_qctag_rpt", "notify_30min_flag", "", ""),
    "HSI03032850_1": ("crv_qctag_rpt", "op_critical_flag", "", ""),
    "HSI03032851_1": ("medtech_lis_qctag_sample", "spec_error_flag", "", ""),
    "HSI03032852_1": ("medtech_lis_qctag_sample", "iv_spec_collect_flag", "", ""),
    "HSI03032853_1": ("outp_qctag_oper_rec", "oper_cmpl_flag", "", ""),
    "HSI03032854_1": ("outp_qctag_oper_rec", "", "encounter_id", "门诊手术记录数"),
    "HSI03032855_1": ("outp_qctag_ae_rpt", "outp_flag", "", ""),
}

MEASURE_FIELDS = {
    "HSI03032837_1": "emr_vis_cnt",
    "HSI03032838_1": "vis_cnt",
    "HSI03032839_1": "std_dx_vis_cnt",
    "HSI03032840_1": "ontime_sch_cnt",
    "HSI03032841_1": "sch_cnt",
    "HSI03032842_1": "stop_sch_cnt",
    "HSI03032843_1": "plan_sch_cnt",
    "HSI03032844_1": "chemo_cmp_vis_cnt",
    "HSI03032845_1": "chemo_vis_cnt",
    "HSI03032846_1": "chemo_sae_vis_cnt",
    "HSI03032847_1": "chemo_iv_ae_vis_cnt",
    "HSI03032848_1": "chemo_iv_vis_cnt",
    "HSI03032849_1": "crv_30min_cnt",
    "HSI03032850_1": "crv_cnt",
    "HSI03032851_1": "specimen_error_flag",
    "HSI03032852_1": "iv_collection_flag",
    "HSI03032853_1": "outp_surgery_comp_cnt",
    "HSI03032854_1": "outp_surgery_cnt",
    "HSI03032855_1": "outp_ae_case_cnt",
}

EXTRA_ODS_COMMENTS = {
    "ods_wn_lis.dv_qt_sample_list": "检验样本信息表",
}


def configure() -> None:
    base.PROFESSION = "门诊管理专业"
    base.CANVAS_DIR_NAME = "门诊管理医疗质量控制指标24_2025版_skills"
    base.CANVAS_DISPLAY_NAME = "门诊管理医疗质量控制指标24（2025年版）-skills"
    base.CATALOG_ARCHIVE_DIR = "门诊管理_21"
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = OUTPUT_TABLES
    base.SHARED_MEASURE_TARGETS["outp_visit_count"] = {
        "measure_field": "encounter_id",
        "description": "门诊就诊记录数",
    }
    base.load_canvas_data = load_outpatient_canvas_data
    base.parse_df_sources = parse_outpatient_df_sources
    base.source_system_from_ods = outpatient_source_system_from_ods
    base.load_ods_table_comments = load_outpatient_ods_table_comments
    base.resolve_atom_target = resolve_outpatient_atom_target
    base.business_time_for_table = outpatient_business_time_for_table


def load_outpatient_canvas_data() -> tuple[list[dict[str, Any]], dict[str, dict[str, Any]], dict[str, list[str]]]:
    canvas_dir = base.BI_ROOT / "canvas-indicator-statistics" / "output" / base.CANVAS_DIR_NAME
    dep_dir = base.BI_ROOT / "indicator-dependency-generator" / "output" / base.CANVAS_DIR_NAME
    canvas_rows = base.read_json(canvas_dir / "画布指标清单.json")
    summary_rows = base.read_json(dep_dir / "原子指标四层依赖表清单.json")

    atoms: dict[str, dict[str, Any]] = {}
    for row in summary_rows:
        code = base.clean(row.get("指标id"))
        if not code:
            continue
        atoms[code] = {
            "指标id（caliber_code）": code,
            "指标名称（caliber_name）": base.clean(row.get("指标名称")),
            "指标计算公式(depend_indicator)": "",
            "_measure_method": "sum",
            "_measure_field": MEASURE_FIELDS.get(code, ""),
        }

    expansion_map: dict[str, list[str]] = defaultdict(list)
    for row in canvas_rows:
        code = base.clean(row.get("指标id（caliber_code）"))
        formula = base.clean(row.get("指标计算公式(depend_indicator)"))
        for atom_code in base.parse_formula_atoms(formula):
            expansion_map[code].append(atom_code)
    return canvas_rows, atoms, dict(expansion_map)


def parse_outpatient_df_sources(table_comments: dict[str, str]) -> dict[str, dict[str, Any]]:
    evidence = ORIGINAL_PARSE_DF_SOURCES(table_comments)
    invalid_suffixes = (".schema", ".exam_")
    for item in evidence.values():
        tables = [
            table
            for table in item.get("tables", [])
            if not any(table.endswith(suffix) for suffix in invalid_suffixes)
        ]
        item["tables"] = tables
        item["detail_tables"] = "；".join(
            f"{table}({table_comments.get(table, '需补充ODS表中文名')})" for table in tables
        )
    return evidence


def load_outpatient_ods_table_comments() -> dict[str, str]:
    comments = ORIGINAL_LOAD_ODS_TABLE_COMMENTS()
    comments.update(EXTRA_ODS_COMMENTS)
    return comments


def outpatient_source_system_from_ods(tables: list[str]) -> str:
    systems: list[str] = []
    if any(table.startswith("ods_blsj.") for table in tables):
        systems.append("不良事件上报系统")
    base_system = ORIGINAL_SOURCE_SYSTEM_FROM_ODS(tables)
    if not base_system.startswith("需从实际"):
        systems.extend(base_system.split("；"))
    return base.join_unique(systems) if systems else base_system


def outpatient_business_time_for_table(table: str) -> str:
    mapping = {
        "outp_qctag_enc": "就诊时间",
        "outp_qctag_shift_rec": "出诊日期",
        "outp_qctag_chemo_rec": "化疗就诊时间",
        "crv_qctag_rpt": "危急值报告时间",
        "medtech_lis_qctag_sample": "采血时间",
        "outp_qctag_oper_rec": "手术时间",
        "outp_qctag_ae_rpt": "不良事件发生时间",
    }
    return mapping.get(table, ORIGINAL_BUSINESS_TIME_FOR_TABLE(table))


def resolve_outpatient_atom_target(
    atom_code: str,
    atom_row: dict[str, Any],
    details: list[dict[str, Any]],
    table_columns: dict[str, set[str]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    table, flag, measure_field, measure_description = ATOM_TARGET_OVERRIDES.get(atom_code, ("", "", "", ""))
    if table:
        return {
            "table": table,
            "flag": flag,
            "measure_field": measure_field,
            "measure_description": measure_description,
            "query_kind": "flag" if flag else "record_count",
        }
    return {
        "table": "",
        "flag": "",
        "measure_field": "",
        "measure_description": "",
        "query_kind": "",
    }


def normalize_rows(rows: list[dict[str, Any]]) -> None:
    for row in rows:
        if base.clean(row.get("指标编码")) in ATOM_TARGET_OVERRIDES:
            row["指标类型"] = "原子指标"
        detail = base.clean(row.get("数据来源明细表"))
        if "ods_wn_lis.dv_qt_sample_list(需补充ODS表中文名)" in detail:
            row["数据来源明细表"] = detail.replace(
                "ods_wn_lis.dv_qt_sample_list(需补充ODS表中文名)",
                "ods_wn_lis.dv_qt_sample_list(检验样本信息表)",
            )
        if base.clean(row.get("指标类型")) == "复合指标":
            row["业务系统是否需要改造"] = ""
            row["改造类型"] = ""
            row["改造方式"] = ""


def main() -> None:
    configure()
    parser = argparse.ArgumentParser()
    parser.add_argument("--allow-db-missing", action="store_true", help="generate a draft JSON when database access is unavailable")
    args = parser.parse_args()
    rows, errors, flag_counts = base.build_rows(require_db=not args.allow_db_missing)
    normalize_rows(rows)
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps({"headers": base.HEADERS, "rows": rows, "db_errors": errors}, ensure_ascii=False, indent=2), encoding="utf-8")
    FLAG_COUNTS_JSON.write_text(json.dumps(flag_counts, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"output": str(OUT_JSON), "rows": len(rows), "columns": len(base.HEADERS), "db_errors": errors}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
