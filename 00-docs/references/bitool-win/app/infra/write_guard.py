"""统一写入门禁（P1-11）：白名单、文件锁、WAL 备份、多文件事务、崩溃恢复。

P1 先服务 manifest 与下钻状态写入；CSV/MD/XLSX 的批量写入在后续接入。
约束：只允许写白名单根目录下的路径；wal 目录不属于业务交付物。
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import sys
import time
import uuid
from contextlib import contextmanager
from datetime import datetime
from pathlib import Path
from typing import Any, Iterator

WAL_DIR_NAME = ".wal"
LOCK_DIR_NAME = ".write-guard.lock"


class WriteGuardError(RuntimeError):
    pass


class PathNotAllowed(WriteGuardError):
    pass


class WriteTransactionError(WriteGuardError):
    pass


def file_sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _now() -> str:
    return datetime.now().isoformat(timespec="seconds")


class DirectoryLock:
    """跨平台目录锁；超时或陈旧锁（>5 分钟）可清理。"""

    def __init__(self, path: Path, timeout: float = 30.0):
        self.path = Path(path)
        self.timeout = timeout

    def __enter__(self):
        self.path.parent.mkdir(parents=True, exist_ok=True)
        deadline = time.monotonic() + self.timeout
        while True:
            try:
                self.path.mkdir()
                (self.path / "owner.json").write_text(
                    json.dumps({"pid": os.getpid(), "at": _now()}, ensure_ascii=False),
                    encoding="utf-8",
                )
                return self
            except FileExistsError:
                try:
                    age = time.time() - self.path.stat().st_mtime
                except OSError:
                    age = self.timeout + 1
                if age > 300:
                    shutil.rmtree(self.path, ignore_errors=True)
                    continue
                if time.monotonic() >= deadline:
                    raise WriteGuardError(f"获取写锁超时: {self.path}")
                time.sleep(0.05)

    def __exit__(self, exc_type, exc, tb):
        shutil.rmtree(self.path, ignore_errors=True)
        return False


class WriteGuard:
    def __init__(self, allowed_roots: list[str | Path], *, wal_root: str | Path | None = None):
        if not allowed_roots:
            raise ValueError("WriteGuard 至少需要一个白名单根目录")
        self.allowed_roots = [Path(root).resolve() for root in allowed_roots]
        self.wal_root = Path(wal_root).resolve() if wal_root else self.allowed_roots[0] / WAL_DIR_NAME

    def ensure_allowed(self, target: str | Path) -> Path:
        path = Path(target)
        resolved = path.resolve()
        for root in self.allowed_roots:
            if resolved == root or root in resolved.parents:
                return resolved
        raise PathNotAllowed(f"路径不在写入白名单内: {target} -> {resolved}")

    @contextmanager
    def transaction(self, targets: list[str | Path], label: str = "write") -> Iterator["WriteGuard"]:
        paths = [self.ensure_allowed(target) for target in targets]
        if not paths:
            raise ValueError("事务至少需要一个目标文件")
        lock = DirectoryLock(self.wal_root / LOCK_DIR_NAME)
        with lock:
            txn_id = f"{datetime.now().strftime('%Y%m%d-%H%M%S')}-{uuid.uuid4().hex[:8]}"
            txn_dir = self.wal_root / txn_id
            backup_dir = txn_dir / "backup"
            backup_dir.mkdir(parents=True, exist_ok=True)
            entries: list[dict[str, Any]] = []
            for index, path in enumerate(paths):
                path.parent.mkdir(parents=True, exist_ok=True)
                existed = path.is_file()
                backup_rel = f"{index}-{path.name}"
                if existed:
                    shutil.copy2(path, backup_dir / backup_rel)
                entries.append(
                    {
                        "path": str(path),
                        "existed": existed,
                        "backup": backup_rel if existed else None,
                        "sha256_before": file_sha256(path) if existed else None,
                    }
                )
            meta = {"txn_id": txn_id, "label": label, "status": "writing", "created_at": _now(), "entries": entries}
            (txn_dir / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
            try:
                yield self
                missing = [entry["path"] for entry in entries if not Path(entry["path"]).is_file()]
                if missing:
                    raise WriteTransactionError("事务完成后目标文件缺失: " + ", ".join(missing))
                commit = {
                    "txn_id": txn_id,
                    "label": label,
                    "committed_at": _now(),
                    "files": [
                        {"path": entry["path"], "sha256": file_sha256(Path(entry["path"]))}
                        for entry in entries
                    ],
                }
                (txn_dir / "commit.json").write_text(json.dumps(commit, ensure_ascii=False, indent=2), encoding="utf-8")
            except Exception:
                self._restore(txn_dir, backup_dir, entries)
                shutil.rmtree(txn_dir, ignore_errors=True)
                raise
            else:
                shutil.rmtree(txn_dir, ignore_errors=True)

    @staticmethod
    def _restore(txn_dir: Path, backup_dir: Path, entries: list[dict[str, Any]]) -> None:
        for entry in entries:
            path = Path(entry["path"])
            if entry["existed"] and entry.get("backup"):
                backup = backup_dir / entry["backup"]
                if backup.is_file():
                    path.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(backup, path)
            elif not entry["existed"]:
                try:
                    path.unlink()
                except FileNotFoundError:
                    pass

    def recover(self) -> list[str]:
        """恢复所有未提交事务；返回恢复的 txn_id 列表。"""
        recovered: list[str] = []
        if not self.wal_root.is_dir():
            return recovered
        for txn_dir in sorted(self.wal_root.iterdir()):
            if not txn_dir.is_dir() or txn_dir.name == LOCK_DIR_NAME:
                continue
            meta_path = txn_dir / "meta.json"
            if not meta_path.is_file() or (txn_dir / "commit.json").is_file():
                continue
            try:
                meta = json.loads(meta_path.read_text(encoding="utf-8"))
            except (OSError, ValueError):
                continue
            entries = meta.get("entries") or []
            self._restore(txn_dir, txn_dir / "backup", entries)
            shutil.rmtree(txn_dir, ignore_errors=True)
            recovered.append(str(meta.get("txn_id") or txn_dir.name))
        return recovered


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="WriteGuard 崩溃恢复")
    parser.add_argument("--root", required=True, help="白名单根目录（WAL 默认在其下 .wal）")
    parser.add_argument("--wal-root", default=None)
    args = parser.parse_args(argv)
    guard = WriteGuard([args.root], wal_root=args.wal_root)
    recovered = guard.recover()
    print(f"恢复未提交事务 {len(recovered)} 个" + (": " + ", ".join(recovered) if recovered else ""))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
