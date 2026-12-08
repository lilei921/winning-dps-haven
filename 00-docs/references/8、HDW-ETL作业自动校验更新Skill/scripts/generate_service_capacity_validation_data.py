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


OUT_JSON = ROOT / "tmp" / "service_capacity_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "service_capacity_validation_flag_counts.json"

CATALOG_PROFESSION = "医疗服务能力与医院质量安全指标"
OUTPUT_PROFESSION = "医疗服务能力与医院质量安全"
CATALOG_ARCHIVE_DIR = "医疗服务能力与医院质量安全指标_00"

CANVAS_DIRS = [
    ("医疗质量安全核心制度落实情况监测指标_2025版_skills", "医疗质量安全核心制度落实情况监测指标（2025年版）-skills"),
    ("医疗服务能力6_skills", "医疗服务能力6-skills"),
]
QUALITY_CANVAS_NAMES = {
    "医院质量指标7-skills",
    "年度国家医疗质量安全目标改进情况（2025年）-skills",
    "医疗安全指标（年度医院获得性指标）8-skills",
}
QUALITY_DIR = "质量指标-2025"
DRG_MEASURE_MAP = {
    "drgs_type_no": "drgs_type_no",
    "weight": "weight",
    "drg_enrolled_qty": "drg_disch_flag",
    "actual_inp_total_days": "inp_day_count",
    "actual_total_fee": "inp_total_cost",
    "drg_lowrisk_death_pat_cnt": "drg_lowrisk_death_flag",
    "drg_lowrisk_pat_cnt": "drg_lowrisk_flag",
}

DF_SQL_ROOT = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest"
ODR_EXTRACT_STANDARD = base.BI_ROOT / "indicator-sql-generator" / "scripts" / "ODR-extract-standard.json"

CODE_KEY = "指标id（caliber_code）"
NAME_KEY = "指标名称（caliber_name）"
SQL_KEY = "指标计算sql（sql_middle）"
FORMULA_KEY = "指标计算公式(depend_indicator)"
ATOM_LIST_KEY = "原子指标清单"
EXPANSION_KEY = "展开明细"
SOURCE_CODE_KEY = "来源指标id（caliber_code）"
ATOM_CODE_KEY = "原子指标id（caliber_code）"

ALLOWED_DICTS = set(base.ALLOWED_DEPENDENCY_DICTIONARIES)


def configure_base() -> None:
    base.PROFESSION = CATALOG_PROFESSION
    base.CATALOG_ARCHIVE_DIR = CATALOG_ARCHIVE_DIR
    base.CANVAS_DISPLAY_NAME = "、".join([display for _, display in CANVAS_DIRS] + sorted(QUALITY_CANVAS_NAMES))
    base.OUT_JSON = OUT_JSON
    base.FLAG_COUNTS_JSON = FLAG_COUNTS_JSON


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def clean(value: Any) -> str:
    return base.clean(value)


def normalize_name(value: str) -> str:
    return base.normalize_name(value).replace("v2", "")


def parse_hsi_codes(text: str) -> list[str]:
    return re.findall(r"HSI\d+_\d+", clean(text))


def load_catalog_records() -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    path = ROOT / "references" / "profession-indicator-catalog" / "profession_indicator_catalog.records.jsonl"
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        if row.get("profession") == CATALOG_PROFESSION or row.get("archive_profession_dir") == CATALOG_ARCHIVE_DIR:
            records.append(row)
    return records


def add_canvas_row(
    row: dict[str, Any],
    canvas_name: str,
    canvas_rows: dict[str, dict[str, Any]],
    name_to_codes: dict[str, list[str]],
) -> None:
    code = clean(row.get(CODE_KEY))
    if not code:
        return
    item = dict(row)
    item["_canvas_name"] = canvas_name
    sql = clean(item.get(SQL_KEY))
    match = re.search(r"\b(sum|count)\s*\(\s*(?:distinct\s+)?([a-zA-Z_][\w]*)", sql, flags=re.IGNORECASE)
    item["_measure_method"] = match.group(1).lower() if match else ""
    item["_measure_field"] = match.group(2).lower() if match else ""
    canvas_rows.setdefault(code, item)
    for name in [clean(item.get(NAME_KEY))]:
        norm = normalize_name(name)
        if norm and code not in name_to_codes[norm]:
            name_to_codes[norm].append(code)


def load_quality_canvas_codes() -> set[str]:
    path = (
        base.BI_ROOT
        / "canvas-indicator-statistics"
        / "output"
        / QUALITY_DIR
        / "质量指标-2025画布对应指标-含指标名称.json"
    )
    payload = read_json(path)
    codes: set[str] = set()
    for row in payload.get("画布汇总", []):
        if clean(row.get("画布名称")) not in QUALITY_CANVAS_NAMES:
            continue
        codes.update(parse_hsi_codes(clean(row.get("指标代码名称清单"))))
    return codes


def load_canvas_index() -> tuple[dict[str, dict[str, Any]], dict[str, list[str]], dict[str, list[str]]]:
    canvas_rows: dict[str, dict[str, Any]] = {}
    name_to_codes: dict[str, list[str]] = defaultdict(list)
    expansion_map: dict[str, list[str]] = defaultdict(list)

    for canvas_dir, canvas_name in CANVAS_DIRS:
        root = base.BI_ROOT / "canvas-indicator-statistics" / "output" / canvas_dir
        for row in read_json(root / "画布指标清单.json"):
            add_canvas_row(row, canvas_name, canvas_rows, name_to_codes)
        atom_payload = read_json(root / "画布指标清单-原子指标.json")
        for row in atom_payload.get(ATOM_LIST_KEY, []):
            add_canvas_row(row, canvas_name, canvas_rows, name_to_codes)
        for row in atom_payload.get(EXPANSION_KEY, []):
            source = clean(row.get(SOURCE_CODE_KEY))
            atom = clean(row.get(ATOM_CODE_KEY))
            if source and atom and atom not in expansion_map[source]:
                expansion_map[source].append(atom)

    quality_codes = load_quality_canvas_codes()
    quality_root = base.BI_ROOT / "canvas-indicator-statistics" / "output" / QUALITY_DIR
    for row in read_json(quality_root / "画布指标清单.json"):
        code = clean(row.get(CODE_KEY))
        if code in quality_codes:
            add_canvas_row(row, QUALITY_DIR, canvas_rows, name_to_codes)
    atom_payload = read_json(quality_root / "画布指标清单-原子指标.json")
    needed_atoms = set(quality_codes)
    for row in read_json(quality_root / "画布指标清单.json"):
        if clean(row.get(CODE_KEY)) in quality_codes:
            needed_atoms.update(parse_hsi_codes(clean(row.get(FORMULA_KEY))))
    for row in atom_payload.get(EXPANSION_KEY, []):
        source = clean(row.get(SOURCE_CODE_KEY))
        atom = clean(row.get(ATOM_CODE_KEY))
        if source in quality_codes and atom:
            needed_atoms.add(atom)
            if atom not in expansion_map[source]:
                expansion_map[source].append(atom)
    for row in atom_payload.get(ATOM_LIST_KEY, []):
        code = clean(row.get(CODE_KEY))
        if code in needed_atoms:
            add_canvas_row(row, QUALITY_DIR, canvas_rows, name_to_codes)

    return canvas_rows, dict(name_to_codes), dict(expansion_map)


def match_hsi_code(record: dict[str, Any], name_to_codes: dict[str, list[str]]) -> str:
    for field in ("indicator_name", "atomic_indicator_name", "published_indicator_name"):
        norm = normalize_name(clean(record.get(field)))
        if norm and name_to_codes.get(norm):
            return name_to_codes[norm][0]
    wanted = [normalize_name(clean(record.get(field))) for field in ("indicator_name", "atomic_indicator_name", "published_indicator_name")]
    for norm, codes in name_to_codes.items():
        if any(name and (name in norm or norm in name) for name in wanted):
            return codes[0]
    return ""


def parse_df_sources_all(table_comments: dict[str, str]) -> dict[str, dict[str, Any]]:
    evidence: dict[str, dict[str, Any]] = {}
    if not DF_SQL_ROOT.exists():
        return evidence
    for path in sorted(DF_SQL_ROOT.glob("QC-*/*.sql")):
        text = path.read_text(encoding="utf-8", errors="replace")
        targets = re.findall(r"INSERT\s+INTO\s+public\.([A-Z0-9_]+)", text, flags=re.IGNORECASE)
        public_table = targets[-1].lower() if targets else re.sub(r"_60$", "", path.stem.lower())
        ods_tables = sorted(
            {
                match.group(0).lower()
                for match in re.finditer(r"\bods_[a-zA-Z0-9_]+\.[a-zA-Z_][\w]*\b", text, flags=re.IGNORECASE)
            }
        )
        item = evidence.setdefault(public_table, {"file": [], "tables": []})
        label = f"{path.parent.name}/{path.name}"
        if label not in item["file"]:
            item["file"].append(label)
        for table in ods_tables:
            if table not in item["tables"]:
                item["tables"].append(table)
    for item in evidence.values():
        item["detail_tables"] = "；".join(
            f"{table}({table_comments.get(table, '需补充ODS表中文名')})" for table in item["tables"]
        )
    return evidence


def load_odr_sql_map() -> dict[str, str]:
    if not ODR_EXTRACT_STANDARD.exists():
        return {}
    rows = read_json(ODR_EXTRACT_STANDARD)
    mapping: dict[str, str] = {}
    for row in rows if isinstance(rows, list) else []:
        table = clean(row.get("target_table")).lower()
        sql = clean(row.get("source_sql"))
        if table and sql:
            mapping[table] = sql
    return mapping


def source_tables_from_odr(table: str, odr_sql_map: dict[str, str], seen: set[str] | None = None) -> list[str]:
    seen = seen or set()
    table = clean(table).lower()
    if not table or table in seen:
        return []
    seen.add(table)
    sql = odr_sql_map.get(table, "")
    if not sql:
        return []
    result: list[str] = []
    for hdw in re.findall(r"@HDW_SCHEMA\.([A-Z0-9_]+)", sql, flags=re.IGNORECASE):
        t = hdw.lower()
        if t not in result:
            result.append(t)
    for public in re.findall(r"\bpublic\.([A-Z0-9_]+)", sql, flags=re.IGNORECASE):
        t = public.lower()
        if t not in result:
            result.append(t)
    for odr in re.findall(r"\b(?:ODR60\.)?(DWS_[A-Z0-9_]+|ADS_[A-Z0-9_]+)\b", sql, flags=re.IGNORECASE):
        for nested in source_tables_from_odr(odr.lower(), odr_sql_map, seen):
            if nested not in result:
                result.append(nested)
    return result


def alias_hdw_tables(sql: str) -> dict[str, str]:
    aliases: dict[str, str] = {}
    for match in re.finditer(r"\b(?:from|join)\s+@HDW_SCHEMA\.([A-Z0-9_]+)\s+([A-Z][A-Z0-9_]*)", sql, flags=re.IGNORECASE):
        aliases[match.group(2).upper()] = match.group(1).lower()
    return aliases


def first_dws_table(sql: str) -> str:
    match = re.search(r"\bfrom\s+(?:ODR60\.)?(DWS_[A-Z0-9_]+)\s+DWS\b", sql, flags=re.IGNORECASE)
    if match:
        return match.group(1).lower()
    match = re.search(r"\bfrom\s+(?:ODR60\.)?(DWS_[A-Z0-9_]+)\b", sql, flags=re.IGNORECASE)
    return match.group(1).lower() if match else ""


def dws_flag_for_ads_measure(ads_sql: str, measure_field: str) -> str:
    measure = clean(measure_field).upper()
    if not ads_sql or not measure:
        return ""
    alias_pattern = rf"\bAS\s+{re.escape(measure)}\b"
    for match in re.finditer(alias_pattern, ads_sql, flags=re.IGNORECASE):
        start = max(0, match.start() - 500)
        expr = ads_sql[start : match.start()]
        flag_matches = re.findall(r"\bDWS\.([A-Z0-9_]*FLAG)\b", expr, flags=re.IGNORECASE)
        if flag_matches:
            return flag_matches[-1].lower()
    return ""


def hdw_field_for_dws_field(dws_sql: str, dws_field: str) -> tuple[str, str]:
    wanted = clean(dws_field).upper()
    if not dws_sql or not wanted:
        return "", ""
    aliases = alias_hdw_tables(dws_sql)
    alias_pattern = rf"\bAS\s+{re.escape(wanted)}\b"
    for match in re.finditer(alias_pattern, dws_sql, flags=re.IGNORECASE):
        start = max(0, match.start() - 700)
        expr = dws_sql[start : match.start()]
        refs = re.findall(r"\b([A-Z][A-Z0-9_]*)\.([A-Z0-9_]+)\b", expr, flags=re.IGNORECASE)
        for alias, field in reversed(refs):
            table = aliases.get(alias.upper())
            if table:
                return table, field.lower()
    return "", ""


def resolve_odr_target(target: dict[str, str], odr_sql_map: dict[str, str]) -> dict[str, str]:
    table = clean(target.get("table")).lower()
    measure = clean(target.get("measure_field")).lower()
    if table.startswith("ads_drgs_") or table.startswith("dws_drgs_"):
        mapped = DRG_MEASURE_MAP.get(measure, measure)
        return {
            "table": "drgs_main_type",
            "flag": mapped if mapped.endswith("_flag") else "",
            "measure_field": "" if mapped.endswith("_flag") else mapped,
            "query_kind": "flag" if mapped.endswith("_flag") else "record_count",
        }
    if not table.startswith(("ads_", "dws_")):
        return target
    sql = odr_sql_map.get(table, "")
    dws_table = first_dws_table(sql)
    dws_flag = dws_flag_for_ads_measure(sql, measure)
    if dws_table and dws_flag:
        hdw_table, hdw_field = hdw_field_for_dws_field(odr_sql_map.get(dws_table, ""), dws_flag)
        if hdw_table and hdw_field:
            return {"table": hdw_table, "flag": hdw_field if hdw_field.endswith("_flag") else "", "measure_field": "" if hdw_field.endswith("_flag") else hdw_field, "query_kind": "flag" if hdw_field.endswith("_flag") else "record_count"}

    hdw_tables = [item for item in source_tables_from_odr(table, odr_sql_map) if not item.startswith(("ads_", "dws_"))]
    if hdw_tables:
        return {"table": hdw_tables[0], "flag": "", "measure_field": "", "query_kind": "record_count"}
    return target


def source_evidence(
    hdw_or_ads_table: str,
    record: dict[str, Any],
    df_sources: dict[str, dict[str, Any]],
    odr_sql_map: dict[str, str],
) -> tuple[str, str, str]:
    source_hdw_tables = [clean(hdw_or_ads_table).lower()]
    for table in source_tables_from_odr(hdw_or_ads_table, odr_sql_map):
        if table not in source_hdw_tables:
            source_hdw_tables.append(table)

    ods_tables: list[str] = []
    files: list[str] = []
    for table in source_hdw_tables:
        item = df_sources.get(table) or {}
        for ods_table in item.get("tables") or []:
            if ods_table not in ods_tables:
                ods_tables.append(ods_table)
        for file in item.get("file") or []:
            if file not in files:
                files.append(file)
        for relation_table in base.hdw_relation_ods_tables(table):
            if relation_table not in ods_tables:
                ods_tables.append(relation_table)

    if ods_tables:
        detail = "；".join(
            f"{table}({base.load_ods_table_comments_cached().get(table, '需补充ODS表中文名')})" for table in ods_tables
        )
        evidence = "DF专科质控子作业脚本：" + base.join_unique(files) if files else "ODR/DWS链路追溯到HDW-ETL来源ODS表"
        return base.source_system_from_ods(ods_tables), detail, evidence

    source_hint = clean(record.get("source_system_subject"))
    if source_hint.startswith("DRG."):
        return "DRG分组系统", "未解析到实际HDW-ETL脚本使用的ODS来源表", "指标清单源主题为DRG分组结果，需补充DRG结果落地脚本或ODS来源表证据"
    return (
        "需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名",
        "需从实际HDW-ETL脚本使用的ODS表识别来源表",
        "未解析到DF专科质控子作业或ODR/DWS链路对应的ODS来源",
    )


def target_from_sql(row: dict[str, Any]) -> dict[str, str]:
    sql = clean(row.get(SQL_KEY))
    table = ""
    for match in re.finditer(r"\bfrom\s+([a-zA-Z_][\w]*)", sql, flags=re.IGNORECASE):
        candidate = match.group(1).lower()
        if candidate not in {"select"}:
            table = candidate
            break
    measure = clean(row.get("_measure_field")).lower()
    if not measure:
        match = re.search(r"\bconcat\s*\(\s*([a-zA-Z_][\w]*)", sql, flags=re.IGNORECASE)
        measure = match.group(1).lower() if match else ""
    if not measure:
        match = re.search(r"\border\s+by\s+([a-zA-Z_][\w]*)", sql, flags=re.IGNORECASE)
        measure = match.group(1).lower() if match else ""
    query_kind = "record_count" if table else ""
    flag = measure if measure.endswith("_flag") else ""
    if flag:
        query_kind = "flag"
    return {"table": table, "flag": flag, "measure_field": "" if flag else measure, "query_kind": query_kind}


def table_columns(cur, table: str) -> set[str]:
    cur.execute(
        """
        select lower(column_name)
        from information_schema.columns
        where table_schema = 'public'
          and table_name = %s
        """,
        (table,),
    )
    return {row[0] for row in cur.fetchall()}


def query_measure_count(cur, table: str, measure_field: str) -> dict[str, Any]:
    if not table:
        return {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": ""}
    if not base.public_table_exists(cur, table):
        return {"status": "table_not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": ""}
    columns = table_columns(cur, table)
    field = clean(measure_field).lower()
    condition = "1 = 1"
    if "is_del" in columns:
        condition = "coalesce(is_del, 0) = 0"
    if field and field in columns:
        condition = f"{condition} and {field} is not null"
    elif field and field not in columns:
        return {
            "status": "field_not_found",
            "total": 0,
            "yes": 0,
            "no": 0,
            "other": 0,
            "business_time": "",
            "measure_field": field,
        }
    cur.execute(f"select count(*) from public.{table} where {condition}")
    total = int(cur.fetchone()[0] or 0)
    return {
        "status": "ok",
        "total": total,
        "yes": total,
        "no": 0,
        "other": 0,
        "condition": condition,
        "business_time": "",
        "measure_field": field or "记录数",
        "query_kind": "record_count",
    }


def query_targets(targets: dict[str, dict[str, str]], require_db: bool) -> tuple[dict[str, dict[str, Any]], list[str], set[str]]:
    counts: dict[str, dict[str, Any]] = {}
    errors: list[str] = []
    available_tables: set[str] = set()
    try:
        conn = base.connect_db()
        conn.set_session(readonly=True, autocommit=True)
        cur = conn.cursor()
        for table in sorted({target.get("table", "") for target in targets.values() if target.get("table")}):
            if base.public_table_exists(cur, table):
                available_tables.add(table)
        for key, target in sorted(targets.items()):
            table = target.get("table", "")
            flag = target.get("flag", "")
            measure = target.get("measure_field", "")
            if flag and table in available_tables:
                columns = table_columns(cur, table)
                if flag in columns:
                    counts[key] = base.query_flag_counts(cur, table, flag)
                else:
                    counts[key] = {
                        "status": "field_not_found",
                        "total": 0,
                        "yes": 0,
                        "no": 0,
                        "other": 0,
                        "business_time": "",
                        "measure_field": flag,
                    }
            elif table:
                counts[key] = query_measure_count(cur, table, measure)
            else:
                counts[key] = {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "business_time": ""}
        cur.close()
        conn.close()
    except Exception as exc:
        if require_db:
            raise
        errors.append(f"{type(exc).__name__}: {exc}")
        for key, target in targets.items():
            counts[key] = {
                "status": "db_unavailable",
                "total": 0,
                "yes": 0,
                "no": 0,
                "other": 0,
                "business_time": "",
                "measure_field": target.get("measure_field", ""),
                "error": errors[-1],
            }
    return counts, errors, available_tables


def target_key(target: dict[str, str]) -> str:
    table = target.get("table", "")
    flag = target.get("flag", "")
    measure = target.get("measure_field", "")
    if flag:
        return f"{table}.{flag}"
    if table and measure:
        return f"{table}.{measure}#record_count"
    if table:
        return f"{table}#record_count"
    return "missing"


def output_status(table: str, flag: str, measure: str, count: dict[str, Any], stat_time: str) -> str:
    if not table:
        return "否：未定位到可查询的HDW/ADS结果表，需补充指标到统计链路结果字段的映射后再连接数据库统计"
    if count.get("status") == "table_not_found":
        return f"否：现场库未查询到 public.{table}，需确认该结果表是否已落地"
    if count.get("status") == "field_not_found":
        return f"否：现场库 public.{table} 未查询到度量字段 {measure}，需确认统计链路字段映射"
    if count.get("status") != "ok":
        return f"否：未能完成现场库查询，需连接数据库后统计 public.{table} 的记录数或命中数"
    if flag:
        prefix = "是" if count.get("yes", 0) > 0 else "否"
        return (
            f"{prefix}：HDW表 public.{table}，HDW_FLAG={flag}，98175命中数={count.get('yes', 0)}，"
            f"98176未命中数={count.get('no', 0)}，其他非空异常值数={count.get('other', 0)}，"
            f"总记录数={count.get('total', 0)}，业务时间={stat_time}"
        )
    prefix = "是" if count.get("total", 0) > 0 else "否"
    field = measure or "记录数"
    return (
        f"{prefix}：HDW/ADS结果表 public.{table}，不涉及FLAG字段，度量字段={field}，"
        f"记录数={count.get('total', 0)}，业务时间={stat_time}，查询条件={count.get('condition', '')}"
    )


def dictionary_text(record: dict[str, Any]) -> str:
    raw = base.catalog_dependency_text(record)
    values = [item for item in re.split(r"[\n；;,]+", raw) if item in ALLOWED_DICTS]
    return "\n".join(dict.fromkeys(values))


def business_standard_for_record(record: dict[str, Any], by_code: dict[str, dict[str, Any]]) -> str:
    if clean(record.get("indicator_type")) != "复合指标":
        return base.business_standard(record, clean(record.get("indicator_name")))
    lines: list[str] = []
    for idx, code in enumerate([clean(record.get("numerator_indicator_code")), clean(record.get("denominator_indicator_code"))]):
        if not code or code == "/":
            continue
        sub = by_code.get(code)
        sub_lines = base.business_standard_lines(sub, clean((sub or {}).get("indicator_name")) or code)
        if sub_lines:
            label = "分子" if idx == 0 else "分母"
            sub_lines[0] = f"{label}：{sub_lines[0]}"
        lines.extend(sub_lines)
    return base.numbered_rules(lines or base.business_standard_lines(record, clean(record.get("indicator_name"))))


def reform_type_method(
    record: dict[str, Any],
    indicator_name: str,
    detail_tables: str,
    hdw_comment: str,
    has_output: bool,
) -> tuple[str, str, str]:
    if clean(record.get("indicator_type")) == "复合指标":
        return "", "", ""
    if has_output:
        return "否", "无需改造", "无"
    standard = business_standard_for_record(record, {clean(record.get("indicator_code")): record})
    if "出院人次" in indicator_name and any(token in standard for token in ("手术编码", "诊断编码", "ICD-10", "ICD-9-CM-3")):
        return "是", "系统功能", "确认手术编码和诊断编码"
    lower = detail_tables.lower()
    if any(token in lower or token in detail_tables for token in ("emr", "medical_record", "病历", "电子病历", "病程", "出院记录", "入院记录")):
        return "是", "病历模板", f"增加病历节点：{indicator_name}结构化记录节点"
    if any(token in lower for token in ("assessment", "assess", "scale", "form", "eval")) or "评估" in detail_tables:
        return "是", "评估表单", f"增加评估表单：{indicator_name}评估表单"
    label = clean(hdw_comment) or indicator_name
    if label and len(label) > 40:
        label = indicator_name
    return "是", "系统功能", f"增加{label}标签结构化记录"


def build_rows(require_db: bool) -> tuple[list[dict[str, Any]], list[str], dict[str, dict[str, Any]]]:
    configure_base()
    records = load_catalog_records()
    by_code = {clean(row.get("indicator_code")): row for row in records}
    canvas_rows, name_to_codes, expansion_map = load_canvas_index()
    df_sources = parse_df_sources_all(base.load_ods_table_comments_cached())
    odr_sql_map = load_odr_sql_map()
    hdw_comments = base.load_hdw_field_comments()

    record_targets: dict[str, dict[str, str]] = {}
    record_hsi: dict[str, str] = {}
    for record in records:
        record_key = clean(record.get("record_id"))
        hsi = match_hsi_code(record, name_to_codes)
        record_hsi[record_key] = hsi
        target = target_from_sql(canvas_rows.get(hsi, {})) if hsi else {"table": "", "flag": "", "measure_field": "", "query_kind": ""}
        target = resolve_odr_target(target, odr_sql_map)
        if not target.get("table") and clean(record.get("indicator_type")) == "复合指标":
            for dep_code in [clean(record.get("numerator_indicator_code")), clean(record.get("denominator_indicator_code"))]:
                dep = by_code.get(dep_code)
                dep_hsi = match_hsi_code(dep or {}, name_to_codes) if dep else ""
                dep_target = target_from_sql(canvas_rows.get(dep_hsi, {})) if dep_hsi else {"table": "", "flag": "", "measure_field": "", "query_kind": ""}
                dep_target = resolve_odr_target(dep_target, odr_sql_map)
                if dep_target.get("table"):
                    target = dep_target
                    break
        record_targets[record_key] = target

    query_targets_map = {target_key(target): target for target in record_targets.values() if target_key(target) != "missing"}
    flag_counts, errors, available_tables = query_targets(query_targets_map, require_db=require_db)

    rows: list[dict[str, Any]] = []
    for idx, record in enumerate(records, 1):
        record_key = clean(record.get("record_id"))
        hsi = record_hsi.get(record_key, "")
        target = record_targets.get(record_key, {})
        table = clean(target.get("table")).lower()
        flag = clean(target.get("flag")).lower()
        measure = clean(target.get("measure_field")).lower()
        count = flag_counts.get(target_key(target), {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0})
        stat_time = clean(record.get("biz_stat_time")) or base.business_time_for_table(table)
        source_system, detail_tables, source_note = source_evidence(table, record, df_sources, odr_sql_map)
        hdw_comment = hdw_comments.get((table, flag), "") if flag else hdw_comments.get((table, measure), "")
        if not hdw_comment and measure:
            hdw_comment = clean(record.get("indicator_name"))
        has_output = count.get("status") == "ok" and (count.get("yes", 0) > 0 if flag else count.get("total", 0) > 0)
        need_reform, reform_type, reform_method = reform_type_method(
            record,
            clean(record.get("indicator_name")),
            detail_tables,
            hdw_comment,
            has_output,
        )
        indicator_code = hsi or clean(record.get("indicator_code"))
        is_composite = clean(record.get("indicator_type")) == "复合指标"
        rows.append(
            {
                "序号": idx,
                "专业": OUTPUT_PROFESSION,
                "所属业务域": clean(record.get("business_domain_name")) or OUTPUT_PROFESSION,
                "指标编码": indicator_code,
                "指标名称": clean(record.get("indicator_name")) or clean(record.get("atomic_indicator_name")),
                "指标类型": clean(record.get("indicator_type")),
                "发文指标名称": clean(record.get("published_indicator_name")) or "指标清单未提供单独发文指标名称",
                "政策要求": base.policy_requirement(record, clean(record.get("indicator_name"))),
                "政策说明": base.policy_explanation(record),
                "业务规范": business_standard_for_record(record, by_code),
                "业务计算标准": base.business_calc(record, "", ""),
                "统计时间": stat_time or "指标清单未提供业务统计时间",
                "数据来源系统": source_system,
                "数据来源明细表": detail_tables,
                "依赖的数据字典": dictionary_text(record),
                "ODS缺表提示": (
                    "不缺表：已解析到实际ODS来源表"
                    if detail_tables.startswith("ods_")
                    else "缺表：需补充实际HDW-ETL脚本使用的ODS来源表"
                ),
                "HDW表": f"public.{table}" if table else "需补充HDW字段映射：未定位HDW/ADS结果表",
                "HDW_FLAG字段": flag or ("不涉及FLAG字段" if table else "需补充HDW字段映射：未定位FLAG或度量字段"),
                "HDW字段中文注释": hdw_comment or "需补充HDW元数据：字段缺少中文注释",
                "是否出数": output_status(table, flag, measure, count, stat_time),
                "校验修复结果": (
                    f"已校验：依据5个BI画布、医疗服务能力与医院质量安全指标清单、DF子作业脚本和现场库查询生成；{source_note}"
                    if count.get("status") == "ok"
                    else f"未形成出数结论：已完成静态定位，{source_note}；需补充结果表/字段或数据库查询证据"
                ),
                "修复建议分类": "无需修复" if has_output else "需业务确认",
                "建议或不建议原因": (
                    "现场库已有有效结果记录，可支撑业务核对"
                    if has_output
                    else "现场库未查询到有效结果记录或缺少结果表字段映射，需质控科核对是否应出数，并由业务系统或ETL补齐采集映射"
                ),
                "是否已修复": (
                    "不需要修复：当前结果已出数"
                    if has_output
                    else "未修复：需补充业务采集、ODS落地或统计链路映射后复核"
                ),
                "业务系统是否需要改造": "" if is_composite else need_reform,
                "改造类型": "" if is_composite else reform_type,
                "改造方式": "" if is_composite else reform_method,
            }
        )

    return rows, errors, flag_counts


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--allow-db-missing", action="store_true", help="generate a draft JSON when database access is unavailable")
    args = parser.parse_args()
    rows, errors, flag_counts = build_rows(require_db=not args.allow_db_missing)
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps({"headers": base.HEADERS, "rows": rows, "db_errors": errors}, ensure_ascii=False, indent=2), encoding="utf-8")
    FLAG_COUNTS_JSON.write_text(json.dumps(flag_counts, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"output": str(OUT_JSON), "rows": len(rows), "columns": len(base.HEADERS), "db_errors": errors}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
