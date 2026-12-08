"""Parse the HDW metric SQL with sqlglot; only flag-count shapes are accepted in Phase 1."""

from __future__ import annotations

import re

import sqlglot
from sqlglot import exp

from .model import HdwMetric, UntraceableError


def _column_ref(node: exp.Expression) -> tuple[str, str]:
    if isinstance(node, exp.Coalesce):
        node = node.this
    if isinstance(node, exp.Column):
        return node.table, node.name
    raise UntraceableError(f"flag 条件左侧不是列引用: {node.sql()}")


def _case_flag(node: exp.Expression) -> tuple[str, str, str]:
    if isinstance(node, exp.Coalesce):
        node = node.this
    if not isinstance(node, exp.Case):
        raise UntraceableError(f"不是可识别的嵌套 CASE: {node.sql()}")
    for branch in node.args.get("ifs") or []:
        condition = getattr(branch, "this", None)
        if isinstance(condition, exp.EQ):
            table_alias, flag_column = _column_ref(condition.this)
            return table_alias, flag_column, _literal_value(condition.expression)
    raise UntraceableError("嵌套 CASE 中没有等值 flag 条件")


def _literal_value(node: exp.Expression) -> str:
    if isinstance(node, exp.Literal):
        return str(node.this)
    if isinstance(node, exp.Cast) and isinstance(node.this, exp.Literal):
        return str(node.this.this)
    raise UntraceableError(f"flag 命中值不是字面量: {node.sql()}")


def parse_hdw_metric(sql_text: str) -> HdwMetric:
    """Extract SUM(CASE WHEN alias.flag = '98175' THEN 1 ELSE 0 END) from HDW SQL."""
    if not str(sql_text or "").strip():
        raise UntraceableError("HDW SQL 为空")
    try:
        ast = sqlglot.parse_one(sql_text, read="postgres")
    except Exception as exc:  # noqa: BLE001 - any parse failure means fallback
        raise UntraceableError(f"HDW SQL 无法解析: {exc}") from exc

    expressions = list(ast.expressions)
    if not expressions:
        raise UntraceableError("HDW SQL 没有输出表达式")
    measure = expressions[0]
    if isinstance(measure, exp.Alias):
        measure = measure.this
    sums = list(measure.find_all(exp.Sum))
    if len(sums) != 1:
        raise UntraceableError("HDW 度量不是单个 SUM")
    case = sums[0].this
    if not isinstance(case, exp.Case):
        raise UntraceableError("HDW SUM 内部不是 CASE")
    ifs = list(case.args.get("ifs") or [])
    if not ifs or not isinstance(ifs[0], exp.If):
        raise UntraceableError("HDW CASE 缺少 WHEN")
    def collect(node) -> list[tuple[str, str]]:
        if isinstance(node, exp.And):
            return collect(node.this) + collect(node.expression)
        if isinstance(node, exp.Paren):
            return collect(node.this)
        if isinstance(node, exp.EQ) and isinstance(node.this, exp.Column):
            _alias, column = _column_ref(node.this)
            return [(column, _literal_value(node.expression))]
        if isinstance(node, (exp.EQ, exp.GT, exp.GTE)) and isinstance(
            node.this, (exp.Case, exp.Coalesce)
        ):
            _alias, column, value = _case_flag(node.this)
            return [(column, value)]
        raise UntraceableError(f"HDW flag 条件无法拆解: {node.sql()[:120]}")

    flags = collect(ifs[0].this)
    if not flags:
        raise UntraceableError("HDW flag 条件为空")
    table_alias, flag_column = _column_ref(
        next(column for column in ifs[0].this.find_all(exp.Column))
    )
    true_value = flags[0][1]

    from_clause = ast.args.get("from_")
    if from_clause is None or not isinstance(from_clause.this, exp.Table):
        raise UntraceableError("HDW FROM 不是单表")
    table = from_clause.this
    table_name = ".".join(part for part in (table.catalog, table.db, table.name) if part)
    alias = table.alias_or_name
    where = ast.args.get("where")
    where_sql = where.this.sql(dialect="postgres") if where is not None else ""
    return HdwMetric(
        table=table_name.upper(),
        alias=alias,
        flag_column=flag_column.upper(),
        true_value=true_value,
        measure_sql=measure.sql(dialect="postgres"),
        where_sql=where_sql,
        flags=tuple(flags),
    )


def normalize_identifier(value: str) -> str:
    return re.sub(r"\s+", "", str(value or "")).strip('"').upper()
