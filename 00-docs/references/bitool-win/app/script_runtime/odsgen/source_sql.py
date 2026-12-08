"""Phase 2a: resolve a flag CTE directly from a DataFactory source_sql script.

Only self-contained flag CTEs are supported (no `tmp.*` dependencies); flags that
depend on the incremental `_MAIN` union fall back to the existing ODS bootstrap.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Any

from .catalog import SourceCatalog
from .model import FlagSource, HdwMetric, UntraceableError

_INSERT_RE = re.compile(
    r"INSERT\s+INTO\s+([A-Za-z0-9_.]+)\s*(?:\([^;]*?\))?\s*(SELECT\b.*?);",
    re.IGNORECASE | re.DOTALL,
)


def _normalize_table(value: str) -> str:
    return str(value or "").split(".")[-1].strip().strip('"').upper()


def _tmp_refs(sql: str) -> set[str]:
    return {
        str(name).split(".")[-1].strip('"').upper()
        for name in re.findall(r"\b(?:FROM|JOIN)\s+tmp\.([A-Za-z0-9_]+)", str(sql or ""), re.IGNORECASE)
    }


def extract_insert_selects(source_sql: str) -> dict[str, str]:
    selects: dict[str, str] = {}
    for match in _INSERT_RE.finditer(str(source_sql or "")):
        selects[_normalize_table(match.group(1))] = match.group(2).strip()
    return selects


_INSERT_COLUMNS_RE = re.compile(
    r"INSERT\s+INTO\s+([A-Za-z0-9_.]+)\s*\(([^;]*?)\)\s*(SELECT\b.*?);",
    re.IGNORECASE | re.DOTALL,
)


def extract_insert_columns(source_sql: str) -> dict[str, list[str]]:
    columns: dict[str, list[str]] = {}
    for match in _INSERT_COLUMNS_RE.finditer(str(source_sql or "")):
        items = [
            item.strip().strip('"').upper()
            for item in re.split(r",\s*", match.group(2))
            if item.strip()
        ]
        columns[_normalize_table(match.group(1))] = items
    return columns


def _apply_insert_aliases(sql: str, columns: list[str]) -> str:
    if not columns:
        return sql
    ast = _parse(sql)
    if ast is None:
        return sql

    def apply(select: exp.Select) -> None:
        if len(select.expressions) != len(columns):
            return
        select.set(
            "expressions",
            [exp.alias_(expression, column) for expression, column in zip(select.expressions, columns)],
        )

    if isinstance(ast, exp.Select):
        apply(ast)
    elif isinstance(ast, exp.Union):
        for branch in (ast.this, ast.expression):
            if isinstance(branch, exp.Select):
                apply(branch)
    else:
        return sql
    return ast.sql(dialect="postgres", pretty=True)


@dataclass
class SourceSqlFlag:
    target_table: str
    select_sql: str
    keys: tuple[str, ...]
    diagnostics: dict[str, Any]


def find_flag_select(source_sql: str, hdw: HdwMetric) -> SourceSqlFlag:
    selects = extract_insert_selects(source_sql)
    insert_columns = extract_insert_columns(source_sql)
    if not selects:
        raise UntraceableError("source_sql 中未找到 INSERT ... SELECT")
    flag_pattern = re.compile(rf"\bAS\s+{re.escape(hdw.flag_column)}\b", re.IGNORECASE)
    candidates = [(table, sql) for table, sql in selects.items() if flag_pattern.search(sql)]
    if not candidates:
        raise UntraceableError(f"source_sql 中未找到 flag 列 {hdw.flag_column}")
    # Prefer the temp table named after the HDW table, then the shortest SELECT.
    hdw_hint = hdw.table.lower()
    candidates.sort(key=lambda item: (hdw_hint not in item[0].lower(), len(item[1])))
    target, select_sql = candidates[0]
    if re.search(r"\b(?:FROM|JOIN)\s+tmp\.", select_sql, re.IGNORECASE):
        raise UntraceableError(
            f"flag CTE {target} 仍依赖 tmp.* 临时表（Phase 2b 需要 _MAIN 折叠证明）"
        )
    keys = tuple(
        key
        for key in ("ENCOUNTER_ID", "SOURCE_HOSPITAL_SOID")
        if re.search(rf"\bAS\s+{key}\b", select_sql, re.IGNORECASE)
    )
    if not keys:
        raise UntraceableError(f"flag CTE {target} 缺少 ENCOUNTER_ID/SOURCE_HOSPITAL_SOID")
    diagnostics = {
        "target_table": target,
        "keys": list(keys),
        "source": "source_sql",
        "self_contained": True,
    }
    return SourceSqlFlag(target_table=target, select_sql=select_sql, keys=keys, diagnostics=diagnostics)


def build_catalog_from_source_sql(
    source_sql: str,
    hdw: HdwMetric,
    *,
    base_table: str = "ods_win60.inpatient_encounter",
    base_alias: str = "ie",
    time_column: str = "discharged_from_hospital_at",
    delete_expr: str = "COALESCE(ie.lake_del_flag, ie.is_del, 0)",
) -> tuple[SourceCatalog, dict[str, Any]]:
    flag = find_flag_select(source_sql, hdw)
    source = FlagSource(
        base_table=base_table,
        base_alias=base_alias,
        base_keys=tuple("encounter_id" if key == "ENCOUNTER_ID" else "hospital_soid" for key in flag.keys),
        base_time_column=time_column,
        base_delete_expr=delete_expr,
        flag_cte_sql=flag.select_sql,
        flag_key_columns=flag.keys,
        flag_column=hdw.flag_column,
        flag_true=hdw.true_value,
        flag_false="98176" if hdw.true_value == "98175" else "0",
        flag_alias="f",
        source_note=f"source_sql: {flag.target_table}",
    )
    catalog = SourceCatalog()
    catalog.add(hdw.table, hdw.flag_column, source)
    return catalog, flag.diagnostics


# ---------------------------------------------------------------------------
# Phase 2b: collapse the incremental `_MAIN` chain for dedicated flag CTEs
# ---------------------------------------------------------------------------

import sqlglot
from sqlglot import exp


def _parse(sql: str):
    try:
        normalized = re.sub(r"\$\{[^}]+\}", "'2026-01-01'", str(sql or ""))
        normalized = normalized.replace("@kssj", "'2026-01-01'").replace("@jssj", "'2026-12-31'")
        return sqlglot.parse_one(normalized, read="postgres")
    except Exception:  # noqa: BLE001
        return None


def _table_name(table) -> str:
    return str(getattr(table, "name", "") or "").upper()


def _is_incremental_condition(node) -> bool:
    if isinstance(node, exp.Paren):
        return _is_incremental_condition(node.this)
    if isinstance(node, (exp.And, exp.Or)):
        return _is_incremental_condition(node.this) and _is_incremental_condition(node.expression)
    if isinstance(node, exp.Is):
        return True
    if isinstance(node, exp.GTE):
        left = node.this
        return isinstance(left, exp.Column) and left.name.lower().endswith("lake_modified_at")
    return False


def _is_encounter_main(sql: str) -> bool:
    ast = _parse(sql)
    if not isinstance(ast, exp.Select):
        return False
    from_clause = ast.args.get("from_")
    if not from_clause or not isinstance(from_clause.this, exp.Table):
        return False
    if _table_name(from_clause.this) != "INPATIENT_ENCOUNTER":
        return False
    for join in ast.args.get("joins") or []:
        if (join.args.get("side") or "").upper() != "LEFT":
            return False
    where = ast.args.get("where")
    return where is None or _is_incremental_condition(where.this)


def _is_key_union(sql: str) -> bool:
    ast = _parse(sql)
    if not isinstance(ast, exp.Union):
        return False
    branches: list[exp.Expression] = []

    def walk(node):
        if isinstance(node, exp.Union):
            walk(node.this)
            walk(node.expression)
        else:
            branches.append(node)

    walk(ast)
    if not branches:
        return False
    for branch in branches:
        if not isinstance(branch, exp.Select):
            return False
        from_clause = branch.args.get("from_")
        if not from_clause or not isinstance(from_clause.this, exp.Table):
            return False
        if not _table_name(from_clause.this).endswith("_00_KEY"):
            return False
    return True


def _strip_increment(sql: str) -> str:
    text = re.sub(
        r"\s+AND\s+[A-Za-z0-9_]+\.lake_modified_at\s*>=\s*\$\{[^}]+\}",
        "",
        sql,
        flags=re.IGNORECASE,
    )
    text = re.sub(
        r"\s+WHERE\s+[A-Za-z0-9_]+\.lake_modified_at\s*>=\s*\$\{[^}]+\}",
        "",
        text,
        flags=re.IGNORECASE,
    )
    if "${" in text:
        raise UntraceableError("source_sql 仍含未解析的增量占位符")
    return text


def _flag_output_alias(flag_sql: str, hdw: HdwMetric) -> str:
    for match in re.finditer(r"\bAS\s+([A-Za-z0-9_]+)", flag_sql, re.IGNORECASE):
        if match.group(1).upper() == hdw.flag_column.upper():
            return match.group(1)
    return hdw.flag_column


def _flag_key_columns(flag_sql: str) -> tuple[str, ...]:
    aliases = [m.group(1) for m in re.finditer(r"\bAS\s+([A-Za-z0-9_]+)", flag_sql, re.IGNORECASE)]
    keys = []
    for wanted in ("ENCOUNTER_ID", "HOSPITAL_SOID"):
        for alias in aliases:
            if alias.upper().endswith(wanted):
                keys.append(alias)
                break
    return tuple(keys)


def _compact_select(sql: str) -> str:
    """Keep one select item per line, but render each expression compactly."""
    ast = _parse(sql)
    if not isinstance(ast, exp.Select):
        return sql
    expressions = [expression.sql(dialect="postgres") for expression in ast.expressions]
    lines = ["SELECT" + (" DISTINCT" if ast.args.get("distinct") else "")]
    lines.append(",\n".join("    " + expression for expression in expressions))
    from_clause = ast.args.get("from_")
    if from_clause is not None:
        lines.append("FROM " + from_clause.this.sql(dialect="postgres"))
    for join in ast.args.get("joins") or []:
        lines.append(join.sql(dialect="postgres"))
    where = ast.args.get("where")
    if where is not None:
        lines.append("WHERE " + where.this.sql(dialect="postgres"))
    group = ast.args.get("group")
    if group is not None:
        lines.append("GROUP BY " + ", ".join(item.sql(dialect="postgres") for item in group.expressions))
    return "\n".join(lines)


def _prune_select_projection(sql: str, keep_aliases: set[str]) -> str:
    ast = _parse(sql)
    if not isinstance(ast, exp.Select):
        return sql
    kept = []
    for expression in ast.expressions:
        alias = expression.alias_or_name.upper()
        if alias in keep_aliases:
            kept.append(expression)
    if len(kept) < 2:
        return sql
    pruned = ast.copy()
    pruned.set("expressions", kept)
    return pruned.sql(dialect="postgres", pretty=True)


def build_chain_catalog_from_source_sql(
    source_sql: str,
    hdw: HdwMetric,
) -> tuple[SourceCatalog, dict[str, Any]]:
    """Resolve a dedicated flag CTE and collapse its incremental `_MAIN` chain.

    Supported shape:
      flag CTE -> ... -> _main
      _main is either a SELECT from inpatient_encounter with only LEFT JOINs
      and incremental WHEREs, or a UNION over *_00_KEY.
    The full-window ODS replaces _main with BASE_KEYS; incremental predicates are dropped.
    """
    selects = extract_insert_selects(source_sql)
    insert_columns = extract_insert_columns(source_sql)
    if not selects:
        raise UntraceableError("source_sql 中未找到 INSERT ... SELECT")
    flag_pattern = re.compile(rf"\bAS\s+{re.escape(hdw.flag_column)}\b", re.IGNORECASE)
    candidates = [
        (name, sql)
        for name, sql in selects.items()
        if flag_pattern.search(sql) and not name.endswith("_99_FINAL")
    ]
    if not candidates:
        raise UntraceableError(f"source_sql 中未找到可用的 flag CTE {hdw.flag_column}")
    candidates.sort(key=lambda item: len(_tmp_refs(item[1])))
    flag_name, flag_sql_raw = candidates[0]

    main_name = next((name for name in selects if name.endswith("_MAIN")), "")
    if not main_name:
        raise UntraceableError("source_sql 中未找到 _MAIN")
    if not (_is_encounter_main(selects[main_name]) or _is_key_union(selects[main_name])):
        raise UntraceableError(f"_MAIN {main_name} 不满足可折叠证明")

    base_keys_sql = (
        "SELECT encounter_id AS ENCOUNTER_ID, hospital_soid AS SOURCE_HOSPITAL_SOID\n"
        "FROM ods_win60.inpatient_encounter"
    )
    pre_ctes: list[tuple[str, str]] = [("BASE_KEYS", base_keys_sql)]
    seen: set[str] = set()

    def resolve(name: str, sql: str, depth: int) -> str:
        if depth > 6:
            raise UntraceableError("source_sql 临时链过深")
        text = _strip_increment(sql)
        for dep in sorted(_tmp_refs(text)):
            if dep == main_name:
                text = re.sub(rf"\btmp\.{re.escape(dep)}\b", "BASE_KEYS", text, flags=re.IGNORECASE)
                continue
            if dep not in selects:
                raise UntraceableError(f"source_sql 缺少临时表 {dep}")
            if dep not in seen:
                if len(pre_ctes) >= 12:
                    raise UntraceableError("source_sql 临时链 CTE 过多")
                seen.add(dep)
                resolved = resolve(dep, selects[dep], depth + 1)
                pre_ctes.append((dep, resolved))
            text = re.sub(rf"\btmp\.{re.escape(dep)}\b", dep, text, flags=re.IGNORECASE)
        return text

    flag_sql = resolve(flag_name, flag_sql_raw, 0)
    if "tmp." in flag_sql.lower() or any("tmp." in sql.lower() for _name, sql in pre_ctes):
        raise UntraceableError("source_sql 仍有未解析的 tmp.* 引用")
    keys = _flag_key_columns(flag_sql)
    if len(keys) != 2:
        raise UntraceableError(f"flag CTE 缺少 ENCOUNTER_ID/HOSPITAL_SOID: {keys}")
    flag_column = _flag_output_alias(flag_sql, hdw)
    flag_sql = _prune_select_projection(flag_sql, {key.upper() for key in keys} | {flag_column.upper()})
    base_keys = tuple(
        "encounter_id" if key.upper().endswith("ENCOUNTER_ID") else "hospital_soid" for key in keys
    )
    source = FlagSource(
        base_table="ods_win60.inpatient_encounter",
        base_alias="ie",
        base_keys=base_keys,
        base_time_column="discharged_from_hospital_at",
        base_delete_expr="COALESCE(ie.lake_del_flag, ie.is_del, 0)",
        flag_cte_sql=flag_sql,
        flag_key_columns=keys,
        flag_column=flag_column,
        flag_true=hdw.true_value,
        flag_false="98176",
        flag_alias="f",
        source_note=f"source_sql chain: {flag_name}",
        pre_ctes=tuple(pre_ctes),
    )
    catalog = SourceCatalog()
    catalog.add(hdw.table, hdw.flag_column, source)
    diagnostics = {
        "flag_cte": flag_name,
        "main": main_name,
        "pre_ctes": [name for name, _sql in pre_ctes],
        "keys": keys,
        "mode": "main_collapsed",
    }
    return catalog, diagnostics


# ---------------------------------------------------------------------------
# Phase 2c: extract the flag expression from a *_99_FINAL projection
# ---------------------------------------------------------------------------

def _base_union_table(sql: str) -> str:
    ast = _parse(sql)
    if isinstance(ast, exp.Select):
        from_clause = ast.args.get("from_")
        if from_clause is not None and isinstance(from_clause.this, (exp.Subquery, exp.Paren)):
            ast = from_clause.this.this
    if not isinstance(ast, exp.Union):
        return ""
    branches: list[exp.Expression] = []

    def walk(node):
        if isinstance(node, exp.Union):
            walk(node.this)
            walk(node.expression)
        else:
            branches.append(node)

    walk(ast)
    table_sql = ""
    for branch in branches:
        if not isinstance(branch, exp.Select):
            return ""
        from_clause = branch.args.get("from_")
        if not from_clause or not isinstance(from_clause.this, exp.Table):
            return ""
        current = from_clause.this.sql(dialect="postgres")
        if _table_name(from_clause.this).startswith("TMP_"):
            return ""
        if table_sql and current.upper() != table_sql.upper():
            return ""
        table_sql = current
    return table_sql


def _main_base_keys_sql(selects: dict[str, str], main_name: str) -> str:
    main_sql = selects.get(main_name, "")
    if _is_key_union(main_sql):
        for name, sql in selects.items():
            if name.endswith("_00_KEY"):
                return _strip_increment(sql)
    table_sql = _base_union_table(main_sql)
    if table_sql:
        ast = _parse(main_sql)
        first = ast.this if isinstance(ast, exp.Union) else ast
        aliases = [e.alias_or_name for e in first.expressions if e.alias_or_name]
        keys = [
            alias
            for alias in aliases
            if alias.upper().endswith(("ENCOUNTER_ID", "HOSPITAL_SOID", "MAHP_DMTS_ID", "HOSP_SCOPE_SOID", "SYS_SOID"))
            or alias.upper().startswith("RAW_")
        ]
        if not keys:
            raise UntraceableError("_MAIN 投影中找不到 key 列")
        def base_col(alias: str) -> str:
            upper = alias.upper()
            for prefix in ("SOURCE_", "RAW_"):
                if upper.startswith(prefix):
                    return alias[len(prefix):].lower()
            return alias.lower()
        table_source = re.sub(r"\s+AS\s+[A-Za-z0-9_]+\s*$", "", table_sql, flags=re.IGNORECASE)
        columns = []
        for alias in keys:
            upper = alias.upper()
            if upper == "HOSP_SCOPE_SOID":
                columns.append(
                    "CAST(COALESCE((SELECT org.id FROM public.basedata_organization org "
                    "WHERE org.code = CAST(base_src.hospital_soid AS VARCHAR) AND org.is_del = '0'), '1') "
                    "AS VARCHAR) AS HOSP_SCOPE_SOID"
                )
            elif upper == "SYS_SOID":
                columns.append("'WIN60' AS SYS_SOID")
            else:
                columns.append(f"{base_col(alias)} AS {alias}")
        return f"SELECT {', '.join(columns)}\nFROM {table_source} base_src"
    if _is_encounter_main(main_sql):
        ast = _parse(main_sql)
        if isinstance(ast, exp.Select):
            expressions = [expression.sql(dialect="postgres") for expression in ast.expressions]
            return "SELECT\n    " + ",\n    ".join(expressions) + "\nFROM ods_win60.inpatient_encounter"
        return (
            "SELECT encounter_id AS ENCOUNTER_ID, hospital_soid AS SOURCE_HOSPITAL_SOID\n"
            "FROM ods_win60.inpatient_encounter"
        )
    raise UntraceableError(f"_MAIN {main_name} 不满足 Phase 2c 折叠条件")


def _resolve_cte_chain(
    name: str,
    selects: dict[str, str],
    main_name: str,
    base_keys_sql: str,
    insert_columns: dict[str, list[str]] | None = None,
    *,
    max_depth: int = 8,
    max_ctes: int = 14,
) -> tuple[str, list[tuple[str, str]]]:
    pre_ctes: list[tuple[str, str]] = []
    seen: set[str] = set()

    def visit(cte_name: str, sql: str, depth: int) -> str:
        if depth > max_depth:
            raise UntraceableError("source_sql 临时链过深")
        if insert_columns:
            sql = _apply_insert_aliases(sql, insert_columns.get(cte_name, []))
        text = _strip_increment(sql)
        for dep in sorted(_tmp_refs(text)):
            if dep == main_name:
                text = re.sub(rf"\btmp\.{re.escape(dep)}\b", "BASE_KEYS", text, flags=re.IGNORECASE)
                continue
            if dep not in selects:
                raise UntraceableError(f"source_sql 缺少临时表 {dep}")
            if dep not in seen:
                if len(pre_ctes) >= max_ctes:
                    raise UntraceableError("source_sql 临时链 CTE 过多")
                seen.add(dep)
                resolved = visit(dep, selects[dep], depth + 1)
                pre_ctes.append((dep, resolved))
            text = re.sub(rf"\btmp\.{re.escape(dep)}\b", dep, text, flags=re.IGNORECASE)
        return text

    sql = visit(name, selects[name], 0)
    return sql, pre_ctes


def _cte_output_columns(sql: str) -> set[str]:
    ast = _parse(sql)
    if isinstance(ast, exp.Union):
        ast = ast.this
    if not isinstance(ast, exp.Select):
        return set()
    return {
        expression.alias_or_name.upper()
        for expression in ast.expressions
        if expression.alias_or_name
    }


def _validate_cte_column_references(sql_by_name: dict[str, str]) -> None:
    outputs = {name: _cte_output_columns(sql) for name, sql in sql_by_name.items()}
    for name, sql in sql_by_name.items():
        ast = _parse(sql)
        if ast is None:
            raise UntraceableError(f"CTE {name} 无法解析")
        aliases: dict[str, str] = {}
        from_clause = ast.args.get("from_") if isinstance(ast, exp.Select) else None
        tables = []
        if from_clause is not None and isinstance(from_clause.this, exp.Table):
            tables.append(from_clause.this)
        for join in ast.args.get("joins") or []:
            if isinstance(join.this, exp.Table):
                tables.append(join.this)
        for table in tables:
            if table.name.upper() in outputs:
                aliases[table.alias_or_name.upper()] = table.name.upper()
        for column in ast.find_all(exp.Column):
            cte = aliases.get((column.table or "").upper())
            if cte and column.name.upper() not in outputs[cte]:
                raise UntraceableError(
                    f"CTE {cte} 不输出列 {column.name}（引用位置 {name}），疑似位置映射"
                )


def build_final_projection_catalog_from_source_sql(
    source_sql: str,
    hdw: HdwMetric,
) -> tuple[SourceCatalog, dict[str, Any]]:
    """Phase 2c: flag expression lives in *_99_FINAL; keep only its base + one alias."""
    selects = extract_insert_selects(source_sql)
    insert_columns = extract_insert_columns(source_sql)
    if not selects:
        raise UntraceableError("source_sql 中未找到 INSERT ... SELECT")
    flags = hdw.flags or ((hdw.flag_column, hdw.true_value),)
    final_name = next(
        (
            name
            for name, sql in selects.items()
            if name.endswith("_99_FINAL")
            and all(re.search(rf"\bAS\s+{re.escape(flag)}\b", sql, re.IGNORECASE) for flag, _value in flags)
        ),
        "",
    )
    if not final_name:
        raise UntraceableError(f"未找到含 {[flag for flag, _ in flags]} 的 _99_FINAL")
    final_ast = _parse(selects[final_name])
    if not isinstance(final_ast, exp.Select):
        raise UntraceableError("_99_FINAL 不是 SELECT")
    from_clause = final_ast.args.get("from_")
    if not from_clause or not isinstance(from_clause.this, exp.Table):
        raise UntraceableError("_99_FINAL FROM 不是单表")
    base_alias = from_clause.this.alias_or_name
    flag_expressions: list[tuple[str, exp.Expression]] = []
    for flag_column, _true_value in flags:
        expression = next(
            (e for e in final_ast.expressions if e.alias_or_name.upper() == flag_column.upper()),
            None,
        )
        if expression is None:
            raise UntraceableError(f"_99_FINAL 缺少 {flag_column}")
        flag_expressions.append((flag_column, expression))
    where_node = final_ast.args.get("where")
    used_aliases = {
        column.table
        for node in [expression for _flag, expression in flag_expressions]
        + ([where_node.this] if where_node is not None else [])
        for column in node.find_all(exp.Column)
        if column.table and column.table != base_alias
    }
    if not used_aliases or len(used_aliases) > 4:
        raise UntraceableError(f"flag/WHERE 引用 {len(used_aliases)} 个非 base alias，Phase 2c 只支持 1~4 个")
    used_joins: dict[str, Any] = {}
    used_tables: dict[str, str] = {}
    for used_alias in sorted(used_aliases):
        used_join = next(
            (
                join
                for join in final_ast.args.get("joins") or []
                if isinstance(join.this, exp.Table) and join.this.alias_or_name == used_alias
            ),
            None,
        )
        if used_join is None:
            raise UntraceableError(f"找不到 {used_alias} 的 JOIN")
        used_table_name = used_join.this.name.upper()
        if used_table_name not in selects:
            raise UntraceableError(f"source_sql 缺少 {used_table_name}")
        used_joins[used_alias] = used_join
        used_tables[used_alias] = used_table_name

    prefix = final_name[: -len("_99_FINAL")]
    main_name = prefix + "_MAIN"
    if main_name not in selects:
        raise UntraceableError(f"source_sql 中未找到 {main_name}")
    base_keys_sql = _main_base_keys_sql(selects, main_name)
    base_keys_ast = _parse(base_keys_sql)
    base_key_aliases = {
        expression.alias_or_name.upper()
        for expression in (base_keys_ast.expressions if isinstance(base_keys_ast, exp.Select) else [])
        if expression.alias_or_name
    }
    base_encounter_key = next(
        (
            key
            for key in ("SOURCE_ENCOUNTER_ID", "ENCOUNTER_ID", "RAW_ENCOUNTER_ID")
            if key in base_key_aliases
        ),
        "ENCOUNTER_ID",
    )
    base_hospital_key = next(
        (
            key
            for key in ("SOURCE_HOSPITAL_SOID", "HOSPITAL_SOID", "RAW_HOSPITAL_SOID")
            if key in base_key_aliases
        ),
        "HOSPITAL_SOID",
    )

    base_name = prefix + "_01_BASE"
    if base_name not in selects:
        raise UntraceableError(f"source_sql 中未找到 {base_name}")
    base_sql, base_pre = _resolve_cte_chain(
        base_name, selects, main_name, base_keys_sql, insert_columns
    )

    def base_key_name(column: str) -> str:
        upper = column.upper()
        if upper.endswith("ENCOUNTER_ID"):
            return base_encounter_key
        if upper.endswith("HOSPITAL_SOID"):
            return base_hospital_key
        return upper

    pre_ctes: list[tuple[str, str]] = [("BASE_KEYS", base_keys_sql)]
    seen = {"BASE_KEYS"}
    join_sqls: list[str] = []
    used_sqls: list[tuple[str, str]] = []
    for used_alias in sorted(used_aliases):
        used_table_name = used_tables[used_alias]
        used_join = used_joins[used_alias]
        used_sql, used_pre = _resolve_cte_chain(
            used_table_name, selects, main_name, base_keys_sql, insert_columns
        )
        join_on = used_join.args.get("on")
        used_columns = {
            column.name.upper()
            for node in [expression for _flag, expression in flag_expressions]
            + ([where_node.this] if where_node is not None else [])
            + ([join_on] if join_on is not None else [])
            for column in node.find_all(exp.Column)
            if column.table == used_alias
        }
        used_sql = _prune_select_projection(
            used_sql,
            {"SOURCE_ENCOUNTER_ID", "SOURCE_HOSPITAL_SOID", "ENCOUNTER_ID"} | used_columns,
        )
        used_sql = _compact_select(used_sql)
        join_pairs: list[tuple[str, str]] = []
        on = used_join.args.get("on")
        if on is not None:
            for eq in on.find_all(exp.EQ):
                left, right = eq.this, eq.expression
                if not isinstance(left, exp.Column) or not isinstance(right, exp.Column):
                    continue
                if left.table == used_alias:
                    join_pairs.append((right.name, left.name))
                elif right.table == used_alias:
                    join_pairs.append((left.name, right.name))
        if not join_pairs:
            raise UntraceableError(f"{used_alias} JOIN 没有等值 key")
        join_sqls.append(
            f"LEFT JOIN {used_table_name} {used_alias}\n    ON "
            + "\n    AND ".join(
                f"b.{base_key_name(base_col)} = {used_alias}.{used_col}" for base_col, used_col in join_pairs
            )
        )
        for name, sql in used_pre:
            if name not in seen:
                seen.add(name)
                pre_ctes.append((name, sql))
        pre_ctes.append((used_table_name, used_sql))
        used_sqls.append((used_alias, used_sql))

    base_ast = _parse(base_sql)
    base_aliases = {
        expression.alias_or_name.upper()
        for expression in (base_ast.expressions if isinstance(base_ast, exp.Select) else [])
        if expression.alias_or_name
    }
    keep_base = {
        "SOURCE_ENCOUNTER_ID",
        "SOURCE_HOSPITAL_SOID",
        "HOSPITAL_SOID",
        "ENCOUNTER_ID",
        "DISCHARGE_AT",
        "DISCHARGED_AT",
        "IS_DEL",
        "CREATED_AT",
        "MODIFIED_AT",
        "SYS_SOID",
        "HOSP_SCOPE_SOID",
    }
    base_sql = _prune_select_projection(base_sql, keep_base)
    dedup_keys: tuple[str, ...] = ()
    dedup_order: tuple[str, ...] = ()
    base_time_key = next(
        (key for key in ("DISCHARGE_AT", "DISCHARGED_AT") if key in base_aliases),
        "DISCHARGE_AT",
    )
    base_encounter_out = next(
        (key for key in ("SOURCE_ENCOUNTER_ID", "ENCOUNTER_ID") if key in base_aliases),
        "SOURCE_ENCOUNTER_ID",
    )
    base_hospital_out = next(
        (key for key in ("SOURCE_HOSPITAL_SOID", "HOSPITAL_SOID") if key in base_aliases),
        "SOURCE_HOSPITAL_SOID",
    )
    if {base_encounter_out, "SYS_SOID", "HOSP_SCOPE_SOID"} <= base_aliases:
        dedup_keys = (base_encounter_out, "SYS_SOID", "HOSP_SCOPE_SOID")
    else:
        dedup_keys = (base_encounter_out, base_hospital_out)
    if dedup_keys and {"CREATED_AT", "MODIFIED_AT"} <= base_aliases:
        dedup_order = ("CREATED_AT DESC NULLS LAST", "MODIFIED_AT DESC NULLS LAST")
    for name, sql in base_pre:
        if name not in seen:
            seen.add(name)
            pre_ctes.append((name, sql))
    pre_ctes.append(("BASE", base_sql))

    flag_selects = ",\n".join(
        f"    {expression.this.sql(dialect='postgres')} AS {flag_column}"
        for flag_column, expression in flag_expressions
    )
    where_sql = ""
    if where_node is not None:
        where_sql = "\nWHERE " + where_node.this.sql(dialect="postgres")
    flag_sql = (
        "SELECT\n"
        f"    b.{base_encounter_key} AS SOURCE_ENCOUNTER_ID,\n"
        f"    b.{base_hospital_key} AS SOURCE_HOSPITAL_SOID,\n"
        f"{flag_selects}\n"
        "FROM BASE_KEYS b\n"
        + "\n".join(join_sqls)
        + where_sql
    )

    sql_by_name = {name: sql for name, sql in pre_ctes}
    sql_by_name["FLAG"] = flag_sql
    _validate_cte_column_references(sql_by_name)
    source = FlagSource(
        base_table="BASE",
        base_alias="b",
        base_keys=(base_encounter_out, base_hospital_out),
        base_time_column=base_time_key,
        base_delete_expr="0",
        flag_cte_sql=flag_sql,
        flag_key_columns=("SOURCE_ENCOUNTER_ID", "SOURCE_HOSPITAL_SOID"),
        flag_column=flags[0][0],
        flag_true=flags[0][1],
        flag_conditions=tuple(flags),
        flag_false="98176",
        flag_alias="f",
        source_note=f"source_sql final projection: {final_name}",
        pre_ctes=tuple(pre_ctes),
        join_type="INNER",
        dedup_keys=dedup_keys,
        dedup_order=dedup_order,
    )
    catalog = SourceCatalog()
    catalog.add(hdw.table, hdw.flag_column, source)
    diagnostics = {
        "final": final_name,
        "used_aliases": sorted(used_aliases),
        "used_tables": sorted(used_tables.values()),
        "pre_ctes": [name for name, _sql in pre_ctes],
        "mode": "final_projection",
    }
    return catalog, diagnostics
