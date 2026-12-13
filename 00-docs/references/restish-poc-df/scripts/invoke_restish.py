"""以二进制方式捕获 Restish 原始输出，避免 PowerShell 文本重定向改写报文。"""

import argparse
import json
from datetime import datetime, timezone
from pathlib import Path
import subprocess


PRIVATE = Path(__file__).resolve().parents[1] / "private"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("name", help="本次调用的本地证据名称")
    parser.add_argument("args", nargs=argparse.REMAINDER, help="Restish API 命令及参数")
    args = parser.parse_args()
    command_args = args.args
    if command_args[:1] == ["--"]:
        command_args = command_args[1:]
    if not command_args:
        parser.error("缺少 Restish API 命令")

    command = [
        "restish",
        "--rsh-config", str(PRIVATE / "config.json"),
        "--rsh-profile", "dev",
        *command_args,
        "--rsh-retry", "0",
        "--rsh-no-cache",
    ]
    completed = subprocess.run(command, cwd=PRIVATE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    evidence = PRIVATE / "evidence"
    evidence.mkdir(exist_ok=True)
    (evidence / f"{args.name}.stdout.bin").write_bytes(completed.stdout)
    (evidence / f"{args.name}.stderr.bin").write_bytes(completed.stderr)
    metadata = {
        "name": args.name,
        "time": datetime.now(timezone.utc).isoformat(),
        "exitCode": completed.returncode,
        "apiCommand": command_args,
        "retry": 0,
        "cache": False,
        "stdoutBytes": len(completed.stdout),
        "stderrBytes": len(completed.stderr),
    }
    (evidence / f"{args.name}.meta.json").write_text(
        json.dumps(metadata, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"Restish exit={completed.returncode}; stdout={len(completed.stdout)} bytes; evidence={args.name}")
    raise SystemExit(completed.returncode)


if __name__ == "__main__":
    main()
