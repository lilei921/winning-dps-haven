"""单机轻量调度（P2-03）：interval / daily，到期任务入现有 JobQueue。

不做分布式调度、不做依赖编排；先覆盖“夜间批”“每 N 小时刷新”两类场景。
tick 可由 cron、systemd timer 或后续内置 daemon 调用。
"""

from __future__ import annotations

import argparse
import json
import sqlite3
import threading
import uuid
from datetime import datetime, timedelta
from pathlib import Path
from typing import Any

from app.infra.job_queue import JobQueue

SCHEMA = """
CREATE TABLE IF NOT EXISTS schedules (
    schedule_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    job_type TEXT NOT NULL,
    payload_json TEXT NOT NULL,
    trigger_type TEXT NOT NULL,
    interval_minutes INTEGER NOT NULL DEFAULT 0,
    at_time TEXT,
    enabled INTEGER NOT NULL DEFAULT 1,
    next_run_at TEXT NOT NULL,
    last_run_at TEXT,
    created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_schedules_next ON schedules(enabled, next_run_at);
"""


def _now() -> datetime:
    return datetime.now().replace(microsecond=0)


def _parse_time(value: str) -> tuple[int, int]:
    try:
        hour, minute = [int(part) for part in str(value).split(":", 1)]
    except (ValueError, TypeError) as exc:
        raise ValueError(f"时间格式应为 HH:MM: {value}") from exc
    if not (0 <= hour <= 23 and 0 <= minute <= 59):
        raise ValueError(f"时间超出范围: {value}")
    return hour, minute


def compute_next(trigger_type: str, *, interval_minutes: int = 0, at_time: str = "", now: datetime | None = None) -> datetime:
    current = (now or _now()).replace(microsecond=0)
    if trigger_type == "interval":
        if interval_minutes < 1:
            raise ValueError("interval_minutes 必须 >= 1")
        return current + timedelta(minutes=interval_minutes)
    if trigger_type == "daily":
        hour, minute = _parse_time(at_time)
        candidate = current.replace(hour=hour, minute=minute, second=0)
        if candidate <= current:
            candidate += timedelta(days=1)
        return candidate
    raise ValueError(f"不支持的调度类型: {trigger_type}")


class ScheduleStore:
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

    def add(
        self,
        *,
        name: str,
        job_type: str,
        payload: dict[str, Any] | None = None,
        trigger_type: str = "daily",
        interval_minutes: int = 0,
        at_time: str = "",
        enabled: bool = True,
        now: datetime | None = None,
    ) -> dict[str, Any]:
        self.initialize()
        next_run = compute_next(trigger_type, interval_minutes=interval_minutes, at_time=at_time, now=now)
        data = {
            "schedule_id": f"sch-{uuid.uuid4().hex[:16]}",
            "name": str(name or job_type).strip(),
            "job_type": str(job_type).strip(),
            "payload_json": json.dumps(payload or {}, ensure_ascii=False),
            "trigger_type": trigger_type,
            "interval_minutes": int(interval_minutes or 0),
            "at_time": at_time or None,
            "enabled": 1 if enabled else 0,
            "next_run_at": next_run.isoformat(timespec="seconds"),
            "last_run_at": None,
            "created_at": _now().isoformat(timespec="seconds"),
        }
        conn = self._connect()
        try:
            conn.execute(
                """INSERT INTO schedules(schedule_id, name, job_type, payload_json, trigger_type,
                        interval_minutes, at_time, enabled, next_run_at, last_run_at, created_at)
                   VALUES(:schedule_id, :name, :job_type, :payload_json, :trigger_type,
                        :interval_minutes, :at_time, :enabled, :next_run_at, :last_run_at, :created_at)""",
                data,
            )
            conn.commit()
        finally:
            conn.close()
        return data

    def list(self) -> list[dict[str, Any]]:
        self.initialize()
        conn = self._connect()
        try:
            rows = conn.execute("SELECT * FROM schedules ORDER BY created_at").fetchall()
        finally:
            conn.close()
        return [dict(row) for row in rows]

    def set_enabled(self, schedule_id: str, enabled: bool) -> dict[str, Any] | None:
        self.initialize()
        conn = self._connect()
        try:
            conn.execute("UPDATE schedules SET enabled = ? WHERE schedule_id = ?", (1 if enabled else 0, schedule_id))
            conn.commit()
            row = conn.execute("SELECT * FROM schedules WHERE schedule_id = ?", (schedule_id,)).fetchone()
        finally:
            conn.close()
        return dict(row) if row else None

    def delete(self, schedule_id: str) -> bool:
        self.initialize()
        conn = self._connect()
        try:
            cursor = conn.execute("DELETE FROM schedules WHERE schedule_id = ?", (schedule_id,))
            conn.commit()
        finally:
            conn.close()
        return cursor.rowcount > 0

    def tick(self, queue: JobQueue, *, now: datetime | None = None) -> list[dict[str, Any]]:
        current = (now or _now()).replace(microsecond=0)
        self.initialize()
        conn = self._connect()
        try:
            rows = conn.execute(
                "SELECT * FROM schedules WHERE enabled = 1 AND next_run_at <= ? ORDER BY next_run_at",
                (current.isoformat(timespec="seconds"),),
            ).fetchall()
            fired: list[dict[str, Any]] = []
            for row in rows:
                next_run = compute_next(
                    row["trigger_type"],
                    interval_minutes=int(row["interval_minutes"] or 0),
                    at_time=str(row["at_time"] or ""),
                    now=current,
                )
                conn.execute(
                    "UPDATE schedules SET last_run_at = ?, next_run_at = ? WHERE schedule_id = ?",
                    (current.isoformat(timespec="seconds"), next_run.isoformat(timespec="seconds"), row["schedule_id"]),
                )
                conn.commit()
                job = queue.enqueue(
                    row["job_type"],
                    json.loads(row["payload_json"] or "{}"),
                    idempotency_key=f"sched:{row['schedule_id']}:{row['next_run_at']}",
                )
                fired.append(
                    {
                        "schedule_id": row["schedule_id"],
                        "name": row["name"],
                        "job_id": job["job_id"],
                        "scheduled_for": row["next_run_at"],
                        "next_run_at": next_run.isoformat(timespec="seconds"),
                    }
                )
        finally:
            conn.close()
        return fired


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="单机轻量调度")
    parser.add_argument("--db", required=True)
    parser.add_argument("--queue-db", default=None)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list")
    add = sub.add_parser("add")
    add.add_argument("--name", required=True)
    add.add_argument("--type", required=True, dest="job_type")
    add.add_argument("--payload", default="{}")
    add.add_argument("--trigger", choices=["daily", "interval"], default="daily")
    add.add_argument("--at", default="02:00")
    add.add_argument("--interval-minutes", type=int, default=0)
    add.add_argument("--disabled", action="store_true")
    tick = sub.add_parser("tick")
    tick.add_argument("--now", default=None)
    args = parser.parse_args(argv)
    store = ScheduleStore(args.db)
    if args.command == "list":
        for item in store.list():
            state = "enabled" if item["enabled"] else "disabled"
            print(f"{item['schedule_id']} {item['name']} {item['job_type']} {state} next={item['next_run_at']}")
        return 0
    if args.command == "add":
        item = store.add(
            name=args.name,
            job_type=args.job_type,
            payload=json.loads(args.payload),
            trigger_type=args.trigger,
            interval_minutes=args.interval_minutes,
            at_time=args.at,
            enabled=not args.disabled,
        )
        print(f"已创建 {item['schedule_id']}，下次运行 {item['next_run_at']}")
        return 0
    queue = JobQueue(args.queue_db or args.db.replace("schedules.db", "jobs.db"))
    now = datetime.fromisoformat(args.now) if args.now else None
    fired = store.tick(queue, now=now)
    print(f"触发 {len(fired)} 个调度" + (": " + ", ".join(item["name"] for item in fired) if fired else ""))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
