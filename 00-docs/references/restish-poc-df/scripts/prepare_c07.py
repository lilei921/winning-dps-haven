"""C07 上线前闸门：使用最新回读 DTO，确认 OFFLINE 且无非预期 Cron 变化。"""

import json
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
SCHEDULE_ID = "542387322699776"
JOB_ID = "542372807651328"
ORG_ID = "490029692674048"


TARGET_TASK_ID = "542372812279808"


def main():
    response = json.loads((EVIDENCE / "SURG-C07-pre-online-detail.stdout.bin").read_bytes())
    assert response.get("success") is True
    schedule = response["data"]
    assert schedule["id"] == SCHEDULE_ID and schedule["jobId"] == JOB_ID and schedule["orgId"] == ORG_ID
    assert schedule["releaseState"] == "OFFLINE", schedule["releaseState"]
    # 该 DTO 的 checkOnline 表示当前上线标记；OFFLINE 时应为 0。
    assert schedule.get("checkOnline") == 0, schedule.get("checkOnline")
    run = json.loads((PRIVATE / "SURG-run.json").read_text(encoding="utf-8"))
    assert schedule["remark"] == run["runId"]
    assert schedule["crontab"] == run["originalCrontab"] and schedule["useCron"] == run["originalUseCron"]
    assert len(schedule.get("children") or []) == 9
    # 上线与执行一次相同，服务器要求至少勾选一个子任务；仅勾选本轮授权的 surg_exec_record。
    for child in schedule["children"]:
        child["checkOnline"] = 1 if str(child.get("taskId")) == TARGET_TASK_ID else 0
    for task in schedule.get("scheduleTasks") or []:
        task["checkOnline"] = 1 if str(task.get("taskId")) == TARGET_TASK_ID else 0
    (PRIVATE / "online-settings.json").write_text(
        json.dumps(schedule, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(
        f"C07 上线前校验通过；releaseState={schedule['releaseState']}，"
        f"crontab={schedule['crontab']}，useCron={schedule['useCron']}，children=9。"
    )


if __name__ == "__main__":
    main()
