"""Data model for the v2 ODS generator."""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any


class OdsgenError(Exception):
    """Base error for v2 ODS generation."""


class UntraceableError(OdsgenError):
    """Required lineage/columns cannot be resolved; caller should fall back to legacy."""


@dataclass(frozen=True)
class HdwMetric:
    """Minimal parsed shape of a flag-count HDW query."""

    table: str
    alias: str
    flag_column: str
    true_value: str
    measure_sql: str
    where_sql: str = ""
    flags: tuple[tuple[str, str], ...] = ()


@dataclass(frozen=True)
class FlagSource:
    """Resolved ODS source for one flag column."""

    base_table: str
    base_alias: str
    base_keys: tuple[str, ...]
    base_time_column: str
    base_delete_expr: str
    flag_cte_sql: str
    flag_key_columns: tuple[str, ...]
    flag_column: str
    flag_true: str = "98175"
    flag_false: str = "98176"
    flag_alias: str = "f"
    source_note: str = ""
    pre_ctes: tuple[tuple[str, str], ...] = ()
    join_type: str = "LEFT"
    dedup_keys: tuple[str, ...] = ()
    dedup_order: tuple[str, ...] = ()
    flag_conditions: tuple[tuple[str, str], ...] = ()


@dataclass
class OdsRequest:
    indicator: dict[str, Any]
    hdw_sql: str
    options: dict[str, Any] = field(default_factory=dict)


@dataclass
class OdsResult:
    sql: str
    template: str
    line_count: int
    lineage: dict[str, Any]
    warnings: list[str] = field(default_factory=list)
    fallback_reason: str = ""

    @property
    def ok(self) -> bool:
        return bool(self.sql) and not self.fallback_reason
