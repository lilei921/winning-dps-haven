"""B08 Job 恢复闸门：Task 恢复后基于最新 Job 和任务列表恢复原 remark。"""

import json
from pathlib import Path

from prepare_b07 import strict_equal


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"


def without_tasks(value):
    result = json.loads(json.dumps(value, ensure_ascii=False))
    result.pop("tasks", None)
    return result


def main():
    run = json.loads((PRIVATE / "run.json").read_text(encoding="utf-8"))
    detail = json.loads((EVIDENCE / "B08-pre-restore-job-detail.stdout.bin").read_bytes())
    tasks_response = json.loads((EVIDENCE / "B08-post-restore-task-details.stdout.bin").read_bytes())
    assert detail.get("success") is True and tasks_response.get("success") is True
    current = detail["data"]
    tasks = tasks_response["data"]
    assert current["id"] == "542323719725056" and current["orgId"] == "490029647110144"
    assert current["remark"] == run["runId"] and current["releaseState"] == "OFFLINE"
    assert {item["id"] for item in current.get("tasks", [])} == {item["id"] for item in tasks}
    after_b06 = json.loads((PRIVATE / "job-after-job-save.json").read_text(encoding="utf-8"))
    if not strict_equal(without_tasks(current), without_tasks(after_b06)):
        raise RuntimeError("恢复前 Job 与 B06 回读结果不一致；停止恢复写入")
    current["tasks"] = tasks
    restore = json.loads(json.dumps(current, ensure_ascii=False))
    restore["remark"] = run["originalJobRemark"]
    (PRIVATE / "job-restore.json").write_text(json.dumps(restore, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("B08 Job 恢复前置校验通过；将基于最新完整 DTO 仅恢复原始 remark。")


if __name__ == "__main__":
    main()
