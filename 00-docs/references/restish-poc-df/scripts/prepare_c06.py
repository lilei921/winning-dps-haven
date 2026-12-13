"""C06 写入前闸门：以 getExecuteSettings 返回的完整真实设置作为 executeOnce 请求。"""

import json
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
SCHEDULE_ID = "542387322699776"
JOB_ID = "542372807651328"
ORG_ID = "490029692674048"


TARGET_TASK_ID = "542372812279808"


def main():
    response = json.loads((EVIDENCE / "SURG-C06-execute-settings.stdout.bin").read_bytes())
    assert response.get("success") is True
    settings = response["data"]
    assert settings["id"] == SCHEDULE_ID and settings["jobId"] == JOB_ID and settings["orgId"] == ORG_ID
    assert settings["executionMode"] == "BATCH" and settings["releaseState"] == "OFFLINE"
    assert settings["commandParam"] in (None, "{}") and settings["extendParams"] in (None, "{}")
    assert isinstance(settings.get("children"), list) and settings["children"]
    assert isinstance(settings.get("scheduleTasks"), list) and settings["scheduleTasks"]

    # 服务器要求至少勾选一个子任务；仅勾选本轮授权的 surg_exec_record，其他任务保持未选中。
    selected = [child for child in settings["children"] if str(child.get("taskId")) == TARGET_TASK_ID]
    assert len(selected) == 1, "未唯一匹配授权子任务"
    for child in settings["children"]:
        child["checkOnline"] = 1 if str(child.get("taskId")) == TARGET_TASK_ID else 0
    for task in settings["scheduleTasks"]:
        task["checkOnline"] = 1 if str(task.get("taskId")) == TARGET_TASK_ID else 0

    baseline = json.loads((EVIDENCE / "SURG-C06-pre-debug-logs.stdout.bin").read_bytes())
    assert baseline.get("success") is True and isinstance(baseline["data"], list)
    (PRIVATE / "execute-settings.json").write_text(
        json.dumps(settings, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    (PRIVATE / "SURG-C06-debug-baseline.json").write_text(
        json.dumps({"ids": [str(item["id"]) for item in baseline["data"]]}, indent=2) + "\n",
        encoding="utf-8",
    )
    print(
        f"C06 前置校验通过；仅勾选子任务 {TARGET_TASK_ID}（surg_exec_record），"
        f"workerGroup={settings['workerGroup']}，workCluster={settings['workCluster']}。"
    )


if __name__ == "__main__":
    main()
