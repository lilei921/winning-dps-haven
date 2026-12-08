"""审计日志（P2）：记录所有变更请求的 actor/method/path/action。

不记录请求体，避免凭据/业务数据进入日志；actor 取 `X-Actor` 头，缺省 local。
"""

from __future__ import annotations

import sqlite3
import threading
import uuid
from datetime import datetime
from pathlib import Path
from typing import Any

SCHEMA = """
CREATE TABLE IF NOT EXISTS audit_events (
    event_id TEXT PRIMARY KEY,
    at TEXT NOT NULL,
    actor TEXT NOT NULL,
    method TEXT NOT NULL,
    path TEXT NOT NULL,
    action TEXT NOT NULL,
    target TEXT,
    ip TEXT,
    user_agent TEXT,
    outcome TEXT NOT NULL DEFAULT 'requested'
);
CREATE INDEX IF NOT EXISTS idx_audit_at ON audit_events(at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_actor ON audit_events(actor);
"""


def classify_action(method: str, path: str) -> str:
    clean = path.rstrip("/")
    parts = [part for part in clean.split("/") if part]
    method = method.upper()
    if clean.startswith("/api/cases/"):
        tail = parts[-1] if parts else ""
        mapping = {
            "readiness": "case.readiness",
            "generate": "case.generate",
            "verify": "case.verify",
            "drilldown": "case.drilldown",
            "approvals": "case.approval",
            "manifest": "case.manifest",
            "deliver": "case.deliver",
            "package": "case.package",
        }
        return mapping.get(tail, "case.update")
    if clean.startswith("/api/issues/"):
        tail = parts[-1] if parts else ""
        return f"issue.{tail}" if tail not in {"issues"} else "issue.query"
    if clean.startswith("/api/environments"):
        return "environment.delete" if method == "DELETE" else "environment.update"
    if clean.startswith("/api/datasources"):
        return "datasource.update"
    if clean.startswith("/api/script-source"):
        return "script_source.update"
    if clean.startswith("/api/index"):
        return "index.rebuild"
    if clean.startswith("/api/run"):
        return "run.execute"
    return f"{parts[1] if len(parts) > 1 else 'api'}.{method.lower()}"


class AuditLog:
    def __init__(self, db_path: str | Path):
        self.db_path = Path(db_path)
        self._lock = threading.Lock()
        self._initialized = False

    def _connect(self) -> sqlite3.Connection:
        self.db_path.parent.mkdir(parents=True, exist_ok=True)
        conn = sqlite3.connect(self.db_path, timeout=20)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA busy_timeout=5000")
        return conn

    def initialize(self) -> None:
        if self._initialized:
            return
        with self._lock:
            if self._initialized:
                return
            conn = self._connect()
            try:
                conn.execute("PRAGMA journal_mode=WAL")
                conn.executescript(SCHEMA)
                conn.commit()
            finally:
                conn.close()
            self._initialized = True

    def record(
        self,
        *,
        actor: str,
        method: str,
        path: str,
        ip: str = "",
        user_agent: str = "",
        outcome: str = "requested",
    ) -> dict[str, Any]:
        self.initialize()
        data = {
            "event_id": f"aud-{uuid.uuid4().hex[:20]}",
            "at": datetime.now().isoformat(timespec="seconds"),
            "actor": (actor or "local").strip()[:120],
            "method": method.upper(),
            "path": path,
            "action": classify_action(method, path),
            "target": path,
            "ip": ip[:80],
            "user_agent": user_agent[:200],
            "outcome": outcome,
        }
        conn = self._connect()
        try:
            conn.execute(
                """INSERT INTO audit_events(event_id, at, actor, method, path, action, target, ip, user_agent, outcome)
                   VALUES(:event_id, :at, :actor, :method, :path, :action, :target, :ip, :user_agent, :outcome)""",
                data,
            )
            conn.commit()
        finally:
            conn.close()
        return data

    def list(self, *, actor: str = "", limit: int = 200) -> list[dict[str, Any]]:
        self.initialize()
        sql = "SELECT * FROM audit_events WHERE 1=1"
        params: list[Any] = []
        if actor:
            sql += " AND actor = ?"
            params.append(actor)
        sql += " ORDER BY at DESC LIMIT ?"
        params.append(max(1, min(limit, 2000)))
        conn = self._connect()
        try:
            rows = conn.execute(sql, params).fetchall()
        finally:
            conn.close()
        return [dict(row) for row in rows]
