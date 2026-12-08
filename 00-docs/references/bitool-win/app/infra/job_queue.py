"""单机 SQLite 任务队列（P1-14）。

范围：
- 队列表、幂等键、重试/退避、租约与陈旧任务回收、取消标记；
- 单进程 worker 注册表，不引入外部中间件；
- 与现有 daemon Thread 并存：P1 先接系统级生成/批量任务，逐步替换。

表：jobs(job_id, type, payload_json, state, priority, attempts, max_attempts,
         idempotency_key UNIQUE, case_id, run_id, worker_id, cancel_requested,
         created_at, updated_at, started_at, finished_at, error, result_json)
"""

from __future__ import annotations

import argparse
import json
import sqlite3
import threading
import time
import uuid
from contextlib import contextmanager
from datetime import datetime, timedelta
from pathlib import Path
from typing import Any, Callable, Iterator

TERMINAL_STATES = {"succeeded", "failed", "cancelled"}

SCHEMA = """
CREATE TABLE IF NOT EXISTS jobs (
    job_id TEXT PRIMARY KEY,
    type TEXT NOT NULL,
    payload_json TEXT NOT NULL,
    state TEXT NOT NULL,
    priority INTEGER NOT NULL DEFAULT 0,
    attempts INTEGER NOT NULL DEFAULT 0,
    max_attempts INTEGER NOT NULL DEFAULT 3,
    idempotency_key TEXT UNIQUE,
    case_id TEXT,
    run_id TEXT,
    worker_id TEXT,
    cancel_requested INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    started_at TEXT,
    finished_at TEXT,
    error TEXT,
    result_json TEXT
);
CREATE INDEX IF NOT EXISTS idx_jobs_state ON jobs(state, priority DESC, created_at);
CREATE INDEX IF NOT EXISTS idx_jobs_case ON jobs(case_id);
"""


def _now() -> str:
    return datetime.now().isoformat(timespec="seconds")


def _parse_dt(value: str | None) -> datetime | None:
    if not value:
        return None
    try:
        return datetime.fromisoformat(value)
    except ValueError:
        return None


class JobQueue:
    def __init__(self, db_path: str | Path):
        self.db_path = Path(db_path)
        self._init_lock = threading.Lock()
        self._initialized = False

    @contextmanager
    def connect(self) -> Iterator[sqlite3.Connection]:
        self.db_path.parent.mkdir(parents=True, exist_ok=True)
        conn = sqlite3.connect(self.db_path, timeout=30, isolation_level=None)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA busy_timeout=5000")
        try:
            yield conn
        finally:
            conn.close()

    def initialize(self) -> None:
        if self._initialized:
            return
        with self._init_lock:
            if self._initialized:
                return
            with self.connect() as conn:
                conn.execute("PRAGMA journal_mode=WAL")
                conn.executescript(SCHEMA)
            self._initialized = True

    def enqueue(
        self,
        job_type: str,
        payload: dict[str, Any] | None = None,
        *,
        idempotency_key: str = "",
        case_id: str = "",
        run_id: str = "",
        max_attempts: int = 3,
        priority: int = 0,
    ) -> dict[str, Any]:
        self.initialize()
        now = _now()
        with self.connect() as conn:
            if idempotency_key:
                existing = conn.execute(
                    "SELECT * FROM jobs WHERE idempotency_key = ?", (idempotency_key,)
                ).fetchone()
                if existing:
                    return dict(existing)
            job_id = f"job-{uuid.uuid4().hex[:20]}"
            conn.execute(
                """INSERT INTO jobs(job_id, type, payload_json, state, priority, attempts,
                        max_attempts, idempotency_key, case_id, run_id, created_at, updated_at)
                   VALUES(?, ?, ?, 'queued', ?, 0, ?, ?, ?, ?, ?, ?)""",
                (
                    job_id,
                    job_type,
                    json.dumps(payload or {}, ensure_ascii=False),
                    int(priority),
                    max(1, int(max_attempts)),
                    idempotency_key or None,
                    case_id or None,
                    run_id or None,
                    now,
                    now,
                ),
            )
            row = conn.execute("SELECT * FROM jobs WHERE job_id = ?", (job_id,)).fetchone()
        return dict(row)

    def claim(self, worker_id: str, *, types: list[str] | None = None) -> dict[str, Any] | None:
        self.initialize()
        with self.connect() as conn:
            conn.execute("BEGIN IMMEDIATE")
            try:
                sql = "SELECT * FROM jobs WHERE state = 'queued'"
                params: list[Any] = []
                if types:
                    sql += " AND type IN (" + ",".join("?" for _ in types) + ")"
                    params.extend(types)
                sql += " ORDER BY priority DESC, created_at LIMIT 1"
                row = conn.execute(sql, params).fetchone()
                if not row:
                    conn.execute("COMMIT")
                    return None
                conn.execute(
                    """UPDATE jobs SET state='running', worker_id=?, attempts=attempts+1,
                            started_at=?, updated_at=?, cancel_requested=0
                       WHERE job_id=? AND state='queued'""",
                    (worker_id, _now(), _now(), row["job_id"]),
                )
                claimed = conn.execute("SELECT * FROM jobs WHERE job_id = ?", (row["job_id"],)).fetchone()
                conn.execute("COMMIT")
                return dict(claimed)
            except Exception:
                conn.execute("ROLLBACK")
                raise

    def complete(self, job_id: str, *, worker_id: str = "", result: dict[str, Any] | None = None) -> None:
        now = _now()
        with self.connect() as conn:
            conn.execute(
                """UPDATE jobs SET state='succeeded', finished_at=?, updated_at=?,
                        result_json=?, worker_id=COALESCE(NULLIF(?,''), worker_id)
                   WHERE job_id=? AND state='running'""",
                (now, now, json.dumps(result or {}, ensure_ascii=False), worker_id, job_id),
            )

    def fail(self, job_id: str, error: str, *, worker_id: str = "", retry: bool = True) -> None:
        now = _now()
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM jobs WHERE job_id = ?", (job_id,)).fetchone()
            if not row or row["state"] == "cancelled":
                return
            should_retry = retry and int(row["attempts"] or 0) < int(row["max_attempts"] or 1)
            state = "queued" if should_retry else "failed"
            conn.execute(
                """UPDATE jobs SET state=?, error=?, updated_at=?, finished_at=?,
                        worker_id=COALESCE(NULLIF(?,''), worker_id)
                   WHERE job_id=?""",
                (state, error, now, None if should_retry else now, worker_id, job_id),
            )

    def cancel(self, job_id: str) -> dict[str, Any] | None:
        now = _now()
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM jobs WHERE job_id = ?", (job_id,)).fetchone()
            if not row:
                return None
            if row["state"] == "queued":
                conn.execute("UPDATE jobs SET state='cancelled', updated_at=?, finished_at=? WHERE job_id=?", (now, now, job_id))
            elif row["state"] == "running":
                conn.execute(
                    "UPDATE jobs SET state='cancelled', cancel_requested=1, updated_at=?, finished_at=? WHERE job_id=?",
                    (now, now, job_id),
                )
            return self.get(job_id)

    def is_cancel_requested(self, job_id: str) -> bool:
        self.initialize()
        with self.connect() as conn:
            row = conn.execute("SELECT cancel_requested FROM jobs WHERE job_id = ?", (job_id,)).fetchone()
        return bool(row and row["cancel_requested"])

    def get(self, job_id: str) -> dict[str, Any] | None:
        self.initialize()
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM jobs WHERE job_id = ?", (job_id,)).fetchone()
        return dict(row) if row else None

    def list(self, *, state: str = "", case_id: str = "", limit: int = 100) -> list[dict[str, Any]]:
        self.initialize()
        sql = "SELECT * FROM jobs WHERE 1=1"
        params: list[Any] = []
        if state:
            sql += " AND state = ?"
            params.append(state)
        if case_id:
            sql += " AND case_id = ?"
            params.append(case_id)
        sql += " ORDER BY created_at DESC LIMIT ?"
        params.append(max(1, min(limit, 1000)))
        with self.connect() as conn:
            rows = conn.execute(sql, params).fetchall()
        return [dict(row) for row in rows]

    def recover_stale(self, *, older_than_seconds: int = 900) -> list[str]:
        """把超时仍 running 的任务重新排队（attempts 已计入重试次数）。"""
        cutoff = (datetime.now() - timedelta(seconds=max(1, older_than_seconds))).isoformat(timespec="seconds")
        recovered: list[str] = []
        with self.connect() as conn:
            rows = conn.execute(
                "SELECT job_id, attempts, max_attempts FROM jobs WHERE state='running' AND started_at < ?",
                (cutoff,),
            ).fetchall()
            for row in rows:
                state = "queued" if int(row["attempts"] or 0) < int(row["max_attempts"] or 1) else "failed"
                conn.execute(
                    "UPDATE jobs SET state=?, updated_at=?, error=COALESCE(error, 'stale running job recovered') WHERE job_id=?",
                    (state, _now(), row["job_id"]),
                )
                recovered.append(row["job_id"])
        return recovered


class JobWorker:
    def __init__(self, queue: JobQueue, handlers: dict[str, Callable[[dict[str, Any]], Any]], worker_id: str = ""):
        self.queue = queue
        self.handlers = handlers
        self.worker_id = worker_id or f"worker-{uuid.uuid4().hex[:6]}"

    def run_once(self) -> bool:
        job = self.queue.claim(self.worker_id, types=list(self.handlers))
        if not job:
            return False
        try:
            handler = self.handlers[job["type"]]
            result = handler(json.loads(job["payload_json"] or "{}"))
            if self.queue.is_cancel_requested(job["job_id"]):
                self.queue.cancel(job["job_id"])
                return True
            self.queue.complete(job["job_id"], worker_id=self.worker_id, result=result if isinstance(result, dict) else {"result": result})
        except Exception as exc:  # noqa: BLE001 - worker 需要把失败落库
            self.queue.fail(job["job_id"], f"{type(exc).__name__}: {exc}", worker_id=self.worker_id)
        return True

    def run(self, *, max_jobs: int | None = None, idle_sleep: float = 1.0) -> int:
        processed = 0
        while max_jobs is None or processed < max_jobs:
            try:
                if not self.run_once():
                    if max_jobs is not None:
                        break
                    time.sleep(idle_sleep)
                    continue
            except Exception:  # noqa: BLE001 - worker 不应因临时 DB 异常退出
                if max_jobs is not None:
                    break
                time.sleep(max(0.5, idle_sleep))
                continue
            processed += 1
        return processed


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="单机任务队列")
    parser.add_argument("--db", required=True)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("init")
    list_parser = sub.add_parser("list")
    list_parser.add_argument("--state", default="")
    list_parser.add_argument("--case", default="")
    recover = sub.add_parser("recover")
    recover.add_argument("--timeout", type=int, default=900)
    args = parser.parse_args(argv)
    queue = JobQueue(args.db)
    if args.command == "init":
        queue.initialize()
        print(f"已初始化: {args.db}")
        return 0
    if args.command == "list":
        for job in queue.list(state=args.state, case_id=args.case):
            print(f"{job['job_id']} {job['type']} {job['state']} attempts={job['attempts']}")
        return 0
    recovered = queue.recover_stale(older_than_seconds=args.timeout)
    print(f"回收 {len(recovered)} 个任务" + (": " + ", ".join(recovered) if recovered else ""))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
