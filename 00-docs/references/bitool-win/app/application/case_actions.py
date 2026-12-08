"""旧端点 → Case 动作挂接的薄适配层。

使用 `CaseStore` 读取只读索引找到同一 (env, system, canvas) 的 Case，
再交给 `CaseService.record_action`。找不到 Case 时静默返回 None，
不影响旧端点行为；索引/数据库异常由调用方记录日志。
"""

from __future__ import annotations

from pathlib import Path
from typing import Any

from app.application.case_service import CaseService
from app.infra.case_store import CaseStore


def find_case_id(store: CaseStore, env_key: str, system: str, canvas_dir: str) -> str | None:
    rows = store.list_cases(env_key=env_key, system=system, query=canvas_dir, limit=50)
    for row in rows:
        if row["canvas_dir"] == canvas_dir:
            return str(row["case_id"])
    return None


def record_case_action(
    db_path: str | Path | None,
    *,
    env_key: str,
    system: str,
    canvas_dir: str,
    action: str,
    ok: bool,
    detail: str = "",
    run_id: str = "",
) -> dict[str, Any] | None:
    if not db_path or not Path(db_path).is_file():
        return None
    store = CaseStore(db_path)
    case_id = find_case_id(store, env_key, system, canvas_dir)
    if not case_id:
        return None
    service = CaseService(store, Path(db_path).parent.parent)
    case = service.record_action(case_id, action, ok=ok, detail=detail, run_id=run_id)
    return {"case_id": case_id, "state": case.state.value, "revision": case.revision}
