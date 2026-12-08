"""构建信息（P2 运维可见性）：版本、提交、Case schema、生成器哈希。"""

from __future__ import annotations

import re
from pathlib import Path

from app.engine.generator.adapter import LegacyGeneratorAdapter
from app.infra.case_store import SCHEMA_VERSION

ROOT = Path(__file__).resolve().parents[2]


def app_version() -> str:
    path = ROOT / "pyproject.toml"
    try:
        match = re.search(r'^version\s*=\s*"([^"]+)"', path.read_text(encoding="utf-8"), re.MULTILINE)
        return match.group(1) if match else "0.0.0"
    except OSError:
        return "0.0.0"


def git_commit() -> str:
    git = ROOT / ".git"
    try:
        head = (git / "HEAD").read_text(encoding="utf-8").strip()
        if head.startswith("ref: "):
            ref = head[5:]
            ref_path = git / ref
            if ref_path.is_file():
                return ref_path.read_text(encoding="utf-8").strip()[:12]
            packed = git / "packed-refs"
            if packed.is_file():
                for line in packed.read_text(encoding="utf-8").splitlines():
                    if line.endswith(" " + ref):
                        return line.split()[0][:12]
            return ""
        return head[:12]
    except OSError:
        return ""


def build_info() -> dict:
    return {
        "version": app_version(),
        "git_commit": git_commit(),
        "case_schema": SCHEMA_VERSION,
        "generator": LegacyGeneratorAdapter.generator_version(),
    }
