#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import re
from collections import defaultdict
from pathlib import Path
from typing import Any

import psycopg2


ROOT = Path(__file__).resolve().parents[1]
BI_ROOT = ROOT.parent / "BI-skills"
DB_CONFIG = ROOT / "config" / "postgresql_connections.json"
ODR_EXTRACT_STANDARD = BI_ROOT / "indicator-sql-generator" / "scripts" / "ODR-extract-standard.json"
DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest" / "QC-病案管理"
OUT_JSON = ROOT / "tmp" / "case_record_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "case_record_validation_flag_counts.json"

PROFESSION = "病案管理"
CANVAS_DIR_NAME = "病案管理质量控制指标21_skills"
CANVAS_DISPLAY_NAME = "病案管理质量控制指标21-skills"
CATALOG_ARCHIVE_DIR = "病案管理_32"
OUTPUT_TABLES = ["mahp_qctag_archive", "mahp_qctag_hrc"]
SHARED_MEASURE_TARGETS = {
    "outp_visit_count": {
        "measure_field": "encounter_id",
        "description": "门诊就诊记录数",
    }
}
ALLOWED_DEPENDENCY_DICTIONARIES = [
    "ICD-10诊断字典",
    "ICD-9-CM-3手术操作字典",
    "标准术语字典",
    "肿瘤TNM/分期结构化值集",
    "医嘱项目/药品治疗规则字典",
    "检查项目/影像项目规则字典",
    "检验项目/分子病理项目规则字典",
    "病理诊断/病理项目规则字典",
    "住院就诊/出院转归业务字典",
]
FLAG_ALIASES = {
    "surgery_flag": "surg_flag",
    "impl_comp_flag": "implant_comp_flag",
    "blood_exists_flag": "blood_use_flag",
    "rsc_comp_flag": "rescue_comp_flag",
    "rsc_flag": "rescue_treat_flag",
    "rcd_comp_flag": "archive_comp_flag",
    "dxcd_corr_flag": "dx_cd_corr_flag",
    "ic_exists_flag": "ic_sign_exists_flag",
}

HEADERS = [
    "序号",
    "专业",
    "所属业务域",
    "指标编码",
    "指标名称",
    "指标类型",
    "发文指标名称",
    "政策要求",
    "政策说明",
    "业务规范",
    "业务计算标准",
    "统计时间",
    "数据来源系统",
    "数据来源明细表",
    "依赖的数据字典",
    "ODS缺表提示",
    "HDW表",
    "HDW_FLAG字段",
    "HDW字段中文注释",
    "是否出数",
    "校验修复结果",
    "修复建议分类",
    "建议或不建议原因",
    "是否已修复",
    "业务系统是否需要改造",
    "改造类型",
    "改造方式",
]


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def clean(value: Any) -> str:
    text = "" if value is None else str(value).strip()
    return "" if text == "/" else text


def strip_version(value: str) -> str:
    return re.sub(r"v\d+$", "", clean(value), flags=re.IGNORECASE)


def normalize_name(value: str) -> str:
    text = strip_version(value)
    text = text.replace("（", "(").replace("）", ")")
    text = re.sub(r"[()\s]", "", text)
    return text


def join_unique(values: list[str], sep: str = "；") -> str:
    seen: list[str] = []
    for value in values:
        text = clean(value)
        if text and text not in seen:
            seen.append(text)
    return sep.join(seen)


def load_canvas_data() -> tuple[list[dict[str, Any]], dict[str, dict[str, Any]], dict[str, list[str]]]:
    canvas_dir = BI_ROOT / "canvas-indicator-statistics" / "output" / CANVAS_DIR_NAME
    canvas_rows = read_json(canvas_dir / "画布指标清单.json")
    atom_payload = read_json(canvas_dir / "画布指标清单-原子指标.json")
    atoms: dict[str, dict[str, Any]] = {}
    expansion_map: dict[str, list[str]] = defaultdict(list)
    for row in atom_payload.get("原子指标清单", []):
        code = clean(row.get("指标id（caliber_code）"))
        sql = clean(row.get("指标计算sql（sql_middle）"))
        match = re.search(r"(sum|count)\s*\(\s*([a-zA-Z_][\w]*)\s*\)", sql, flags=re.IGNORECASE)
        row["_measure_method"] = match.group(1).lower() if match else ""
        row["_measure_field"] = match.group(2).lower() if match else ""
        if code:
            atoms[code] = row
    for row in atom_payload.get("展开明细", []):
        source = clean(row.get("来源指标id（caliber_code）"))
        atom = clean(row.get("原子指标id（caliber_code）"))
        if source and atom:
            expansion_map[source].append(atom)
    return canvas_rows, atoms, dict(expansion_map)


def load_dependency_detail() -> dict[str, list[dict[str, Any]]]:
    dep_dir = BI_ROOT / "indicator-dependency-generator" / "output" / CANVAS_DIR_NAME
    rows = read_json(dep_dir / "指标四层依赖表字段明细.json")
    detail_map: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        code = clean(row.get("指标代码"))
        if code:
            detail_map[code].append(row)
    return dict(detail_map)


def load_dependency_table_summary() -> dict[str, list[str]]:
    dep_dir = BI_ROOT / "indicator-dependency-generator" / "output" / CANVAS_DIR_NAME
    rows = read_json(dep_dir / "原子指标四层依赖表清单.json")
    table_map: dict[str, list[str]] = {}
    for row in rows:
        code = clean(row.get("指标id"))
        raw_tables = clean(row.get("ODS表"))
        if not code or not raw_tables:
            continue
        tables: list[str] = []
        for part in re.split(r"[\n；;]+", raw_tables):
            table = clean(part).lower()
            if table.startswith("ods_") and table not in tables:
                tables.append(table)
        if tables:
            table_map[code] = tables
    return table_map


def load_profession_records() -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    path = ROOT / "references" / "profession-indicator-catalog" / "profession_indicator_catalog.records.jsonl"
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        if row.get("profession") == PROFESSION or row.get("archive_profession_dir") == CATALOG_ARCHIVE_DIR:
            records.append(row)
    return records


def match_catalog_by_name(records: list[dict[str, Any]], indicator_name: str) -> dict[str, Any] | None:
    wanted = normalize_name(indicator_name)
    if not wanted:
        return None
    fields = ["indicator_name", "published_indicator_name", "atomic_indicator_name"]
    for row in records:
        if any(normalize_name(row.get(field, "")) == wanted for field in fields):
            return row
    for row in records:
        names = [normalize_name(row.get(field, "")) for field in fields]
        if any(name and (wanted in name or name in wanted) for name in names):
            return row
    return None


def load_ods_table_comments() -> dict[str, str]:
    comments: dict[str, str] = {}
    path = ROOT / "references" / "ods-source-table-structure" / "ods_source_table_structure.table_index.json"
    for row in read_json(path):
        ods = clean(row.get("ods_name")).lower()
        table = clean(row.get("table_name")).lower()
        if ods and table:
            comments[f"{ods}.{table}"] = clean(row.get("table_comment")) or "需补充ODS表中文名"
    return comments


def load_hdw_field_comments() -> dict[tuple[str, str], str]:
    comments: dict[tuple[str, str], str] = {}
    path = ROOT / "references" / "hdw-target-table-structure" / "hdw_target_table_structure.table_index.json"
    for table in read_json(path):
        table_name = clean(table.get("table_name")).lower()
        if not table_name:
            continue
        for field in table.get("fields") or []:
            column = clean(field.get("column_name")).lower()
            desc = clean(field.get("column_description"))
            if column and desc and (table_name, column) not in comments:
                comments[(table_name, column)] = desc
    return comments


def parse_formula_atoms(formula: str) -> list[str]:
    return re.findall(r"HSI\d+_\d+", formula or "")


def parse_df_sources(table_comments: dict[str, str]) -> dict[str, dict[str, Any]]:
    evidence: dict[str, dict[str, Any]] = {}
    for path in sorted(DF_SQL_DIR.glob("*.sql")):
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
        evidence[public_table] = {
            "file": path.name,
            "tables": tables,
            "detail_tables": "；".join(f"{table}({table_comments.get(table, '需补充ODS表中文名')})" for table in tables),
        }
    return evidence


def source_system_from_ods(tables: list[str]) -> str:
    systems: list[str] = []
    if any(table.startswith("ods_win60.") for table in tables):
        systems.append("卫宁WIN60医院信息系统")
    if any(table.startswith("ods_wn_sm.") for table in tables):
        systems.append("卫宁手麻系统")
    if any(table.startswith("ods_wn_icu.") for table in tables):
        systems.append("卫宁ICU系统")
    if any(table.startswith(("ods_lis.", "ods_wn_lis.")) for table in tables):
        systems.append("临床检验LIS系统")
    return join_unique(systems) if systems else "需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名"


def source_evidence_for_tables(
    hdw_tables: list[str],
    df_sources: dict[str, dict[str, Any]],
    fallback_ods_tables: list[str] | None = None,
) -> tuple[str, str, str]:
    tables: list[str] = []
    files: list[str] = []
    for table in hdw_tables:
        item = df_sources.get(table) or {}
        for ods_table in item.get("tables") or []:
            if ods_table not in tables:
                tables.append(ods_table)
        if item.get("file"):
            files.append(item["file"])
    if not tables:
        for ods_table in fallback_ods_tables or []:
            table = clean(ods_table).lower()
            if table.startswith("ods_") and table not in tables:
                tables.append(table)
    if not tables:
        for hdw_table in hdw_tables:
            for ods_table in hdw_relation_ods_tables(clean(hdw_table)):
                if ods_table not in tables:
                    tables.append(ods_table)
    if not tables:
        return (
            "需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名",
            "需从实际HDW-ETL脚本使用的ODS表识别来源表",
            "未解析到DF专科质控子作业ODS来源",
        )
    detail_tables = "；".join(
        f"{table}({load_ods_table_comments_cached().get(table, '需补充ODS表中文名')})" for table in tables
    )
    evidence = f"DF专科质控子作业脚本：{join_unique(files)}" if files else "BI-skills指标四层依赖ODS表清单"
    return source_system_from_ods(tables), detail_tables, evidence


_ODS_COMMENTS_CACHE: dict[str, str] | None = None
_HDW_RELATION_ODS_CACHE: dict[str, list[str]] | None = None


def hdw_relation_ods_tables(hdw_table: str) -> list[str]:
    global _HDW_RELATION_ODS_CACHE
    if _HDW_RELATION_ODS_CACHE is None:
        path = ROOT / "references" / "ods-source-table-structure" / "ods_source_table_structure.relation_index.json"
        relation_map: dict[str, list[str]] = {}
        if path.exists():
            for item in json.loads(path.read_text(encoding="utf-8")):
                if clean(item.get("target_ods")).lower() != "public":
                    continue
                target_table = clean(item.get("target_table")).lower()
                source_ods = clean(item.get("source_ods")).lower()
                source_table = clean(item.get("source_table")).lower()
                if not target_table or not source_ods.startswith("ods_") or not source_table:
                    continue
                qualified = f"{source_ods}.{source_table}"
                relation_map.setdefault(target_table, [])
                if qualified not in relation_map[target_table]:
                    relation_map[target_table].append(qualified)
        _HDW_RELATION_ODS_CACHE = relation_map
    return _HDW_RELATION_ODS_CACHE.get(clean(hdw_table).lower(), [])


def load_ods_table_comments_cached() -> dict[str, str]:
    global _ODS_COMMENTS_CACHE
    if _ODS_COMMENTS_CACHE is None:
        _ODS_COMMENTS_CACHE = load_ods_table_comments()
    return _ODS_COMMENTS_CACHE


def connect_db():
    config = read_json(DB_CONFIG)
    selected = config["connections"][config["default_connection"]]
    return psycopg2.connect(
        host=selected["host"],
        port=int(selected["port"]),
        dbname=selected["database"],
        user=selected["user"],
        password=selected["password"],
        connect_timeout=int(selected.get("connect_timeout", 10)),
    )


def load_public_flag_columns(cur) -> dict[str, set[str]]:
    cur.execute(
        """
        select table_name, lower(column_name)
        from information_schema.columns
        where table_schema = 'public'
          and table_name = any(%s)
          and lower(column_name) like %s
        order by table_name, ordinal_position
        """,
        (OUTPUT_TABLES, "%\\_flag"),
    )
    mapping: dict[str, set[str]] = defaultdict(set)
    for table, column in cur.fetchall():
        mapping[table].add(column)
    return dict(mapping)


def public_table_exists(cur, table: str) -> bool:
    cur.execute(
        """
        select exists (
          select 1
          from information_schema.tables
          where table_schema = 'public'
            and table_name = %s
        )
        """,
        (table,),
    )
    return bool(cur.fetchone()[0])


def extract_hdw_table_from_sql(sql: str) -> str:
    text = clean(sql)
    if not text:
        return ""
    for pattern in (
        r"\bfrom\s+@HDW_SCHEMA\.([A-Z_][A-Z0-9_]*)",
        r"\bjoin\s+@HDW_SCHEMA\.([A-Z_][A-Z0-9_]*)",
        r"\bfrom\s+(?:public\.)?([A-Z_][A-Z0-9_]*)",
    ):
        match = re.search(pattern, text, flags=re.IGNORECASE)
        if match:
            table = match.group(1).lower()
            if table not in {"v_badm", "value_set"}:
                return table
    return ""


def dws_tables_from_details(details: list[dict[str, Any]]) -> list[str]:
    text = json.dumps(details, ensure_ascii=False)
    tables: list[str] = []
    for match in re.finditer(r"\bDWS_[A-Z0-9_]+", text, flags=re.IGNORECASE):
        table = match.group(0).lower()
        if table not in tables:
            tables.append(table)
    return tables


def load_indicator_hdw_layer_targets() -> dict[str, str]:
    output_dir = BI_ROOT / "bi-canvas-value-tool" / "output" / CANVAS_DIR_NAME
    target_map: dict[str, str] = {}
    for result_dir in sorted(output_dir.glob("four_layer_values_*"), key=lambda path: path.stat().st_mtime, reverse=True):
        path = result_dir / "layer_check_results.json"
        if not path.exists():
            continue
        for row in read_json(path):
            if clean(row.get("layer")).upper() != "HDW":
                continue
            code = clean(row.get("indicator_code"))
            table = extract_hdw_table_from_sql(clean(row.get("executed_sql")))
            if code and table and code not in target_map:
                target_map[code] = table
    return target_map


def load_dws_hdw_source_tables() -> dict[str, str]:
    if not ODR_EXTRACT_STANDARD.exists():
        return {}
    table_map: dict[str, str] = {}
    rows = read_json(ODR_EXTRACT_STANDARD)
    for row in rows if isinstance(rows, list) else []:
        target_table = clean(row.get("target_table")).lower()
        source_sql = clean(row.get("source_sql"))
        hdw_table = extract_hdw_table_from_sql(source_sql)
        if target_table.startswith("dws_") and hdw_table:
            table_map[target_table] = hdw_table
    return table_map


def flag_table(flag: str, table_columns: dict[str, set[str]]) -> str:
    flag = FLAG_ALIASES.get(flag, flag)
    for table, columns in table_columns.items():
        if flag in columns:
            return table
    if table_columns:
        return ""
    if flag in {"ip_admin_flag", "op_admin_flag", "coder_flag"}:
        return "mahp_qctag_hrc"
    if flag:
        return "mahp_qctag_archive"
    return ""


def resolve_atom_target(
    atom_code: str,
    atom_row: dict[str, Any],
    details: list[dict[str, Any]],
    table_columns: dict[str, set[str]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    flag = find_atom_flag(atom_row, details)
    table = flag_table(flag, table_columns)
    target: dict[str, str] = {
        "flag": flag,
        "table": table,
        "measure_field": "",
        "measure_description": "",
        "query_kind": "flag",
    }
    if table_columns and (not flag or not table):
        target = infer_shared_measure_target(
            atom_code,
            atom_row,
            details,
            available_public_tables,
            indicator_hdw_targets,
            dws_hdw_tables,
        )
    if not target:
        target = {"flag": "", "table": "", "measure_field": "", "measure_description": "", "query_kind": ""}
    return target


def infer_shared_measure_target(
    atom_code: str,
    atom_row: dict[str, Any],
    details: list[dict[str, Any]],
    available_public_tables: set[str],
    indicator_hdw_targets: dict[str, str],
    dws_hdw_tables: dict[str, str],
) -> dict[str, str]:
    name = clean(atom_row.get("指标名称（caliber_name）"))
    measure = clean(atom_row.get("_measure_field")).lower()
    is_outpatient_measure = ("门诊就诊人次" in name or "门诊患者病历总数" in name) and measure in {"vis_cnt", "encounter_id", ""}
    if is_outpatient_measure:
        table = indicator_hdw_targets.get(atom_code, "")
        if not table:
            for dws_table in dws_tables_from_details(details):
                table = dws_hdw_tables.get(dws_table, "")
                if table:
                    break
        if not table or table not in available_public_tables:
            return {}
        target = SHARED_MEASURE_TARGETS["outp_visit_count"]
        return {
            "table": table,
            "flag": "",
            "measure_field": target["measure_field"],
            "measure_description": target["description"],
            "query_kind": "record_count",
        }
    return {}


def query_flag_counts(cur, table: str, flag: str) -> dict[str, Any]:
    if not table or not flag:
        return {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": ""}
    condition = "coalesce(is_del, 0) = 0"
    flag_expr = f"trim({flag}::text)"
    sql = f"""
        select
          count(*) as total,
          count(*) filter (where {flag_expr} = '98175') as yes_count,
          count(*) filter (where {flag_expr} = '98176') as no_count,
          count(*) filter (
            where {flag} is not null and {flag_expr} <> '' and {flag_expr} not in ('98175','98176')
          ) as other_count
        from public.{table}
        where {condition}
    """
    cur.execute(sql)
    total, yes, no, other = cur.fetchone()
    return {
        "status": "ok",
        "total": int(total or 0),
        "yes": int(yes or 0),
        "no": int(no or 0),
        "other": int(other or 0),
        "condition": condition,
        "business_time": business_time_for_table(table),
    }


def query_record_count(cur, table: str, measure_field: str) -> dict[str, Any]:
    if not table:
        return {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": ""}
    condition = "coalesce(is_del, 0) = 0"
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
        "business_time": business_time_for_table(table),
        "measure_field": measure_field,
        "query_kind": "record_count",
    }


def target_count_key(target: dict[str, str]) -> str:
    table = clean(target.get("table"))
    flag = clean(target.get("flag"))
    if flag:
        return f"{table}.{flag}"
    measure = clean(target.get("measure_field")) or "_record_count"
    return f"{table}.{measure}#record_count"


def business_time_for_table(table: str) -> str:
    if table == "mahp_qctag_hrc" or table.endswith("_hrc"):
        return "统计日期"
    if table == "bi_his_inbed_daily":
        return "床位统计日期"
    if table in {"outp_encounter", "outp_qctag_enc"}:
        return "就诊时间"
    return "出院时间"


def find_atom_flag(atom_row: dict[str, Any], details: list[dict[str, Any]]) -> str:
    name = clean(atom_row.get("指标名称（caliber_name）"))
    measure = clean(atom_row.get("_measure_field")).lower()
    candidates: list[str] = []
    for row in details:
        target_level = clean(row.get("目标层级"))
        target_field = clean(row.get("目标字段")).lower()
        source_field = clean(row.get("来源字段")).lower()
        if target_level == "ADS" and target_field == measure and source_field.endswith("_flag"):
            return FLAG_ALIASES.get(source_field, source_field)
        if source_field.endswith("_flag"):
            candidates.append(FLAG_ALIASES.get(source_field, source_field))
    if measure == "actual_work_duration":
        if "住院" in name:
            return "ip_admin_flag"
        if "门诊" in name:
            return "op_admin_flag"
        if "编码" in name:
            return "coder_flag"
    if measure.endswith("_cnt"):
        return FLAG_ALIASES.get(f"{measure[:-4]}_flag", f"{measure[:-4]}_flag")
    return FLAG_ALIASES.get(candidates[0], candidates[0]) if candidates else ""


def catalog_dependency_text(record: dict[str, Any] | None) -> str:
    if not record:
        return ""
    raw_values: list[str] = []
    for entry in (record.get("dependent_dict_entries") or []) + (record.get("dependent_term_entries") or []):
        if isinstance(entry, str):
            raw_values.append(entry)
        elif isinstance(entry, dict):
            raw_values.append(clean(entry.get("dict_name") or entry.get("term_name") or entry.get("name") or entry.get("value")))
    raw_values.extend([clean(record.get("dependent_dicts")), clean(record.get("dependent_terms")), clean(record.get("tag_requirement"))])
    raw = "；".join(raw_values)
    selected: list[str] = []
    if re.search(r"ICD-?10|诊断|主诊断|疾病", raw, flags=re.IGNORECASE):
        selected.append("ICD-10诊断字典")
    if re.search(r"ICD-?9|手术|操作", raw, flags=re.IGNORECASE):
        selected.append("ICD-9-CM-3手术操作字典")
    if re.search(r"术语|DICT_|TAG:|标志|编码|等级", raw, flags=re.IGNORECASE):
        selected.append("标准术语字典")
    if re.search(r"TNM|分期|肿瘤", raw, flags=re.IGNORECASE):
        selected.append("肿瘤TNM/分期结构化值集")
    if re.search(r"医嘱|药|抗菌|化疗|治疗", raw, flags=re.IGNORECASE):
        selected.append("医嘱项目/药品治疗规则字典")
    if re.search(r"检查|影像|CT|MRI|放射|植入物", raw, flags=re.IGNORECASE):
        selected.append("检查项目/影像项目规则字典")
    if re.search(r"检验|分子病理|细菌培养", raw, flags=re.IGNORECASE):
        selected.append("检验项目/分子病理项目规则字典")
    if re.search(r"病理诊断|病理项目|病理", raw, flags=re.IGNORECASE):
        selected.append("病理诊断/病理项目规则字典")
    if re.search(r"住院|出院|转归|归档|病案|病历", raw, flags=re.IGNORECASE):
        selected.append("住院就诊/出院转归业务字典")
    return "\n".join(item for item in ALLOWED_DEPENDENCY_DICTIONARIES if item in selected)


def policy_requirement(record: dict[str, Any] | None, name: str) -> str:
    if not record:
        return f"需补充知识库：{PROFESSION}指标清单未匹配到{name}的政策要求"
    return clean(record.get("definition_original")) or clean(record.get("formula_original")) or f"按{PROFESSION}指标清单统计{name}"


def policy_explanation(record: dict[str, Any] | None) -> str:
    if not record:
        return f"需补充知识库：{PROFESSION}指标清单未匹配到政策说明"
    return clean(record.get("explanation_original")) or "指标清单未提供单独政策说明"


def business_standard_lines(record: dict[str, Any] | None, indicator_name: str) -> list[str]:
    current_name = indicator_name or clean((record or {}).get("indicator_name")) or clean((record or {}).get("published_indicator_name"))
    if not record:
        return [
            f"需补充知识库记录后核对{current_name}统计对象",
            f"需补充知识库记录后核对{current_name}计数规则",
            f"需补充知识库记录后核对{current_name}统计范围和排除条件",
        ]
    definition = clean(record.get("definition_original")) or clean(record.get("biz_logic"))
    calculation = clean(record.get("biz_calculation")) or clean(record.get("formula_original"))
    filters = clean(record.get("biz_filter_condition")) or clean(record.get("tag_requirement"))
    return [
        business_friendly_text(definition or f"统计{current_name}"),
        business_friendly_text(calculation or "按指标清单公式计算，统计对象以当前指标业务定义为准"),
        business_friendly_text(filters or f"统计范围与统计期、机构范围和{PROFESSION}口径保持一致"),
    ]


def business_friendly_text(text: str) -> str:
    text = clean(text)
    if not text:
        return ""
    parts = re.split(r"[\n]+", text)
    cleaned: list[str] = []
    for part in parts:
        item = clean(part)
        if not item:
            continue
        item = re.sub(r"DICT:(?:DICT_DEPT\.)?DeptType\s*∈\s*\{([^}]+)\}", r"字典条件：科室类型为\1", item, flags=re.IGNORECASE)
        item = re.sub(r"TERM:ICD-10\.[^∈；;{}]+\s*∈\s*\{([^}]+)\}", r"诊断编码范围：\1", item, flags=re.IGNORECASE)
        item = re.sub(r"TERM:ICD-9-CM-3\.[^∈；;{}]+\s*∈\s*\{([^}]+)\}", r"手术操作编码范围：\1", item, flags=re.IGNORECASE)
        item = re.sub(r"TERM:([^∈；;{}]+)\s*∈\s*\{([^}]+)\}", r"术语条件：\1为\2", item, flags=re.IGNORECASE)
        item = re.sub(r"TAG[:：]\s*", "标签条件：", item, flags=re.IGNORECASE)
        item = item.replace(";", "；")
        item = re.sub(r"\s*=\s*是(?=；|$)", "", item)
        item = re.sub(r"^TAG[:：]\s*", "", item, flags=re.IGNORECASE)
        item = re.sub(r"^DICT[:：]\s*DICT_[A-Za-z0-9_]+\.", "", item, flags=re.IGNORECASE)
        item = re.sub(r"\bDICT_[A-Za-z0-9_]+\.?", "", item)
        item = re.sub(r"\s*=\s*是\s*$", "为是", item)
        item = re.sub(r"\s*=\s*", "为", item)
        item = item.replace("为是", "为是")
        if item.endswith("为是"):
            item = f"满足{item[:-2]}"
        cleaned.append(item)
    return "；".join(cleaned)


def numbered_rules(lines: list[str]) -> str:
    return "\n".join(f"{idx}、{line}" for idx, line in enumerate(lines, 1) if clean(line))


def business_standard(record: dict[str, Any] | None, indicator_name: str) -> str:
    return numbered_rules(business_standard_lines(record, indicator_name))


def atom_relation_name(index: int) -> str:
    if index == 0:
        return "分子"
    if index == 1:
        return "分母"
    return f"原子指标{index + 1}"


def composite_business_standard(
    formula_atoms: list[str],
    atoms: dict[str, dict[str, Any]],
    records: list[dict[str, Any]],
    canvas_record: dict[str, Any] | None,
    canvas_name: str,
) -> str:
    lines: list[str] = []
    for atom_idx, atom_code in enumerate(formula_atoms):
        atom_row = atoms.get(atom_code) or {}
        atom_name = clean(atom_row.get("指标名称（caliber_name）")) or atom_code
        atom_record = match_catalog_by_name(records, atom_name)
        atom_lines = business_standard_lines(atom_record, atom_name)
        if atom_lines:
            atom_lines[0] = f"{atom_relation_name(atom_idx)}：{atom_lines[0]}"
        lines.extend(atom_lines)
    if not lines:
        lines = business_standard_lines(canvas_record, canvas_name)
    return numbered_rules(lines)


def business_calc(record: dict[str, Any] | None, numerator_name: str, denominator_name: str) -> str:
    if record:
        calc = clean(record.get("biz_calculation")) or clean(record.get("formula_original"))
        if calc:
            return calc
    if numerator_name and denominator_name:
        return f"{numerator_name} / {denominator_name}"
    return "按指标清单公式和画布依赖原子指标计算"


def reform_type_and_method(need_reform: bool, detail_tables: str, indicator_name: str) -> tuple[str, str]:
    if not need_reform:
        return "无需改造", "无"
    lower = detail_tables.lower()
    medical_record_markers = ("emr", "medical_record", "病历", "电子病历", "病程", "出院记录", "入院记录")
    if any(marker in lower or marker in detail_tables for marker in medical_record_markers):
        return "病历模板", f"增加病历节点：{indicator_name}结构化记录节点"
    if any(token in lower for token in ("assessment", "assess", "scale", "form", "eval")) or "评估" in detail_tables:
        return "评估表单", f"增加评估表单：{indicator_name}评估表单"
    return "系统功能", f"增加系统功能：{indicator_name}数据采集与质控标识维护功能"


def output_status_text(table: str, flag: str, count: dict[str, Any]) -> str:
    if not table:
        return "否：未能定位现场HDW结果表，需补充画布指标到HDW结果字段的映射后再连库统计"
    if not flag:
        if count.get("status") != "ok":
            return f"否：未能完成现场库查询，需连接数据库后统计public.{table}的记录数或度量字段"
        prefix = "是" if count.get("total", 0) > 0 else "否"
        measure = clean(count.get("measure_field")) or "记录数"
        return (
            f"{prefix}：HDW表=public.{table}，HDW_FLAG=不涉及 FLAG 字段，"
            f"度量字段={measure}，记录数={count.get('total', 0)}，业务时间={count.get('business_time')}，"
            f"查询条件={count.get('condition')}"
        )
    if count.get("status") != "ok":
        return f"否：未能完成现场库查询，需连接数据库后统计public.{table}.{flag}的98175有效命中数、98176未命中数、其他非空异常值数和总记录数"
    prefix = "是" if count.get("yes", 0) > 0 else "否"
    return (
        f"{prefix}：HDW表=public.{table}，HDW_FLAG={flag}，98175命中数={count.get('yes', 0)}，"
        f"98176未命中数={count.get('no', 0)}，其他非空异常值数={count.get('other', 0)}，"
        f"总记录数={count.get('total', 0)}，业务时间={count.get('business_time')}"
    )


def row_context(
    *,
    code: str,
    name: str,
    display_name: str,
    row_kind: str,
    parent_name: str,
    record: dict[str, Any] | None,
    numerator_name: str,
    denominator_name: str,
    hdw_table: str,
    flag: str,
    measure_field: str,
    count: dict[str, Any],
    source_system: str,
    detail_tables: str,
    source_evidence: str,
    hdw_comment: str,
    business_standard_override: str = "",
) -> dict[str, Any]:
    db_ok = count.get("status") == "ok"
    has_output = db_ok and (count.get("yes", 0) > 0 if flag else count.get("total", 0) > 0)
    need_reform = not has_output
    reform_type, reform_method = reform_type_and_method(need_reform, detail_tables, display_name or name)
    output_status = output_status_text(hdw_table, flag, count)
    repair_category = "无需修复" if has_output else "需业务确认"
    fixed_status = (
        "不需修复：该指标已有98175有效命中，现有数据结果可支撑业务校验"
        if has_output and flag
        else "不需修复：该指标对应HDW结果表已有记录，现有数据结果可支撑业务校验"
        if has_output
        else "未修复：该指标98175有效命中数为0，需业务确认是否应在当前统计期出数"
        if db_ok and flag
        else "未修复：该指标对应HDW结果表记录数为0，需业务确认是否应在当前统计期出数"
        if db_ok
        else "无法自动修复：缺少现场结果表或标志字段映射证据"
        if not hdw_table
        else "未完成：数据库连接受限，尚未完成现场库出数校验"
    )
    reason = (
        "现场库存在98175有效命中，现有业务系统来源和ETL结果可支撑该指标。"
        if has_output and flag
        else "现场库对应HDW结果表已有记录，现有业务系统来源和ETL结果可支撑该指标。"
        if has_output
        else "现场库无98175有效命中；需质控科核对该指标是否应出数，并由业务系统补齐采集或由ETL补齐映射。"
        if db_ok and flag
        else "现场库对应HDW结果表记录数为0；需质控科核对该指标是否应出数，并由业务系统补齐采集或由ETL补齐映射。"
        if db_ok
        else "缺少现场结果表或标志字段映射证据，不能仅凭指标名称或非空值判断是否有效命中。"
        if not hdw_table
        else f"已定位HDW表和FLAG字段，但数据库访问未完成，不能仅凭非空或静态脚本判断{flag}是否有效命中。"
    )
    relation_note = f"；对应复合指标：{parent_name}" if row_kind == "原子指标" and parent_name else ""
    result = (
        f"已校验：使用{CANVAS_DISPLAY_NAME}画布、{PROFESSION}指标清单、专科质控子作业脚本和现场库规则。"
        + (
            f"按98175=有效命中、98176=否统计，98175命中数={count.get('yes', 0)}，"
            f"98176未命中数={count.get('no', 0)}，其他非空异常值数={count.get('other', 0)}{relation_note}。"
            if flag
            else f"该指标不涉及 FLAG 字段，按HDW结果表记录数统计，记录数={count.get('total', 0)}{relation_note}。"
        )
        if db_ok
        else (
            f"未完成现场库校验：已用{CANVAS_DISPLAY_NAME}画布、{PROFESSION}指标清单和专科质控子作业脚本完成静态定位；"
            "需补跑现场库查询后才能形成最终出数结论。"
        )
    )
    indicator_type = clean((record or {}).get("indicator_type")) or row_kind
    reform_system = "是" if need_reform else "否"
    if need_reform and flag:
        label_name = clean(hdw_comment) or display_name or name
        reform_method = f"增加{label_name}标签结构化记录"
    if need_reform and "出院人次" in (display_name or name) and ("编码" in business_standard(record, name) or "编码" in policy_requirement(record, name)):
        reform_method = "确认手术编码和诊断编码"
    if indicator_type == "复合指标" or row_kind == "复合指标":
        reform_system = ""
        reform_type = ""
        reform_method = ""
    return {
        "序号": "",
        "专业": PROFESSION,
        "所属业务域": clean((record or {}).get("business_domain_name")) or PROFESSION,
        "指标编码": code,
        "指标名称": display_name,
        "指标类型": indicator_type,
        "发文指标名称": clean((record or {}).get("published_indicator_name")) or ("未单独发文命名：沿用原子指标名称" if row_kind == "原子指标" else "未单独发文命名：沿用指标名称"),
        "政策要求": policy_requirement(record, name),
        "政策说明": policy_explanation(record),
        "业务规范": business_standard_override or business_standard(record, name),
        "业务计算标准": business_calc(record, numerator_name, denominator_name),
        "统计时间": business_time_for_table(hdw_table),
        "数据来源系统": source_system,
        "数据来源明细表": detail_tables,
        "依赖的数据字典": catalog_dependency_text(record),
        "ODS缺表提示": "不缺表：DF专科质控子作业脚本已解析到实际ODS来源表" if detail_tables.startswith("ods_") else "缺表：需补充实际HDW-ETL脚本使用的ODS来源表",
        "HDW表": f"public.{hdw_table}" if hdw_table else "需补充HDW字段映射：未定位HDW结果表",
        "HDW_FLAG字段": flag or ("不涉及 FLAG 字段" if hdw_table else "需补充HDW字段映射：未定位FLAG字段"),
        "HDW字段中文注释": hdw_comment or "需补充 HDW 元数据：字段缺少中文注释",
        "是否出数": output_status,
        "校验修复结果": result,
        "修复建议分类": repair_category,
        "建议或不建议原因": reason,
        "是否已修复": fixed_status,
        "业务系统是否需要改造": reform_system,
        "改造类型": reform_type,
        "改造方式": reform_method,
    }


def build_rows(require_db: bool) -> tuple[list[dict[str, Any]], list[str], dict[str, dict[str, Any]]]:
    canvas_rows, atoms, expansion_map = load_canvas_data()
    detail_map = load_dependency_detail()
    dependency_tables = load_dependency_table_summary()
    records = load_profession_records()
    hdw_comments = load_hdw_field_comments()
    df_sources = parse_df_sources(load_ods_table_comments_cached())
    indicator_hdw_targets = load_indicator_hdw_layer_targets()
    dws_hdw_tables = load_dws_hdw_source_tables()

    flag_counts: dict[str, dict[str, Any]] = {}
    table_columns: dict[str, set[str]] = {}
    available_public_tables: set[str] = set()
    db_error = ""
    try:
        conn = connect_db()
        conn.set_session(readonly=True, autocommit=True)
        cur = conn.cursor()
        table_columns = load_public_flag_columns(cur)
        candidate_tables = set(indicator_hdw_targets.values()) | set(dws_hdw_tables.values())
        for table in candidate_tables:
            if public_table_exists(cur, table):
                available_public_tables.add(table)
    except Exception as exc:
        if require_db:
            raise
        db_error = f"{type(exc).__name__}: {exc}"
        cur = None
        conn = None

    atom_target_map: dict[str, dict[str, str]] = {}
    all_flags: set[tuple[str, str]] = set()
    all_measures: set[tuple[str, str]] = set()
    for atom_code, atom_row in atoms.items():
        target = resolve_atom_target(
            atom_code,
            atom_row,
            detail_map.get(atom_code, []),
            table_columns,
            available_public_tables,
            indicator_hdw_targets,
            dws_hdw_tables,
        )
        atom_target_map[atom_code] = target
        if target.get("flag") and target.get("table"):
            table = target["table"]
            flag = target["flag"]
            all_flags.add((table, flag))
        elif target.get("table") and target.get("measure_field"):
            all_measures.add((target["table"], target["measure_field"]))

    if cur is not None:
        for table, flag in sorted(all_flags):
            flag_counts[f"{table}.{flag}"] = query_flag_counts(cur, table, flag)
        for table, measure_field in sorted(all_measures):
            flag_counts[f"{table}.{measure_field}#record_count"] = query_record_count(cur, table, measure_field)
        cur.close()
        conn.close()
    else:
        for table, flag in sorted(all_flags):
            flag_counts[f"{table}.{flag}"] = {
                "status": "db_unavailable",
                "total": 0,
                "yes": 0,
                "no": 0,
                "other": 0,
                "business_time": business_time_for_table(table),
                "error": db_error,
            }
        for table, measure_field in sorted(all_measures):
            flag_counts[f"{table}.{measure_field}#record_count"] = {
                "status": "db_unavailable",
                "total": 0,
                "yes": 0,
                "no": 0,
                "other": 0,
                "business_time": business_time_for_table(table),
                "measure_field": measure_field,
                "query_kind": "record_count",
                "error": db_error,
            }

    output_rows: list[dict[str, Any]] = []
    for canvas_row in canvas_rows:
        canvas_code = clean(canvas_row.get("指标id（caliber_code）"))
        canvas_name = clean(canvas_row.get("指标名称（caliber_name）"))
        formula = clean(canvas_row.get("指标计算公式(depend_indicator)"))
        formula_atoms = parse_formula_atoms(formula)
        if formula and not formula_atoms:
            formula_atoms = expansion_map.get(canvas_code, [])
        numerator_name = clean(atoms.get(formula_atoms[0], {}).get("指标名称（caliber_name）")) if formula_atoms else ""
        denominator_name = clean(atoms.get(formula_atoms[1], {}).get("指标名称（caliber_name）")) if len(formula_atoms) > 1 else ""
        canvas_record = match_catalog_by_name(records, canvas_name)
        row_kind = "复合指标" if formula_atoms and len(formula_atoms) > 1 else "原子指标"

        primary_atom = formula_atoms[0] if formula_atoms else canvas_code
        mapping = atom_target_map.get(primary_atom, {})
        hdw_table = mapping.get("table", "")
        flag = mapping.get("flag", "")
        measure_field = mapping.get("measure_field", "")
        source_system, detail_tables, source_evidence = source_evidence_for_tables([hdw_table], df_sources, dependency_tables.get(primary_atom, []))
        count = flag_counts.get(target_count_key(mapping), {"status": "not_found", "yes": 0, "no": 0, "other": 0, "total": 0})
        hdw_comment = hdw_comments.get((hdw_table, flag), "") if flag else hdw_comments.get((hdw_table, measure_field), "") or mapping.get("measure_description", "")
        composite_standard = (
            composite_business_standard(formula_atoms, atoms, records, canvas_record, canvas_name) if row_kind == "复合指标" else ""
        )
        output_rows.append(
            row_context(
                code=canvas_code,
                name=canvas_name,
                display_name=strip_version(canvas_name),
                row_kind=row_kind,
                parent_name="",
                record=canvas_record,
                numerator_name=numerator_name,
                denominator_name=denominator_name,
                hdw_table=hdw_table,
                flag=flag,
                measure_field=measure_field,
                count=count,
                source_system=source_system,
                detail_tables=detail_tables,
                source_evidence=source_evidence,
                hdw_comment=hdw_comment,
                business_standard_override=composite_standard,
            )
        )

        for atom_code in formula_atoms:
            atom_row = atoms.get(atom_code) or {}
            atom_name = clean(atom_row.get("指标名称（caliber_name）")) or atom_code
            atom_record = match_catalog_by_name(records, atom_name)
            mapping = atom_target_map.get(atom_code, {})
            hdw_table = mapping.get("table", "")
            flag = mapping.get("flag", "")
            measure_field = mapping.get("measure_field", "")
            source_system, detail_tables, source_evidence = source_evidence_for_tables([hdw_table], df_sources, dependency_tables.get(atom_code, []))
            count = flag_counts.get(target_count_key(mapping), {"status": "not_found", "yes": 0, "no": 0, "other": 0, "total": 0})
            hdw_comment = hdw_comments.get((hdw_table, flag), "") if flag else hdw_comments.get((hdw_table, measure_field), "") or mapping.get("measure_description", "")
            output_rows.append(
                row_context(
                    code=atom_code,
                    name=atom_name,
                    display_name=strip_version(atom_name),
                    row_kind="原子指标",
                    parent_name=strip_version(canvas_name),
                    record=atom_record,
                    numerator_name="",
                    denominator_name="",
                    hdw_table=hdw_table,
                    flag=flag,
                    measure_field=measure_field,
                    count=count,
                    source_system=source_system,
                    detail_tables=detail_tables,
                    source_evidence=source_evidence,
                    hdw_comment=hdw_comment,
                )
            )

    for idx, row in enumerate(output_rows, 1):
        row["序号"] = idx
    return output_rows, [db_error] if db_error else [], flag_counts


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--allow-db-missing", action="store_true", help="generate a draft JSON when database access is unavailable")
    args = parser.parse_args()
    rows, errors, flag_counts = build_rows(require_db=not args.allow_db_missing)
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps({"headers": HEADERS, "rows": rows, "db_errors": errors}, ensure_ascii=False, indent=2), encoding="utf-8")
    FLAG_COUNTS_JSON.write_text(json.dumps(flag_counts, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"output": str(OUT_JSON), "rows": len(rows), "columns": len(HEADERS), "db_errors": errors}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
