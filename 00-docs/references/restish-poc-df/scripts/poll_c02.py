"""仅轮询已唯一关联的 C02 实例，不重复提交任务。"""

import json
from pathlib import Path
import subprocess
import sys
import time


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
INVOKE = Path(__file__).resolve().parent / "invoke_restish.py"
TERMINAL = {"SUCCESS", "FAILURE", "STOP", "KILL"}


def main():
    # 参数：实例快照名、轮询证据前缀、任务请求文件、终态结果名。
    instance_name = sys.argv[1] if len(sys.argv) > 1 else "C02-instance.json"
    prefix = sys.argv[2] if len(sys.argv) > 2 else "C02"
    task_file = sys.argv[3] if len(sys.argv) > 3 else "phase2-task-current.json"
    result_name = sys.argv[4] if len(sys.argv) > 4 else "C02-final-instance.json"
    instance = json.loads((PRIVATE / instance_name).read_text(encoding="utf-8"))
    target = instance["id"]
    deadline = time.monotonic() + 600
    last_state = None
    for sequence in range(2, 78):
        if time.monotonic() >= deadline:
            break
        time.sleep(8)
        name = f"{prefix}-poll-{sequence:02d}"
        completed = subprocess.run(
            [sys.executable, "-X", "utf8", str(INVOKE), name, "--", "df-integration", "get-task-logs", f"@./{task_file}"],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120, check=False,
        )
        if completed.returncode != 0:
            print(f"轮询调用失败：{name}，停止后续提交并保留证据")
            return 3
        response = json.loads((EVIDENCE / f"{name}.stdout.bin").read_bytes())
        if response.get("success") is not True:
            print(f"轮询业务失败：{name}")
            return 3
        matches = [item for item in response["data"] if str(item.get("id")) == target]
        if len(matches) != 1:
            print(f"目标实例关联异常：{len(matches)}")
            return 3
        current = matches[0]
        state = current.get("state")
        if state != last_state:
            print(f"实例 {target} 状态：{state}")
            last_state = state
        if state in TERMINAL:
            result = {
                "id": target,
                "processInstanceId": str(current.get("processInstanceId")),
                "state": state,
                "startTime": current.get("startTime"),
                "endTime": current.get("endTime"),
                "workerGroup": current.get("workerGroup"),
                "evidence": name,
            }
            (PRIVATE / result_name).write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            return 0 if state == "SUCCESS" else 2
    print("轮询超过 10 分钟仍未确认终态；不重复提交")
    return 3


if __name__ == "__main__":
    raise SystemExit(main())
