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


DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-心血管系统疾病专业"
OUT_JSON = ROOT / "tmp" / "cardiovascular_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "cardiovascular_validation_flag_counts.json"

ORIGINAL_LOAD_CANVAS_DATA = base.load_canvas_data
ORIGINAL_RESOLVE_ATOM_TARGET = base.resolve_atom_target
ORIGINAL_BUSINESS_TIME_FOR_TABLE = base.business_time_for_table

OUTPUT_TABLES = [
    "cvd_qctag_inp_stemi",
    "cvd_qctag_inp_af",
    "cvd_qctag_inp_hf",
    "cvd_qctag_inp_htn",
    "cvd_qctag_inp_cabg",
    "cvd_qctag_inp_avs",
    "cvd_qctag_inp_mvs",
    "cvd_qctag_inp_evar",
    "cvd_qctag_inp_pci",
    "cvd_qctag_inp_chd",
    "cvd_qctag_inp_ara",
]

LAYER_TABLE_TO_HDW = {
    "dws_inp_car_stemi_d": "cvd_qctag_inp_stemi",
    "ads_car_stemi_d": "cvd_qctag_inp_stemi",
    "ads_inp_car_stemi_d": "cvd_qctag_inp_stemi",
    "dws_inp_car_af_d": "cvd_qctag_inp_af",
    "ads_car_af_d": "cvd_qctag_inp_af",
    "ads_inp_car_af_d": "cvd_qctag_inp_af",
    "dws_inp_car_hf_d": "cvd_qctag_inp_hf",
    "ads_car_hf_d": "cvd_qctag_inp_hf",
    "ads_inp_car_hf_d": "cvd_qctag_inp_hf",
    "dws_inp_car_htn_d": "cvd_qctag_inp_htn",
    "ads_car_htn_d": "cvd_qctag_inp_htn",
    "ads_inp_car_htn_d": "cvd_qctag_inp_htn",
    "dws_inp_car_cabg_d": "cvd_qctag_inp_cabg",
    "ads_car_cabg_d": "cvd_qctag_inp_cabg",
    "ads_inp_car_cabg_d": "cvd_qctag_inp_cabg",
    "dws_inp_car_avs_d": "cvd_qctag_inp_avs",
    "ads_car_avs_d": "cvd_qctag_inp_avs",
    "ads_inp_car_avs_d": "cvd_qctag_inp_avs",
    "dws_inp_car_mvs_d": "cvd_qctag_inp_mvs",
    "ads_car_mvs_d": "cvd_qctag_inp_mvs",
    "ads_inp_car_mvs_d": "cvd_qctag_inp_mvs",
    "dws_inp_car_evar_d": "cvd_qctag_inp_evar",
    "ads_car_evar_d": "cvd_qctag_inp_evar",
    "ads_inp_car_evar_d": "cvd_qctag_inp_evar",
    "dws_inp_car_pci_d": "cvd_qctag_inp_pci",
    "ads_car_pci_d": "cvd_qctag_inp_pci",
    "ads_inp_car_pci_d": "cvd_qctag_inp_pci",
    "dws_inp_car_chd_d": "cvd_qctag_inp_chd",
    "ads_car_chd_d": "cvd_qctag_inp_chd",
    "ads_inp_car_chd_d": "cvd_qctag_inp_chd",
    "dws_inp_car_ara_d": "cvd_qctag_inp_ara",
    "ads_car_ara_d": "cvd_qctag_inp_ara",
    "ads_inp_car_ara_d": "cvd_qctag_inp_ara",
    "dws_inp_car_cnt_d": "cvd_qctag_inp_ara",
    "ads_car_cnt_d": "cvd_qctag_inp_ara",
    "ads_inp_car_cnt_d": "cvd_qctag_inp_ara",
}

FLAG_ALIASES = {
    "stemi_death_flag": "death_flag",
    "stemi_disch_death_flag": "disch_death_flag",
    "death_avs_flag": "disch_death_flag",
    "death_mvs_flag": "disch_death_flag",
    "cabg_inp_death_flag": "disch_death_flag",
    "pci_inp_death_flag": "disch_death_flag",
    "evar_inp_death_flag": "disch_death_flag",
    "chd_inp_death_flag": "disch_death_flag",
    "aki_avs_flag": "aki_flag",
    "stroke_avs_flag": "stroke_flag",
    "deep_inf_avs_flag": "deep_inf_flag",
    "mv_24h_avs_flag": "mv_24h_flag",
    "unplan_surg_avs_flag": "unplan_surg_flag",
    "avr_dc_avs_flag": "dis_acgl_flag",
    "dis_anticoag_avs_flag": "dis_acgl_flag",
    "deep_inf_mvs_flag": "deep_inf_flag",
    "degen_surg_flag": "degen_mv_surg_flag",
    "degen_repair_flag": "degen_mv_repair_flag",
    "mv_24h_mvs_flag": "mv_24h_flag",
    "unplan_surg_mvs_flag": "unplan_surg_flag",
    "dis_anticoag_flag": "dis_acgl_flag",
    "aki_evar_flag": "aki_flag",
    "mi_evar_flag": "mi_flag",
    "mv24h_evar_flag": "mv_24h_flag",
    "stroke_evar_flag": "stroke_flag",
    "unplan_surg_evar_flag": "unplan_surg_flag",
    "asd_vsd_post_severe_avb_flag": "avb_flag",
    "chd_post_tamponade_flag": "cardiac_tamp_flag",
    "chd_post_transfusion_flag": "peri_bld_flag",
    "chd_post_unplanned_reop_flag": "unplan_surg_flag",
    "discharge_noac_flag": "dis_acgl_flag",
    "discharge_warfarin_flag": "dis_warfarin_flag",
    "nvaf_discharge_noac_flag": "dis_acgl_flag",
    "nvaf_discharge_warfarin_flag": "dis_warfarin_flag",
    "pte_estimate_flag": "te_risk_flag",
    "he_estimate_flag": "bleed_risk_flag",
    "laac_treat_flag": "laac_flag",
    "cabg_iso_flag": "cabg_flag",
    "preop_bb_24h_flag": "pre_bb_24h_flag",
    "periop_transfuse_flag": "peri_bld_flag",
    "intra_ima_graft_flag": "ima_flag",
    "postop_asa_24h_flag": "post_asa_24h_flag",
    "tee_avs_flag": "tee_flag",
    "psvt_ca_flag": "psvt_flag",
    "psvt_ca_success_flag": "ablation_success_flag",
}

MEASURE_FLAG_ALIASES = {
    "car_af_total_visit_cnt": "af_flag",
}


def configure() -> None:
    base.PROFESSION = "心血管专业"
    base.CANVAS_DIR_NAME = "心血管系统疾病相关专业医疗质量控制指标22_skills"
    base.CANVAS_DISPLAY_NAME = "心血管系统疾病相关专业医疗质量控制指标22-skills"
    base.CATALOG_ARCHIVE_DIR = "心血管内科_07"
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = OUTPUT_TABLES
    base.load_canvas_data = load_cardiovascular_canvas_data
    base.resolve_atom_target = resolve_cardiovascular_atom_target
    base.business_time_for_table = cardiovascular_business_time_for_table


def load_cardiovascular_canvas_data() -> tuple[list[dict[str, Any]], dict[str, dict[str, Any]], dict[str, list[str]]]:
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


def normalize_flag(flag: str) -> str:
    flag = base.clean(flag).lower()
    if not flag:
        return ""
    for prefix in ("src_", "f_", "vs_", "nx_", "ex_"):
        if flag.startswith(prefix):
            flag = flag[len(prefix):]
    if flag.endswith("_flag_flag"):
        flag = flag[:-5]
    return FLAG_ALIASES.get(flag, flag)


def measure_candidate_flag(measure: str) -> str:
    measure = base.clean(measure).lower()
    if not measure:
        return ""
    if measure in MEASURE_FLAG_ALIASES:
        return normalize_flag(MEASURE_FLAG_ALIASES[measure])
    replacements = [
        ("_pat_cnt", "_flag"),
        ("_adm_cnt", "_flag"),
        ("_enc_cnt", "_flag"),
        ("_case_cnt", "_flag"),
        ("_surg_cnt", "_flag"),
        ("_cnt", "_flag"),
    ]
    for suffix, replacement in replacements:
        if measure.endswith(suffix):
            return normalize_flag(measure[: -len(suffix)] + replacement)
    return ""


def detail_flag_candidates(measure: str, details: list[dict[str, Any]]) -> list[tuple[str, str]]:
    candidates: list[tuple[str, str]] = []
    measure = base.clean(measure).lower()
    for row in details:
        target_field = base.clean(row.get("目标字段")).lower()
        source_table = base.clean(row.get("来源表")).lower()
        source_field = base.clean(row.get("来源字段")).lower()
        target_table = base.clean(row.get("目标表")).lower()
        if not source_field.endswith("_flag"):
            continue
        if target_field == measure or not measure:
            candidates.append((source_table or target_table, source_field))
    for row in details:
        source_table = base.clean(row.get("来源表")).lower()
        source_field = base.clean(row.get("来源字段")).lower()
        if source_field.endswith("_flag"):
            item = (source_table, source_field)
            if item not in candidates:
                candidates.append(item)
    return candidates


def table_for_layer(layer_table: str, flag: str, table_columns: dict[str, set[str]]) -> str:
    mapped = LAYER_TABLE_TO_HDW.get(base.clean(layer_table).lower(), "")
    if mapped and flag in table_columns.get(mapped, set()):
        return mapped
    return ""


def table_with_flag(flag: str, table_columns: dict[str, set[str]]) -> str:
    for table in OUTPUT_TABLES:
        if flag in table_columns.get(table, set()):
            return table
    return ""


def resolve_cardiovascular_atom_target(
    atom_code: str,
    atom_row: dict[str, Any],
    details: list[dict[str, Any]],
    table_columns: dict[str, set[str]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    measure = base.clean(atom_row.get("_measure_field")).lower()
    for layer_table, raw_flag in detail_flag_candidates(measure, details):
        flag = normalize_flag(raw_flag)
        if not flag:
            continue
        table = table_for_layer(layer_table, flag, table_columns) or table_with_flag(flag, table_columns)
        if table:
            return {"table": table, "flag": flag, "measure_field": "", "measure_description": "", "query_kind": "flag"}

    flag = measure_candidate_flag(measure)
    if flag:
        table = table_with_flag(flag, table_columns)
        if table:
            return {"table": table, "flag": flag, "measure_field": "", "measure_description": "", "query_kind": "flag"}

    fallback = ORIGINAL_RESOLVE_ATOM_TARGET(
        atom_code,
        atom_row,
        details,
        table_columns,
        available_public_tables,
        indicator_hdw_targets,
        dws_hdw_tables,
    )
    if fallback.get("table") in OUTPUT_TABLES:
        return fallback
    return {"table": "", "flag": "", "measure_field": "", "measure_description": "", "query_kind": ""}


def cardiovascular_business_time_for_table(table: str) -> str:
    if table.startswith("cvd_qctag_inp_"):
        return "出院时间"
    return ORIGINAL_BUSINESS_TIME_FOR_TABLE(table)


def normalize_rows(rows: list[dict[str, Any]]) -> None:
    for row in rows:
        if base.clean(row.get("指标编码")).startswith("HSI"):
            if row.get("指标类型") != "复合指标":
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
