"""本地密钥生成（P2-02）：审批 HMAC 密钥。

只生成高熵随机密钥并以 0600 写入；不读取/打印密钥内容。
"""

from __future__ import annotations

import argparse
import os
import secrets as random_secrets
from pathlib import Path


def generate_approval_key(path: str | Path, *, force: bool = False, length: int = 64) -> Path:
    target = Path(path)
    if target.exists() and not force:
        raise FileExistsError(f"密钥文件已存在: {target}（如需轮换请加 --force）")
    target.parent.mkdir(parents=True, exist_ok=True)
    try:
        os.chmod(target.parent, 0o700)
    except OSError:
        pass
    value = random_secrets.token_hex(max(16, length // 2)).encode("ascii") + b"\n"
    flags = os.O_WRONLY | os.O_CREAT | os.O_TRUNC
    fd = os.open(target, flags, 0o600)
    try:
        os.write(fd, value)
    finally:
        os.close(fd)
    try:
        os.chmod(target, 0o600)
    except OSError:
        pass
    return target


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description="生成本地审批 HMAC 密钥")
    parser.add_argument("--path", default=".secrets/approval.key")
    parser.add_argument("--force", action="store_true", help="覆盖已有密钥（会使旧审批签名失效）")
    parser.add_argument("--length", type=int, default=64)
    args = parser.parse_args(argv)
    target = generate_approval_key(args.path, force=args.force, length=args.length)
    print(f"已生成 {target}（0600）。请设置 METRICS_APPROVAL_KEY_FILE={target}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
