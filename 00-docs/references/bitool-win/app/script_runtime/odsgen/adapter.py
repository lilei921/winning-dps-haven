"""Thin adapter used by the legacy generator to try the v2 T1 emitter.

Phase 1 bootstrap: v2 derives its flag source from the already-generated legacy ODS.
Callers should treat a None/fallback result as "keep legacy output".
"""

from __future__ import annotations

from .model import OdsRequest, OdsResult
from .pipeline import generate_from_ods


def maybe_generate_v2(
    ods_sql: str,
    hdw_sql: str,
    indicator: dict,
    mode: str = "legacy",
) -> OdsResult | None:
    normalized = str(mode or "legacy").strip().lower()
    if normalized not in {"v2", "shadow"}:
        return None
    return generate_from_ods(OdsRequest(indicator=indicator, hdw_sql=hdw_sql), ods_sql)
