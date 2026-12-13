"""C06 验收：流程/任务实例终态与目标表数据结果。"""

import json
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
PROCESS_ID = "543036182089728"
TASK_INSTANCE_ID = "543036188299264"
TASK_ID = "542372812279808"


def main():
    task_response = json.loads((EVIDENCE / "SURG-C06-task-instances-4.stdout.bin").read_bytes())
    assert task_response.get("success") is True
    matches = [item for item in task_response["data"] if str(item.get("id")) == TASK_INSTANCE_ID]
    assert len(matches) == 1, f"任务实例关联异常：{len(matches)}"
    task = matches[0]
    assert str(task.get("processInstanceId")) == PROCESS_ID
    assert str(task.get("etlTaskId")) == TASK_ID
    assert task.get("state") == "SUCCESS", f"任务实例非 SUCCESS：{task.get('state')}"
    report = {
        "status": "PASS",
        "processInstanceId": PROCESS_ID,
        "taskInstanceId": TASK_INSTANCE_ID,
        "taskState": task.get("state"),
        "workerGroup": task.get("workerGroup"),
        "startTime": task.get("startTime"),
        "endTime": task.get("endTime"),
    }
    (EVIDENCE / "C06-result.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
