#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from scripts import generate_case_record_validation_data as base


DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-放射性粒子植入治疗技术"
OUT_JSON = ROOT / "tmp" / "radioactive_seed_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "radioactive_seed_validation_flag_counts.json"

SURG = "rad_impl_qctag_surg_rpt"
FOLLOWUP = "rad_impl_qctag_followup"
FU_PLAN = "rad_impl_qctag_fu_plan"

OUTPUT_TABLES = [SURG, FOLLOWUP, FU_PLAN]

ATOM_TARGETS = {
    "HSI03034434_1": (SURG, "indic_corr_flag"),
    "HSI03034435_1": (SURG, "bseed_treat_flag"),
    "HSI03034436_1": (SURG, "pre_tps_fin_flag"),
    "HSI03034437_1": (SURG, "post_dosi_veri_fin_flag"),
    "HSI03034438_1": (SURG, "punc_main_comp_flag"),
    "HSI03034439_1": (SURG, "punc_infect_flag"),
    "HSI03034440_1": (SURG, "punc_bleed_flag"),
    "HSI03034441_1": (SURG, "punc_pneu_flag"),
    "HSI03034442_1": (SURG, "lung_soli_tum_flag"),
    "HSI03034443_1": (SURG, "punc_nerve_inj_flag"),
    "HSI03034444_1": (SURG, "rad_main_comp_flag"),
    "HSI03034445_1": (SURG, "rad_skin_ulc_flag"),
    "HSI03034446_1": (SURG, "superf_tum_flag"),
    "HSI03034447_1": (SURG, "rad_pneu_flag"),
    "HSI03034448_1": (SURG, "rad_myel_flag"),
    "HSI03034449_1": (SURG, "bone_adj_tum_flag"),
    "HSI03034450_1": (SURG, "rad_cyst_flag"),
    "HSI03034451_1": (SURG, "pelv_soli_tum_flag"),
    "HSI03034452_1": (SURG, "rad_enter_flag"),
    "HSI03034453_1": (SURG, "abd_org_tum_flag"),
    "HSI03034454_1": (SURG, "rad_brain_nec_flag"),
    "HSI03034455_1": (SURG, "intra_cra_tum_flag"),
    "HSI03034456_1": (FOLLOWUP, "bseed_eff_flag"),
    "HSI03034457_1": (FU_PLAN, "fu_win_flag"),
    "HSI03034458_1": (FOLLOWUP, "death_30d_flag"),
    "HSI03034459_1": (FU_PLAN, "fu_win_30d_flag"),
    "HSI03034460_1": (FOLLOWUP, "fup_done_flag"),
    "HSI03034461_1": (FOLLOWUP, "surv_2m_flag"),
    # BI-skills字段血缘为2个月随访计划；当前HDW随访计划表只有3个月、6个月、1年字段。
    "HSI03034462_1": (FU_PLAN, ""),
    "HSI03034463_1": (FOLLOWUP, "surv_6m_flag"),
    "HSI03034464_1": (FU_PLAN, "fu_win_6m_flag"),
    "HSI03034465_1": (FOLLOWUP, "surv_1y_flag"),
    "HSI03034466_1": (FU_PLAN, "fu_win_1y_flag"),
}

DEPENDENCY_DICT_BY_CODE = {
    "default": "ICD-10诊断字典\nICD-9-CM-3手术操作字典\n标准术语字典\n肿瘤TNM/分期结构化值集\n住院就诊/出院转归业务字典",
    "HSI03034468_1": "ICD-9-CM-3手术操作字典\n标准术语字典\n检查项目/影像项目规则字典",
    "HSI03034469_1": "ICD-9-CM-3手术操作字典\n标准术语字典\n检查项目/影像项目规则字典",
    "HSI03034436_1": "ICD-9-CM-3手术操作字典\n标准术语字典\n检查项目/影像项目规则字典",
    "HSI03034437_1": "ICD-9-CM-3手术操作字典\n标准术语字典\n检查项目/影像项目规则字典",
}

ORIGINAL_BUSINESS_TIME_FOR_TABLE = base.business_time_for_table
ORIGINAL_OUTPUT_STATUS_TEXT = base.output_status_text


def configure() -> None:
    base.PROFESSION = "放射性粒子植入治疗技术"
    base.CANVAS_DIR_NAME = "放射性粒子植入治疗技术临床应用质量控制指标34_skills"
    base.CANVAS_DISPLAY_NAME = "放射性粒子植入治疗技术临床应用质量控制指标34-skills"
    base.CATALOG_ARCHIVE_DIR = "放射性粒子植入治疗技术_G07"
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = OUTPUT_TABLES
    base.resolve_atom_target = resolve_radioactive_seed_atom_target
    base.business_time_for_table = business_time_for_table
    base.output_status_text = output_status_text


def resolve_radioactive_seed_atom_target(
    atom_code: str,
    atom_row: dict,
    details: list[dict],
    table_columns: dict[str, set[str]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    table, flag = ATOM_TARGETS.get(atom_code, ("", ""))
    return {
        "table": table,
        "flag": flag,
        "measure_field": "",
        "measure_description": "",
        "query_kind": "flag" if flag else "",
    }


def business_time_for_table(table: str) -> str:
    mapping = {
        SURG: "治疗执行时间",
        FOLLOWUP: "随访时间",
        FU_PLAN: "计划开始时间",
    }
    return mapping.get(table, ORIGINAL_BUSINESS_TIME_FOR_TABLE(table))


def output_status_text(table: str, flag: str, count: dict) -> str:
    if table == FU_PLAN and not flag:
        return "否：BI-skills字段血缘为术后2个月随访计划，当前HDW随访计划表未定位到对应2个月FLAG字段"
    return ORIGINAL_OUTPUT_STATUS_TEXT(table, flag, count)


def normalize_rows(rows: list[dict]) -> None:
    for row in rows:
        code = base.clean(row.get("指标编码"))
        row["依赖的数据字典"] = DEPENDENCY_DICT_BY_CODE.get(code, DEPENDENCY_DICT_BY_CODE["default"])

        if code == "HSI03034462_1":
            row["HDW表"] = f"public.{FU_PLAN}"
            row["HDW_FLAG字段"] = "未定位到术后2个月随访计划FLAG字段"
            row["HDW字段中文注释"] = "当前HDW随访计划表存在术后满3月、6月、1年随访完成标志，未见术后满2个月随访计划标志"
            row["是否出数"] = "否：BI-skills字段血缘为术后2个月随访计划，当前HDW随访计划表未定位到对应2个月FLAG字段"
            row["校验修复结果"] = (
                "已校验：BI-skills依赖链路需要术后2个月随访计划字段；"
                "现场HDW表public.rad_impl_qctag_fu_plan未落到对应2个月FLAG，不能按3个月字段替代判定出数。"
            )
            row["建议或不建议原因"] = "当前现场HDW缺少术后2个月随访计划FLAG，不能用术后3个月随访计划FLAG替代。"
            row["是否已修复"] = "未修复：需确认术后2个月随访计划业务口径，并补充对应HDW字段或调整BI统计链路"

        detail = base.clean(row.get("数据来源明细表"))
        if detail.startswith("ods_"):
            row["ODS缺表提示"] = "不缺表：DF专科质控子作业脚本已解析到实际ODS来源表"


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
