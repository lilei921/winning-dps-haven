"""Plan a minimal T1 (flag count) ODS query from HDW metric + FlagSource."""

from __future__ import annotations

from dataclasses import dataclass

from .model import FlagSource, HdwMetric, UntraceableError


@dataclass(frozen=True)
class OdsPlan:
    template: str
    hdw: HdwMetric
    source: FlagSource
    measure_sql: str
    join_conditions: tuple[str, ...]
    where_conditions: tuple[str, ...]


def plan_t1(hdw: HdwMetric, source: FlagSource) -> OdsPlan:
    if not source.base_table:
        raise UntraceableError("FlagSource 缺少 base_table")
    if len(source.base_keys) != len(source.flag_key_columns) or not source.base_keys:
        raise UntraceableError("FlagSource 的 JOIN 键不完整")
    if source.flag_true and hdw.true_value != source.flag_true:
        raise UntraceableError(
            f"flag 命中值不一致: HDW={hdw.true_value}, ODS={source.flag_true}"
        )
    conditions = source.flag_conditions or ((source.flag_column or hdw.flag_column, hdw.true_value),)
    measure_alias = "t" if source.dedup_keys else source.flag_alias
    parts = [
        f"COALESCE({measure_alias}.{column}, '{source.flag_false}') = '{true_value}'"
        for column, true_value in conditions
    ]
    measure = f"SUM(CASE WHEN {' AND '.join(parts)} THEN 1 ELSE 0 END)"
    def operand(alias: str, key: str) -> str:
        if key.upper().endswith(("ENCOUNTER_ID", "HOSPITAL_SOID")):
            return f"CAST({alias}.{key} AS VARCHAR)"
        return f"{alias}.{key}"

    joins = tuple(
        f"{operand(source.base_alias, base_key)} = {operand(source.flag_alias, flag_key)}"
        for base_key, flag_key in zip(source.base_keys, source.flag_key_columns)
    )
    wheres = (
        f"{source.base_delete_expr} = 0",
        f"{source.base_alias}.{source.base_time_column} BETWEEN @kssj AND @jssj",
    )
    return OdsPlan(
        template="T1_FLAG_COUNT",
        hdw=hdw,
        source=source,
        measure_sql=measure,
        join_conditions=joins,
        where_conditions=wheres,
    )
