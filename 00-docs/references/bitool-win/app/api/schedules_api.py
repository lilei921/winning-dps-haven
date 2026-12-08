"""轻量调度 API（P2-03）。"""

from __future__ import annotations

from http import HTTPStatus
from urllib.parse import unquote


def handle_schedules_get(handler, parsed, schedule_store):
    return handler.send_json({"data": schedule_store.list()})


def handle_schedules_post(handler, parsed, body: dict | None, schedule_store, job_queue):
    path = parsed.path.rstrip("/")
    body = body or {}
    if path == "/api/schedules/tick":
        fired = schedule_store.tick(job_queue)
        return handler.send_json({"data": fired, "count": len(fired)})
    if path == "/api/schedules":
        try:
            item = schedule_store.add(
                name=str(body.get("name") or ""),
                job_type=str(body.get("job_type") or ""),
                payload=body.get("payload") or {},
                trigger_type=str(body.get("trigger_type") or "daily"),
                interval_minutes=int(body.get("interval_minutes") or 0),
                at_time=str(body.get("at_time") or "02:00"),
                enabled=bool(body.get("enabled", True)),
            )
        except ValueError as exc:
            return handler.send_json({"error": str(exc)}, status=HTTPStatus.BAD_REQUEST)
        return handler.send_json({"data": item})
    if path.startswith("/api/schedules/"):
        parts = [part for part in path.split("/") if part]
        if len(parts) == 4 and parts[3] in {"enable", "disable"}:
            schedule_id = unquote(parts[2])
            item = schedule_store.set_enabled(schedule_id, parts[3] == "enable")
            if not item:
                return handler.send_json({"error": "调度不存在"}, status=HTTPStatus.NOT_FOUND)
            return handler.send_json({"data": item})
    return handler.send_json({"error": "not_found"}, status=HTTPStatus.NOT_FOUND)
