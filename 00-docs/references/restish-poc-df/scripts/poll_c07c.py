"""C07 重测：轮询触发流程的任务实例至终态。"""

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
    trigger = json.loads((PRIVATE / "SURG-C07c-trigger.json").read_text(encoding="utf-8"))
    instances = trigger["triggeredInstances"]
    assert len(instances) == 1, f"触发实例数量异常：{len(instances)}"
    process_id = instances[0]["id"]
    (PRIVATE / "triggered-process.json").write_text(
        json.dumps({"id": process_id}, indent=2) + "\n", encoding="utf-8"
    )

    deadline = time.monotonic() + 20 * 60
    last = None
    sequence = 0
    while time.monotonic() < deadline:
        time.sleep(20)
        sequence += 1
        name = f"SURG-C07c-poll-{sequence:03d}"
        completed = subprocess.run(
            [sys.executable, "-X", "utf8", str(INVOKE), name, "--", "df-integration", "get-task-instances", "@./triggered-process.json"],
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
        if states != last:
            print(f"状态：{json.dumps(states, ensure_ascii=False)}")
            last = states
        if rows and all(state in TERMINAL for state in states.values()):
            result = {
                "processInstanceId": process_id,
                "allTerminal": True,
                "tasks": [
                    {
                        "id": str(item.get("id")),
                        "name": item.get("name"),
                        "state": item.get("state"),
                        "startTime": item.get("startTime"),
                        "endTime": item.get("endTime"),
                    }
                    for item in rows
                ],
                "evidence": name,
            }
            (PRIVATE / "SURG-C07c-final.json").write_text(
                json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
            )
            print(json.dumps(result, ensure_ascii=False, indent=2))
            return 0
    print("20 分钟仍未终态")
    return 3


if __name__ == "__main__":
    raise SystemExit(main())
