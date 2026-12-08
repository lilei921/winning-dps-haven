"""告警查询（P2-04）。"""

from __future__ import annotations

from urllib.parse import parse_qs


def handle_alerts_get(handler, parsed, alert_service):
    env_key = str((parse_qs(parsed.query).get("env") or [""])[0]).strip()
    try:
        data = alert_service.list(env_key=env_key)
    except Exception as exc:  # noqa: BLE001 - 告警不可用时不阻塞页面
        return handler.send_json({"alerts": [], "error": str(exc), "counts": {"error": 0, "warning": 0}})
    return handler.send_json({"data": data, "counts": data["counts"]})
