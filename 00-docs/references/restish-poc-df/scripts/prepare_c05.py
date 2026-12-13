"""C05 写入前闸门：以当前完整调度 DTO 为基础，仅修改顶层 remark。"""

import json
from datetime import datetime, timezone
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
SCHEDULE_ID = "542387322699776"
JOB_ID = "542372807651328"
ORG_ID = "490029692674048"


def main():
    current = json.loads((PRIVATE / "schedule-before.json").read_text(encoding="utf-8"))
    assert current["id"] == SCHEDULE_ID and current["jobId"] == JOB_ID and current["orgId"] == ORG_ID
    assert current["releaseState"] == "OFFLINE"
    run_id = "restish-poc-" + datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    edit = json.loads(json.dumps(current, ensure_ascii=False))
    edit["remark"] = run_id
    (PRIVATE / "schedule-edit.json").write_text(json.dumps(edit, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (PRIVATE / "SURG-run.json").write_text(json.dumps({
        "runId": run_id,
        "scheduleId": SCHEDULE_ID,
        "originalScheduleRemark": current.get("remark"),
        "originalCrontab": current.get("crontab"),
        "originalUseCron": current.get("useCron"),
    }, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"C05 前置校验通过；仅顶层 remark 将改为 {run_id}")


if __name__ == "__main__":
    main()
