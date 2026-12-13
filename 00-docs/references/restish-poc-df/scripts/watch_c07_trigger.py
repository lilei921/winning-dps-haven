"""C07 受控触发：轮询调度实例，检测到新触发后立即下线。"""

import json
from pathlib import Path
import subprocess
import sys
import time


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
INVOKE = Path(__file__).resolve().parent / "invoke_restish.py"


def main():
    baseline = json.loads((PRIVATE / "SURG-C07b-baseline.json").read_text(encoding="utf-8"))
    old = set(baseline["ids"])
    deadline = time.monotonic() + 15 * 60
    sequence = 0
    while time.monotonic() < deadline:
        time.sleep(15)
        sequence += 1
        name = f"SURG-C07b-watch-{sequence:03d}"
        completed = subprocess.run(
            [sys.executable, "-X", "utf8", str(INVOKE), name, "--", "df-integration", "get-job-debug-logs", "@./schedule-id.json"],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120, check=False,
        )
        if completed.returncode != 0:
            print(f"轮询调用失败：{name}")
            return 3
        response = json.loads((EVIDENCE / f"{name}.stdout.bin").read_bytes())
        if response.get("success") is not True:
            print(f"轮询业务失败：{name}")
            return 3
        new = [item for item in response["data"] if str(item.get("id")) not in old]
        if not new:
            continue
        # 检测到新触发，立即下线，避免下一个 10 分钟窗口再次触发。
        offline = subprocess.run(
            [sys.executable, "-X", "utf8", str(INVOKE), f"SURG-C07b-offline", "--", "df-integration", "schedule-job-offline", "@./online-settings.json"],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120, check=False,
        )
        result = {
            "triggeredInstances": [
                {"id": str(item.get("id")), "state": item.get("state"), "testFlag": item.get("testFlag"), "startTime": item.get("startTime")}
                for item in new
            ],
            "offlineExitCode": offline.returncode,
        }
        (PRIVATE / "SURG-C07b-trigger.json").write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 0
    print("15 分钟内未检测到新触发实例")
    return 3


if __name__ == "__main__":
    raise SystemExit(main())
