"""A11 最薄 Agent 执行入口：仅允许明确授权的操作，不透传 Restish 全局参数。"""

import argparse
import os
from pathlib import Path
import shutil
import subprocess


ALLOWED_OPERATIONS = {
    ("service-a", "alpha-operation"),
    ("service-b", "beta-operation"),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", required=True, type=Path)
    parser.add_argument("--profile", default="dev", choices=("dev", "denied"))
    parser.add_argument("api")
    parser.add_argument("operation")
    args = parser.parse_args()

    if (args.api, args.operation) not in ALLOWED_OPERATIONS:
        print(f"操作未获 Agent 执行入口授权: {args.api} {args.operation}", file=os.sys.stderr)
        return 2
    executable = os.environ.get("RESTISH_BIN") or shutil.which("restish")
    if not executable:
        print("找不到 restish", file=os.sys.stderr)
        return 2
    completed = subprocess.run([
        executable, "--rsh-config", str(args.config.resolve()),
        "--rsh-profile", args.profile, args.api, args.operation, "--rsh-no-cache",
    ], check=False)
    return completed.returncode


if __name__ == "__main__":
    raise SystemExit(main())
