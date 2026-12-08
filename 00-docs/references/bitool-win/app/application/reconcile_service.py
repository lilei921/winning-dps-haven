"""P1-05 双读对账：只读索引 vs DeliveryCase 领域状态。

输出用于：
- 找出“索引里有、Case 没建”与“Case 有、索引已消失”的漂移；
- 找出“领域态已经前进，但 G0–G2 已失败”或“领域态仍 Blocked，但门禁已通过”的矛盾；
- P1 试点期间每日对账，差异清零后再切主。
"""

from __future__ import annotations

from pathlib import Path
from typing import Any

from app.application.readiness_service import ReadinessService
from app.domain.case import CaseState
from app.infra.case_store import CaseStore

ADVANCED_STATES = {
    CaseState.ASSETS_READY,
    CaseState.GENERATED,
    CaseState.VERIFIED,
    CaseState.DRILLDOWN_DONE,
    CaseState.DELIVERED,
}


class ReconcileService:
    def __init__(self, store: CaseStore, runtime_root: str | Path, *, config_path: str | Path | None = None):
        self.store = store
        self.runtime_root = Path(runtime_root)
        self.config_path = config_path

    def reconcile(self, env_key: str, *, evaluate_gates: bool = True, limit: int = 500) -> dict[str, Any]:
        read_cases = self.store.list_cases(env_key=env_key, limit=1000)
        delivery_cases = self.store.list_delivery_cases(env_key=env_key)
        read_ids = {row["case_id"] for row in read_cases}
        delivery_ids = {row["case_id"] for row in delivery_cases}

        missing_delivery = [
            {"case_id": row["case_id"], "canvas_dir": row["canvas_dir"], "state": row["state"]}
            for row in read_cases
            if row["case_id"] not in delivery_ids
        ]
        missing_index = [
            {
                "case_id": row["case_id"],
                "canvas_dir": row["canvas_dir"],
                "state": row["state"],
            }
            for row in delivery_cases
            if row["case_id"] not in read_ids
        ]

        conflicts: list[dict[str, Any]] = []
        if evaluate_gates:
            service = ReadinessService(self.store, self.runtime_root, config_path=self.config_path)
            for row in delivery_cases[: max(1, limit)]:
                case_id = row["case_id"]
                if case_id not in read_ids:
                    continue
                try:
                    readiness = service.evaluate(case_id)
                except Exception as exc:  # noqa: BLE001 - 对账要汇总单 Case 失败
                    conflicts.append({"case_id": case_id, "code": "READINESS_ERROR", "detail": str(exc)})
                    continue
                failing = [gate for gate in readiness["gates"] if gate["status"] == "fail"]
                state = CaseState.coerce(row["state"])
                if state in ADVANCED_STATES and failing:
                    conflicts.append(
                        {
                            "case_id": case_id,
                            "canvas_dir": row["canvas_dir"],
                            "code": "DOMAIN_AHEAD_OF_GATES",
                            "detail": f"领域态 {state.value}，但 {failing[0]['gate']} 失败：{failing[0]['blockers'][0].get('message', '') if failing[0]['blockers'] else ''}",
                        }
                    )
                if state == CaseState.BLOCKED and not failing:
                    conflicts.append(
                        {
                            "case_id": case_id,
                            "canvas_dir": row["canvas_dir"],
                            "code": "DOMAIN_BLOCKED_GATES_PASS",
                            "detail": "领域态 Blocked，但 G0–G2 当前全部通过；可重新计算就绪解除阻塞",
                        }
                    )

        return {
            "env_key": env_key,
            "index_cases": len(read_cases),
            "delivery_cases": len(delivery_cases),
            "missing_delivery": missing_delivery,
            "missing_index": missing_index,
            "conflicts": conflicts,
            "consistent": not missing_delivery and not missing_index and not conflicts,
        }
