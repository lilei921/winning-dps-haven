"""Issue 生命周期与证据（P1-06）。

只读索引负责发现 Issue；本服务负责人的处置状态（open/acknowledged/resolved/wont_fix）
与证据链（错误、SQL、source、run、file、note），写入独立的 issue_lifecycle /
issue_evidence 表，索引重建不会覆盖。
"""

from __future__ import annotations

import hashlib
import uuid
from datetime import datetime
from pathlib import Path
from typing import Any

from app.infra.case_store import CaseStore

ACTION_STATUS = {
    "acknowledge": "acknowledged",
    "resolve": "resolved",
    "reopen": "open",
    "wontfix": "wont_fix",
}

ALLOWED_TRANSITIONS = {
    "open": {"acknowledged", "resolved", "wont_fix"},
    "acknowledged": {"resolved", "open", "wont_fix"},
    "resolved": {"open"},
    "wont_fix": {"open"},
}

STATUS_LABELS = {
    "open": "待处理",
    "acknowledged": "已确认",
    "resolved": "已解决",
    "wont_fix": "不修复",
}

EVIDENCE_KINDS = {"error", "sql", "source", "run", "file", "note"}


class IssueServiceError(ValueError):
    pass


class InvalidIssueTransition(IssueServiceError):
    pass


class IssueService:
    def __init__(self, store: CaseStore):
        self.store = store

    def list(self, *, env_key: str | None = None, case_id: str | None = None, status: str | None = None, limit: int = 500) -> list[dict[str, Any]]:
        rows = self.store.list_issues(env_key=env_key, case_id=case_id, status=status, limit=limit)
        for row in rows:
            row["status_label"] = STATUS_LABELS.get(row["status"], row["status"])
            row["evidence_count"] = len(self.store.list_issue_evidence(row["issue_id"]))
        return rows

    def get(self, issue_id: str) -> dict[str, Any]:
        issue = self.store.get_issue(issue_id)
        if not issue:
            raise KeyError(issue_id)
        lifecycle = self.store.get_issue_lifecycle(issue_id) or {}
        status = lifecycle.get("status") or issue.get("status") or "open"
        return {
            "issue": {
                **issue,
                "status": status,
                "status_label": STATUS_LABELS.get(status, status),
                "owner": lifecycle.get("owner") or "",
                "resolution": lifecycle.get("resolution") or "",
                "lifecycle_updated_at": lifecycle.get("updated_at") or "",
            },
            "evidence": self.store.list_issue_evidence(issue_id),
        }

    def transition(self, issue_id: str, action: str, *, owner: str = "", note: str = "") -> dict[str, Any]:
        if action not in ACTION_STATUS:
            raise IssueServiceError(f"不支持的动作: {action}")
        issue = self.store.get_issue(issue_id)
        if not issue:
            raise KeyError(issue_id)
        lifecycle = self.store.get_issue_lifecycle(issue_id) or {}
        current = lifecycle.get("status") or issue.get("status") or "open"
        target = ACTION_STATUS[action]
        if target == current:
            return self.get(issue_id)["issue"]
        if target not in ALLOWED_TRANSITIONS.get(current, set()):
            raise InvalidIssueTransition(f"{current} 不能通过 {action} 流转到 {target}")
        if action in {"resolve", "wontfix"} and not str(note or "").strip():
            raise IssueServiceError("resolve/wontfix 需要填写说明")
        now = datetime.now().isoformat(timespec="seconds")
        self.store.upsert_issue_lifecycle(
            {
                "issue_id": issue_id,
                "status": target,
                "owner": owner or lifecycle.get("owner") or "",
                "resolution": note or (lifecycle.get("resolution") if action == "reopen" else ""),
                "updated_at": now,
            }
        )
        if note:
            self.add_evidence(issue_id, "note", ref="", note=f"{action}: {note}")
        return self.get(issue_id)["issue"]

    def add_evidence(self, issue_id: str, kind: str, *, ref: str = "", note: str = "") -> dict[str, Any]:
        if kind not in EVIDENCE_KINDS:
            raise IssueServiceError(f"不支持的证据类型: {kind}")
        if not self.store.get_issue(issue_id):
            raise KeyError(issue_id)
        sha256 = ""
        path = Path(ref) if ref else None
        if path and path.is_file():
            digest = hashlib.sha256()
            with path.open("rb") as handle:
                for chunk in iter(lambda: handle.read(1024 * 1024), b""):
                    digest.update(chunk)
            sha256 = digest.hexdigest()
        data = {
            "evidence_id": f"ev-{uuid.uuid4().hex[:20]}",
            "issue_id": issue_id,
            "kind": kind,
            "ref": ref,
            "sha256": sha256,
            "note": note,
            "created_at": datetime.now().isoformat(timespec="seconds"),
        }
        self.store.add_issue_evidence(data)
        return data

    def summary(self, *, env_key: str | None = None) -> dict[str, Any]:
        rows = self.store.list_issues(env_key=env_key, limit=5000)
        by_status: dict[str, int] = {}
        by_cause: dict[str, int] = {}
        by_severity: dict[str, int] = {}
        for row in rows:
            status = row.get("status") or "open"
            by_status[status] = by_status.get(status, 0) + 1
            if status in {"open", "acknowledged"}:
                by_cause[row["cause_code"]] = by_cause.get(row["cause_code"], 0) + 1
                by_severity[row["severity"]] = by_severity.get(row["severity"], 0) + 1
        return {"total": len(rows), "by_status": by_status, "unresolved_by_cause": by_cause, "unresolved_by_severity": by_severity}
