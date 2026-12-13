"""B07 写入前闸门：使用当前完整 Task，仅修改已存在的顶层 remark。"""

import json
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
TASK_ID = "542323724328960"
JOB_ID = "542323719725056"
ORG_ID = "490029647110144"


def strict_equal(left, right):
    if type(left) is not type(right):
        return False
    if isinstance(left, dict):
        return left.keys() == right.keys() and all(strict_equal(left[key], right[key]) for key in left)
    if isinstance(left, list):
        return len(left) == len(right) and all(strict_equal(a, b) for a, b in zip(left, right))
    return left == right


def main():
    response = json.loads((EVIDENCE / "B07-pre-task-detail.stdout.bin").read_bytes())
    assert response.get("success") is True
    task = response["data"]
    assert task["id"] == TASK_ID and task["jobId"] == JOB_ID and task["orgId"] == ORG_ID
    assert task["taskType"] == "DF" and "remark" in task
    baseline = json.loads((PRIVATE / "task-before.json").read_text(encoding="utf-8"))
    # 产品查询可能调整 hopList 返回顺序；按稳定 ID 对齐后再比较完整对象。
    normalized_task = json.loads(json.dumps(task, ensure_ascii=False))
    normalized_baseline = json.loads(json.dumps(baseline, ensure_ascii=False))
    normalized_task["hopList"].sort(key=lambda item: item["id"])
    normalized_baseline["hopList"].sort(key=lambda item: item["id"])
    if not strict_equal(normalized_task, normalized_baseline):
        raise RuntimeError("B07 前当前 Task 与 B05 基线存在非排序差异；停止写入")

    run = json.loads((PRIVATE / "run.json").read_text(encoding="utf-8"))
    edit = json.loads(json.dumps(task, ensure_ascii=False))
    edit["remark"] = run["runId"]
    (PRIVATE / "task-current.json").write_text(json.dumps(task, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (PRIVATE / "task-edit.json").write_text(json.dumps(edit, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    run["originalTaskRemark"] = task["remark"]
    run["b07PreconditionNote"] = "hopList 仅返回顺序变化；按 hop ID 对齐后完整 DTO 与 B05 基线一致"
    (PRIVATE / "run.json").write_text(json.dumps(run, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"B07 前置校验通过；仅顶层 remark 将改为 {run['runId']}。")


if __name__ == "__main__":
    main()
