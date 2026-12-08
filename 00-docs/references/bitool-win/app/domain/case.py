"""DeliveryCase 聚合与状态机（P1-01）。

领域对象只表达“允许怎么流转、需要哪道门禁”，不依赖文件系统、数据库或 HTTP。
持久化与门禁计算分别在 `app/infra/case_store.py` 与 `app/application/*`。
"""

from __future__ import annotations

from dataclasses import dataclass, field, replace
from datetime import datetime
from enum import Enum
from typing import Any, Iterable


class CaseState(str, Enum):
    DRAFT = "Draft"
    ENV_READY = "EnvReady"
    PARSED = "Parsed"
    ASSETS_READY = "AssetsReady"
    GENERATED = "Generated"
    VERIFIED = "Verified"
    DRILLDOWN_DONE = "DrilldownDone"
    DELIVERED = "Delivered"
    BLOCKED = "Blocked"
    NEEDS_FIX = "NeedsFix"

    @classmethod
    def coerce(cls, value: "CaseState | str") -> "CaseState":
        if isinstance(value, cls):
            return value
        return cls(str(value))


class Gate(str, Enum):
    G0 = "G0"
    G1 = "G1"
    G2 = "G2"
    G3 = "G3"
    G4 = "G4"
    G5 = "G5"
    G6 = "G6"


GATE_LABELS = {
    Gate.G0: "环境就绪",
    Gate.G1: "解析就绪",
    Gate.G2: "资产就绪",
    Gate.G3: "生成就绪",
    Gate.G4: "质控完成",
    Gate.G5: "下钻完成",
    Gate.G6: "交付就绪",
}

STATE_LABELS = {
    CaseState.DRAFT: "草稿",
    CaseState.ENV_READY: "环境就绪",
    CaseState.PARSED: "已解析",
    CaseState.ASSETS_READY: "资产就绪",
    CaseState.GENERATED: "已生成",
    CaseState.VERIFIED: "已质控",
    CaseState.DRILLDOWN_DONE: "下钻完成",
    CaseState.DELIVERED: "已交付",
    CaseState.BLOCKED: "受阻",
    CaseState.NEEDS_FIX: "待修复",
}

# 主链顺序；Blocked/NeedsFix 不在其中，resume 时回到 blocked_from
MAIN_SEQUENCE: tuple[CaseState, ...] = (
    CaseState.DRAFT,
    CaseState.ENV_READY,
    CaseState.PARSED,
    CaseState.ASSETS_READY,
    CaseState.GENERATED,
    CaseState.VERIFIED,
    CaseState.DRILLDOWN_DONE,
    CaseState.DELIVERED,
)

PASSING_GATE_STATUSES = {"pass", "waived"}

TRANSITIONS: dict[CaseState, set[CaseState]] = {
    CaseState.DRAFT: {CaseState.ENV_READY},
    CaseState.ENV_READY: {CaseState.PARSED},
    CaseState.PARSED: {CaseState.ASSETS_READY},
    CaseState.ASSETS_READY: {CaseState.GENERATED},
    CaseState.GENERATED: {CaseState.VERIFIED},
    # G5 可选：Verified 可直接 Delivered，也可先进 DrilldownDone
    CaseState.VERIFIED: {CaseState.DRILLDOWN_DONE, CaseState.DELIVERED},
    CaseState.DRILLDOWN_DONE: {CaseState.DELIVERED},
    CaseState.DELIVERED: set(),
    # Blocked/NeedsFix 的恢复目标由 resume 校验
    CaseState.BLOCKED: set(MAIN_SEQUENCE[:-1]),
    CaseState.NEEDS_FIX: {CaseState.ASSETS_READY, CaseState.GENERATED, CaseState.VERIFIED, CaseState.DRILLDOWN_DONE},
}

TRANSITION_GATE: dict[tuple[CaseState, CaseState], Gate] = {
    (CaseState.DRAFT, CaseState.ENV_READY): Gate.G0,
    (CaseState.ENV_READY, CaseState.PARSED): Gate.G1,
    (CaseState.PARSED, CaseState.ASSETS_READY): Gate.G2,
    (CaseState.ASSETS_READY, CaseState.GENERATED): Gate.G3,
    (CaseState.GENERATED, CaseState.VERIFIED): Gate.G4,
    (CaseState.VERIFIED, CaseState.DRILLDOWN_DONE): Gate.G5,
    (CaseState.VERIFIED, CaseState.DELIVERED): Gate.G6,
    (CaseState.DRILLDOWN_DONE, CaseState.DELIVERED): Gate.G6,
}


class CaseTransitionError(ValueError):
    """Case 状态流转非法。"""


class InvalidCaseTransition(CaseTransitionError):
    pass


class GateNotSatisfied(CaseTransitionError):
    def __init__(self, gate: Gate, status: str, blockers: Iterable[dict[str, Any]] = ()):
        self.gate = gate
        self.status = status
        self.blockers = list(blockers)
        super().__init__(f"{gate.value} 未通过（status={status}）")


@dataclass(frozen=True)
class GateResult:
    gate: Gate
    status: str  # pass / fail / unknown / waived
    blockers: tuple[dict[str, Any], ...] = ()
    checked_at: str = ""

    @property
    def passed(self) -> bool:
        return self.status in PASSING_GATE_STATUSES

    def to_dict(self) -> dict[str, Any]:
        return {
            "gate": self.gate.value,
            "status": self.status,
            "blockers": list(self.blockers),
            "checked_at": self.checked_at,
        }

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> "GateResult":
        return cls(
            gate=Gate(str(data.get("gate") or "")),
            status=str(data.get("status") or "unknown"),
            blockers=tuple(data.get("blockers") or ()),
            checked_at=str(data.get("checked_at") or ""),
        )


class GatePolicy:
    @staticmethod
    def required_gate(source: CaseState, target: CaseState) -> Gate | None:
        return TRANSITION_GATE.get((source, target))

    @classmethod
    def check(cls, source: CaseState, target: CaseState, result: GateResult | None) -> None:
        required = cls.required_gate(source, target)
        if required is None:
            return
        if result is None:
            raise GateNotSatisfied(required, "missing")
        if result.gate != required:
            raise InvalidCaseTransition(f"门禁不匹配：需要 {required.value}，收到 {result.gate.value}")
        if not result.passed:
            raise GateNotSatisfied(required, result.status, result.blockers)

    @staticmethod
    def allowed_transitions(state: CaseState) -> set[CaseState]:
        return set(TRANSITIONS.get(state, set()))


@dataclass
class DeliveryCase:
    case_id: str
    env_key: str
    system: str
    canvas_dir: str
    batch_start: str = ""
    batch_end: str = ""
    state: CaseState = CaseState.DRAFT
    state_reason: str = ""
    owner: str = ""
    blocked_from: CaseState | None = None
    blocked_gate: Gate | None = None
    revision: int = 0
    created_at: str = field(default_factory=lambda: datetime.now().isoformat(timespec="seconds"))
    updated_at: str = field(default_factory=lambda: datetime.now().isoformat(timespec="seconds"))
    history: list[dict[str, Any]] = field(default_factory=list)

    # ---- 查询 ----

    def can_advance(self, target: CaseState | str) -> bool:
        target = CaseState.coerce(target)
        return target in GatePolicy.allowed_transitions(self.state)

    def next_state(self) -> CaseState | None:
        index = MAIN_SEQUENCE.index(self.state) if self.state in MAIN_SEQUENCE else -1
        if index < 0 or index + 1 >= len(MAIN_SEQUENCE):
            return None
        return MAIN_SEQUENCE[index + 1]

    # ---- 流转 ----

    def advance(
        self,
        target: CaseState | str,
        *,
        gate_result: GateResult | None = None,
        reason: str = "",
    ) -> "DeliveryCase":
        target = CaseState.coerce(target)
        if target == self.state:
            return self
        if target not in GatePolicy.allowed_transitions(self.state):
            raise InvalidCaseTransition(f"{self.state.value} 不允许直接流转到 {target.value}")
        GatePolicy.check(self.state, target, gate_result)
        self._record("transition", target, reason, gate_result)
        previous = self.state
        self.state = target
        self.state_reason = reason
        self.blocked_from = None
        self.blocked_gate = None
        self.revision += 1
        self.updated_at = datetime.now().isoformat(timespec="seconds")
        return self

    def block(self, reason: str, *, gate: Gate | None = None) -> "DeliveryCase":
        if self.state == CaseState.DELIVERED:
            raise InvalidCaseTransition("已交付的 Case 不能直接阻塞")
        if self.state not in {CaseState.BLOCKED, CaseState.NEEDS_FIX}:
            self.blocked_from = self.state
        self.blocked_gate = gate or self.blocked_gate
        self._record("blocked", CaseState.BLOCKED, reason, None, gate)
        self.state = CaseState.BLOCKED
        self.state_reason = reason
        self.revision += 1
        self.updated_at = datetime.now().isoformat(timespec="seconds")
        return self

    def needs_fix(self, reason: str) -> "DeliveryCase":
        if self.state in {CaseState.DRAFT, CaseState.DELIVERED, CaseState.BLOCKED}:
            raise InvalidCaseTransition(f"{self.state.value} 不能进入 NeedsFix")
        if self.state != CaseState.NEEDS_FIX:
            self.blocked_from = self.state
        self._record("needs_fix", CaseState.NEEDS_FIX, reason, None)
        self.state = CaseState.NEEDS_FIX
        self.state_reason = reason
        self.revision += 1
        self.updated_at = datetime.now().isoformat(timespec="seconds")
        return self

    def resume(self, target: CaseState | str | None = None, *, reason: str = "") -> "DeliveryCase":
        if self.state not in {CaseState.BLOCKED, CaseState.NEEDS_FIX}:
            raise InvalidCaseTransition(f"{self.state.value} 不在 Blocked/NeedsFix，无法恢复")
        destination = CaseState.coerce(target) if target else (self.blocked_from or CaseState.DRAFT)
        if destination not in GatePolicy.allowed_transitions(self.state):
            raise InvalidCaseTransition(f"{self.state.value} 不能恢复到 {destination.value}")
        self._record("resumed", destination, reason, None, self.blocked_gate)
        self.state = destination
        self.state_reason = reason
        self.blocked_from = None
        self.blocked_gate = None
        self.revision += 1
        self.updated_at = datetime.now().isoformat(timespec="seconds")
        return self

    # ---- 序列化 ----

    def to_dict(self) -> dict[str, Any]:
        return {
            "case_id": self.case_id,
            "env_key": self.env_key,
            "system": self.system,
            "canvas_dir": self.canvas_dir,
            "batch_start": self.batch_start,
            "batch_end": self.batch_end,
            "state": self.state.value,
            "state_label": STATE_LABELS[self.state],
            "state_reason": self.state_reason,
            "owner": self.owner,
            "blocked_from": self.blocked_from.value if self.blocked_from else None,
            "blocked_gate": self.blocked_gate.value if self.blocked_gate else None,
            "revision": self.revision,
            "created_at": self.created_at,
            "updated_at": self.updated_at,
            "history": list(self.history),
        }

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> "DeliveryCase":
        blocked_from = data.get("blocked_from")
        blocked_gate = data.get("blocked_gate")
        return cls(
            case_id=str(data["case_id"]),
            env_key=str(data.get("env_key") or ""),
            system=str(data.get("system") or ""),
            canvas_dir=str(data.get("canvas_dir") or ""),
            batch_start=str(data.get("batch_start") or ""),
            batch_end=str(data.get("batch_end") or ""),
            state=CaseState.coerce(data.get("state") or CaseState.DRAFT),
            state_reason=str(data.get("state_reason") or ""),
            owner=str(data.get("owner") or ""),
            blocked_from=CaseState.coerce(blocked_from) if blocked_from else None,
            blocked_gate=Gate(blocked_gate) if blocked_gate else None,
            revision=int(data.get("revision") or 0),
            created_at=str(data.get("created_at") or ""),
            updated_at=str(data.get("updated_at") or ""),
            history=list(data.get("history") or []),
        )

    def _record(
        self,
        event_type: str,
        target: CaseState,
        reason: str,
        gate_result: GateResult | None,
        gate: Gate | None = None,
    ) -> None:
        self.history.append(
            {
                "type": event_type,
                "from": self.state.value,
                "to": target.value,
                "gate": (gate_result.gate if gate_result else gate).value if (gate_result or gate) else None,
                "gate_status": gate_result.status if gate_result else None,
                "reason": reason,
                "at": datetime.now().isoformat(timespec="seconds"),
            }
        )
