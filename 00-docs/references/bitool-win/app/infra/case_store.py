"""Case Store：P0 只读索引库（SQLite）。

设计边界（见《重构方案》5.2 / P0-04）：
- 只存索引与读模型，不存业务真相；文件仍是权威交付物。
- 可随时删除并从文件重建（`CaseFileIndexer.rebuild()`）。
- 表结构按 P0 需要精简，P1 再扩展 Issue/Evidence/Approval 的完整生命周期。
"""

from __future__ import annotations

import sqlite3
from contextlib import contextmanager
from pathlib import Path
from typing import Any, Iterable, Iterator

SCHEMA_VERSION = 7

SCHEMA_SQL = """
CREATE TABLE IF NOT EXISTS schema_meta (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS cases (
    case_id TEXT PRIMARY KEY,
    env_key TEXT NOT NULL,
    env_name TEXT,
    system TEXT NOT NULL,
    canvas_dir TEXT NOT NULL,
    report_id TEXT,
    menu_title TEXT,
    state TEXT NOT NULL,
    state_reason TEXT,
    indicator_count INTEGER NOT NULL DEFAULT 0,
    generated_layers INTEGER NOT NULL DEFAULT 0,
    total_layers INTEGER NOT NULL DEFAULT 0,
    indexed_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_cases_env_system ON cases(env_key, system);
CREATE INDEX IF NOT EXISTS idx_cases_state ON cases(state);

CREATE TABLE IF NOT EXISTS case_targets (
    case_id TEXT NOT NULL REFERENCES cases(case_id) ON DELETE CASCADE,
    indicator_code TEXT NOT NULL,
    indicator_name TEXT,
    layer TEXT NOT NULL,
    status TEXT NOT NULL,
    error TEXT,
    sql_sha256 TEXT,
    PRIMARY KEY (case_id, indicator_code, layer)
);
CREATE INDEX IF NOT EXISTS idx_targets_code ON case_targets(indicator_code);

CREATE TABLE IF NOT EXISTS issues (
    issue_id TEXT PRIMARY KEY,
    case_id TEXT NOT NULL REFERENCES cases(case_id) ON DELETE CASCADE,
    env_key TEXT NOT NULL,
    indicator_code TEXT,
    layer TEXT,
    phase TEXT NOT NULL,
    cause_code TEXT NOT NULL,
    severity TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'open',
    detail TEXT,
    first_seen TEXT NOT NULL,
    last_seen TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_issues_case ON issues(case_id);
CREATE INDEX IF NOT EXISTS idx_issues_env_status ON issues(env_key, status);

CREATE TABLE IF NOT EXISTS approvals (
    approval_id TEXT PRIMARY KEY,
    case_id TEXT NOT NULL,
    target TEXT,
    decision TEXT NOT NULL,
    reviewer TEXT NOT NULL,
    checklist_json TEXT,
    sql_hash TEXT,
    file_hash TEXT,
    note TEXT,
    signature TEXT,
    created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_approvals_case ON approvals(case_id);

CREATE TABLE IF NOT EXISTS issue_lifecycle (
    issue_id TEXT PRIMARY KEY,
    status TEXT NOT NULL,
    owner TEXT,
    resolution TEXT,
    updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS issue_evidence (
    evidence_id TEXT PRIMARY KEY,
    issue_id TEXT NOT NULL,
    kind TEXT NOT NULL,
    ref TEXT,
    sha256 TEXT,
    note TEXT,
    created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_issue_evidence_issue ON issue_evidence(issue_id);

CREATE TABLE IF NOT EXISTS runs (
    env_key TEXT NOT NULL,
    run_id TEXT NOT NULL,
    case_id TEXT,
    label TEXT,
    status TEXT,
    percent INTEGER,
    current_step TEXT,
    created_at TEXT,
    updated_at TEXT,
    path TEXT,
    PRIMARY KEY (env_key, run_id)
);
CREATE INDEX IF NOT EXISTS idx_runs_env ON runs(env_key);
CREATE INDEX IF NOT EXISTS idx_runs_case ON runs(case_id);

CREATE TABLE IF NOT EXISTS drilldowns (
    entry_id TEXT PRIMARY KEY,
    env_key TEXT NOT NULL,
    case_id TEXT,
    system TEXT,
    canvas_dir TEXT,
    indicator_code TEXT,
    indicator_name TEXT,
    status TEXT,
    sql_sha256 TEXT,
    saved_at TEXT,
    path TEXT
);
CREATE INDEX IF NOT EXISTS idx_drilldowns_case ON drilldowns(case_id);
CREATE INDEX IF NOT EXISTS idx_drilldowns_env ON drilldowns(env_key);

CREATE TABLE IF NOT EXISTS artifacts (
    artifact_id TEXT PRIMARY KEY,
    env_key TEXT NOT NULL,
    case_id TEXT,
    run_id TEXT,
    path TEXT NOT NULL,
    kind TEXT NOT NULL,
    sha256 TEXT,
    size INTEGER,
    mtime TEXT
);
CREATE INDEX IF NOT EXISTS idx_artifacts_case ON artifacts(case_id);
CREATE INDEX IF NOT EXISTS idx_artifacts_env ON artifacts(env_key);

CREATE TABLE IF NOT EXISTS delivery_cases (
    case_id TEXT PRIMARY KEY,
    env_key TEXT NOT NULL,
    system TEXT NOT NULL,
    canvas_dir TEXT NOT NULL,
    batch_start TEXT,
    batch_end TEXT,
    state TEXT NOT NULL,
    state_reason TEXT,
    owner TEXT,
    blocked_from TEXT,
    blocked_gate TEXT,
    revision INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS case_events (
    event_id TEXT PRIMARY KEY,
    case_id TEXT NOT NULL,
    type TEXT NOT NULL,
    from_state TEXT,
    to_state TEXT,
    gate TEXT,
    gate_status TEXT,
    reason TEXT,
    run_id TEXT,
    created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_case_events_case ON case_events(case_id, created_at);
CREATE UNIQUE INDEX IF NOT EXISTS uq_case_events_run
    ON case_events(case_id, type, run_id)
    WHERE run_id IS NOT NULL AND run_id <> '';

CREATE TABLE IF NOT EXISTS readiness_checks (
    check_id TEXT PRIMARY KEY,
    case_id TEXT NOT NULL REFERENCES cases(case_id) ON DELETE CASCADE,
    gate TEXT NOT NULL,
    status TEXT NOT NULL,
    blockers_json TEXT,
    checked_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_readiness_case ON readiness_checks(case_id);

CREATE TABLE IF NOT EXISTS events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    env_key TEXT,
    case_id TEXT,
    type TEXT NOT NULL,
    payload_json TEXT,
    created_at TEXT NOT NULL
);
"""


class CaseStore:
    """SQLite 读写封装；所有方法都接受可选的连接以复用事务。"""

    def __init__(self, db_path: str | Path):
        self.db_path = Path(db_path)

    @contextmanager
    def connect(self) -> Iterator[sqlite3.Connection]:
        self.db_path.parent.mkdir(parents=True, exist_ok=True)
        conn = sqlite3.connect(self.db_path, timeout=30)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA journal_mode=WAL")
        conn.execute("PRAGMA foreign_keys=ON")
        conn.execute("PRAGMA busy_timeout=5000")
        try:
            yield conn
            conn.commit()
        except Exception:
            conn.rollback()
            raise
        finally:
            conn.close()

    def initialize(self) -> None:
        with self.connect() as conn:
            conn.executescript(SCHEMA_SQL)
            conn.execute(
                "INSERT INTO schema_meta(key, value) VALUES('schema_version', ?) "
                "ON CONFLICT(key) DO UPDATE SET value=excluded.value",
                (str(SCHEMA_VERSION),),
            )

    def schema_version(self) -> int:
        with self.connect() as conn:
            row = conn.execute("SELECT value FROM schema_meta WHERE key='schema_version'").fetchone()
        return int(row["value"]) if row else 0

    def replace_environment(
        self,
        env_key: str,
        cases: Iterable[dict[str, Any]],
        targets: Iterable[dict[str, Any]],
        issues: Iterable[dict[str, Any]],
        runs: Iterable[dict[str, Any]],
        drilldowns: Iterable[dict[str, Any]],
        artifacts: Iterable[dict[str, Any]],
    ) -> None:
        """整环境替换，保证幂等；在单事务内完成。"""
        with self.connect() as conn:
            conn.execute("DELETE FROM issues WHERE env_key = ?", (env_key,))
            conn.execute("DELETE FROM case_targets WHERE case_id IN (SELECT case_id FROM cases WHERE env_key = ?)", (env_key,))
            conn.execute("DELETE FROM cases WHERE env_key = ?", (env_key,))
            conn.execute("DELETE FROM runs WHERE env_key = ?", (env_key,))
            conn.execute("DELETE FROM drilldowns WHERE env_key = ?", (env_key,))
            conn.execute("DELETE FROM artifacts WHERE env_key = ?", (env_key,))
            conn.executemany(
                """INSERT INTO cases(case_id, env_key, env_name, system, canvas_dir, report_id,
                        menu_title, state, state_reason, indicator_count, generated_layers,
                        total_layers, indexed_at)
                   VALUES(:case_id, :env_key, :env_name, :system, :canvas_dir, :report_id,
                        :menu_title, :state, :state_reason, :indicator_count, :generated_layers,
                        :total_layers, :indexed_at)""",
                list(cases),
            )
            conn.executemany(
                """INSERT INTO case_targets(case_id, indicator_code, indicator_name, layer,
                        status, error, sql_sha256)
                   VALUES(:case_id, :indicator_code, :indicator_name, :layer, :status, :error, :sql_sha256)""",
                list(targets),
            )
            conn.executemany(
                """INSERT INTO issues(issue_id, case_id, env_key, indicator_code, layer, phase,
                        cause_code, severity, status, detail, first_seen, last_seen)
                   VALUES(:issue_id, :case_id, :env_key, :indicator_code, :layer, :phase,
                        :cause_code, :severity, :status, :detail, :first_seen, :last_seen)""",
                list(issues),
            )
            conn.executemany(
                """INSERT INTO runs(run_id, env_key, case_id, label, status, percent,
                        current_step, created_at, updated_at, path)
                   VALUES(:run_id, :env_key, :case_id, :label, :status, :percent,
                        :current_step, :created_at, :updated_at, :path)""",
                list(runs),
            )
            conn.executemany(
                """INSERT INTO drilldowns(entry_id, env_key, case_id, system, canvas_dir,
                        indicator_code, indicator_name, status, sql_sha256, saved_at, path)
                   VALUES(:entry_id, :env_key, :case_id, :system, :canvas_dir,
                        :indicator_code, :indicator_name, :status, :sql_sha256, :saved_at, :path)""",
                list(drilldowns),
            )
            conn.executemany(
                """INSERT INTO artifacts(artifact_id, env_key, case_id, run_id, path, kind,
                        sha256, size, mtime)
                   VALUES(:artifact_id, :env_key, :case_id, :run_id, :path, :kind,
                        :sha256, :size, :mtime)""",
                list(artifacts),
            )
            conn.execute(
                "INSERT INTO events(env_key, case_id, type, payload_json, created_at) "
                "VALUES(?, NULL, 'index.rebuild', ?, datetime('now'))",
                (env_key, None),
            )

    def delete_environment(self, env_key: str) -> None:
        self.replace_environment(env_key, [], [], [], [], [], [])

    # ---- 读模型 API ----

    def list_cases(
        self,
        *,
        env_key: str | None = None,
        system: str | None = None,
        state: str | None = None,
        query: str | None = None,
        limit: int = 200,
        offset: int = 0,
    ) -> list[dict[str, Any]]:
        sql = "SELECT * FROM cases WHERE 1=1"
        params: list[Any] = []
        if env_key:
            sql += " AND env_key = ?"
            params.append(env_key)
        if system:
            sql += " AND system = ?"
            params.append(system)
        if state:
            sql += " AND state = ?"
            params.append(state)
        if query:
            sql += " AND (canvas_dir LIKE ? OR menu_title LIKE ? OR report_id LIKE ?)"
            like = f"%{query}%"
            params.extend([like, like, like])
        sql += " ORDER BY system, canvas_dir LIMIT ? OFFSET ?"
        params.extend([max(1, min(limit, 1000)), max(0, offset)])
        with self.connect() as conn:
            rows = conn.execute(sql, params).fetchall()
        return [dict(row) for row in rows]

    def get_case(self, case_id: str) -> dict[str, Any] | None:
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM cases WHERE case_id = ?", (case_id,)).fetchone()
        return dict(row) if row else None

    def case_targets(self, case_id: str) -> list[dict[str, Any]]:
        with self.connect() as conn:
            rows = conn.execute(
                "SELECT * FROM case_targets WHERE case_id = ? ORDER BY indicator_code, layer",
                (case_id,),
            ).fetchall()
        return [dict(row) for row in rows]

    def list_issues(
        self,
        *,
        case_id: str | None = None,
        env_key: str | None = None,
        status: str | None = None,
        limit: int = 1000,
    ) -> list[dict[str, Any]]:
        sql = (
            "SELECT i.*, COALESCE(l.status, i.status) AS effective_status, "
            "l.owner AS owner, l.resolution AS resolution, l.updated_at AS lifecycle_updated_at "
            "FROM issues i LEFT JOIN issue_lifecycle l ON l.issue_id = i.issue_id WHERE 1=1"
        )
        params: list[Any] = []
        if case_id:
            sql += " AND i.case_id = ?"
            params.append(case_id)
        if env_key:
            sql += " AND i.env_key = ?"
            params.append(env_key)
        if status:
            sql += " AND COALESCE(l.status, i.status) = ?"
            params.append(status)
        sql += " ORDER BY i.severity, i.cause_code, i.indicator_code LIMIT ?"
        params.append(max(1, min(limit, 5000)))
        with self.connect() as conn:
            rows = conn.execute(sql, params).fetchall()
        result = []
        for row in rows:
            item = dict(row)
            item["index_status"] = item.get("status")
            item["status"] = item.get("effective_status") or item.get("status")
            result.append(item)
        return result

    def upsert_issue(self, data: dict[str, Any]) -> None:
        with self.connect() as conn:
            conn.execute(
                """INSERT INTO issues(issue_id, case_id, env_key, indicator_code, layer, phase,
                        cause_code, severity, status, detail, first_seen, last_seen)
                   VALUES(:issue_id, :case_id, :env_key, :indicator_code, :layer, :phase,
                        :cause_code, :severity, :status, :detail, :first_seen, :last_seen)
                   ON CONFLICT(issue_id) DO UPDATE SET
                        status=excluded.status, severity=excluded.severity,
                        detail=excluded.detail, last_seen=excluded.last_seen""",
                data,
            )

    def get_issue(self, issue_id: str) -> dict[str, Any] | None:
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM issues WHERE issue_id = ?", (issue_id,)).fetchone()
        return dict(row) if row else None

    def get_issue_lifecycle(self, issue_id: str) -> dict[str, Any] | None:
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM issue_lifecycle WHERE issue_id = ?", (issue_id,)).fetchone()
        return dict(row) if row else None

    def upsert_issue_lifecycle(self, data: dict[str, Any]) -> None:
        with self.connect() as conn:
            conn.execute(
                """INSERT INTO issue_lifecycle(issue_id, status, owner, resolution, updated_at)
                   VALUES(:issue_id, :status, :owner, :resolution, :updated_at)
                   ON CONFLICT(issue_id) DO UPDATE SET
                        status=excluded.status, owner=excluded.owner,
                        resolution=excluded.resolution, updated_at=excluded.updated_at""",
                data,
            )

    def add_issue_evidence(self, data: dict[str, Any]) -> None:
        with self.connect() as conn:
            conn.execute(
                """INSERT INTO issue_evidence(evidence_id, issue_id, kind, ref, sha256, note, created_at)
                   VALUES(:evidence_id, :issue_id, :kind, :ref, :sha256, :note, :created_at)""",
                data,
            )

    def list_issue_evidence(self, issue_id: str) -> list[dict[str, Any]]:
        with self.connect() as conn:
            rows = conn.execute(
                "SELECT * FROM issue_evidence WHERE issue_id = ? ORDER BY created_at",
                (issue_id,),
            ).fetchall()
        return [dict(row) for row in rows]

    def list_runs(self, *, env_key: str | None = None, case_id: str | None = None, limit: int = 100) -> list[dict[str, Any]]:
        sql = "SELECT * FROM runs WHERE 1=1"
        params: list[Any] = []
        if env_key:
            sql += " AND env_key = ?"
            params.append(env_key)
        if case_id:
            sql += " AND case_id = ?"
            params.append(case_id)
        sql += " ORDER BY created_at DESC LIMIT ?"
        params.append(max(1, min(limit, 1000)))
        with self.connect() as conn:
            rows = conn.execute(sql, params).fetchall()
        return [dict(row) for row in rows]

    def list_drilldowns(self, *, case_id: str | None = None, env_key: str | None = None) -> list[dict[str, Any]]:
        sql = "SELECT * FROM drilldowns WHERE 1=1"
        params: list[Any] = []
        if case_id:
            sql += " AND case_id = ?"
            params.append(case_id)
        if env_key:
            sql += " AND env_key = ?"
            params.append(env_key)
        sql += " ORDER BY indicator_code"
        with self.connect() as conn:
            rows = conn.execute(sql, params).fetchall()
        return [dict(row) for row in rows]

    def list_artifacts(self, *, case_id: str | None = None, env_key: str | None = None) -> list[dict[str, Any]]:
        sql = "SELECT * FROM artifacts WHERE 1=1"
        params: list[Any] = []
        if case_id:
            sql += " AND case_id = ?"
            params.append(case_id)
        if env_key:
            sql += " AND env_key = ?"
            params.append(env_key)
        sql += " ORDER BY kind, path"
        with self.connect() as conn:
            rows = conn.execute(sql, params).fetchall()
        return [dict(row) for row in rows]

    def upsert_delivery_case(self, data: dict[str, Any]) -> None:
        with self.connect() as conn:
            conn.execute(
                """INSERT INTO delivery_cases(case_id, env_key, system, canvas_dir, batch_start,
                        batch_end, state, state_reason, owner, blocked_from, blocked_gate, revision,
                        created_at, updated_at)
                   VALUES(:case_id, :env_key, :system, :canvas_dir, :batch_start, :batch_end,
                        :state, :state_reason, :owner, :blocked_from, :blocked_gate, :revision,
                        :created_at, :updated_at)
                   ON CONFLICT(case_id) DO UPDATE SET
                        env_key=excluded.env_key, system=excluded.system,
                        canvas_dir=excluded.canvas_dir, batch_start=excluded.batch_start,
                        batch_end=excluded.batch_end, state=excluded.state,
                        state_reason=excluded.state_reason, owner=excluded.owner,
                        blocked_from=excluded.blocked_from, blocked_gate=excluded.blocked_gate,
                        revision=excluded.revision, updated_at=excluded.updated_at""",
                data,
            )

    def get_delivery_case(self, case_id: str) -> dict[str, Any] | None:
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM delivery_cases WHERE case_id = ?", (case_id,)).fetchone()
        return dict(row) if row else None

    def list_delivery_cases(self, *, env_key: str | None = None) -> list[dict[str, Any]]:
        sql = "SELECT * FROM delivery_cases WHERE 1=1"
        params: list[Any] = []
        if env_key:
            sql += " AND env_key = ?"
            params.append(env_key)
        sql += " ORDER BY updated_at DESC"
        with self.connect() as conn:
            rows = conn.execute(sql, params).fetchall()
        return [dict(row) for row in rows]

    def append_case_event(self, data: dict[str, Any]) -> bool:
        """写事件；同一 (case, type, run_id) 幂等，第二次返回 False。"""
        with self.connect() as conn:
            run_id = data.get("run_id") or ""
            if run_id:
                exists = conn.execute(
                    "SELECT 1 FROM case_events WHERE case_id = ? AND type = ? AND run_id = ?",
                    (data.get("case_id"), data.get("type"), run_id),
                ).fetchone()
                if exists:
                    return False
            conn.execute(
                """INSERT INTO case_events(event_id, case_id, type, from_state, to_state, gate,
                        gate_status, reason, run_id, created_at)
                   VALUES(:event_id, :case_id, :type, :from_state, :to_state, :gate,
                        :gate_status, :reason, :run_id, :created_at)""",
                data,
            )
        return True

    def list_case_events(self, case_id: str, limit: int = 200) -> list[dict[str, Any]]:
        with self.connect() as conn:
            rows = conn.execute(
                "SELECT * FROM case_events WHERE case_id = ? ORDER BY created_at DESC LIMIT ?",
                (case_id, max(1, min(limit, 1000))),
            ).fetchall()
        return [dict(row) for row in rows]

    def add_approval(self, data: dict[str, Any]) -> None:
        with self.connect() as conn:
            conn.execute(
                """INSERT INTO approvals(approval_id, case_id, target, decision, reviewer,
                        checklist_json, sql_hash, file_hash, note, signature, created_at)
                   VALUES(:approval_id, :case_id, :target, :decision, :reviewer,
                        :checklist_json, :sql_hash, :file_hash, :note, :signature, :created_at)""",
                data,
            )

    def get_approval(self, approval_id: str) -> dict[str, Any] | None:
        with self.connect() as conn:
            row = conn.execute("SELECT * FROM approvals WHERE approval_id = ?", (approval_id,)).fetchone()
        return dict(row) if row else None

    def list_approvals(self, case_id: str) -> list[dict[str, Any]]:
        with self.connect() as conn:
            rows = conn.execute(
                "SELECT * FROM approvals WHERE case_id = ? ORDER BY created_at DESC",
                (case_id,),
            ).fetchall()
        return [dict(row) for row in rows]

    def replace_readiness(self, case_id: str, checks: list[dict[str, Any]]) -> None:
        with self.connect() as conn:
            conn.execute("DELETE FROM readiness_checks WHERE case_id = ?", (case_id,))
            conn.executemany(
                """INSERT INTO readiness_checks(check_id, case_id, gate, status, blockers_json, checked_at)
                   VALUES(:check_id, :case_id, :gate, :status, :blockers_json, :checked_at)""",
                checks,
            )

    def list_readiness(self, case_id: str) -> list[dict[str, Any]]:
        with self.connect() as conn:
            rows = conn.execute(
                "SELECT * FROM readiness_checks WHERE case_id = ? ORDER BY gate",
                (case_id,),
            ).fetchall()
        return [dict(row) for row in rows]

    def summary(self, *, env_key: str | None = None) -> dict[str, Any]:
        where = " WHERE env_key = ?" if env_key else ""
        params: tuple[Any, ...] = (env_key,) if env_key else ()
        with self.connect() as conn:
            cases = conn.execute(f"SELECT COUNT(*) AS n FROM cases{where}", params).fetchone()["n"]
            issues = conn.execute(
                f"SELECT COUNT(*) AS n FROM issues{where} AND status = 'open'" if env_key else
                "SELECT COUNT(*) AS n FROM issues WHERE status = 'open'",
                params,
            ).fetchone()["n"]
            by_state = conn.execute(
                f"SELECT state, COUNT(*) AS n FROM cases{where} GROUP BY state ORDER BY n DESC",
                params,
            ).fetchall()
            by_cause = conn.execute(
                f"SELECT cause_code, COUNT(*) AS n FROM issues{where} AND status = 'open' GROUP BY cause_code ORDER BY n DESC" if env_key else
                "SELECT cause_code, COUNT(*) AS n FROM issues WHERE status = 'open' GROUP BY cause_code ORDER BY n DESC",
                params,
            ).fetchall()
        return {
            "cases": cases,
            "open_issues": issues,
            "by_state": {row["state"]: row["n"] for row in by_state},
            "by_cause": {row["cause_code"]: row["n"] for row in by_cause},
        }

    def environments(self) -> list[dict[str, Any]]:
        with self.connect() as conn:
            rows = conn.execute(
                "SELECT env_key, env_name, COUNT(*) AS cases, "
                "SUM(CASE WHEN state IN ('Blocked','NeedsFix') THEN 1 ELSE 0 END) AS need_fix "
                "FROM cases GROUP BY env_key, env_name ORDER BY env_key"
            ).fetchall()
        return [dict(row) for row in rows]
