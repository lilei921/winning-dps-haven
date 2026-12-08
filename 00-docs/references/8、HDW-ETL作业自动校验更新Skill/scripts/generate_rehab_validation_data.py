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


DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-康复医学专业"
OUT_JSON = ROOT / "tmp" / "rehab_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "rehab_validation_flag_counts.json"
ORIGINAL_RESOLVE_ATOM_TARGET = base.resolve_atom_target
ORIGINAL_PARSE_DF_SOURCES = base.parse_df_sources

REHAB_OUTPUT_TABLES = [
    "rehab_qctag_hrc",
    "rehab_qctag_inp_rpt",
    "bi_his_inbed_daily",
]

DWS_TO_HDW_FLAG = {
    "dws_inp_reh_d": {
        "rhb_disch_dept_flag": ("rehab_qctag_inp_rpt", "rehab_disch_dept_flag"),
        "iv_infusion_flag": ("rehab_qctag_inp_rpt", "iv_infusion_treat_flag"),
        "vte_proph_flag": ("rehab_qctag_inp_rpt", "vte_proph_std_flag"),
        "vte_occur_flag": ("rehab_qctag_inp_rpt", "vte_occur_flag"),
        "stroke_dx_flag": ("rehab_qctag_inp_rpt", "stroke_dx_flag"),
        "erh_stroke_flag": ("rehab_qctag_inp_rpt", "erh_stroke_rehab_flag"),
        "stroke_shoulder_prev_flag": ("rehab_qctag_inp_rpt", "stroke_shoulder_prev_flag"),
        "stroke_shoulder_pain_flag": ("rehab_qctag_inp_rpt", "stroke_shoulder_pain_flag"),
        "tka_op_flag": ("rehab_qctag_inp_rpt", "tka_hip_joint_op_flag"),
        "tka_postop_fn_assess_flag": ("rehab_qctag_inp_rpt", "tka_postop_func_assess_flag"),
        "erh_tka_flag": ("rehab_qctag_inp_rpt", "erh_tka_rehab_flag"),
        "sci_dx_flag": ("rehab_qctag_inp_rpt", "sci_dx_flag"),
        "sci_neuro_assess_flag": ("rehab_qctag_inp_rpt", "sci_neuro_func_assess_flag"),
        "erh_sci_flag": ("rehab_qctag_inp_rpt", "erh_sci_rehab_flag"),
        "sci_uti_flag": ("rehab_qctag_inp_rpt", "sci_uti_infect_flag"),
        "n31_ngb_flag": ("rehab_qctag_inp_rpt", "neuro_bladder_dx_flag"),
        "intermittent_cath_flag": ("rehab_qctag_inp_rpt", "intermittent_cath_impl_flag"),
        "motor_fn_assess_flag": ("rehab_qctag_inp_rpt", "motor_func_assess_flag"),
        "speech_fn_assess_flag": ("rehab_qctag_inp_rpt", "speech_func_assess_flag"),
        "swallow_fn_assess_flag": ("rehab_qctag_inp_rpt", "swallow_func_assess_flag"),
        "adl_improve_flag": ("rehab_qctag_inp_rpt", "adl_improve_flag"),
    },
    "dws_reh_hrc_staff_d": {
        "rhb_dept_staff_flag": ("rehab_qctag_hrc", "rehab_dept_flag"),
        "rehab_physician_flag": ("rehab_qctag_hrc", "is_rehab_doctor"),
        "registered_nurse_flag": ("rehab_qctag_hrc", "is_rehab_nurse"),
        "rehab_therapist_flag": ("rehab_qctag_hrc", "is_rehab_therapist"),
    },
    "dws_inp_bed_service_new_d": {
        "open_bed_flag": ("bi_his_inbed_daily", "bed_open_flag"),
        "rehabilitation_bed_flag": ("bi_his_inbed_daily", "bed_rehab_flag"),
    },
}

ADS_TO_DWS = {
    "ads_inp_reh_d": "dws_inp_reh_d",
    "ads_reh_hrc_staff_d": "dws_reh_hrc_staff_d",
    "ads_inp_bed_service_d": "dws_inp_bed_service_new_d",
}

BASE_OR_SCOPE_FLAGS = {
    "rhb_disch_dept_flag",
    "rhb_dept_staff_flag",
    "open_bed_flag",
    "statistic_flag",
    "stroke_dx_flag",
    "sci_dx_flag",
    "tka_op_flag",
    "n31_ngb_flag",
}


def configure() -> None:
    base.PROFESSION = "康复医学专业"
    base.CANVAS_DIR_NAME = "康复医学专业医疗质量控制指标24_新20260512"
    base.CANVAS_DISPLAY_NAME = "康复医学专业医疗质量控制指标24-新20260512"
    base.CATALOG_ARCHIVE_DIR = "康复医学专业_14"
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = REHAB_OUTPUT_TABLES
    base.parse_df_sources = parse_rehab_df_sources
    base.resolve_atom_target = resolve_rehab_atom_target


def parse_sql_source(path: Path, table_comments: dict[str, str]) -> tuple[str, dict[str, Any]]:
    text = path.read_text(encoding="utf-8", errors="replace")
    target_matches = re.findall(r"INSERT\s+INTO\s+public\.([A-Z0-9_]+)", text, flags=re.IGNORECASE)
    public_targets = [target.lower() for target in target_matches if target.lower() not in {"tmp", "temp"}]
    public_table = public_targets[-1] if public_targets else re.sub(r"_60$", "", path.stem.lower())
    tables = sorted(
        {
            match.group(0).lower()
            for match in re.finditer(r"\bods_[a-zA-Z0-9_]+\.[a-zA-Z_][\w]*\b", text, flags=re.IGNORECASE)
        }
    )
    return public_table, {
        "file": path.name,
        "tables": tables,
        "detail_tables": "；".join(f"{table}({table_comments.get(table, '需补充ODS表中文名')})" for table in tables),
    }


def parse_rehab_df_sources(table_comments: dict[str, str]) -> dict[str, dict[str, Any]]:
    evidence = ORIGINAL_PARSE_DF_SOURCES(table_comments)
    common_files = list((ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest").rglob("BI_HIS_INBED_DAILY_60.sql"))
    if common_files:
        public_table, item = parse_sql_source(common_files[0], table_comments)
        evidence[public_table] = item
    return evidence


def atom_sql(atom_row: dict[str, Any]) -> str:
    for key, value in atom_row.items():
        if "sql" in str(key).lower():
            return base.clean(value)
    return ""


def atom_ads_table(atom_row: dict[str, Any]) -> str:
    match = re.search(r"\bfrom\s+([a-zA-Z_][\w]*)", atom_sql(atom_row), flags=re.IGNORECASE)
    return match.group(1).lower() if match else ""


def sql_condition_flags(atom_row: dict[str, Any]) -> list[str]:
    flags: list[str] = []
    for match in re.finditer(r"\b([a-zA-Z_][\w]*_flag)\s+in\s*\(\s*1\s*\)", atom_sql(atom_row), flags=re.IGNORECASE):
        flag = match.group(1).lower()
        if flag not in flags:
            flags.append(flag)
    return flags


def choose_primary_flag(flags: list[str]) -> str:
    unique_flags: list[str] = []
    for flag in flags:
        if flag and flag not in unique_flags:
            unique_flags.append(flag)
    if not unique_flags:
        return ""
    specific = [flag for flag in unique_flags if flag not in BASE_OR_SCOPE_FLAGS]
    return (specific or unique_flags)[-1]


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


def resolve_rehab_atom_target(
    atom_code: str,
    atom_row: dict[str, Any],
    details: list[dict[str, Any]],
    table_columns: dict[str, set[str]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    del atom_code, indicator_hdw_targets, dws_hdw_tables
    measure = base.clean(atom_row.get("_measure_field")).lower()
    candidates: list[tuple[str, str]] = detail_dws_flags(measure, details) if measure else []

    ads_table = atom_ads_table(atom_row)
    if not candidates:
        dws_table = ADS_TO_DWS.get(ads_table, "")
        candidates = [(dws_table, flag) for flag in sql_condition_flags(atom_row) if dws_table]

    grouped: dict[str, list[str]] = {}
    for dws_table, flag in candidates:
        grouped.setdefault(dws_table, []).append(flag)

    for dws_table, flags in grouped.items():
        flag = choose_primary_flag(flags)
        mapped = DWS_TO_HDW_FLAG.get(dws_table, {}).get(flag)
        if not mapped:
            continue
        table, hdw_field = mapped
        if table in available_public_tables or table in table_columns:
            return {
                "flag": hdw_field,
                "table": table,
                "measure_field": "",
                "measure_description": "",
                "query_kind": "flag",
            }

    fallback = ORIGINAL_RESOLVE_ATOM_TARGET(
        "",
        atom_row,
        details,
        table_columns,
        available_public_tables,
        {},
        {},
    )
    return fallback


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
