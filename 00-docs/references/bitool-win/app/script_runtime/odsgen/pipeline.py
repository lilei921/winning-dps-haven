"""v2 ODS generator pipeline."""

from __future__ import annotations

import re
from dataclasses import asdict

from .catalog import SourceCatalog, build_catalog_from_ods
from .emitter import render_plan
from .model import HdwMetric, OdsRequest, OdsResult, UntraceableError
from .parser import parse_hdw_metric
from .source_sql import (
    build_catalog_from_source_sql,
    build_chain_catalog_from_source_sql,
    build_final_projection_catalog_from_source_sql,
)
from .planner import plan_t1
from .validate import validate_sql


def generate(request: OdsRequest, catalog: SourceCatalog) -> OdsResult:
    hdw = parse_hdw_metric(request.hdw_sql)
    source = catalog.resolve_flag(hdw.table, hdw.flag_column)
    if source is None:
        return OdsResult(
            sql="",
            template="",
            line_count=0,
            lineage={"hdw_table": hdw.table, "flag_column": hdw.flag_column},
            fallback_reason=f"未找到 {hdw.table}.{hdw.flag_column} 的 ODS 来源映射",
        )
    plan = plan_t1(hdw, source)
    sql = render_plan(plan, request.indicator)
    # DataFactory pretty-printing can split regex quantifiers (e.g. "{0, 25}"); normalize them.
    sql = re.sub(r"\{\s*(\d+)\s*,\s*(\d+)\s*\}", r"{\1,\2}", sql)
    sql = re.sub(r"\{\s*(\d+)\s*\}", r"{\1}", sql)
    errors = validate_sql(sql, max_lines=int(request.options.get("max_lines") or 500))
    if errors:
        return OdsResult(
            sql="",
            template=plan.template,
            line_count=0,
            lineage={"hdw": asdict(hdw), "flag_source": asdict(source)},
            warnings=errors,
            fallback_reason="；".join(errors),
        )
    return OdsResult(
        sql=sql,
        template=plan.template,
        line_count=len(sql.splitlines()),
        lineage={"hdw": asdict(hdw), "flag_source": asdict(source)},
    )


def generate_from_ods(request: OdsRequest, ods_sql: str) -> OdsResult:
    """Bootstrap path: derive the flag source from an existing ODS, then emit T1."""
    hdw = parse_hdw_metric(request.hdw_sql)
    try:
        catalog, diagnostics = build_catalog_from_ods(ods_sql, hdw)
    except UntraceableError as exc:
        return OdsResult(
            sql="",
            template="",
            line_count=0,
            lineage={"hdw_table": hdw.table, "flag_column": hdw.flag_column},
            fallback_reason=str(exc),
        )
    result = generate(request, catalog)
    result.lineage["catalog"] = diagnostics
    return result


def generate_from_source_sql(request: OdsRequest, source_sql: str) -> OdsResult:
    """Phase 2a: resolve the flag CTE from a DataFactory source_sql, then emit T1."""
    hdw = parse_hdw_metric(request.hdw_sql)
    errors: list[str] = []
    try:
        catalog, diagnostics = build_catalog_from_source_sql(source_sql, hdw)
    except UntraceableError as exc:
        errors.append(str(exc))
        try:
            catalog, diagnostics = build_chain_catalog_from_source_sql(source_sql, hdw)
        except UntraceableError as chain_exc:
            errors.append(str(chain_exc))
            try:
                catalog, diagnostics = build_final_projection_catalog_from_source_sql(source_sql, hdw)
            except UntraceableError as final_exc:
                errors.append(str(final_exc))
                return OdsResult(
                    sql="",
                    template="",
                    line_count=0,
                    lineage={"hdw_table": hdw.table, "flag_column": hdw.flag_column},
                    fallback_reason="；".join(errors),
                )
    result = generate(request, catalog)
    result.lineage["source_sql"] = diagnostics
    return result
