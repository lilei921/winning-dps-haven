from __future__ import annotations

import argparse
import json
import os
import re
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path

import psycopg2
from psycopg2.extras import RealDictCursor


ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config" / "postgresql_connections.json"
DEFAULT_FLAG_INPUT = ROOT / "runs" / "tumor_zero_atomic_flag_distribution_latest.json"
DEFAULT_ATOMIC_INPUT = ROOT / "runs" / "tumor_canvas_atomic_hdw_values_latest.json"

EXCLUDED_COLUMN_TERMS = {
    "id",
    "soid",
    "code",
    "name",
    "no",
    "at",
    "time",
    "date",
    "dept",
    "org",
    "hospital",
    "person",
    "source",
    "lake",
    "created",
    "modified",
    "updated",
    "is_del",
    "remark",
}

GENERAL_USEFUL_TERMS = [
    "flag",
    "tnm",
    "stage",
    "figo",
    "cnlc",
    "path",
    "clin",
    "surg",
    "oper",
    "rt",
    "radi",
    "chemo",
    "target",
    "immun",
    "endo",
    "trt",
    "therapy",
    "plan",
    "gene",
    "her",
    "mmr",
    "msi",
    "pd",
    "pdl",
    "marker",
    "node",
    "lymph",
    "tace",
    "mini",
    "biopsy",
    "scope",
    "resect",
    "death",
    "comp",
    "infect",
    "bleed",
    "trans",
    "leak",
    "serum",
    "tsh",
    "tg",
    "i131",
    "voice",
]

BASE_DISEASE_FLAGS = {
    "BC_FLAG",
    "LC_FLAG",
    "HCC_FLAG",
    "CC_FLAG",
    "GC_FLAG",
    "CRC_FLAG",
    "EC_FLAG",
    "TC_FLAG",
    "PC_FLAG",
    "RC_FLAG",
}


def load_connection_config() -> dict:
    config = json.loads(CONFIG.read_text(encoding="utf-8"))
    name = config.get("default_connection", "hdw")
    conn = config["connections"][name]
    password = os.getenv(conn.get("password_env", "")) or conn.get("password")
    if not password:
        raise SystemExit("HDW password is not configured in env/config")
    return {
        "host": conn["host"],
        "port": conn["port"],
        "dbname": conn["database"],
        "user": conn["user"],
        "password": password,
        "connect_timeout": conn.get("connect_timeout", 10),
    }


def strip_comments(sql: str) -> str:
    lines = []
    for line in sql.replace("\r\n", "\n").split("\n"):
        if line.strip().startswith("--"):
            continue
        lines.append(line)
    return "\n".join(lines).strip().rstrip(";")


def split_select_from(sql: str) -> tuple[str, str]:
    executable = strip_comments(sql)
    match = re.search(r"\bfrom\b", executable, flags=re.IGNORECASE)
    if not match:
        return executable, ""
    return executable[: match.start()], executable[match.start() :]


def extract_tables(from_part: str) -> dict[str, str]:
    alias_to_table: dict[str, str] = {}
    pattern = re.compile(
        r"\b(?:from|join)\s+([A-Z_][A-Z0-9_\.]*)\s+([A-Z_][A-Z0-9_]*)",
        flags=re.IGNORECASE,
    )
    for match in pattern.finditer(from_part):
        table = match.group(1).split(".")[-1].lower()
        alias = match.group(2).upper()
        alias_to_table[alias] = table
    return alias_to_table


def period_from_payload(row: dict) -> str:
    return str(row.get("period") or "2026-01-01至2026-12-31")


def normalize_identifier(value: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", value.lower()).strip("_")


def keyword_terms(flag_field: str, comment: str, indicator_name: str) -> list[str]:
    text = f"{flag_field} {comment} {indicator_name}".lower()
    terms = set()

    buckets = [
        (("tnm", "分期", "stage", "figo", "cnlc", "早期", "晚期", "局部晚期", "m0", "iii", "iv"), ["tnm", "stage", "figo", "cnlc", "clin", "path", "early", "adv", "labc", "m0", "iii", "iv"]),
        (("放疗", "rt", "radi", "精确放疗"), ["rt", "radi", "rad", "imrt", "igrt", "sbrt", "3d", "plan"]),
        (("手术", "根治", "切除", "淋巴", "微创", "清扫", "保乳"), ["surg", "oper", "resect", "lymph", "node", "mini", "scope", "bcs", "mrm"]),
        (("化疗", "靶向", "免疫", "内分泌", "治疗", "新辅助", "辅助", "tace"), ["chemo", "target", "immun", "endo", "trt", "therapy", "plan", "tace", "neo", "adjuvant"]),
        (("病理", "基因", "her", "mmr", "msi", "pdl", "pd-l1", "标志物", "检测"), ["path", "gene", "her", "mmr", "msi", "pd", "pdl", "marker", "test", "biopsy"]),
        (("感染", "并发", "死亡", "输血", "出血", "吻合口瘘"), ["infect", "comp", "death", "trans", "bleed", "leak", "fist"]),
        (("甲状腺", "血清", "tsh", "tg", "131", "发声", "喉返"), ["thy", "serum", "tsh", "tg", "i131", "voice", "laryn"]),
    ]
    for keys, values in buckets:
        if any(key in text for key in keys):
            terms.update(values)

    for token in re.split(r"[_\W]+", flag_field.lower()):
        if token and token not in {"flag", "qctag", "inp", "onc"}:
            terms.add(token)

    terms.update(["flag"])
    return [term for term in GENERAL_USEFUL_TERMS if term in terms] + sorted(terms - set(GENERAL_USEFUL_TERMS))


def get_table_columns(cur: RealDictCursor, table_name: str) -> list[dict]:
    cur.execute(
        """
        select
          a.attname as column_name,
          pg_catalog.format_type(a.atttypid, a.atttypmod) as data_type,
          coalesce(pg_catalog.col_description(a.attrelid, a.attnum), '') as comment
        from pg_catalog.pg_attribute a
        join pg_catalog.pg_class c on c.oid = a.attrelid
        join pg_catalog.pg_namespace n on n.oid = c.relnamespace
        where n.nspname = 'public'
          and c.relname = %s
          and a.attnum > 0
          and not a.attisdropped
        order by a.attnum
        """,
        (table_name.lower(),),
    )
    return [dict(row) for row in cur.fetchall()]


def candidate_columns(columns: list[dict], target_field: str, terms: list[str]) -> list[dict]:
    ranked = []
    target_norm = normalize_identifier(target_field)
    term_set = {term.lower() for term in terms}
    for col in columns:
        name = str(col["column_name"]).upper()
        norm = normalize_identifier(name)
        if name == target_field.upper():
            continue
        if name in BASE_DISEASE_FLAGS and target_field.upper() not in BASE_DISEASE_FLAGS:
            continue
        parts = set(norm.split("_"))
        if parts and parts <= EXCLUDED_COLUMN_TERMS:
            continue
        comment = str(col.get("comment") or "")
        haystack = f"{norm} {comment.lower()}"
        matched = [term for term in term_set if term and term in haystack]
        if not matched:
            continue
        if set(matched) <= {"flag"}:
            continue
        if "主诊断标志" in comment and "主诊断" not in target_field and "主诊断" not in comment:
            continue
        if "主诊断标志" in comment and "主诊断" not in str(target_field):
            continue
        score = len(matched) * 10
        if name.endswith("FLAG"):
            score += 25
        if "FLAG" in target_field.upper() and name.endswith("FLAG"):
            score += 10
        if any(part in norm for part in target_norm.split("_") if len(part) >= 3):
            score += 8
        ranked.append((score, len(name), col, matched))
    ranked.sort(key=lambda item: (-item[0], item[1], item[2]["column_name"]))
    result = []
    seen = set()
    for _, _, col, matched in ranked:
        key = str(col["column_name"]).upper()
        if key in seen:
            continue
        item = dict(col)
        item["matched_terms"] = matched
        result.append(item)
        seen.add(key)
        if len(result) >= 16:
            break
    return result


def count_candidate(cur: RealDictCursor, from_part: str, qualified_column: str) -> dict:
    query = f"""
        select
          count(*)::bigint as total_rows,
          count(*) filter (where {qualified_column}::text = '98175')::bigint as rows_98175,
          count(*) filter (where {qualified_column}::text = '98176')::bigint as rows_98176,
          count(*) filter (where {qualified_column} is null)::bigint as rows_null,
          count(*) filter (
            where {qualified_column} is not null
              and nullif(btrim({qualified_column}::text), '') is not null
          )::bigint as rows_non_empty,
          count(distinct {qualified_column}::text)::bigint as distinct_value_count
        {from_part}
    """
    cur.execute("set search_path to public")
    cur.execute(query)
    row = dict(cur.fetchone() or {})
    return {key: int(row.get(key) or 0) for key in row}


def sample_values(cur: RealDictCursor, from_part: str, qualified_column: str) -> list[str]:
    query = f"""
        select {qualified_column}::text as value, count(*)::bigint as rows
        {from_part}
          and {qualified_column} is not null
          and nullif(btrim({qualified_column}::text), '') is not null
        group by {qualified_column}::text
        order by rows desc, value
        limit 8
    """
    # The source SQL always has a where clause in the generated HDW atomic SQL.
    if not re.search(r"\bwhere\b", from_part, flags=re.IGNORECASE):
        query = f"""
            select {qualified_column}::text as value, count(*)::bigint as rows
            {from_part}
            where {qualified_column} is not null
              and nullif(btrim({qualified_column}::text), '') is not null
            group by {qualified_column}::text
            order by rows desc, value
            limit 8
        """
    cur.execute(query)
    return [f"{row['value']}({row['rows']})" for row in cur.fetchall()]


def choose_best_candidate(stats: list[dict]) -> dict | None:
    valid = [
        item
        for item in stats
        if item.get("error") == ""
        and (
            (str(item["candidate_field"]).upper().endswith("FLAG") and item.get("rows_98175", 0) > 0)
            or (not str(item["candidate_field"]).upper().endswith("FLAG") and item.get("rows_non_empty", 0) > 0)
        )
    ]
    if not valid:
        return None
    valid.sort(
        key=lambda item: (
            0 if str(item["candidate_field"]).upper().endswith("FLAG") and item.get("rows_98175", 0) > 0 else 1,
            -item.get("rows_98175", 0),
            -item.get("rows_non_empty", 0),
            item["candidate_field"],
        )
    )
    return valid[0]


def make_recommendation(target: dict, best: dict | None) -> tuple[str, str, str]:
    target_field = target["hdw_flag_field"]
    comment = target.get("field_comment") or ""
    if not best:
        return (
            "未在同一HDW表、同一统计范围内找到可直接复用的有数据候选字段。",
            "当前FLAG全部为98176，且同范围相关候选字段均未形成有效命中；需要回溯业务源表补齐采集或重新生成标签逻辑。",
            "回溯ODS业务源表和字段字典，补齐该标签对应事实数据；修复前不建议用无命中字段替代。",
        )

    field = best["candidate_field"]
    comment_suffix = f"（{best['candidate_comment']}）" if best.get("candidate_comment") else ""
    if str(field).upper().endswith("FLAG") and best.get("rows_98175", 0) > 0:
        caliber = f"推荐口径：以 {field}=98175 作为有数据判定来源{comment_suffix}，当前同一统计范围命中 {best['rows_98175']} 行。"
        evidence = (
            f"{target_field} 当前 {target.get('rows_98176', 0)} 行全部为98176；"
            f"{field} 在相同FROM/WHERE范围内存在98175命中，样例值：{best.get('sample_values') or '98175'}。"
        )
        repair = f"建议将 {target_field} 的生成逻辑回溯到 {field} 对应来源口径，优先复用其已出数条件，再补充 {comment or target_field} 的专属限制。"
        return caliber, evidence, repair

    caliber = f"推荐口径：以 {field} 非空作为有数据证据{comment_suffix}，当前同一统计范围非空 {best.get('rows_non_empty', 0)} 行。"
    evidence = (
        f"{target_field} 当前 {target.get('rows_98176', 0)} 行全部为98176；"
        f"{field} 在相同范围有非空值，样例值：{best.get('sample_values') or '已存在非空值'}。"
    )
    repair = f"建议回溯 {field} 的业务来源字段，结合政策筛选条件生成 {target_field}，不要继续依赖当前无命中的FLAG逻辑。"
    return caliber, evidence, repair


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--flag-input", default=str(DEFAULT_FLAG_INPUT))
    parser.add_argument("--atomic-input", default=str(DEFAULT_ATOMIC_INPUT))
    parser.add_argument("--out", default=str(ROOT / "runs" / "tumor_all_98176_recommended_calibers_latest.json"))
    args = parser.parse_args()

    flag_payload = json.loads(Path(args.flag_input).read_text(encoding="utf-8"))
    atomic_payload = json.loads(Path(args.atomic_input).read_text(encoding="utf-8"))
    atomic_by_code = {row["indicator_code"]: row for row in atomic_payload["rows"]}

    all_98176_rows = [
        row
        for row in flag_payload["rows"]
        if row.get("flag_position") == "聚合判定"
        and row.get("flag_classification") in {"全部98176", "全部等价0：98176或NULL"}
    ]

    grouped: dict[tuple[str, str], list[dict]] = defaultdict(list)
    for row in all_98176_rows:
        grouped[(row["hdw_table"].lower(), row["hdw_flag_field"].upper())].append(row)

    output_rows = []
    table_column_cache: dict[str, list[dict]] = {}
    conn = psycopg2.connect(**load_connection_config())
    conn.set_session(readonly=True, autocommit=True)
    with conn.cursor(cursor_factory=RealDictCursor) as cur:
        for (table, flag_field), rows in sorted(grouped.items()):
            representative = rows[0]
            atomic = atomic_by_code.get(representative["indicator_code"], {})
            _, from_part = split_select_from(atomic.get("sql") or "")
            alias_to_table = extract_tables(from_part)
            alias = ""
            for item_alias, item_table in alias_to_table.items():
                if item_table == table:
                    alias = item_alias
                    break
            if not alias:
                alias = table.upper()

            if table not in table_column_cache:
                table_column_cache[table] = get_table_columns(cur, table)
            terms = keyword_terms(flag_field, representative.get("field_comment") or "", representative.get("indicator_name") or "")
            candidates = candidate_columns(table_column_cache[table], flag_field, terms)

            candidate_stats = []
            for candidate in candidates:
                field = str(candidate["column_name"]).upper()
                qualified = f"{alias}.{field}"
                try:
                    stat = count_candidate(cur, from_part, qualified)
                    samples = sample_values(cur, from_part, qualified)
                    error = ""
                except Exception as exc:
                    conn.rollback()
                    stat = {
                        "total_rows": 0,
                        "rows_98175": 0,
                        "rows_98176": 0,
                        "rows_null": 0,
                        "rows_non_empty": 0,
                        "distinct_value_count": 0,
                    }
                    samples = []
                    error = f"{type(exc).__name__}: {exc}"
                candidate_stats.append(
                    {
                        "candidate_field": field,
                        "candidate_type": candidate.get("data_type") or "",
                        "candidate_comment": candidate.get("comment") or "",
                        "matched_terms": candidate.get("matched_terms") or [],
                        "sample_values": "；".join(samples),
                        "error": error,
                        **stat,
                    }
                )

            best = choose_best_candidate(candidate_stats)
            recommendation, evidence, repair = make_recommendation(representative, best)
            indicator_codes = sorted({row["indicator_code"] for row in rows})
            indicator_names = sorted({row["indicator_name"] for row in rows})

            output_rows.append(
                {
                    "hdw_table": table.upper(),
                    "hdw_flag_field": flag_field,
                    "field_comment": representative.get("field_comment") or "",
                    "affected_indicator_count": len(indicator_codes),
                    "affected_indicator_codes": "；".join(indicator_codes),
                    "affected_indicator_names": "；".join(indicator_names),
                    "period": period_from_payload(representative),
                    "flag_total_rows": representative.get("total_rows"),
                    "flag_rows_98175": representative.get("rows_98175"),
                    "flag_rows_98176": representative.get("rows_98176"),
                    "flag_rows_null": representative.get("rows_null"),
                    "recommended_candidate_field": best["candidate_field"] if best else "",
                    "candidate_type": best["candidate_type"] if best else "",
                    "candidate_comment": best["candidate_comment"] if best else "",
                    "candidate_rows_98175": best.get("rows_98175", 0) if best else 0,
                    "candidate_rows_non_empty": best.get("rows_non_empty", 0) if best else 0,
                    "candidate_sample_values": best.get("sample_values", "") if best else "",
                    "recommendation": recommendation,
                    "evidence": evidence,
                    "repair_suggestion": repair,
                    "candidate_checked_count": len(candidate_stats),
                    "candidate_top3": json.dumps(candidate_stats[:3], ensure_ascii=False),
                }
            )
    conn.close()

    summary = {
        "all_98176_flag_rows": len(all_98176_rows),
        "unique_hdw_flag_count": len(grouped),
        "with_recommended_candidate_count": sum(1 for row in output_rows if row["recommended_candidate_field"]),
        "without_recommended_candidate_count": sum(1 for row in output_rows if not row["recommended_candidate_field"]),
        "table_count": len({row["hdw_table"] for row in output_rows}),
        "tables": dict(Counter(row["hdw_table"] for row in output_rows)),
    }
    payload = {
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "profession": "肿瘤专业",
        "source_flag_input": str(Path(args.flag_input)),
        "source_atomic_input": str(Path(args.atomic_input)),
        "summary": summary,
        "rows": output_rows,
    }
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"out": str(out), **summary}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
