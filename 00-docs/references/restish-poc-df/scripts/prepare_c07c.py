"""C07 重测：以最新回读 DTO 构造上线请求，仅勾选 surg_bld_transfusion。"""

import json
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
SCHEDULE_ID = "542387322699776"
JOB_ID = "542372807651328"
ORG_ID = "490029692674048"
TARGET_TASK_ID = "542372878225408"


def main():
    response = json.loads((EVIDENCE / "SURG-C07c-pre-detail.stdout.bin").read_bytes())
    assert response.get("success") is True
    schedule = response["data"]
    assert schedule["id"] == SCHEDULE_ID and schedule["jobId"] == JOB_ID and schedule["orgId"] == ORG_ID
    assert schedule["releaseState"] == "OFFLINE", schedule["releaseState"]
    assert schedule["crontab"] == "0 0/10 * * * ?" and schedule["useCron"] == 1
    for child in schedule["children"]:
        child["checkOnline"] = 1 if str(child.get("taskId")) == TARGET_TASK_ID else 0
    for task in schedule.get("scheduleTasks") or []:
        task["checkOnline"] = 1 if str(task.get("taskId")) == TARGET_TASK_ID else 0

    baseline = json.loads((EVIDENCE / "SURG-C08-final-debug-logs-3.stdout.bin").read_bytes())
    assert baseline.get("success") is True
    (PRIVATE / "online-settings.json").write_text(
        json.dumps(schedule, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    (PRIVATE / "SURG-C07c-baseline.json").write_text(
        json.dumps({"ids": [str(item["id"]) for item in baseline["data"]]}, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"C07c 上线前校验通过；crontab={schedule['crontab']}，仅勾选 {TARGET_TASK_ID}（surg_bld_transfusion）。")


if __name__ == "__main__":
    main()
