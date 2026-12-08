#!/usr/bin/env python3
from __future__ import annotations

import json
import re
from collections import defaultdict
from pathlib import Path
from typing import Any

import psycopg2


ROOT = Path(__file__).resolve().parents[1]
BI_ROOT = ROOT.parent / "BI-skills"
DB_CONFIG = ROOT / "config" / "postgresql_connections.json"
DF_SQL_DIR = ROOT / "runs" / "specialty_qc_visible_transform_sql_export_latest"
OUT_JSON = ROOT / "tmp" / "neuro_validation_standard_output_data.json"
FLAG_COUNTS_JSON = ROOT / "tmp" / "neuro_validation_flag_counts.json"

PROFESSION = "神经系统"
CANVAS_NAME = "神经系统疾病医疗质量控制指标17-skills"
DEFAULT_START = "2026-01-01"
DEFAULT_END_EXCLUSIVE = "2026-07-01"
DEFAULT_END_DISPLAY = "2026-06-30"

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

PUBLIC_NEU_TABLES = [
    "neu_qctag_inp_ep_cse",
    "neu_qctag_inp_ci",
    "neu_qctag_inp_pd",
    "neu_qctag_inp_cas",
    "neu_qctag_inp_cag",
]


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def clean(value: Any) -> str:
    text = "" if value is None else str(value).strip()
    return "" if text == "/" else text


def normalize_name(value: str) -> str:
    text = clean(value)
    text = re.sub(r"v\d+$", "", text, flags=re.IGNORECASE)
    text = text.replace("（", "(").replace("）", ")")
    return re.sub(r"\s+", "", text)


def join_unique(values: list[str]) -> str:
    seen: list[str] = []
    for value in values:
        text = clean(value)
        if text and text not in seen:
            seen.append(text)
    return "；".join(seen)


def locate_single_dir(base: Path, suffix: str) -> Path:
    matches = sorted(base.glob(f"*{suffix}"))
    if not matches:
        raise SystemExit(f"missing BI-skills directory under {base}: *{suffix}")
    for path in matches:
        if "神经系统疾病医疗质量控制指标17" in path.name:
            return path
    return matches[0]


def load_profession_records() -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    path = ROOT / "references" / "profession-indicator-catalog" / "profession_indicator_catalog.records.jsonl"
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        if row.get("profession") == PROFESSION or row.get("archive_profession_dir") == "神经系统_08":
            rows.append(row)
    return rows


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
        ods_name = str(row.get("ods_name") or "").lower()
        table = str(row.get("table_name") or "").lower()
        if ods_name and table:
            comments[f"{ods_name}.{table}"] = clean(row.get("table_comment")) or "需补充ODS表中文名"
    return comments


def load_hdw_field_comments() -> dict[tuple[str, str], str]:
    comments: dict[tuple[str, str], str] = {}
    path = ROOT / "references" / "hdw-target-table-structure" / "hdw_target_table_structure.table_index.json"
    for table in read_json(path):
        table_name = str(table.get("table_name") or "").lower()
        if not table_name:
            continue
        for field in table.get("fields") or []:
            column = str(field.get("column_name") or "").lower()
            desc = clean(field.get("column_description"))
            if column and desc and (table_name, column) not in comments:
                comments[(table_name, column)] = desc
    return comments


def load_canvas_data() -> tuple[list[dict[str, Any]], dict[str, dict[str, Any]], dict[str, list[str]]]:
    canvas_dir = locate_single_dir(BI_ROOT / "canvas-indicator-statistics" / "output", "17_skills")
    canvas_rows = read_json(canvas_dir / "画布指标清单.json")
    atom_payload = read_json(canvas_dir / "画布指标清单-原子指标.json")
    atoms: dict[str, dict[str, Any]] = {}
    expansion_map: dict[str, list[str]] = defaultdict(list)
    for row in atom_payload.get("原子指标清单", []):
        code = clean(row.get("指标id（caliber_code）"))
        if not code:
            continue
        sql = clean(row.get("指标计算sql（sql_middle）"))
        measure = ""
        match = re.search(r"sum\s*\(\s*([a-zA-Z_][\w]*)\s*\)\s+\w+", sql, flags=re.IGNORECASE)
        if match:
            measure = match.group(1).lower()
        row["_measure_field"] = measure
        atoms[code] = row
    for row in atom_payload.get("展开明细", []):
        source = clean(row.get("来源指标id（caliber_code）"))
        atom = clean(row.get("原子指标id（caliber_code）"))
        if source and atom:
            expansion_map[source].append(atom)
    return canvas_rows, atoms, dict(expansion_map)


def load_dependency_detail() -> dict[str, list[dict[str, Any]]]:
    dep_dir = locate_single_dir(BI_ROOT / "indicator-dependency-generator" / "output", "17_skills")
    detail_rows = read_json(dep_dir / "指标四层依赖表字段明细.json")
    detail_map: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in detail_rows:
        code = clean(row.get("指标代码"))
        if code:
            detail_map[code].append(row)
    return dict(detail_map)


def parse_formula_atoms(formula: str) -> list[str]:
    return re.findall(r"HSI\d+_\d+", formula or "")


def find_atom_flag(atom_row: dict[str, Any], details: list[dict[str, Any]]) -> str:
    measure = clean(atom_row.get("_measure_field")).lower()
    for row in details:
        if clean(row.get("目标层级")) == "ADS" and clean(row.get("目标字段")).lower() == measure:
            source_field = clean(row.get("来源字段")).lower()
            if source_field.endswith("_flag") or source_field == "death_flag":
                return source_field
    if measure.endswith("_cnt"):
        return f"{measure[:-4]}_flag"
    return ""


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
          and (lower(column_name) like %s or lower(column_name) = 'death_flag')
        order by table_name, ordinal_position
        """,
        (PUBLIC_NEU_TABLES, "%\\_flag"),
    )
    mapping: dict[str, set[str]] = defaultdict(set)
    for table, column in cur.fetchall():
        mapping[table].add(column)
    return dict(mapping)


def flag_table(flag: str, table_columns: dict[str, set[str]]) -> str:
    for table, columns in table_columns.items():
        if flag in columns:
            return table
    return ""


def query_flag_counts(cur, table: str, flag: str) -> dict[str, Any]:
    if not table or not flag:
        return {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "condition": "", "business_time": ""}
    condition = "coalesce(is_del, 0) = 0"
    display_condition = condition
    cur.execute(
        """
        select 1
        from information_schema.columns
        where table_schema = 'public' and table_name = %s and column_name = 'discharge_at'
        """,
        (table,),
    )
    if cur.fetchone():
        condition += f" and discharge_at >= DATE '{DEFAULT_START}' and discharge_at < DATE '{DEFAULT_END_EXCLUSIVE}'"
    sql = f"""
        select
          count(*) as total,
          count(*) filter (where {flag} = '98175') as yes_count,
          count(*) filter (where {flag} = '98176') as no_count,
          count(*) filter (where {flag} is not null and trim({flag}) <> '' and {flag} not in ('98175','98176')) as other_count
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
        "display_condition": display_condition,
        "business_time": "出院时间",
    }


def parse_df_ods_tables(table_comments: dict[str, str]) -> dict[str, dict[str, Any]]:
    evidence: dict[str, dict[str, Any]] = {}
    for path in sorted(DF_SQL_DIR.rglob("NEU_QCTAG_INP_*_60.sql")):
        public_table = path.stem.lower()
        public_table = re.sub(r"_60$", "", public_table)
        text = path.read_text(encoding="utf-8", errors="replace")
        tables = sorted(
            {
                match.group(0).lower()
                for match in re.finditer(r"\bods_[a-zA-Z0-9_]+\.[a-zA-Z_][\w]*\b", text, flags=re.IGNORECASE)
            }
        )
        evidence[public_table] = {
            "file": str(path),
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
    if any(table.startswith("ods_lis.") or table.startswith("ods_wn_lis.") for table in tables):
        systems.append("临床检验LIS系统")
    return join_unique(systems) if systems else "需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名"


def source_evidence_for_tables(hdw_tables: list[str], df_sources: dict[str, dict[str, Any]]) -> tuple[str, str, str]:
    tables: list[str] = []
    evidence_files: list[str] = []
    for table in hdw_tables:
        item = df_sources.get(table) or {}
        for ods_table in item.get("tables") or []:
            if ods_table not in tables:
                tables.append(ods_table)
        if item.get("file"):
            evidence_files.append(Path(item["file"]).name)
    if tables:
        detail_tables = "；".join(
            f"{table}({load_ods_table_comments_cached().get(table, '需补充ODS表中文名')})" for table in tables
        )
        return source_system_from_ods(tables), detail_tables, f"DF专科质控子作业脚本：{join_unique(evidence_files)}"
    return (
        "需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名",
        "需从实际HDW-ETL脚本使用的ODS表识别来源表",
        "未解析到DF专科质控子作业ODS来源",
    )


_ODS_COMMENTS_CACHE: dict[str, str] | None = None


def load_ods_table_comments_cached() -> dict[str, str]:
    global _ODS_COMMENTS_CACHE
    if _ODS_COMMENTS_CACHE is None:
        _ODS_COMMENTS_CACHE = load_ods_table_comments()
    return _ODS_COMMENTS_CACHE


def catalog_dependency_text(record: dict[str, Any] | None) -> str:
    if not record:
        return "需补充指标清单：无法匹配依赖数据字典"
    entries = record.get("dependent_dict_entries") or []
    terms = record.get("dependent_term_entries") or []
    raw = clean(record.get("dependent_dicts")) or clean(record.get("dependent_terms"))
    values: list[str] = []
    for entry in entries + terms:
        if isinstance(entry, str) and clean(entry):
            values.append(clean(entry))
        elif isinstance(entry, dict):
            text = clean(entry.get("dict_name") or entry.get("term_name") or entry.get("name") or entry.get("value"))
            if text:
                values.append(text)
    if raw:
        values.append(raw)
    return join_unique(values) if values else "不依赖数据字典：直接使用结构化时间/数值字段"


def policy_requirement(record: dict[str, Any] | None, name: str) -> str:
    if not record:
        return f"需补充指标清单：未匹配到{name}的政策要求"
    definition = clean(record.get("definition_original"))
    formula = clean(record.get("formula_original"))
    return definition or formula or f"按神经系统指标清单统计{name}"


def policy_explanation(record: dict[str, Any] | None) -> str:
    if not record:
        return "需补充指标清单：无法匹配政策说明"
    explanation = clean(record.get("explanation_original"))
    return explanation if explanation else "指标清单未提供单独政策说明"


def business_standard_lines(record: dict[str, Any] | None, indicator_name: str) -> list[str]:
    current_name = indicator_name or clean((record or {}).get("indicator_name")) or clean((record or {}).get("published_indicator_name"))
    if not record:
        return [
            f"需补充指标清单记录后核对{current_name}统计对象",
            f"需补充指标清单记录后核对{current_name}计数规则",
            f"需补充指标清单记录后核对{current_name}统计范围和排除条件",
        ]
    definition = clean(record.get("definition_original")) or clean(record.get("biz_logic"))
    calculation = clean(record.get("biz_calculation")) or clean(record.get("formula_original"))
    filters = clean(record.get("biz_filter_condition")) or clean(record.get("tag_requirement"))
    return [
        definition or f"统计{current_name}",
        calculation or "按指标清单公式计算，统计对象以人次/人数定义为准",
        filters or "统计范围与统计期、机构范围和专科口径保持一致",
    ]


def numbered_rules(lines: list[str]) -> str:
    return "\n".join(f"{idx}、{line}" for idx, line in enumerate(lines, 1) if clean(line))


def business_standard(record: dict[str, Any] | None, indicator_name: str) -> str:
    return numbered_rules(business_standard_lines(record, indicator_name))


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
            relation_label = atom_relation_name(atom_idx)
            atom_lines[0] = f"{relation_label}：{atom_lines[0]}"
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
        return f"{numerator_name} / {denominator_name} × 100%"
    return "按指标清单公式和画布依赖原子指标计算"


def reform_type_and_method(need_reform: bool, detail_tables: str, indicator_name: str) -> tuple[str, str]:
    if not need_reform:
        return "无需改造", "无"
    lower = detail_tables.lower()
    medical_record_markers = ("emr", "medical_record", "病历", "电子病历", "病程", "出院记录", "入院记录")
    if any(marker in lower or marker in detail_tables for marker in medical_record_markers):
        return "病历模板", f"增加病历节点：{indicator_name}结构化记录节点"
    if any(token in lower for token in ("assessment", "assess", "scale", "form", "eval")):
        return "评估表单", f"增加评估表单：{indicator_name}评估表单"
    return "系统功能", f"增加系统功能：{indicator_name}数据采集与质控标识维护功能"


def atom_relation_name(index: int) -> str:
    if index == 0:
        return "分子"
    if index == 1:
        return "分母"
    return f"原子指标{index + 1}"


def row_context(
    *,
    code: str,
    name: str,
    display_name: str,
    row_kind: str,
    relation: str,
    parent_name: str,
    record: dict[str, Any] | None,
    numerator_name: str,
    denominator_name: str,
    hdw_table: str,
    flag: str,
    count: dict[str, Any],
    source_system: str,
    detail_tables: str,
    source_evidence: str,
    hdw_comment: str,
    business_standard_override: str = "",
) -> dict[str, Any]:
    has_output = count.get("yes", 0) > 0
    if flag and hdw_table and count.get("status") == "ok":
        prefix = "是" if has_output else "否"
        output_status = (
            f"{prefix}：HDW表=public.{hdw_table}，HDW_FLAG={flag}，"
            f"98175命中数={count.get('yes', 0)}，98176未命中数={count.get('no', 0)}，"
            f"其他非空异常值数={count.get('other', 0)}，总记录数={count.get('total', 0)}，"
            f"业务时间={count.get('business_time') or '出院时间'}，查询条件={count.get('display_condition') or count.get('condition', '')}"
        )
    else:
        output_status = f"否：未能定位{code}的HDW_FLAG字段，需补充四端SQL或字段映射证据"

    need_reform = not has_output
    reform_type, reform_method = reform_type_and_method(need_reform, detail_tables, display_name or name)
    repair_category = "无需修复" if has_output else "需业务确认"
    fixed_status = (
        f"不需修复：public.{hdw_table}.{flag} 已有98175命中"
        if has_output and hdw_table and flag
        else f"未修复：public.{hdw_table}.{flag} 98175命中数为0，需业务确认是否应采集该口径数据"
        if hdw_table and flag
        else "无法自动修复：缺少HDW_FLAG字段映射证据"
    )
    reason = (
        f"HDW_FLAG字段{flag}存在98175有效命中，现有业务系统来源和ETL结果可支撑该指标。"
        if has_output
        else f"HDW_FLAG字段{flag or '未定位'}无98175有效命中；需质控科核对该指标是否应在当前统计期出数，并由业务系统补齐采集或由ETL补齐映射。"
    )
    relation_note = f"；对应复合指标={parent_name}" if row_kind == "原子指标" else ""
    result = (
        f"已校验：使用BI-skills画布“{CANVAS_NAME}”、指标清单、DF专科质控子作业脚本和HDW现场库校验。"
        f"{source_evidence}。按98175=有效命中、98176=否统计，"
        f"98175命中数={count.get('yes', 0)}，98176未命中数={count.get('no', 0)}，"
        f"其他非空异常值数={count.get('other', 0)}{relation_note}。"
    )
    indicator_type = clean((record or {}).get("indicator_type"))
    if row_kind == "原子指标":
        indicator_type = indicator_type or "原子指标"
    else:
        indicator_type = indicator_type or "复合指标"
    return {
        "序号": "",
        "专业": PROFESSION,
        "所属业务域": clean((record or {}).get("specialty")) or "神经系统疾病医疗质量控制指标",
        "指标编码": code,
        "指标名称": display_name,
        "指标类型": indicator_type,
        "发文指标名称": clean((record or {}).get("published_indicator_name")) or ("沿用复合指标名称" if row_kind == "原子指标" else "未单独发文命名：沿用指标名称"),
        "政策要求": policy_requirement(record, name),
        "政策说明": policy_explanation(record),
        "业务规范": business_standard_override or business_standard(record, name),
        "业务计算标准": business_calc(record, numerator_name, denominator_name),
        "统计时间": "出院时间",
        "数据来源系统": source_system,
        "数据来源明细表": detail_tables,
        "依赖的数据字典": catalog_dependency_text(record),
        "ODS缺表提示": "不缺表：DF专科质控子作业脚本已解析到实际ODS来源表" if detail_tables.startswith("ods_") else "缺表：需补充实际HDW-ETL脚本使用的ODS来源表",
        "HDW表": f"public.{hdw_table}" if hdw_table else "需补充HDW字段映射：未定位HDW结果表",
        "HDW_FLAG字段": flag if flag else "需补充HDW字段映射：未定位FLAG字段",
        "HDW字段中文注释": hdw_comment or "需补充 HDW 元数据：字段缺少中文注释",
        "是否出数": output_status,
        "校验修复结果": result,
        "修复建议分类": repair_category,
        "建议或不建议原因": reason,
        "是否已修复": fixed_status,
        "业务系统是否需要改造": "是" if need_reform else "否",
        "改造类型": reform_type,
        "改造方式": reform_method,
    }


def main() -> None:
    canvas_rows, atoms, expansion_map = load_canvas_data()
    detail_map = load_dependency_detail()
    records = load_profession_records()
    hdw_comments = load_hdw_field_comments()
    ods_comments = load_ods_table_comments_cached()
    df_sources = parse_df_ods_tables(ods_comments)

    conn = connect_db()
    conn.set_session(readonly=True, autocommit=True)
    cur = conn.cursor()
    table_columns = load_public_flag_columns(cur)

    atom_flag_map: dict[str, dict[str, str]] = {}
    all_flags: set[tuple[str, str]] = set()
    for atom_code, atom_row in atoms.items():
        flag = find_atom_flag(atom_row, detail_map.get(atom_code, []))
        table = flag_table(flag, table_columns)
        atom_flag_map[atom_code] = {"flag": flag, "table": table}
        if flag and table:
            all_flags.add((table, flag))

    flag_counts: dict[str, dict[str, Any]] = {}
    for table, flag in sorted(all_flags):
        flag_counts[f"{table}.{flag}"] = query_flag_counts(cur, table, flag)
    cur.close()
    conn.close()

    output_rows: list[dict[str, Any]] = []
    for canvas_idx, canvas_row in enumerate(canvas_rows, 1):
        canvas_code = clean(canvas_row.get("指标id（caliber_code）"))
        canvas_name = clean(canvas_row.get("指标名称（caliber_name）"))
        formula = clean(canvas_row.get("指标计算公式(depend_indicator)"))
        formula_atoms = parse_formula_atoms(formula) or expansion_map.get(canvas_code, [])
        if not formula_atoms:
            formula_atoms = expansion_map.get(canvas_code, [])
        numerator_atom = formula_atoms[0] if formula_atoms else ""
        denominator_atom = formula_atoms[1] if len(formula_atoms) > 1 else ""
        numerator_name = clean((atoms.get(numerator_atom) or {}).get("指标名称（caliber_name）"))
        denominator_name = clean((atoms.get(denominator_atom) or {}).get("指标名称（caliber_name）"))
        canvas_record = match_catalog_by_name(records, canvas_name)

        related_tables = [
            atom_flag_map.get(atom_code, {}).get("table", "")
            for atom_code in formula_atoms
            if atom_flag_map.get(atom_code, {}).get("table", "")
        ]
        source_system, detail_tables, source_evidence = source_evidence_for_tables(related_tables, df_sources)
        composite_flag_info = atom_flag_map.get(numerator_atom, {})
        composite_table = composite_flag_info.get("table", "")
        composite_flag = composite_flag_info.get("flag", "")
        composite_count = flag_counts.get(
            f"{composite_table}.{composite_flag}",
            {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "condition": ""},
        )
        composite_standard = composite_business_standard(formula_atoms, atoms, records, canvas_record, canvas_name)
        output_rows.append(
            row_context(
                code=canvas_code,
                name=canvas_name,
                display_name=canvas_name,
                row_kind="复合指标",
                relation="复合",
                parent_name=canvas_name,
                record=canvas_record,
                numerator_name=numerator_name,
                denominator_name=denominator_name,
                hdw_table=composite_table,
                flag=composite_flag,
                count=composite_count,
                source_system=source_system,
                detail_tables=detail_tables,
                source_evidence=source_evidence,
                hdw_comment=hdw_comments.get((composite_table, composite_flag), ""),
                business_standard_override=composite_standard,
            )
        )

        for atom_idx, atom_code in enumerate(formula_atoms):
            atom_row = atoms.get(atom_code) or {}
            atom_name = clean(atom_row.get("指标名称（caliber_name）")) or atom_code
            relation = atom_relation_name(atom_idx)
            atom_record = match_catalog_by_name(records, atom_name)
            flag_info = atom_flag_map.get(atom_code, {})
            hdw_table = flag_info.get("table", "")
            flag = flag_info.get("flag", "")
            count = flag_counts.get(
                f"{hdw_table}.{flag}",
                {"status": "not_found", "total": 0, "yes": 0, "no": 0, "other": 0, "condition": ""},
            )
            atom_source_system, atom_detail_tables, atom_source_evidence = source_evidence_for_tables([hdw_table], df_sources)
            output_rows.append(
                row_context(
                    code=atom_code,
                    name=atom_name,
                    display_name=atom_name,
                    row_kind="原子指标",
                    relation=relation,
                    parent_name=canvas_name,
                    record=atom_record,
                    numerator_name=atom_name if relation == "分子" else numerator_name,
                    denominator_name=atom_name if relation == "分母" else denominator_name,
                    hdw_table=hdw_table,
                    flag=flag,
                    count=count,
                    source_system=atom_source_system,
                    detail_tables=atom_detail_tables,
                    source_evidence=atom_source_evidence,
                    hdw_comment=hdw_comments.get((hdw_table, flag), ""),
                )
            )

    for idx, row in enumerate(output_rows, 1):
        row["序号"] = idx

    payload = {
        "headers": HEADERS,
        "rows": output_rows,
        "metadata": {
            "profession": PROFESSION,
            "canvas_name": CANVAS_NAME,
            "canvas_count": len(canvas_rows),
            "output_count": len(output_rows),
            "database_config": str(DB_CONFIG),
            "df_sql_dir": str(DF_SQL_DIR),
            "start": DEFAULT_START,
            "end": DEFAULT_END_DISPLAY,
            "flag_rule": "仅98175计为有效命中；98176为否；其他非空值不计命中",
            "row_rule": "复合指标行后按公式顺序展开对应原子指标行；复合指标行业务规范合并其公式下原子指标业务规范并标注分子/分母；非复合指标业务规范不出现分子/分母字样；指标名称不展示分子/分母字样",
            "removed_columns": ["数据来源明细字段"],
        },
    }
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    FLAG_COUNTS_JSON.write_text(json.dumps(flag_counts, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"rows": len(output_rows), "flag_queries": len(flag_counts), "output": str(OUT_JSON)}, ensure_ascii=False))


if __name__ == "__main__":
    main()
