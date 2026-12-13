"""B08 最终验收：Job/Task 原业务字段恢复，且无未解释配置差异。"""

import json
from pathlib import Path

from check_b06 import differences
from check_b07 import ALLOWED_TASK_PATTERNS, normalized


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
SELECTED_TASK = "542323724328960"


def load_response(name):
    value = json.loads((EVIDENCE / name).read_bytes())
    assert value.get("success") is True, name
    return value


def main():
    run = json.loads((PRIVATE / "run.json").read_text(encoding="utf-8"))
    page = load_response("B08-final-page-jobs.stdout.bin")
    detail = load_response("B08-final-job-detail.stdout.bin")
    tasks_response = load_response("B08-final-task-details.stdout.bin")
    task_response = load_response("B08-final-task-detail.stdout.bin")
    matches = [item for item in page["data"] if item.get("id") == "542323719725056"]
    assert len(matches) == 1 and matches[0]["remark"] == run["originalJobRemark"]
    assert matches[0]["orgId"] == "490029647110144" and matches[0]["releaseState"] == "OFFLINE"

    job_baseline = json.loads((PRIVATE / "job-before.json").read_text(encoding="utf-8"))
    job_actual = detail["data"]
    tasks = tasks_response["data"]
    assert {item["id"] for item in job_actual.get("tasks", [])} == {item["id"] for item in tasks}
    job_actual["tasks"] = tasks
    job_diff = differences(job_baseline, job_actual)
    selected_index = next(i for i, item in enumerate(job_baseline["tasks"]) if item["id"] == SELECTED_TASK)
    allowed_job_paths = {"$.updateTime", f"$.tasks[{selected_index}].updateTime"}
    unexpected_job = [item for item in job_diff if item["path"] not in allowed_job_paths]

    task_baseline = normalized(json.loads((PRIVATE / "task-before.json").read_text(encoding="utf-8")))
    task_actual = normalized(task_response["data"])
    task_diff = differences(task_baseline, task_actual)
    unexpected_task = [item for item in task_diff if not any(p.fullmatch(item["path"]) for p in ALLOWED_TASK_PATTERNS)]
    column_changes = [item for item in task_diff if item["path"].endswith("].id")]
    assert len({item["after"] for item in column_changes}) == len(column_changes)

    selected_summary = next(item for item in tasks if item["id"] == SELECTED_TASK)
    for key in ("jobId", "orgId", "remark", "updateTime"):
        assert selected_summary[key] == task_actual[key]
    job_remark_restored = job_actual["remark"] == run["originalJobRemark"]
    task_remark_restored = task_actual["remark"] == run["originalTaskRemark"]
    passed = job_remark_restored and task_remark_restored and not unexpected_job and not unexpected_task
    report = {
        "status": "PASS" if passed else "FAIL",
        "jobRemarkRestored": job_remark_restored,
        "taskRemarkRestored": task_remark_restored,
        "jobId": job_actual["id"],
        "taskId": task_actual["id"],
        "taskIdSetRestored": True,
        "allowedJobDifferences": [item for item in job_diff if item not in unexpected_job],
        "taskAllowedDifferenceCount": len(task_diff) - len(unexpected_task),
        "regeneratedColumnIdCount": len(column_changes),
        "unexpectedJobDifferences": unexpected_job,
        "unexpectedTaskDifferences": unexpected_task,
        "scope": "仅恢复原业务 remark；服务端维护时间和重建的列元数据物理 ID 不回滚。",
    }
    (PRIVATE / "job-restored.json").write_text(json.dumps(job_actual, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (PRIVATE / "task-restored-final.json").write_text(json.dumps(task_actual, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (EVIDENCE / "B08-final-result.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    if not passed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
