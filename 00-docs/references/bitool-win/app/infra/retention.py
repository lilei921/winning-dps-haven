"""运行数据保留策略（P2-09）：扫描旧 run / 交付包，默认只出计划不删除。

安全边界：
- 只处理 `runtime_data/env/<env>/output/<run_id>` 与 `.../delivery/<case>/<ts>`；
- 默认保留每个环境最近 N 个 run；
- 只删除早于 `--days` 的目录；
- `--apply` 前会再次校验路径位于 runtime_root 内且符合目录结构。
"""

from __future__ import annotations

import argparse
import json
import shutil
import time
from dataclasses import asdict, dataclass
from pathlib import Path


@dataclass
class Candidate:
    path: str
    kind: str
    size_bytes: int
    age_days: float
    reason: str


def _dir_size(path: Path) -> int:
    total = 0
    for item in path.rglob("*"):
        try:
            if item.is_file():
                total += item.stat().st_size
        except OSError:
            continue
    return total


def _age_days(path: Path, now: float) -> float:
    try:
        return (now - path.stat().st_mtime) / 86400
    except OSError:
        return 0.0


def scan(runtime_root: str | Path, *, days: int = 90, keep_latest: int = 20) -> list[Candidate]:
    root = Path(runtime_root)
    env_root = root / "env"
    now = time.time()
    candidates: list[Candidate] = []
    if not env_root.is_dir():
        return candidates
    for env_dir in sorted(env_root.iterdir()):
        if not env_dir.is_dir():
            continue
        output_dir = env_dir / "output"
        if output_dir.is_dir():
            runs = sorted(
                (path for path in output_dir.iterdir() if path.is_dir() and not path.is_symlink()),
                key=lambda path: path.name,
                reverse=True,
            )
            for path in runs[max(0, keep_latest) :]:
                age = _age_days(path, now)
                if age >= days:
                    candidates.append(Candidate(str(path), "run", _dir_size(path), round(age, 1), f"older_than_{days}d"))
        delivery_dir = env_dir / "delivery"
        if delivery_dir.is_dir():
            for case_dir in sorted(delivery_dir.iterdir()):
                if not case_dir.is_dir():
                    continue
                for package_dir in sorted(case_dir.iterdir()):
                    if not package_dir.is_dir():
                        continue
                    age = _age_days(package_dir, now)
                    if age >= days:
                        candidates.append(
                            Candidate(str(package_dir), "delivery", _dir_size(package_dir), round(age, 1), f"older_than_{days}d")
                        )
    return candidates


def apply(candidates: list[Candidate], runtime_root: str | Path) -> int:
    root = Path(runtime_root).resolve()
    deleted = 0
    for item in candidates:
        path = Path(item.path)
        resolved = path.resolve()
        if resolved == root or root not in resolved.parents:
            raise ValueError(f"拒绝删除 runtime_root 之外路径: {path}")
        if resolved.name.startswith("_") or resolved.parent.name in {"input", "source_sql"}:
            raise ValueError(f"拒绝删除受保护目录: {path}")
        if resolved.is_dir() and not resolved.is_symlink():
            shutil.rmtree(resolved)
            deleted += 1
    return deleted


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description="运行数据保留策略")
    parser.add_argument("--runtime-root", required=True)
    parser.add_argument("--days", type=int, default=90)
    parser.add_argument("--keep-latest", type=int, default=20)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args(argv)
    candidates = scan(args.runtime_root, days=args.days, keep_latest=args.keep_latest)
    payload = {
        "runtime_root": str(Path(args.runtime_root).resolve()),
        "days": args.days,
        "keep_latest": args.keep_latest,
        "candidates": [asdict(item) for item in candidates],
        "total_bytes": sum(item.size_bytes for item in candidates),
    }
    if args.json:
        print(json.dumps(payload, ensure_ascii=False, indent=2))
    else:
        print(f"候选 {len(candidates)} 个目录，共 {payload['total_bytes'] / 1024 / 1024:.1f} MB")
        for item in candidates:
            print(f"  {item.kind:8} {item.age_days:6.1f}d {item.size_bytes / 1024 / 1024:8.1f}MB {item.path}")
    if args.apply:
        deleted = apply(candidates, args.runtime_root)
        print(f"已删除 {deleted} 个目录")
    elif candidates:
        print("未删除；确认后加 --apply 执行。")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
