"""交付物 manifest v0：为画布产物计算哈希并校验。

P0 只做“计算/记录/校验”，不改变现有写入路径；P1 由 WriteGuard 在提交时生成。
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime
from pathlib import Path
from typing import Any

from app.infra.write_guard import WriteGuard

DETAIL_SUFFIX = "_指标四层脚本明细.csv"
SUMMARY_SUFFIX = "_四层脚本汇总.md"
RULES_SUFFIX = "_生成规则说明.md"
XLSX_SUFFIX = "_交付清单.xlsx"
MANIFEST_NAME = "manifest.json"

KINDS = [
    (f"*{DETAIL_SUFFIX}", "detail_csv"),
    (f"*{SUMMARY_SUFFIX}", "summary_md"),
    (f"*{RULES_SUFFIX}", "rules_md"),
    (f"*{XLSX_SUFFIX}", "delivery_xlsx"),
]


def file_sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def collect_artifacts(canvas_dir: str | Path) -> list[dict[str, Any]]:
    root = Path(canvas_dir)
    artifacts: list[dict[str, Any]] = []
    for pattern, kind in KINDS:
        for path in sorted(root.glob(pattern)):
            if not path.is_file():
                continue
            stat = path.stat()
            artifacts.append(
                {
                    "path": path.name,
                    "kind": kind,
                    "sha256": file_sha256(path),
                    "size": stat.st_size,
                }
            )
    return artifacts


def build_manifest(
    canvas_dir: str | Path,
    *,
    case_id: str | None = None,
    run_id: str | None = None,
    generator_path: str | Path | None = None,
) -> dict[str, Any]:
    root = Path(canvas_dir)
    generator = None
    if generator_path:
        generator_file = Path(generator_path)
        generator = {
            "name": generator_file.name,
            "sha256": file_sha256(generator_file) if generator_file.is_file() else "",
        }
    return {
        "schema_version": 1,
        "case_id": case_id,
        "run_id": run_id,
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "generator": generator,
        "artifacts": collect_artifacts(root),
        "approvals": [],
    }


def write_manifest(canvas_dir: str | Path, **kwargs: Any) -> Path:
    root = Path(canvas_dir)
    manifest = build_manifest(root, **kwargs)
    target = root / MANIFEST_NAME
    with WriteGuard([root]).transaction([target], label="manifest"):
        target.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return target


def verify_manifest(canvas_dir: str | Path, manifest_path: str | Path | None = None) -> list[str]:
    root = Path(canvas_dir)
    path = Path(manifest_path) if manifest_path else root / MANIFEST_NAME
    if not path.is_file():
        return [f"manifest 不存在: {path}"]
    try:
        manifest = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        return [f"manifest 无法解析: {exc}"]
    problems: list[str] = []
    for artifact in manifest.get("artifacts", []):
        target = root / str(artifact.get("path") or "")
        if not target.is_file():
            problems.append(f"交付物缺失: {artifact.get('path')}")
            continue
        if artifact.get("sha256") and file_sha256(target) != artifact["sha256"]:
            problems.append(f"哈希不一致: {artifact.get('path')}")
    return problems


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="画布交付物 manifest v0")
    sub = parser.add_subparsers(dest="command", required=True)
    capture = sub.add_parser("capture")
    capture.add_argument("--canvas-dir", required=True)
    capture.add_argument("--case-id", default=None)
    capture.add_argument("--run-id", default=None)
    capture.add_argument("--generator", default=None)
    verify = sub.add_parser("verify")
    verify.add_argument("--canvas-dir", required=True)
    verify.add_argument("--manifest", default=None)
    args = parser.parse_args(argv)

    if args.command == "capture":
        target = write_manifest(
            args.canvas_dir,
            case_id=args.case_id,
            run_id=args.run_id,
            generator_path=args.generator,
        )
        manifest = json.loads(target.read_text(encoding="utf-8"))
        print(f"manifest 已写入 {target}，{len(manifest['artifacts'])} 个交付物")
        return 0

    problems = verify_manifest(args.canvas_dir, args.manifest)
    if problems:
        print(f"manifest 校验失败：{len(problems)} 项")
        for item in problems:
            print(f"  - {item}")
        return 1
    print("manifest 校验通过")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
