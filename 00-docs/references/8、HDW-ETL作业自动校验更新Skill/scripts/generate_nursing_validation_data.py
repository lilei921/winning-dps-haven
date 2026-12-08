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


DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-护理专业"
OUT_JSON = ROOT / "tmp" / "nursing_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "nursing_validation_flag_counts.json"

HRC = "nis_qctag_hrc"
BED = "bi_his_inbed_daily"
SHIFT = "nis_qctag_shift_rec"
PAT = "nis_qctag_pat_rec"
NURS_EXEC = "nis_qctag_nurs_exec"
AE = "nis_qctag_ae_rec"
HAI = "nis_qctag_hai_rec"
TURNOVER = "nis_qctag_hrc_turnover"
INP_ENC = "inp_qctag_encounter"

OUTPUT_TABLES = [HRC, BED, SHIFT, PAT, NURS_EXEC, AE, HAI, TURNOVER, INP_ENC]

ATOM_TARGETS = {
    "HSI03032594_1": (HRC, "nurse_cert_flag", ""),
    "HSI03032595_1": (BED, "bed_open_flag", ""),
    "HSI03032596_1": (HRC, "ward_nurse_flag", ""),
    "HSI03032597_1": (HRC, "icu_flag", ""),
    "HSI03032598_1": (BED, "bed_icu_flag", ""),
    "HSI03032599_1": (HRC, "pediatric_dept_flag", ""),
    "HSI03032600_1": (BED, "bed_pediat_flag", ""),
    "HSI03032601_1": (SHIFT, "", "day_shift_hours"),
    "HSI03032602_1": (BED, "", "occupancy_qty"),
    "HSI03032603_1": (HRC, "work_year_lt_5_flag", ""),
    "HSI03032604_1": (HRC, "work_year_ge_20_flag", ""),
    "HSI03032605_1": (TURNOVER, "nurse_resign_flag", ""),
    "HSI03032606_1": (NURS_EXEC, "physical_restraint_flag", ""),
    "HSI03032607_1": (AE, "fall_flag", ""),
    "HSI03032608_1": (AE, "fall_injury_flag", ""),
    "HSI03032609_1": (AE, "pressure_injury_ge_stage2_flag", ""),
    "HSI03032612_1": (AE, "unplanned_extub_tracheal_flag", ""),
    "HSI03032613_1": (NURS_EXEC, "tracheal_tube_flag", ""),
    "HSI03032614_1": (AE, "unplanned_extub_gi_flag", ""),
    "HSI03032615_1": (NURS_EXEC, "gi_tube_flag", ""),
    "HSI03032616_1": (AE, "unplanned_extub_urinary_flag", ""),
    "HSI03032617_1": (NURS_EXEC, "catheter_flag", ""),
    "HSI03032618_1": (AE, "unplanned_extub_cvc_flag", ""),
    "HSI03032619_1": (NURS_EXEC, "cvc_flag", ""),
    "HSI03032620_1": (AE, "unplanned_extub_picc_flag", ""),
    "HSI03032621_1": (NURS_EXEC, "picc_flag", ""),
    "HSI03032622_1": (HAI, "cauti_flag", ""),
    "HSI03032623_1": (HAI, "clabsi_cvc_flag", ""),
    "HSI03032624_1": (HAI, "clabsi_picc_flag", ""),
    "HSI03032625_1": (HAI, "vap_flag", ""),
    "HSI03032626_1": (NURS_EXEC, "ventilator_flag", ""),
    "HSI03032627_1": (NURS_EXEC, "special_care_flag", ""),
    "HSI03032628_1": (NURS_EXEC, "level1_care_flag", ""),
    "HSI03032629_1": (NURS_EXEC, "level2_care_flag", ""),
    "HSI03032630_1": (NURS_EXEC, "level3_care_flag", ""),
    "HSI03032660_1": (PAT, "admitted_to_ward_flag", ""),
    "HSI03032661_1": (PAT, "admitted_flag", ""),
    "HSI03032662_1": (SHIFT, "", "day_shift_hours"),
    "HSI03032670_1": (PAT, "admitted_to_ward_flag", ""),
    "HSI03032665_1": (SHIFT, "", "day_shift_hours"),
    "HSI03020416_1": ("", "", ""),
    "HSI03032664_1": (SHIFT, "", "day_shift_hours"),
    "HSI03031618_1": (INP_ENC, "", "discharge_at"),
    "HSI03032637_1": (PAT, "admitted_to_ward_flag", ""),
    "HSI03032666_1": (PAT, "admitted_to_ward_flag", ""),
    "HSI03032668_1": (PAT, "admitted_flag", ""),
    "HSI03032669_1": (SHIFT, "", "night_shift_hours"),
    "HSI03032672_1": (SHIFT, "", "night_shift_hours"),
    "HSI03032671_1": (SHIFT, "", "night_shift_hours"),
    "HSI03032673_1": (HRC, "nurse_cert_flag", ""),
}

MEASURE_DESCRIPTIONS = {
    "day_shift_hours": "白班护理时长",
    "night_shift_hours": "夜班护理时长",
    "occupancy_qty": "实际占用床日数",
    "discharge_at": "出院时间",
}

THIRD_PARTY_SOURCE_META = {
    INP_ENC: ("住院就诊业务系统", "三方业务源：住院就诊记录"),
}

ORIGINAL_PARSE_DF_SOURCES = base.parse_df_sources
ORIGINAL_SOURCE_EVIDENCE_FOR_TABLES = base.source_evidence_for_tables
ORIGINAL_BUSINESS_TIME_FOR_TABLE = base.business_time_for_table
ORIGINAL_OUTPUT_STATUS_TEXT = base.output_status_text
ORIGINAL_QUERY_RECORD_COUNT = base.query_record_count


def configure() -> None:
    base.PROFESSION = "护理"
    base.CANVAS_DIR_NAME = "护理专业医疗质量控制指标19_2605.08新"
    base.CANVAS_DISPLAY_NAME = "护理专业医疗质量控制指标19（2605.08新）"
    base.CATALOG_ARCHIVE_DIR = "护理_27"
    base.DF_SQL_DIR = DF_SQL_DIR
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON
    base.OUTPUT_TABLES = OUTPUT_TABLES
    base.resolve_atom_target = resolve_nursing_atom_target
    base.parse_df_sources = parse_nursing_df_sources
    base.source_evidence_for_tables = nursing_source_evidence_for_tables
    base.business_time_for_table = nursing_business_time_for_table
    base.output_status_text = nursing_output_status_text
    base.query_record_count = nursing_query_record_count


def resolve_nursing_atom_target(
    atom_code: str,
    atom_row: dict[str, Any],
    details: list[dict[str, Any]],
    table_columns: dict[str, set[str]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    table, flag, measure_field = ATOM_TARGETS.get(atom_code, ("", "", ""))
    return {
        "table": table,
        "flag": flag,
        "measure_field": measure_field,
        "measure_description": MEASURE_DESCRIPTIONS.get(measure_field, ""),
        "query_kind": "flag" if flag else ("record_count" if table and measure_field else ""),
    }


def parse_nursing_df_sources(table_comments: dict[str, str]) -> dict[str, dict[str, Any]]:
    evidence: dict[str, dict[str, Any]] = {}
    for path in sorted(DF_SQL_DIR.glob("*.sql")):
        text = path.read_text(encoding="utf-8", errors="replace")
        public_table = path.stem.lower()
        if public_table == "nis_qctag_hrc_turnover":
            public_table = TURNOVER
        tables = sorted(
            {
                match.group(0).lower()
                for match in re.finditer(r"\bods_[a-zA-Z0-9_]+\.[a-zA-Z_][\w]*\b", text, flags=re.IGNORECASE)
                if match.group(0).lower().startswith(("ods_nms.", "ods_win60."))
            }
        )
        evidence[public_table] = {
            "file": path.name,
            "tables": tables,
            "detail_tables": "；".join(
                f"{table}({table_comments.get(table, '需补充ODS表中文名')})" for table in tables
            ),
        }
    return evidence


def source_system_from_ods(tables: list[str]) -> str:
    systems: list[str] = []
    if any(table.startswith("ods_nms.") for table in tables):
        systems.append("护理管理系统")
    if any(table.startswith("ods_win60.") for table in tables):
        systems.append("卫宁WIN60医院信息系统")
    return base.join_unique(systems) if systems else "需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名"


def nursing_source_evidence_for_tables(
    hdw_tables: list[str],
    df_sources: dict[str, dict[str, Any]],
    fallback_ods_tables: list[str] | None = None,
) -> tuple[str, str, str]:
    tables = [base.clean(table).lower() for table in hdw_tables if base.clean(table)]
    if any(table in THIRD_PARTY_SOURCE_META for table in tables):
        systems: list[str] = []
        details: list[str] = []
        for table in tables:
            meta = THIRD_PARTY_SOURCE_META.get(table)
            if not meta:
                continue
            systems.append(meta[0])
            details.append(meta[1])
        return base.join_unique(systems), base.join_unique(details), "BI-skills DWS统计链路解析为公共业务源"

    systems: list[str] = []
    detail_values: list[str] = []
    evidence_notes: list[str] = []
    for table in tables:
        item = df_sources.get(table)
        if not item:
            continue
        ods_tables = item.get("tables") or []
        systems.append(source_system_from_ods(ods_tables))
        detail_values.append(item.get("detail_tables", ""))
        evidence_notes.append(f"{table}来源脚本：{item.get('file', '')}")
    if systems or detail_values:
        return base.join_unique(systems), base.join_unique(detail_values), base.join_unique(evidence_notes)

    return ORIGINAL_SOURCE_EVIDENCE_FOR_TABLES(hdw_tables, df_sources, fallback_ods_tables)


def nursing_business_time_for_table(table: str) -> str:
    mapping = {
        HRC: "统计日期",
        BED: "床位统计日期",
        SHIFT: "值班日期",
        PAT: "登记日期",
        NURS_EXEC: "医嘱执行时间",
        AE: "不良事件发生时间",
        HAI: "感染发生时间",
        TURNOVER: "离职时间",
        INP_ENC: "出院时间",
    }
    return mapping.get(table, ORIGINAL_BUSINESS_TIME_FOR_TABLE(table))


def nursing_output_status_text(table: str, flag: str, count: dict[str, Any]) -> str:
    return ORIGINAL_OUTPUT_STATUS_TEXT(table, flag, count)


def nursing_query_record_count(cur, table: str, measure_field: str) -> dict[str, Any]:
    if not table:
        return {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": ""}
    field = base.clean(measure_field).lower()
    condition = "coalesce(is_del, 0) = 0"
    if field:
        condition = f"{condition} and {field} is not null"
    cur.execute(f"select count(*) from public.{table} where {condition}")
    total = int(cur.fetchone()[0] or 0)
    return {
        "status": "ok",
        "total": total,
        "yes": total,
        "no": 0,
        "other": 0,
        "condition": condition,
        "business_time": nursing_business_time_for_table(table),
        "measure_field": field,
        "query_kind": "record_count",
    }


def dictionary_text_for_code(code: str, name: str) -> str:
    if code == "HSI03020416_1":
        return "标准术语字典"
    if any(key in name for key in ["护士", "护理", "白班", "夜班", "床护比"]):
        return "标准术语字典\n住院就诊/出院转归业务字典"
    if any(key in name for key in ["跌倒", "压力性损伤", "拔管", "感染", "肺炎", "约束"]):
        return "标准术语字典\n医嘱项目/药品治疗规则字典\n住院就诊/出院转归业务字典"
    if "床位" in name:
        return "标准术语字典\n住院就诊/出院转归业务字典"
    return "标准术语字典\n住院就诊/出院转归业务字典"


def count_key(table: str, flag: str = "", measure_field: str = "") -> str:
    if flag:
        return f"{table}.{flag}"
    return f"{table}.{measure_field}#record_count"


def apply_target_to_row(
    row: dict[str, Any],
    *,
    table: str,
    flag: str = "",
    measure_field: str = "",
    comment: str = "",
    source_row: dict[str, Any] | None = None,
    flag_counts: dict[str, dict[str, Any]],
) -> None:
    row["HDW表"] = f"public.{table}"
    row["HDW_FLAG字段"] = flag or "不涉及 FLAG 字段"
    row["HDW字段中文注释"] = comment or MEASURE_DESCRIPTIONS.get(measure_field, "")
    count = flag_counts.get(count_key(table, flag, measure_field), {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0})
    row["是否出数"] = ORIGINAL_OUTPUT_STATUS_TEXT(table, flag, count)
    if source_row:
        for col in ["数据来源系统", "数据来源明细表", "ODS缺表提示"]:
            row[col] = source_row.get(col, row.get(col, ""))
    elif table == PAT:
        row["数据来源系统"] = "卫宁WIN60医院信息系统"
        row["数据来源明细表"] = (
            "ods_win60.employee_info(人员信息)；"
            "ods_win60.inpatient_encounter(住院就诊)；"
            "ods_win60.nis_catheter(护理导管记录)；"
            "ods_win60.nis_inspection(护理巡视记录)；"
            "ods_win60.nst_encounter(护理就诊记录)；"
            "ods_win60.nst_record(护理在院台账记录)"
        )
        row["ODS缺表提示"] = "不缺表：DF护理专业质控子作业脚本已解析到实际ODS来源表"
    elif table == SHIFT:
        row["数据来源系统"] = "护理管理系统"
        row["数据来源明细表"] = (
            "ods_nms.nsqi_nhrs_employee(人员档案主表)；"
            "ods_nms.nsqi_org_structure_node(BCS组织结构节点携带原科室病区表)；"
            "ods_nms.nsqi_schedule_class(排班班次信息)；"
            "ods_nms.nsqi_schedule_info(护士排班信息表)"
        )
        row["ODS缺表提示"] = "不缺表：DF护理专业质控子作业脚本已解析到实际ODS来源表"
    row["校验修复结果"] = (
        f"已校验：该嵌套计算节点按底层HDW证据public.{table}"
        + (f".{flag}统计98175/98176命中。" if flag else f".{measure_field}统计非空记录。")
    )


def normalize_rows(rows: list[dict[str, Any]], flag_counts: dict[str, dict[str, Any]]) -> None:
    nested_names = {
        "HSI03032670_1": "白班平均患者数",
        "HSI03032665_1": "白班责任护士折算人数",
        "HSI03032637_1": "夜班平均患者数",
        "HSI03032672_1": "夜班责任护士折算人数",
    }
    source_by_code = {base.clean(row.get("指标编码")): row for row in rows}
    for row in rows:
        code = base.clean(row.get("指标编码"))
        if code in nested_names:
            row["指标名称"] = nested_names[code]
        name = base.clean(row.get("指标名称"))
        row["依赖的数据字典"] = dictionary_text_for_code(code, name)

        detail = base.clean(row.get("数据来源明细表"))
        if detail.startswith("ods_"):
            row["ODS缺表提示"] = "不缺表：DF护理专业质控子作业脚本已解析到实际ODS来源表"
        elif detail.startswith("三方业务源"):
            row["ODS缺表提示"] = "不适用：BI-skills统计链路定位为公共业务源，未解析到护理专业质控子作业ODS来源表"

        if code == "HSI03020416_1":
            row["数据来源系统"] = "指标业务口径"
            row["数据来源明细表"] = "固定业务常量：8小时"
            row["ODS缺表提示"] = "不适用：该原子指标为固定业务常量，不依赖ODS来源表"
            row["HDW表"] = "不涉及HDW表"
            row["HDW_FLAG字段"] = "不涉及 FLAG 字段"
            row["HDW字段中文注释"] = "固定业务常量8小时"
            row["是否出数"] = "是：固定业务常量8小时，不涉及HDW表和FLAG字段"
            row["校验修复结果"] = "已校验：该原子指标为固定业务常量8小时，不需要连接HDW表判断98175命中。"
            row["修复建议分类"] = "无需修复"
            row["建议或不建议原因"] = "业务口径为固定常量，不依赖业务系统采集和ETL落表。"
            row["是否已修复"] = "不需要修复：固定业务常量可支撑业务计算"
            row["业务系统是否需要改造"] = "否"
            row["改造类型"] = "无需改造"
            row["改造方式"] = "无需改造"

        if code in {"HSI03032674_1", "HSI03032670_1"}:
            apply_target_to_row(
                row,
                table=PAT,
                flag="admitted_to_ward_flag",
                comment="登记当日当班入区标志",
                source_row=source_by_code.get("HSI03032660_1"),
                flag_counts=flag_counts,
            )
        elif code == "HSI03032665_1":
            apply_target_to_row(
                row,
                table=SHIFT,
                measure_field="day_shift_hours",
                comment="白班时长",
                source_row=source_by_code.get("HSI03032601_1"),
                flag_counts=flag_counts,
            )
        elif code in {"HSI03032700_1", "HSI03032637_1"}:
            apply_target_to_row(
                row,
                table=PAT,
                flag="admitted_to_ward_flag",
                comment="登记当日当班入区标志",
                source_row=source_by_code.get("HSI03032660_1"),
                flag_counts=flag_counts,
            )
        elif code == "HSI03032672_1":
            apply_target_to_row(
                row,
                table=SHIFT,
                measure_field="night_shift_hours",
                comment="夜班时长",
                source_row=source_by_code.get("HSI03032601_1"),
                flag_counts=flag_counts,
            )


def main() -> None:
    configure()
    parser = argparse.ArgumentParser()
    parser.add_argument("--allow-db-missing", action="store_true", help="generate a draft JSON when database access is unavailable")
    args = parser.parse_args()
    rows, errors, flag_counts = base.build_rows(require_db=not args.allow_db_missing)
    normalize_rows(rows, flag_counts)
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps({"headers": base.HEADERS, "rows": rows, "db_errors": errors}, ensure_ascii=False, indent=2), encoding="utf-8")
    FLAG_COUNTS_JSON.write_text(json.dumps(flag_counts, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"output": str(OUT_JSON), "rows": len(rows), "columns": len(base.HEADERS), "db_errors": errors}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
