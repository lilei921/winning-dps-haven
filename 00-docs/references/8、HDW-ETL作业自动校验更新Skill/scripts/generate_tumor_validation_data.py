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

DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-肿瘤专业"
OUT_JSON = ROOT / "tmp" / "tumor_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "tumor_validation_flag_counts.json"

ADS_TO_HDW_TABLE = {
    "ads_inp_onc_bc_d": "onc_qctag_inp_bc",
    "ads_inp_onc_lc_d": "onc_qctag_inp_lc",
    "ads_inp_onc_hcc_d": "onc_qctag_inp_hcc",
    "ads_inp_onc_gc_d": "onc_qctag_inp_gc",
    "ads_inp_onc_crc_d": "onc_qctag_inp_crc",
    "ads_inp_onc_ec_d": "onc_qctag_inp_ec",
    "ads_inp_onc_pc_d": "onc_qctag_inp_pc",
    "ads_inp_onc_rc_d": "onc_qctag_inp_rc",
    "ads_inp_onc_cc_d": "onc_qctag_inp_cc",
    "ads_inp_onc_tc_d": "onc_qctag_inp_tc",
}

BASE_OR_SCOPE_FLAGS = {
    "bc_flag",
    "lc_flag",
    "hcc_flag",
    "gc_flag",
    "crc_flag",
    "ec_flag",
    "pc_flag",
    "rc_flag",
    "cc_flag",
    "tc_flag",
    "first_trt_flag",
    "first_nonsurg_trt_flag",
    "first_anti_tumor_drug_flag",
    "first_tumor_drug_flag",
    "first_line_recomm_plan_flag",
    "line1_plan_flag",
    "surg_trt_flag",
    "init_trt_flag",
}


def configure() -> None:
    base.PROFESSION = "肿瘤专业"
    base.CANVAS_DIR_NAME = "肿瘤专业医疗质量控制指标15_2025版_skills"
    base.CANVAS_DISPLAY_NAME = "肿瘤专业医疗质量控制指标15（2025年版）-skills"
    base.CATALOG_ARCHIVE_DIR = "肿瘤专业_11"
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = sorted(ADS_TO_HDW_TABLE.values())
    base.resolve_atom_target = resolve_oncology_atom_target


def load_dws_hdw_flag_maps() -> tuple[dict[str, str], dict[str, dict[str, str]]]:
    table_map: dict[str, str] = {}
    flag_map: dict[str, dict[str, str]] = {}
    if not base.ODR_EXTRACT_STANDARD.exists():
        return table_map, flag_map
    for row in base.read_json(base.ODR_EXTRACT_STANDARD):
        dws_table = base.clean(row.get("target_table")).lower()
        if not dws_table.startswith("dws_inp_onc_"):
            continue
        sql = base.clean(row.get("source_sql"))
        hdw_table = base.extract_hdw_table_from_sql(sql)
        if hdw_table:
            table_map[dws_table] = hdw_table
        mapping: dict[str, str] = {}
        for match in re.finditer(
            r"CASE\s+WHEN\s+A\.([A-Z0-9_]+)\s*=\s*'98175'.*?END\s+AS\s+([A-Z0-9_]+)",
            sql,
            flags=re.IGNORECASE | re.DOTALL,
        ):
            mapping[match.group(2).lower()] = match.group(1).lower()
        if mapping:
            flag_map[dws_table] = mapping
    return table_map, flag_map


_DWS_TABLE_MAP: dict[str, str] | None = None
_DWS_FLAG_MAP: dict[str, dict[str, str]] | None = None


def dws_maps() -> tuple[dict[str, str], dict[str, dict[str, str]]]:
    global _DWS_TABLE_MAP, _DWS_FLAG_MAP
    if _DWS_TABLE_MAP is None or _DWS_FLAG_MAP is None:
        _DWS_TABLE_MAP, _DWS_FLAG_MAP = load_dws_hdw_flag_maps()
    return _DWS_TABLE_MAP, _DWS_FLAG_MAP


def atom_ads_table(atom_row: dict[str, Any]) -> str:
    sql = base.clean(atom_row.get("指标计算sql（sql_middle）")).lower()
    match = re.search(r"\bfrom\s+([a-zA-Z_][\w]*)", sql, flags=re.IGNORECASE)
    return match.group(1).lower() if match else ""


def choose_primary_flag(flags: list[str]) -> str:
    unique_flags = []
    for flag in flags:
        if flag and flag not in unique_flags:
            unique_flags.append(flag)
    if not unique_flags:
        return ""
    specific = [flag for flag in unique_flags if flag not in BASE_OR_SCOPE_FLAGS]
    return (specific or unique_flags)[-1]


def resolve_oncology_atom_target(
    atom_code: str,
    atom_row: dict[str, Any],
    details: list[dict[str, Any]],
    table_columns: dict[str, set[str]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    measure = base.clean(atom_row.get("_measure_field")).lower()
    ads_table = atom_ads_table(atom_row)
    target_table = ADS_TO_HDW_TABLE.get(ads_table, "")
    dws_table_map, dws_flag_map = dws_maps()
    candidate_flags: list[str] = []

    for row in details:
        target_field = base.clean(row.get("目标字段")).lower()
        source_layer = base.clean(row.get("来源层级")).upper()
        source_table = base.clean(row.get("来源表")).lower()
        source_field = base.clean(row.get("来源字段")).lower()
        if target_field != measure or source_layer != "DWS" or not source_field.endswith("_flag"):
            continue
        if not target_table:
            target_table = dws_table_map.get(source_table, "")
        hdw_flag = dws_flag_map.get(source_table, {}).get(source_field, source_field)
        candidate_flags.append(hdw_flag)

    flag = choose_primary_flag(candidate_flags)
    if target_table and flag and flag in table_columns.get(target_table, set()):
        return {"flag": flag, "table": target_table, "measure_field": "", "measure_description": "", "query_kind": "flag"}

    fallback_flag = base.find_atom_flag(atom_row, details)
    fallback_table = base.flag_table(fallback_flag, table_columns)
    if fallback_flag and fallback_table:
        return {"flag": fallback_flag, "table": fallback_table, "measure_field": "", "measure_description": "", "query_kind": "flag"}

    return {"flag": "", "table": target_table, "measure_field": "", "measure_description": "", "query_kind": ""}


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
