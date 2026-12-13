"""仅轮询已唯一关联的 C06 流程实例，不重复提交调度。"""

import json
from pathlib import Path
import subprocess
import sys
import time


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
INVOKE = Path(__file__).resolve().parent / "invoke_restish.py"
INSTANCE_ID = "543036182089728"
TERMINAL = {"SUCCESS", "FAILURE", "STOP", "KILL"}


def main():
    deadline = time.monotonic() + 600
    last_state = None
    for sequence in range(2, 78):
        if time.monotonic() >= deadline:
            break
        time.sleep(10)
        name = f"SURG-C06-poll-{sequence:02d}"
        completed = subprocess.run(
            [sys.executable, "-X", "utf8", str(INVOKE), name, "--", "df-integration", "get-job-debug-logs", "@./schedule-id.json"],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120, check=False,
        )
        if completed.returncode != 0:
            print(f"轮询调用失败：{name}；停止后续提交")
            return 3
        response = json.loads((EVIDENCE / f"{name}.stdout.bin").read_bytes())
        if response.get("success") is not True or not isinstance(response.get("data"), list):
            print(f"轮询业务失败：{name}")
            return 3
        matches = [item for item in response["data"] if str(item.get("id")) == INSTANCE_ID]
        if len(matches) != 1:
            print(f"目标实例关联异常：{len(matches)}")
            return 3
        current = matches[0]
        state = current.get("state")
        if state != last_state:
            print(f"实例 {INSTANCE_ID} 状态：{state}")
            last_state = state
        if state in TERMINAL:
            result = {
                "processInstanceId": INSTANCE_ID,
                "state": state,
                "startTime": current.get("startTime"),
                "endTime": current.get("endTime"),
                "testFlag": current.get("testFlag"),
                "evidence": name,
            }
            (PRIVATE / "SURG-C06-final-instance.json").write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            return 0 if state == "SUCCESS" else 2
    print("轮询超过 10 分钟仍未确认终态；不重复提交")
    return 3


if __name__ == "__main__":
    raise SystemExit(main())
