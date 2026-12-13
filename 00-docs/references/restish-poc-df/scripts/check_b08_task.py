"""B08 Task 恢复验收：业务内容回到 B05 基线，仅物理 ID/维护时间除外。"""

import json
from pathlib import Path

from check_b06 import differences
from check_b07 import ALLOWED_TASK_PATTERNS, normalized


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"


def main():
    run = json.loads((PRIVATE / "run.json").read_text(encoding="utf-8"))
    baseline = normalized(json.loads((PRIVATE / "task-before.json").read_text(encoding="utf-8")))
    response = json.loads((EVIDENCE / "B08-post-restore-task-detail.stdout.bin").read_bytes())
    assert response.get("success") is True
    actual = normalized(response["data"])
    diff = differences(baseline, actual)
    unexpected = [item for item in diff if not any(p.fullmatch(item["path"]) for p in ALLOWED_TASK_PATTERNS)]
    column_changes = [item for item in diff if item["path"].endswith("].id")]
    assert len({item["after"] for item in column_changes}) == len(column_changes)
    remark_restored = actual["remark"] == run["originalTaskRemark"]

    before_list = json.loads((EVIDENCE / "B04-get-task-details.stdout.bin").read_bytes())
    after_list = json.loads((EVIDENCE / "B08-post-restore-task-details.stdout.bin").read_bytes())
    before_tasks = sorted(before_list["data"], key=lambda item: item["id"])
    after_tasks = sorted(after_list["data"], key=lambda item: item["id"])
    list_diff = differences(before_tasks, after_tasks)
    selected_index = next(i for i, item in enumerate(before_tasks) if item["id"] == actual["id"])
    unexpected_list = [item for item in list_diff if item["path"] != f"$[{selected_index}].updateTime"]

    passed = remark_restored and not unexpected and not unexpected_list
    report = {
        "status": "PASS" if passed else "FAIL",
        "taskRemarkRestored": remark_restored,
        "regeneratedColumnIdCount": len(column_changes),
        "allowedDifferenceCount": len(diff) - len(unexpected),
        "unexpectedDifferences": unexpected,
        "unexpectedTaskListDifferences": unexpected_list,
    }
    (PRIVATE / "task-restored.json").write_text(json.dumps(actual, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (EVIDENCE / "B08-task-result.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    if not passed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
