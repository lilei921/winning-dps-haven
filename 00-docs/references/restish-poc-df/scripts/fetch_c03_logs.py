"""终态后按 lineNum 读取 C02 实例全部日志，不访问其他实例。"""

import json
from pathlib import Path
import subprocess
import sys


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
INVOKE = Path(__file__).resolve().parent / "invoke_restish.py"
INSTANCE_ID = "543030562578432"


def main():
    if len(sys.argv) < 2:
        raise SystemExit("用法：fetch_c03_logs.py <taskInstanceId>")
    instance_id = sys.argv[1]
    messages = []
    skip = 0
    for page in range(101):
        name = f"C03-read-log-{skip:06d}"
        completed = subprocess.run(
            [sys.executable, "-X", "utf8", str(INVOKE), name, "--", "df-integration", "read-log", instance_id, str(skip), "100"],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120, check=False,
        )
        if completed.returncode != 0:
            raise RuntimeError(f"日志读取失败：{name}")
        response = json.loads((EVIDENCE / f"{name}.stdout.bin").read_bytes())
        if response.get("success") is not True or not isinstance(response.get("data"), dict):
            raise RuntimeError(f"日志业务响应异常：{name}")
        data = response["data"]
        line_num = data.get("lineNum")
        message = data.get("message")
        if not isinstance(line_num, int) or isinstance(line_num, bool) or line_num < 0 or not isinstance(message, str):
            raise RuntimeError(f"日志分页字段异常：{name}")
        messages.append(message)
        print(f"skip={skip}, lineNum={line_num}")
        if line_num == 0:
            break
        skip += line_num
    else:
        raise RuntimeError("日志分页超过安全上限")
    (PRIVATE / "C03-full-log.txt").write_text("".join(messages), encoding="utf-8")
    (PRIVATE / "C03-log-pagination.json").write_text(json.dumps({"instanceId": instance_id, "finalSkip": skip, "complete": True}, indent=2) + "\n", encoding="utf-8")
    print(f"日志读取完成，最终偏移={skip}")


if __name__ == "__main__":
    main()
