"""DeliveryCase 应用服务（P1-02 骨架）。

职责：
- 在只读索引（cases）与领域状态（delivery_cases）之间建立 Case；
- 调用 ReadinessService 计算 G0–G2，并按状态机推进/阻塞；
- 每次流转写入 case_events，供 timeline 与审计使用。

P1 后续把 parse/generate/verify/drilldown 包成本服务的方法；当前先完成
“就绪 → 状态机 → 事件”的主干，避免一次改太多入口。
"""

from __future__ import annotations

import uuid
from datetime import datetime
from pathlib import Path
from typing import Any

from app.application.readiness_service import ReadinessService
from app.domain.case import (
    CaseState,
    DeliveryCase,
    Gate,
    GatePolicy,
    GateResult,
)
from app.infra.case_store import CaseStore

PASSING = {"pass", "waived"}

ACTION_TARGETS = {
    "generate": (CaseState.GENERATED, Gate.G3),
    "verify": (CaseState.VERIFIED, Gate.G4),
    "drilldown": (CaseState.DRILLDOWN_DONE, Gate.G5),
    "deliver": (CaseState.DELIVERED, Gate.G6),
}


def _now() -> str:
    return datetime.now().isoformat(timespec="seconds")


class CaseService:
    def __init__(self, store: CaseStore, runtime_root: str | Path, *, config_path: str | Path | None = None):
        self.store = store
        self.runtime_root = Path(runtime_root)
        self.config_path = config_path
        self._readiness = None

    def _readiness_service(self) -> ReadinessService:
        if self._readiness is None:
            self._readiness = ReadinessService(self.store, self.runtime_root, config_path=self.config_path)
        return self._readiness

    # ---- 查询/创建 ----

    def ensure(self, case_id: str) -> DeliveryCase:
        row = self.store.get_delivery_case(case_id)
        if row:
            return self._from_row(row)
        read_model = self.store.get_case(case_id)
        if not read_model:
            raise KeyError(case_id)
        case = DeliveryCase(
            case_id=case_id,
            env_key=str(read_model["env_key"]),
            system=str(read_model["system"]),
            canvas_dir=str(read_model["canvas_dir"]),
        )
        self._save(case)
        self._event(case, "created", None, case.state.value, None, "从只读索引创建 Case")
        return case

    def create(
        self,
        *,
        env_key: str,
        system: str,
        canvas_dir: str,
        batch_start: str = "",
        batch_end: str = "",
        owner: str = "",
    ) -> DeliveryCase:
        matches = [
            row
            for row in self.store.list_cases(env_key=env_key, system=system, query=canvas_dir, limit=1000)
            if row["canvas_dir"] == canvas_dir
        ]
        if not matches:
            raise KeyError(f"{env_key}/{system}/{canvas_dir}")
        read_model = matches[0]
        case = DeliveryCase(
            case_id=str(read_model["case_id"]),
            env_key=env_key,
            system=system,
            canvas_dir=canvas_dir,
            batch_start=batch_start,
            batch_end=batch_end,
            owner=owner,
        )
        self._save(case)
        self._event(case, "created", None, case.state.value, None, "创建交付 Case")
        return case

    def get(self, case_id: str) -> dict[str, Any]:
        case = self.ensure(case_id)
        read_model = self.store.get_case(case_id) or {}
        return {
            "case": case.to_dict(),
            "read_model": read_model,
            "events": self.timeline(case_id),
        }

    def list(self, *, env_key: str | None = None) -> list[dict[str, Any]]:
        return self.store.list_delivery_cases(env_key=env_key)

    def timeline(self, case_id: str, limit: int = 200) -> list[dict[str, Any]]:
        return self.store.list_case_events(case_id, limit=limit)

    # ---- 门禁推进 ----

    def apply_readiness(self, case_id: str) -> DeliveryCase:
        case = self.ensure(case_id)
        readiness = self._readiness_service().evaluate(case_id)
        results: dict[str, GateResult] = {}
        for gate in readiness["gates"]:
            blockers = tuple(gate.get("blockers") or ())
            results[str(gate["gate"])] = GateResult(
                gate=Gate(str(gate["gate"])),
                status=str(gate["status"]),
                blockers=blockers,
                checked_at=str(gate.get("checked_at") or ""),
            )

        # 从 Blocked/NeedsFix 恢复：只有阻塞门禁重新通过才继续
        if case.state in {CaseState.BLOCKED, CaseState.NEEDS_FIX}:
            blocked_gate = case.blocked_gate.value if case.blocked_gate else ""
            result = results.get(blocked_gate)
            if not result or not result.passed:
                return case
            previous = case.state
            case.resume(reason="阻塞门禁已通过")
            self._save(case)
            self._event(case, "resumed", previous.value, case.state.value, result, "阻塞门禁已通过")

        # 只在主链前段推进；G3+ 由生成/质控动作推进
        while True:
            target = case.next_state()
            if target not in {CaseState.ENV_READY, CaseState.PARSED, CaseState.ASSETS_READY}:
                break
            required = GatePolicy.required_gate(case.state, target)
            if required is None:
                break
            result = results.get(required.value)
            if result is None:
                break
            if not result.passed:
                first = result.blockers[0] if result.blockers else {}
                reason = first.get("message") or f"{required.value} 未通过（{result.status}）"
                case.block(reason, gate=required)
                self._save(case)
                self._event(case, "blocked", None, case.state.value, result, reason)
                break
            previous = case.state
            case.advance(target, gate_result=result, reason=f"{required.value} 通过")
            self._save(case)
            self._event(case, "transition", previous.value, case.state.value, result, f"{required.value} 通过")
        return case

    def advance(self, case_id: str, target: CaseState | str, *, gate_result: GateResult | None = None, reason: str = "") -> DeliveryCase:
        case = self.ensure(case_id)
        previous = case.state
        case.advance(target, gate_result=gate_result, reason=reason)
        self._save(case)
        self._event(case, "transition", previous.value, case.state.value, gate_result, reason)
        return case

    def mark_blocked(self, case_id: str, reason: str, *, gate: Gate | None = None) -> DeliveryCase:
        case = self.ensure(case_id)
        case.block(reason, gate=gate)
        self._save(case)
        self._event(case, "blocked", None, case.state.value, None, reason)
        return case

    def mark_needs_fix(self, case_id: str, reason: str) -> DeliveryCase:
        case = self.ensure(case_id)
        case.needs_fix(reason)
        self._save(case)
        self._event(case, "needs_fix", None, case.state.value, None, reason)
        return case

    def record_action(
        self,
        case_id: str,
        action: str,
        *,
        ok: bool = True,
        detail: str = "",
        run_id: str = "",
    ) -> DeliveryCase:
        """记录旧端点的动作结果，并在状态允许时推进/标记待修复。

        P1 先做“动作 → 事件 → 状态”的挂接；真正的 preflight/门禁校验在
        parse/generate/verify/drilldown 包装完成后再加强。
        """
        case = self.ensure(case_id)
        previous = case.state
        target_gate = ACTION_TARGETS.get(action)
        gate_result = None
        if ok and target_gate:
            target, gate = target_gate
            if case.can_advance(target):
                gate_result = GateResult(gate, "pass", (), _now())
                case.advance(target, gate_result=gate_result, reason=detail or f"{action} 完成")
            elif case.state == target:
                gate_result = GateResult(gate, "pass", (), _now())
        elif not ok:
            if case.state in {CaseState.GENERATED, CaseState.VERIFIED, CaseState.DRILLDOWN_DONE, CaseState.ASSETS_READY, CaseState.NEEDS_FIX}:
                case.needs_fix(detail or f"{action} 失败")
        self._save(case)
        event_type = f"action.{action}" if ok else f"action.{action}.failed"
        self._event(case, event_type, previous.value, case.state.value, gate_result, detail or f"{action} 完成", run_id)
        return case

    # ---- 持久化 ----

    def _save(self, case: DeliveryCase) -> None:
        self.store.upsert_delivery_case(
            {
                "case_id": case.case_id,
                "env_key": case.env_key,
                "system": case.system,
                "canvas_dir": case.canvas_dir,
                "batch_start": case.batch_start,
                "batch_end": case.batch_end,
                "state": case.state.value,
                "state_reason": case.state_reason,
                "owner": case.owner,
                "blocked_from": case.blocked_from.value if case.blocked_from else None,
                "blocked_gate": case.blocked_gate.value if case.blocked_gate else None,
                "revision": case.revision,
                "created_at": case.created_at,
                "updated_at": case.updated_at,
            }
        )

    @staticmethod
    def _from_row(row: dict[str, Any]) -> DeliveryCase:
        return DeliveryCase.from_dict(
            {
                "case_id": row["case_id"],
                "env_key": row["env_key"],
                "system": row["system"],
                "canvas_dir": row["canvas_dir"],
                "batch_start": row.get("batch_start") or "",
                "batch_end": row.get("batch_end") or "",
                "state": row["state"],
                "state_reason": row.get("state_reason") or "",
                "owner": row.get("owner") or "",
                "blocked_from": row.get("blocked_from"),
                "blocked_gate": row.get("blocked_gate"),
                "revision": row.get("revision") or 0,
                "created_at": row.get("created_at") or "",
                "updated_at": row.get("updated_at") or "",
            }
        )

    def _event(
        self,
        case: DeliveryCase,
        event_type: str,
        from_state: str | None,
        to_state: str,
        gate_result: GateResult | None,
        reason: str,
        run_id: str = "",
    ) -> None:
        self.store.append_case_event(
            {
                "event_id": f"evt-{uuid.uuid4().hex[:20]}",
                "case_id": case.case_id,
                "type": event_type,
                "from_state": from_state,
                "to_state": to_state,
                "gate": gate_result.gate.value if gate_result else None,
                "gate_status": gate_result.status if gate_result else None,
                "reason": reason,
                "run_id": run_id,
                "created_at": _now(),
            }
        )
