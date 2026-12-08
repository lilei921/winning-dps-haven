"""只读任务队列 API（P1-14）。"""

from __future__ import annotations

from urllib.parse import parse_qs


def handle_jobs_get(handler, parsed, queue):
    query = parse_qs(parsed.query)
    state = str((query.get("state") or [""])[0]).strip()
    case_id = str((query.get("case") or [""])[0]).strip()
    try:
        rows = queue.list(state=state, case_id=case_id, limit=200)
    except Exception as exc:  # noqa: BLE001 - 队列不可用时返回空列表而非 500
        return handler.send_json({"data": [], "error": str(exc), "indexed": False})
    return handler.send_json({"data": rows, "count": len(rows)})
