"""轮询确认 C06 停止后的终态（只读）。"""

import json
from pathlib import Path
import subprocess
import sys
import time


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
INVOKE = Path(__file__).resolve().parent / "invoke_restish.py"
TASK_INSTANCE_ID = "543036188299264"
TERMINAL = {"SUCCESS", "FAILURE", "STOP", "KILL"}


def main():
    deadline = time.monotonic() + 300
    sequence = 200
    last_state = None
    while time.monotonic() < deadline:
        time.sleep(10)
        sequence += 1
        name = f"SURG-C06-stoppoll-{sequence:03d}"
        completed = subprocess.run(
            [sys.executable, "-X", "utf8", str(INVOKE), name, "--", "df-integration", "get-task-instances", "@./process-instance.json"],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120, check=False,
        )
        if completed.returncode != 0:
            print(f"轮询调用失败：{name}")
            return 3
        response = json.loads((EVIDENCE / f"{name}.stdout.bin").read_bytes())
        if response.get("success") is not True:
            print(f"轮询业务失败：{name}")
            return 3
        matches = [item for item in response["data"] if str(item.get("id")) == TASK_INSTANCE_ID]
        if len(matches) != 1:
            print(f"任务实例关联异常：{len(matches)}")
            return 3
        state = matches[0].get("state")
        if state != last_state:
            print(f"任务实例 {TASK_INSTANCE_ID} 状态：{state}")
            last_state = state
        if state in TERMINAL:
            result = {
                "taskInstanceId": TASK_INSTANCE_ID,
                "state": state,
                "endTime": matches[0].get("endTime"),
                "evidence": name,
            }
            (PRIVATE / "SURG-C06-stop-final.json").write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            return 0 if state == "STOP" else 2
    print("停止后 5 分钟仍未确认终态")
    return 3


if __name__ == "__main__":
    raise SystemExit(main())
