#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from scripts import generate_case_record_validation_data as base


DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-重症医学专业"
OUT_JSON = ROOT / "tmp" / "critical_care_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "critical_care_validation_flag_counts.json"

ORIGINAL_BUSINESS_TIME_FOR_TABLE = base.business_time_for_table
ORIGINAL_SOURCE_SYSTEM_FROM_ODS = base.source_system_from_ods
ORIGINAL_LOAD_CANVAS_DATA = base.load_canvas_data

OUTPUT_TABLES = [
    "icu_qctag_adm",
    "icu_qctag_cath",
    "icu_qctag_hrc",
    "icu_qctag_trans",
    "icu_qctag_vent",
    "bi_his_inbed_daily",
]

ATOM_TARGET_OVERRIDES = {
    "HSI03032478_1": ("icu_qctag_adm", "analgesia_assess_flag", "", ""),
    "HSI03032475_1": ("icu_qctag_adm", "", "encounter_id", "ICU患者记录数"),
    "HSI03032482_1": ("icu_qctag_vent", "unplanned_extub_flag", "", ""),
    "HSI03032483_1": ("icu_qctag_vent", "", "encounter_id", "气管插管拔管记录数"),
    "HSI03032487_1": ("icu_qctag_trans", "return_48h_flag", "", ""),
    "HSI03032489_1": ("icu_qctag_trans", "trans_flag", "", ""),
    "HSI03032460_1": ("bi_his_inbed_daily", "", "occupancy_qty", "ICU住院患者实际占用床日数"),
    "HSI03032461_1": ("bi_his_inbed_daily", "bed_open_flag", "", ""),
    "HSI03032462_1": ("icu_qctag_hrc", "is_icu_doctor", "", ""),
    "HSI03032463_1": ("bi_his_inbed_daily", "bed_open_flag", "", ""),
    "HSI03032464_1": ("icu_qctag_hrc", "is_icu_nurse", "", ""),
    "HSI03032465_1": ("icu_qctag_adm", "apache_ii_score_gt15_flag", "", ""),
    "HSI03032466_1": ("icu_qctag_adm", "valid_flag", "", ""),
    "HSI03032467_1": ("icu_qctag_adm", "bundle_ss_flag", "", ""),
    "HSI03032468_1": ("icu_qctag_adm", "sepsis_flag", "", ""),
    "HSI03032469_1": ("icu_qctag_adm", "bundle_1h_ss_flag", "", ""),
    "HSI03032470_1": ("icu_qctag_adm", "bundle_3h_ss_flag", "", ""),
    "HSI03032471_1": ("icu_qctag_adm", "bundle_6h_ss_flag", "", ""),
    "HSI03032472_1": ("icu_qctag_adm", "pre_antibact_speci_test_flag", "", ""),
    "HSI03032473_1": ("icu_qctag_adm", "antibact_treat_flag", "", ""),
    "HSI03032474_1": ("icu_qctag_adm", "icu_dvt_pt_flag", "", ""),
    "HSI03032479_1": ("icu_qctag_adm", "sedative_assess_flag", "", ""),
    "HSI03032481_1": ("icu_qctag_adm", "", "apache_ii_score", "ICU患者死亡风险评分依据"),
    "HSI03032484_1": ("icu_qctag_vent", "reintub_48h_flag", "", ""),
    "HSI03032494_1": ("icu_qctag_adm", "abi_assess_flag", "", ""),
    "HSI03032495_1": ("icu_qctag_adm", "abi_flag", "", ""),
    "HSI03032496_1": ("icu_qctag_adm", "icu_en_in48h_flag", "", ""),
    "HSI03032497_1": ("icu_qctag_adm", "icu_entry_out48h_flag", "", ""),
    "HSI03032476_1": ("icu_qctag_adm", "ards_prone_flag", "", ""),
    "HSI03032477_1": ("icu_qctag_adm", "ms_ards_pt_flag", "", ""),
    "HSI03032480_1": ("icu_qctag_adm", "dead_flag", "", ""),
    "HSI03032485_1": ("icu_qctag_trans", "unplanned_icu_flag", "", ""),
    "HSI03032486_1": ("icu_qctag_trans", "is_surgery_trans", "", ""),
    "HSI03032490_1": ("icu_qctag_vent", "vap_flag", "", ""),
    "HSI03032491_1": ("icu_qctag_vent", "", "vent_days", "ICU患者有创呼吸机累计使用天数"),
    "HSI03032492_1": ("icu_qctag_cath", "crbsi_flag", "", ""),
    "HSI03032493_1": ("icu_qctag_cath", "", "bld_cath_days", "ICU患者血管导管累计使用天数"),
}


def configure() -> None:
    base.PROFESSION = "重症医学"
    base.CANVAS_DIR_NAME = "重症医学专业医疗质量控制指标20_2024版_2605.08新"
    base.CANVAS_DISPLAY_NAME = "重症医学专业医疗质量控制指标20（2024年版）2605.08新"
    base.CATALOG_ARCHIVE_DIR = "重症医学_03"
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = OUTPUT_TABLES
    base.resolve_atom_target = resolve_critical_care_atom_target
    base.business_time_for_table = critical_care_business_time_for_table
    base.source_system_from_ods = critical_care_source_system_from_ods
    base.load_canvas_data = load_critical_care_canvas_data


def load_critical_care_canvas_data() -> tuple[list[dict[str, Any]], dict[str, dict[str, Any]], dict[str, list[str]]]:
    canvas_rows, atoms, expansion_map = ORIGINAL_LOAD_CANVAS_DATA()
    formula_key = "指标计算公式(depend_indicator)"
    code_key = "指标id（caliber_code）"
    for row in canvas_rows:
        code = base.clean(row.get(code_key))
        formula_atoms = base.parse_formula_atoms(base.clean(row.get(formula_key)))
        if formula_atoms and any(atom_code not in atoms for atom_code in formula_atoms):
            expanded = expansion_map.get(code, [])
            if expanded:
                row[formula_key] = "/".join(expanded)
    return canvas_rows, atoms, expansion_map


def resolve_critical_care_atom_target(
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
    return base.resolve_atom_target(
        atom_code,
        atom_row,
        details,
        table_columns,
        available_public_tables,
        indicator_hdw_targets,
        dws_hdw_tables,
    )


def critical_care_business_time_for_table(table: str) -> str:
    mapping = {
        "icu_qctag_adm": "入ICU时间",
        "icu_qctag_cath": "导管记录时间",
        "icu_qctag_hrc": "统计日期",
        "icu_qctag_trans": "ICU转科时间",
        "icu_qctag_vent": "呼吸机使用时间",
        "bi_his_inbed_daily": "床位统计日期",
    }
    return mapping.get(table, ORIGINAL_BUSINESS_TIME_FOR_TABLE(table))


def critical_care_source_system_from_ods(tables: list[str]) -> str:
    systems: list[str] = []
    if any(table.startswith("ods_wn_icu.") for table in tables):
        systems.append("卫宁ICU系统")
    base_system = ORIGINAL_SOURCE_SYSTEM_FROM_ODS(tables)
    if not base_system.startswith("需从实际"):
        systems.extend(base_system.split("；"))
    return base.join_unique(systems) if systems else base_system


def normalize_rows(rows: list[dict[str, Any]]) -> None:
    for row in rows:
        if base.clean(row.get("指标编码")) in ATOM_TARGET_OVERRIDES:
            row["指标类型"] = "原子指标"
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
