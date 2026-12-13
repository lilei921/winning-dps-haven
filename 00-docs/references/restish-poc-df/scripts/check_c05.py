"""C05 回读验收：仅 remark、服务端时间允许变化，其余完整调度 DTO 严格一致。"""

import json
from pathlib import Path
import re

from check_b06 import differences


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
ALLOWED = {"$.remark", "$.updateTime"}


def main():
    run = json.loads((PRIVATE / "SURG-run.json").read_text(encoding="utf-8"))
    save = json.loads((EVIDENCE / "SURG-C05-save-schedule.stdout.bin").read_bytes())
    assert save.get("success") is True
    before = json.loads((PRIVATE / "schedule-before.json").read_text(encoding="utf-8"))
    detail = json.loads((EVIDENCE / "SURG-C05-post-schedule-detail.stdout.bin").read_bytes())
    assert detail.get("success") is True
    after = detail["data"]
    assert after["id"] == before["id"] and after["jobId"] == before["jobId"] and after["orgId"] == before["orgId"]
    assert after["remark"] == run["runId"]
    assert after["releaseState"] == "OFFLINE"
    assert after["executionMode"] == "BATCH"
    assert after["crontab"] == before["crontab"] and after["useCron"] == before["useCron"]
    assert [child.get("id") for child in after.get("children") or []] == [child.get("id") for child in before.get("children") or []]
    assert [task.get("id") for task in after.get("scheduleTasks") or []] == [task.get("id") for task in before.get("scheduleTasks") or []]
    # 产品保存会重建 relation 物理 ID 且返回顺序可能变化；按 (preNodeId, postNodeId) 无序比较拓扑。
    topology = lambda value: sorted((r.get("preNodeId"), r.get("postNodeId")) for r in value.get("relations") or [])
    assert topology(after) == topology(before)
    diff = differences(before, after)
    allowed_patterns = (
        re.compile(r"^\$\.remark$"),
        re.compile(r"^\$\.updateTime$"),
        re.compile(r"^\$\.children\[\d+\]\.updateTime$"),
        re.compile(r"^\$\.scheduleTasks\[\d+\]\.updateTime$"),
        re.compile(r"^\$\.relations\[\d+\]\.(id|createTime|updateTime|postNodeId|preNodeId)$"),
    )
    unexpected = [item for item in diff if not any(p.fullmatch(item["path"]) for p in allowed_patterns)]
    report = {
        "status": "PASS" if not unexpected else "FAIL",
        "scheduleId": after["id"],
        "childrenCount": len(after.get("children") or []),
        "crontab": after["crontab"],
        "useCron": after["useCron"],
        "topologyPreserved": True,
        "allowedDifferenceCount": len(diff) - len(unexpected),
        "unexpectedDifferences": unexpected,
    }
    (PRIVATE / "schedule-after-edit.json").write_text(json.dumps(after, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (EVIDENCE / "C05-result.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    if unexpected:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
