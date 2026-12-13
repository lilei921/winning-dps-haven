"""B08 Task 恢复闸门：仅允许从本次 POC remark 恢复原始值。"""

import json
from pathlib import Path

from check_b07 import normalized
from prepare_b07 import strict_equal


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"


def main():
    run = json.loads((PRIVATE / "run.json").read_text(encoding="utf-8"))
    response = json.loads((EVIDENCE / "B08-pre-restore-task-detail.stdout.bin").read_bytes())
    assert response.get("success") is True
    current = response["data"]
    assert current["id"] == "542323724328960" and current["remark"] == run["runId"]
    after_save = json.loads((PRIVATE / "task-after-task-save.json").read_text(encoding="utf-8"))
    if not strict_equal(normalized(current), normalized(after_save)):
        raise RuntimeError("恢复前 Task 与 B07 回读结果不一致；停止恢复写入")
    restore = json.loads(json.dumps(current, ensure_ascii=False))
    restore["remark"] = run["originalTaskRemark"]
    (PRIVATE / "task-restore.json").write_text(json.dumps(restore, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("B08 Task 恢复前置校验通过；将基于最新完整 DTO 仅恢复原始 remark。")


if __name__ == "__main__":
    main()
