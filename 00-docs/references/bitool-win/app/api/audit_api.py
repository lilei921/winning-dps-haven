"""只读审计查询（P2）。"""

from __future__ import annotations

from urllib.parse import parse_qs


def handle_audit_get(handler, parsed, audit_log):
    query = parse_qs(parsed.query)
    actor = str((query.get("actor") or [""])[0]).strip()
    try:
        limit = int((query.get("limit") or ["200"])[0])
    except ValueError:
        limit = 200
    return handler.send_json({"data": audit_log.list(actor=actor, limit=limit)})
