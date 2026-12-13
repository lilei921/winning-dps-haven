"""B06 回读验收：除 remark 和服务端 updateTime 外不允许出现差异。"""

import json
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"


def differences(before, after, path="$"):
    if type(before) is not type(after):
        return [{"path": path, "before": before, "after": after}]
    if isinstance(before, dict):
        result = []
        for key in before.keys() | after.keys():
            if key not in before:
                result.append({"path": f"{path}.{key}", "before": "<missing>", "after": after[key]})
            elif key not in after:
                result.append({"path": f"{path}.{key}", "before": before[key], "after": "<missing>"})
            else:
                result.extend(differences(before[key], after[key], f"{path}.{key}"))
        return result
    if isinstance(before, list):
        if len(before) != len(after):
            return [{"path": path, "before": f"length={len(before)}", "after": f"length={len(after)}"}]
        return [item for index, (a, b) in enumerate(zip(before, after)) for item in differences(a, b, f"{path}[{index}]")]
    return [] if before == after else [{"path": path, "before": before, "after": after}]


def main():
    expected = json.loads((PRIVATE / "job-edit.json").read_text(encoding="utf-8"))
    page = json.loads((EVIDENCE / "B06-post-page-jobs.stdout.bin").read_bytes())
    detail = json.loads((EVIDENCE / "B06-post-job-detail.stdout.bin").read_bytes())
    tasks_response = json.loads((EVIDENCE / "B06-post-task-details.stdout.bin").read_bytes())
    assert page.get("success") is True and detail.get("success") is True and tasks_response.get("success") is True
    matches = [item for item in page["data"] if item.get("id") == expected["id"]]
    assert len(matches) == 1 and matches[0]["remark"] == expected["remark"]
    actual = detail["data"]
    tasks = tasks_response["data"]
    assert {item["id"] for item in actual.get("tasks", [])} == {item["id"] for item in expected["tasks"]}
    assert {item["id"] for item in tasks} == {item["id"] for item in expected["tasks"]}
    actual["tasks"] = tasks
    diff = differences(expected, actual)
    unexpected = [item for item in diff if item["path"] not in {"$.updateTime"}]
    report = {"status": "PASS" if not unexpected else "FAIL", "allowedServerDifferences": [item for item in diff if item["path"] == "$.updateTime"], "unexpectedDifferences": unexpected}
    (PRIVATE / "job-after-job-save.json").write_text(json.dumps(actual, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (EVIDENCE / "B06-result.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    if unexpected:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
