"""跟踪用户手动上线的全量流程实例：轮询其全部任务实例至终态。"""

import json
from pathlib import Path
import subprocess
import sys
import time


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
INVOKE = Path(__file__).resolve().parent / "invoke_restish.py"
PROCESS_ID = "543047402708992"
TERMINAL = {"SUCCESS", "FAILURE", "STOP", "KILL"}
EXPECTED_TASKS = 9


def main():
    deadline = time.monotonic() + 60 * 60
    last = {}
    sequence = 0
    while time.monotonic() < deadline:
        time.sleep(30)
        sequence += 1
        name = f"SURG-C08-full-poll-{sequence:03d}"
        completed = subprocess.run(
            [sys.executable, "-X", "utf8", str(INVOKE), name, "--", "df-integration", "get-task-instances", "@./unexpected-process.json"],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120, check=False,
        )
        if completed.returncode != 0:
            print(f"轮询调用失败：{name}")
            return 3
        response = json.loads((EVIDENCE / f"{name}.stdout.bin").read_bytes())
        if response.get("success") is not True or not isinstance(response.get("data"), list):
            print(f"轮询业务失败：{name}")
            return 3
        rows = response["data"]
        states = {str(item.get("id")): item.get("state") for item in rows}
        changed = {k: v for k, v in states.items() if last.get(k) != v}
        if changed:
            print(f"[{sequence:03d}] 状态变化：{json.dumps(changed, ensure_ascii=False)}")
            last = states
        if len(rows) == EXPECTED_TASKS and all(state in TERMINAL for state in states.values()):
            summary = {
                "processInstanceId": PROCESS_ID,
                "allTasksTerminal": True,
                "tasks": [
                    {
                        "id": str(item.get("id")),
                        "name": item.get("name"),
                        "state": item.get("state"),
                        "startTime": item.get("startTime"),
                        "endTime": item.get("endTime"),
                    }
                    for item in sorted(rows, key=lambda x: str(x.get("name")))
                ],
                "evidence": name,
            }
            (PRIVATE / "SURG-C08-full-final.json").write_text(
                json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
            )
            print(json.dumps(summary, ensure_ascii=False, indent=2))
            return 0
    print("60 分钟仍未全部终态")
    return 3


if __name__ == "__main__":
    raise SystemExit(main())
