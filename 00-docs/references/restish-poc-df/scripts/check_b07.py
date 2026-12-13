"""B07 回读验收：仅允许 remark、服务端时间及列元数据 ID 的已解释变化。"""

import json
from pathlib import Path
import re

from check_b06 import differences


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
ALLOWED_TASK_PATTERNS = [
    re.compile(r"^\$\.updateTime$"),
    re.compile(r"^\$\.stepList\[\d+\]\.updateTime$"),
    re.compile(r"^\$\.stepList\[\d+\]\.table\.updateTime$"),
    re.compile(r"^\$\.stepList\[\d+\]\.columns\[\d+\]\.id$"),
    re.compile(r"^\$\.stepList\[\d+\]\.columns\[\d+\]\.createTime$"),
    re.compile(r"^\$\.stepList\[\d+\]\.mappings\[\d+\]\.updateTime$"),
]


def normalized(value):
    result = json.loads(json.dumps(value, ensure_ascii=False))
    # 产品查询不保证步骤和 Hop 的返回顺序；ID 是稳定关联键。
    result["stepList"].sort(key=lambda item: item["id"])
    result["hopList"].sort(key=lambda item: item["id"])
    return result


def main():
    expected = normalized(json.loads((PRIVATE / "task-edit.json").read_text(encoding="utf-8")))
    detail = json.loads((EVIDENCE / "B07-post-task-detail.stdout.bin").read_bytes())
    assert detail.get("success") is True
    actual = normalized(detail["data"])
    diff = differences(expected, actual)
    unexpected = [item for item in diff if not any(p.fullmatch(item["path"]) for p in ALLOWED_TASK_PATTERNS)]
    column_changes = [item for item in diff if item["path"].endswith("].id")]
    assert all(isinstance(item["before"], str) and isinstance(item["after"], str) for item in column_changes)
    assert len({item["after"] for item in column_changes}) == len(column_changes)

    # 其他步骤、Hop、映射、SQL、数据源和目标表字段均由 unexpected 严格兜底。
    before_list = json.loads((EVIDENCE / "B07-pre-task-details.stdout.bin").read_bytes())
    after_list = json.loads((EVIDENCE / "B07-post-task-details.stdout.bin").read_bytes())
    assert before_list.get("success") is True and after_list.get("success") is True
    before_tasks = sorted(before_list["data"], key=lambda item: item["id"])
    after_tasks = sorted(after_list["data"], key=lambda item: item["id"])
    list_diff = differences(before_tasks, after_tasks)
    selected_index = next(i for i, item in enumerate(before_tasks) if item["id"] == actual["id"])
    allowed_list_paths = {f"$[{selected_index}].remark", f"$[{selected_index}].updateTime"}
    unexpected_list = [item for item in list_diff if item["path"] not in allowed_list_paths]

    passed = not unexpected and not unexpected_list and actual["remark"] == expected["remark"]
    report = {
        "status": "PASS" if passed else "FAIL",
        "taskId": actual["id"],
        "stepCount": len(actual["stepList"]),
        "hopCount": len(actual["hopList"]),
        "regeneratedColumnIdCount": len(column_changes),
        "allowedDifferenceCount": len(diff) - len(unexpected),
        "unexpectedDifferences": unexpected,
        "unexpectedTaskListDifferences": unexpected_list,
        "explanation": "仅任务/步骤/表/映射维护时间和步骤列元数据 ID 变化；新列 ID 均为唯一 String。其余完整 DTO（含步骤、Hop、映射、SQL、数据源和目标表）严格一致。",
    }
    (PRIVATE / "task-after-task-save.json").write_text(json.dumps(actual, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (EVIDENCE / "B07-raw-diff.json").write_text(json.dumps(diff, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (EVIDENCE / "B07-result.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    if not passed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
