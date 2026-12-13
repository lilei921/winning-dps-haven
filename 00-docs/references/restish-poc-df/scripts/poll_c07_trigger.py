"""轮询 C07 触发实例终态：只读，不重复提交。"""

import json
from pathlib import Path
import subprocess
import sys
import time


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
INVOKE = Path(__file__).resolve().parent / "invoke_restish.py"
PROCESS_ID = "543046058987520"
TASK_INSTANCE_ID = "543046064017408"
TERMINAL = {"SUCCESS", "FAILURE", "STOP", "KILL"}


def main():
    deadline = time.monotonic() + 20 * 60
    last_state = None
    sequence = 0
    while time.monotonic() < deadline:
        time.sleep(20)
        sequence += 1
        name = f"SURG-C07b-poll-{sequence:03d}"
        completed = subprocess.run(
            [sys.executable, "-X", "utf8", str(INVOKE), name, "--", "df-integration", "get-task-instances", "@./triggered-process.json"],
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
                "processInstanceId": PROCESS_ID,
                "taskInstanceId": TASK_INSTANCE_ID,
                "state": state,
                "startTime": matches[0].get("startTime"),
                "endTime": matches[0].get("endTime"),
                "evidence": name,
            }
            (PRIVATE / "SURG-C07b-final.json").write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            return 0 if state == "SUCCESS" else 2
    print("20 分钟仍未确认终态")
    return 3


if __name__ == "__main__":
    raise SystemExit(main())
