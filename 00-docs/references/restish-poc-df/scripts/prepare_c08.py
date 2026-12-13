"""C08 调度恢复：以最新回读 DTO 为基础，仅恢复原始 remark。"""

import json
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
SCHEDULE_ID = "542387322699776"
JOB_ID = "542372807651328"
ORG_ID = "490029692674048"


def main():
    run = json.loads((PRIVATE / "SURG-run.json").read_text(encoding="utf-8"))
    current = json.loads((PRIVATE / "schedule-offline.json").read_text(encoding="utf-8"))
    assert current["id"] == SCHEDULE_ID and current["jobId"] == JOB_ID and current["orgId"] == ORG_ID
    assert current["releaseState"] == "OFFLINE"
    assert current["remark"] == run["runId"], "当前 remark 不是本次 POC 标记，停止恢复"
    restore = json.loads(json.dumps(current, ensure_ascii=False))
    # 实测 null 被服务端忽略，改用同字段空字符串清除 POC 标记；记录与原值 null 的差异。
    restore["remark"] = "" if run["originalScheduleRemark"] is None else run["originalScheduleRemark"]
    for child in restore.get("children") or []:
        pass
    (PRIVATE / "schedule-restore.json").write_text(
        json.dumps(restore, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"C08 调度恢复前置校验通过；仅将 remark 恢复为 {run['originalScheduleRemark']!r}。")


if __name__ == "__main__":
    main()
