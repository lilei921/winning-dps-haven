from __future__ import annotations

import sys
from pathlib import Path
from typing import Any


SOURCE_PROJECT_ROOT = Path(__file__).resolve().parents[2]
TOOL_PROJECT_ROOT = Path(sys.executable).resolve().parent if getattr(sys, "frozen", False) else SOURCE_PROJECT_ROOT


def normalize_project_root(project_root: str | Path | None = None) -> Path:
    if project_root is None or str(project_root).strip() == "":
        return TOOL_PROJECT_ROOT.resolve()
    return Path(project_root).expanduser().resolve()


def resolve_project_path(path: Any, project_root: str | Path | None = None) -> Path:
    raw = Path(path).expanduser()
    if raw.is_absolute():
        return raw
    return (normalize_project_root(project_root) / raw).resolve()


def resolve_optional_project_path(path: Any, project_root: str | Path | None = None) -> Path | None:
    if path is None or str(path).strip() == "":
        return None
    return resolve_project_path(path, project_root)
