"""C06 停止：仅停止本次唯一关联的调度任务实例，不触碰其他实例。"""

import json
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
TASK_INSTANCE_ID = "543036188299264"
PROCESS_ID = "543036182089728"


def main():
    response = json.loads((EVIDENCE / "SURG-C06-task-instances-4.stdout.bin").read_bytes())
    assert response.get("success") is True
    matches = [item for item in response["data"] if str(item.get("id")) == TASK_INSTANCE_ID]
    assert len(matches) == 1, "未唯一匹配本次任务实例"
    instance = matches[0]
    assert str(instance.get("processInstanceId")) == PROCESS_ID
    assert instance.get("state") == "RUNNING_EXECUTION", instance.get("state")
    (PRIVATE / "stop-task.json").write_text(
        json.dumps(instance, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"C06 停止前置校验通过；仅停止任务实例 {TASK_INSTANCE_ID}（流程 {PROCESS_ID}）。")


if __name__ == "__main__":
    main()
