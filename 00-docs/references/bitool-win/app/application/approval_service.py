"""审批与 HMAC 签名（P1-09）。

密钥来源（按优先级）：
1. 环境变量 `METRICS_APPROVAL_KEY`（测试/本地）
2. 环境变量 `METRICS_APPROVAL_KEY_FILE` 指向的 0400/0600 文件
3. 无密钥：允许落审批记录，但 signature 为空、verify=False；G6 不得把未签名审批当作例外放行。

签名范围：case_id/target/decision/reviewer/checklist/sql_hash/file_hash/note 的规范化 JSON。
"""

from __future__ import annotations

import hashlib
import hmac
import json
import os
import uuid
from datetime import datetime
from pathlib import Path
from typing import Any

from app.infra.case_store import CaseStore

DECISIONS = {"approved", "rejected"}


class ApprovalServiceError(ValueError):
    pass


def load_approval_key() -> bytes:
    raw = os.environ.get("METRICS_APPROVAL_KEY", "")
    if raw:
        return raw.encode("utf-8")
    key_file = os.environ.get("METRICS_APPROVAL_KEY_FILE", "")
    if key_file:
        path = Path(key_file)
        if not path.is_file():
            raise ApprovalServiceError(f"审批密钥文件不存在: {path}")
        return path.read_bytes().rstrip(b"\r\n")
    return b""


class ApprovalService:
    def __init__(self, store: CaseStore, *, key: bytes | None = None):
        self.store = store
        self.key = load_approval_key() if key is None else key

    def create(
        self,
        case_id: str,
        *,
        target: str,
        decision: str,
        reviewer: str,
        checklist: list[str] | None = None,
        sql_hash: str = "",
        file_hash: str = "",
        note: str = "",
    ) -> dict[str, Any]:
        if not self.store.get_case(case_id):
            raise KeyError(case_id)
        if decision not in DECISIONS:
            raise ApprovalServiceError(f"不支持的审批结论: {decision}")
        if not str(reviewer or "").strip():
            raise ApprovalServiceError("reviewer 不能为空")
        payload = {
            "case_id": case_id,
            "target": str(target or ""),
            "decision": decision,
            "reviewer": str(reviewer).strip(),
            "checklist": [str(item) for item in (checklist or [])],
            "sql_hash": str(sql_hash or ""),
            "file_hash": str(file_hash or ""),
            "note": str(note or ""),
        }
        signature = self._sign(payload)
        data = {
            "approval_id": f"appr-{uuid.uuid4().hex[:20]}",
            **payload,
            "checklist_json": json.dumps(payload["checklist"], ensure_ascii=False),
            "signature": signature,
            "created_at": datetime.now().isoformat(timespec="seconds"),
        }
        data.pop("checklist")
        self.store.add_approval(data)
        return self._public(data)

    def get(self, approval_id: str) -> dict[str, Any] | None:
        row = self.store.get_approval(approval_id)
        return self._public(row) if row else None

    def list(self, case_id: str) -> list[dict[str, Any]]:
        return [self._public(row) for row in self.store.list_approvals(case_id)]

    def verify(self, approval_id: str) -> bool:
        row = self.store.get_approval(approval_id)
        if not row:
            raise KeyError(approval_id)
        return self._verify_row(row)

    def summary(self, case_id: str) -> dict[str, Any]:
        rows = self.store.list_approvals(case_id)
        approved = [row for row in rows if row["decision"] == "approved"]
        rejected = [row for row in rows if row["decision"] == "rejected"]
        return {
            "total": len(rows),
            "approved": len(approved),
            "rejected": len(rejected),
            "all_signed": all(self._verify_row(row) for row in rows) if rows else False,
            "unsigned": [row["approval_id"] for row in rows if not self._verify_row(row)],
        }

    def _sign(self, payload: dict[str, Any]) -> str:
        if not self.key:
            return ""
        return hmac.new(self.key, self._canonical(payload), hashlib.sha256).hexdigest()

    @staticmethod
    def _canonical(payload: dict[str, Any]) -> bytes:
        fields = {
            key: payload.get(key)
            for key in ("case_id", "target", "decision", "reviewer", "checklist", "sql_hash", "file_hash", "note")
        }
        return json.dumps(fields, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode("utf-8")

    def _verify_row(self, row: dict[str, Any]) -> bool:
        if not self.key or not row.get("signature"):
            return False
        try:
            checklist = json.loads(row.get("checklist_json") or "[]")
        except ValueError:
            return False
        payload = {
            "case_id": row["case_id"],
            "target": row.get("target") or "",
            "decision": row.get("decision") or "",
            "reviewer": row.get("reviewer") or "",
            "checklist": checklist,
            "sql_hash": row.get("sql_hash") or "",
            "file_hash": row.get("file_hash") or "",
            "note": row.get("note") or "",
        }
        expected = hmac.new(self.key, self._canonical(payload), hashlib.sha256).hexdigest()
        return hmac.compare_digest(str(row.get("signature") or ""), expected)

    def _public(self, row: dict[str, Any]) -> dict[str, Any]:
        item = dict(row)
        try:
            item["checklist"] = json.loads(item.pop("checklist_json", "[]") or "[]")
        except ValueError:
            item["checklist"] = []
        item["signature_valid"] = self._verify_row(row)
        return item
