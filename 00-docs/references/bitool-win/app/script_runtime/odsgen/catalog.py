"""Source catalog and a bootstrap builder that derives a T1 flag source from an existing ODS SQL."""

from __future__ import annotations

import re
from dataclasses import dataclass, field
from typing import Any

import sqlglot
from sqlglot import exp

from .model import FlagSource, HdwMetric, UntraceableError
from .parser import normalize_identifier


@dataclass
class SourceCatalog:
    entries: dict[tuple[str, str], FlagSource] = field(default_factory=dict)

    def add(self, hdw_table: str, flag_column: str, source: FlagSource) -> None:
        self.entries[(normalize_identifier(hdw_table), normalize_identifier(flag_column))] = source

    def resolve_flag(self, hdw_table: str, flag_column: str) -> FlagSource | None:
        key = (normalize_identifier(hdw_table), normalize_identifier(flag_column))
        if key in self.entries:
            return self.entries[key]
        return self.entries.get(("*", normalize_identifier(flag_column)))

    def to_dict(self) -> dict[str, Any]:
        return {
            f"{table}|{column}": {
                "base_table": source.base_table,
                "base_alias": source.base_alias,
                "base_keys": list(source.base_keys),
                "base_time_column": source.base_time_column,
                "base_delete_expr": source.base_delete_expr,
                "flag_cte_sql": source.flag_cte_sql,
                "flag_key_columns": list(source.flag_key_columns),
                "flag_column": source.flag_column,
                "flag_true": source.flag_true,
                "flag_false": source.flag_false,
                "flag_alias": source.flag_alias,
                "source_note": source.source_note,
                "pre_ctes": [[name, sql] for name, sql in source.pre_ctes],
                "join_type": source.join_type,
            }
            for (table, column), source in self.entries.items()
        }


def _final_measure(ast: exp.Expression) -> tuple[exp.Sum, str, str, str, str]:
    expressions = list(ast.expressions)
    if not expressions:
        raise UntraceableError("ODS SQL 没有输出表达式")
    measure = expressions[0]
    if isinstance(measure, exp.Alias):
        measure = measure.this
    sums = list(measure.find_all(exp.Sum))
    if len(sums) != 1:
        raise UntraceableError("ODS 度量不是单个 SUM")
    case = sums[0].this
    if not isinstance(case, exp.Case):
        raise UntraceableError("ODS SUM 内部不是 CASE")
    ifs = list(case.args.get("ifs") or [])
    if not ifs or not isinstance(ifs[0], exp.If):
        raise UntraceableError("ODS CASE 缺少 WHEN")
    condition = ifs[0].this
    if not isinstance(condition, exp.EQ):
        raise UntraceableError("ODS flag 条件不是等值比较")
    left = condition.this
    flag_alias = ""
    flag_column = ""
    flag_false = "98176"
    if isinstance(left, exp.Coalesce):
        inner = left.this
        if isinstance(inner, exp.Column):
            flag_alias = inner.table
            flag_column = inner.name
        else:
            raise UntraceableError("ODS flag COALESCE 左侧不是列")
        false_node = left.args.get("expressions") or []
        if false_node and isinstance(false_node[0], exp.Literal):
            flag_false = str(false_node[0].this)
    elif isinstance(left, exp.Column):
        flag_alias = left.table
        flag_column = left.name
    else:
        raise UntraceableError("ODS flag 条件左侧不是列/COALESCE")
    right = condition.expression
    if not isinstance(right, exp.Literal):
        raise UntraceableError("ODS flag 命中值不是字面量")
    return sums[0], flag_alias, flag_column, str(right.this), flag_false


def _split_and_conditions(node: exp.Expression) -> list[exp.Expression]:
    if isinstance(node, exp.And):
        return _split_and_conditions(node.this) + _split_and_conditions(node.expression)
    if isinstance(node, exp.Paren):
        return _split_and_conditions(node.this)
    return [node]


def _table_name(table: exp.Table) -> str:
    return ".".join(part for part in (table.catalog, table.db, table.name) if part)


def build_catalog_from_ods(ods_sql: str, hdw_metric: HdwMetric | None = None) -> tuple[SourceCatalog, dict[str, Any]]:
    """Derive a T1 flag source from an existing ODS SQL.

    Bootstrap only: the flag source must be a self-contained CTE referenced by the final
    measure, and the final FROM must be a real table (not a CTE chain).
    """
    try:
        ast = sqlglot.parse_one(ods_sql, read="postgres")
    except Exception as exc:  # noqa: BLE001
        raise UntraceableError(f"现有 ODS SQL 无法解析: {exc}") from exc

    measure, flag_alias, flag_column, flag_true, flag_false = _final_measure(ast)
    if ast.args.get("group") or ast.args.get("having") or ast.args.get("distinct") or ast.args.get("qualify"):
        raise UntraceableError("最终查询含 GROUP BY/HAVING/DISTINCT/QUALIFY，T1 不适用")
    joins = list(ast.args.get("joins") or [])
    if len(joins) != 1:
        raise UntraceableError(f"最终查询 JOIN 数为 {len(joins)}，T1 只支持 base + 1 个 flag JOIN")
    from_clause = ast.args.get("from_")
    if from_clause is None or not isinstance(from_clause.this, exp.Table):
        raise UntraceableError("最终 FROM 不是单表（可能是 TARGET_ROWS 等 CTE 链）")
    base_table_node = from_clause.this
    base_table = _table_name(base_table_node)
    base_alias = base_table_node.alias_or_name

    cte_nodes: dict[str, exp.CTE] = {}
    with_clause = ast.args.get("with_")
    if with_clause is not None:
        for cte in with_clause.expressions:
            cte_nodes[normalize_identifier(cte.alias_or_name)] = cte

    flag_alias_norm = normalize_identifier(flag_alias)
    joins = list(ast.args.get("joins") or [])
    base_keys: list[str] = []
    flag_keys: list[str] = []
    flag_join = None
    flag_cte_name = ""
    for join in joins:
        if not isinstance(join.this, exp.Table):
            continue
        if normalize_identifier(join.this.alias_or_name) != flag_alias_norm:
            continue
        flag_join = join
        flag_cte_name = normalize_identifier(join.this.name)
        on = join.args.get("on")
        if on is None:
            continue
        for eq in on.find_all(exp.EQ):
            left, right = eq.this, eq.expression
            if not isinstance(left, exp.Column) or not isinstance(right, exp.Column):
                continue
            if normalize_identifier(left.table) == normalize_identifier(base_alias):
                base_keys.append(left.name)
                flag_keys.append(right.name)
            elif normalize_identifier(right.table) == normalize_identifier(base_alias):
                base_keys.append(right.name)
                flag_keys.append(left.name)
    if flag_join is None or not base_keys:
        raise UntraceableError("最终查询没有 base 与 flag CTE 的等值 JOIN")

    flag_cte = cte_nodes.get(flag_cte_name)
    if flag_cte is None:
        raise UntraceableError(f"flag 来源 {flag_cte_name} 不是自包含 CTE")

    # Only self-contained flag CTEs are supported in Phase 1.
    flag_cte_sql = flag_cte.this.sql(dialect="postgres", pretty=True)
    for table in flag_cte.this.find_all(exp.Table):
        if normalize_identifier(_table_name(table)) in cte_nodes:
            raise UntraceableError(f"flag CTE 仍引用其他 CTE: {_table_name(table)}")

    where_node = ast.args.get("where")
    if where_node is None:
        raise UntraceableError("最终查询缺少 WHERE")
    for condition in _split_and_conditions(where_node.this):
        text = condition.sql(dialect="postgres").lower()
        if ("coalesce" in text or "is_del" in text or "del_flag" in text) and "= 0" in text:
            continue
        if "between" in text and "kssj" in text and "jssj" in text:
            continue
        raise UntraceableError(f"最终 WHERE 含 T1 未保留的附加条件: {condition.sql(dialect='postgres')}")

    # Use the raw SQL for @kssj/@jssj and CAST-wrapped delete flags: sqlglot renders
    # placeholders as ABS(kssj) and would hide the original predicate.
    where_text = str(ods_sql or "")
    base = re.escape(base_alias)
    time_match = re.search(
        rf"\b{base}\.([A-Za-z0-9_]+)\s+BETWEEN\s+@kssj\s+AND\s+@jssj",
        where_text,
        re.IGNORECASE,
    )
    if not time_match:
        raise UntraceableError("最终 WHERE 缺少 base 时间字段 BETWEEN @kssj AND @jssj")
    time_column = time_match.group(1)

    delete_expr = ""
    delete_match = re.search(
        rf"COALESCE\s*\(\s*{base}\.([A-Za-z0-9_]+)\s*,\s*{base}\.([A-Za-z0-9_]+)\s*,\s*0\s*\)",
        where_text,
        re.IGNORECASE,
    )
    if delete_match:
        delete_expr = f"COALESCE({base_alias}.{delete_match.group(1)}, {base_alias}.{delete_match.group(2)}, 0)"
    else:
        simple_delete = re.search(rf"\b{base}\.([A-Za-z0-9_]+)\s*=\s*0", where_text, re.IGNORECASE)
        if simple_delete:
            delete_expr = f"{base_alias}.{simple_delete.group(1)}"
    if not delete_expr:
        raise UntraceableError("最终 WHERE 缺少 base 删除标志 = 0")

    source = FlagSource(
        base_table=base_table,
        base_alias=base_alias,
        base_keys=tuple(base_keys),
        base_time_column=time_column,
        base_delete_expr=delete_expr,
        flag_cte_sql=flag_cte_sql,
        flag_key_columns=tuple(flag_keys),
        flag_column=flag_column.upper(),
        flag_true=flag_true,
        flag_false=flag_false,
        flag_alias=flag_alias,
        source_note="bootstrap: existing ODS flag CTE",
    )
    catalog = SourceCatalog()
    if hdw_metric is not None:
        catalog.add(hdw_metric.table, hdw_metric.flag_column, source)
    else:
        catalog.add("*", flag_column, source)
    diagnostics = {
        "base_table": base_table,
        "base_alias": base_alias,
        "base_keys": base_keys,
        "flag_keys": flag_keys,
        "flag_column": flag_column,
        "flag_true": flag_true,
        "flag_false": flag_false,
        "time_column": time_column,
        "delete_expr": delete_expr,
    }
    return catalog, diagnostics
