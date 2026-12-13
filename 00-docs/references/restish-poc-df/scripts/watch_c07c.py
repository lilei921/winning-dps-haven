"""C07 重测：等待并检测 Cron 触发，随后下线；下线被拒时按方案回读后重试。"""

import json
from pathlib import Path
import subprocess
import sys
import time


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
INVOKE = Path(__file__).resolve().parent / "invoke_restish.py"
RESULT = PRIVATE / "SURG-C07c-trigger.json"


def invoke(name, *args):
    return subprocess.run(
        [sys.executable, "-X", "utf8", str(INVOKE), name, "--", *args],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=180, check=False,
    )


def main():
    baseline = json.loads((PRIVATE / "SURG-C07c-baseline.json").read_text(encoding="utf-8"))
    old = set(baseline["ids"])
    deadline = time.monotonic() + 20 * 60
    sequence = 0
    triggered = None
    while time.monotonic() < deadline and triggered is None:
        time.sleep(15)
        sequence += 1
        name = f"SURG-C07c-watch-{sequence:03d}"
        completed = invoke(name, "df-integration", "get-job-debug-logs", "@./schedule-id.json")
        if completed.returncode != 0:
            print(f"轮询调用失败：{name}")
            return 3
        response = json.loads((EVIDENCE / f"{name}.stdout.bin").read_bytes())
        if response.get("success") is not True:
            print(f"轮询业务失败：{name}")
            return 3
        new = [item for item in response["data"] if str(item.get("id")) not in old]
        if new:
            triggered = new
            print(f"检测到新触发实例：{[str(item.get('id')) for item in new]}")

    # 触发瞬间下线会被拒绝，属正常时序约束；回读确认后重试，最多 4 次。
    attempts = []
    for attempt in range(1, 5):
        time.sleep(20 if attempt == 1 else 60)
        detail_name = f"SURG-C07c-offline-detail-{attempt:02d}"
        detail = invoke(detail_name, "df-integration", "get-schedule-job", "@./schedule-id.json")
        detail_response = json.loads((EVIDENCE / f"{detail_name}.stdout.bin").read_bytes())
        assert detail_response.get("success") is True
        state = detail_response["data"]["releaseState"]
        (PRIVATE / "online-settings.json").write_text(
            json.dumps(detail_response["data"], ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )
        offline_name = f"SURG-C07c-offline-{attempt:02d}"
        offline = invoke(offline_name, "df-integration", "schedule-job-offline", "@./online-settings.json")
        offline_response = json.loads((EVIDENCE / f"{offline_name}.stdout.bin").read_bytes())
        attempts.append({
            "attempt": attempt,
            "releaseStateBefore": state,
            "success": offline_response.get("success"),
            "errorDetail": offline_response.get("errorDetail"),
            "evidence": offline_name,
        })
        print(json.dumps(attempts[-1], ensure_ascii=False))
        if offline_response.get("success") is True:
            break
        if state == "OFFLINE":
            break

    result = {
        "triggeredInstances": [
            {"id": str(item.get("id")), "state": item.get("state"), "testFlag": item.get("testFlag"), "startTime": item.get("startTime")}
            for item in triggered or []
        ],
        "offlineAttempts": attempts,
    }
    RESULT.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return 0 if any(item["success"] for item in attempts) else 2


if __name__ == "__main__":
    raise SystemExit(main())
