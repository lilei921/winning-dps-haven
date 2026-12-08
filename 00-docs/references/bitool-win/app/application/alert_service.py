"""P2 告警：队列积压/失败、未关闭高风险 Issue、调度过期。

只做“本机可读的告警列表”，不接外部通知渠道；前端/运维可通过 /api/alerts 消费。
"""

from __future__ import annotations

from datetime import datetime, timedelta
from pathlib import Path
from typing import Any

from app.infra.case_store import CaseStore
from app.infra.job_queue import JobQueue
from app.infra.scheduler import ScheduleStore


class AlertService:
    def __init__(
        self,
        store: CaseStore,
        queue: JobQueue,
        schedules: ScheduleStore | None = None,
        *,
        queue_backlog_threshold: int = 20,
        schedule_overdue_minutes: int = 10,
    ):
        self.store = store
        self.queue = queue
        self.schedules = schedules
        self.queue_backlog_threshold = max(1, int(queue_backlog_threshold))
        self.schedule_overdue_minutes = max(1, int(schedule_overdue_minutes))

    def list(self, *, env_key: str = "") -> dict[str, Any]:
        alerts: list[dict[str, Any]] = []
        if self.queue.db_path.is_file():
            queued = self.queue.list(state="queued", limit=1000)
            running = self.queue.list(state="running", limit=1000)
            failed = self.queue.list(state="failed", limit=1000)
            if len(queued) >= self.queue_backlog_threshold:
                alerts.append(
                    _alert(
                        "QUEUE_BACKLOG",
                        "warning",
                        f"队列积压 {len(queued)} 个任务",
                        "检查 worker 是否运行、任务是否卡住",
                        [item["job_id"] for item in queued[:10]],
                    )
                )
            if failed:
                alerts.append(
                    _alert(
                        "QUEUE_FAILED",
                        "error",
                        f"{len(failed)} 个任务失败",
                        "查看 /api/jobs?state=failed 与 run.log",
                        [item["job_id"] for item in failed[:10]],
                    )
                )
            if running and not queued and len(running) > 2:
                alerts.append(
                    _alert(
                        "QUEUE_STUCK",
                        "warning",
                        f"{len(running)} 个任务同时运行，可能超过并发上限",
                        "检查 worker 并发与租约",
                        [item["job_id"] for item in running[:10]],
                    )
                )

        try:
            issues = self.store.list_issues(env_key=env_key or None, status=None)
        except Exception:
            issues = []
        blocking = [
            issue
            for issue in issues
            if issue.get("status") in {"open", "acknowledged"} and issue.get("severity") in {"blocker", "high"}
        ]
        blockers = [issue for issue in blocking if issue.get("severity") == "blocker"]
        if blockers:
            alerts.append(
                _alert(
                    "CASE_BLOCKERS",
                    "error",
                    f"{len(blockers)} 个 blocker Issue 未关闭",
                    "在 Case 抽屉或 /api/issues 中处理",
                    [issue["issue_id"] for issue in blockers[:10]],
                )
            )
        high = [issue for issue in blocking if issue.get("severity") == "high"]
        if high:
            alerts.append(
                _alert(
                    "CASE_HIGH_ISSUES",
                    "warning",
                    f"{len(high)} 个 high Issue 未关闭",
                    "处理 Issue 或走例外审批",
                    [issue["issue_id"] for issue in high[:10]],
                )
            )

        if self.schedules:
            schedules = self.schedules.list()
            cutoff = (datetime.now() - timedelta(minutes=self.schedule_overdue_minutes)).isoformat(timespec="seconds")
            overdue = [item for item in schedules if item["enabled"] and item["next_run_at"] < cutoff]
            if overdue:
                alerts.append(
                    _alert(
                        "SCHEDULE_OVERDUE",
                        "warning",
                        f"{len(overdue)} 个调度已过期未触发",
                        "调用 POST /api/schedules/tick 或检查 daemon",
                        [item["schedule_id"] for item in overdue[:10]],
                    )
                )

        return {
            "alerts": alerts,
            "counts": {
                "error": sum(1 for item in alerts if item["severity"] == "error"),
                "warning": sum(1 for item in alerts if item["severity"] == "warning"),
            },
            "checked_at": datetime.now().isoformat(timespec="seconds"),
        }


def _alert(code: str, severity: str, message: str, action: str, evidence: list[str]) -> dict[str, Any]:
    return {
        "code": code,
        "severity": severity,
        "message": message,
        "action": action,
        "evidence": evidence,
    }
