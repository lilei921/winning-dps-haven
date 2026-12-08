from __future__ import annotations

import hashlib
import json
import os
import shutil
import tempfile
import threading
import uuid
from contextlib import contextmanager
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Iterable

from .environment_config import normalize_profile_key


RUNTIME_LAYOUT_VERSION = 1
ENVIRONMENT_DIRECTORY_NAME = "env"
RUNTIME_SUBDIRECTORIES = ("input", "source_sql", "output")
MIGRATION_MANIFEST_FILENAME = "_legacy_migration.json"
INCOMPLETE_MANIFEST_FILENAME = "_legacy_migration_incomplete.json"
_PROCESS_LOCKS: dict[str, threading.Lock] = {}
_PROCESS_LOCKS_GUARD = threading.Lock()


@dataclass(frozen=True)
class EnvironmentRuntimeSpace:
    runtime_data_root: Path
    profile_key: str
    root: Path
    input_root: Path
    source_sql_root: Path
    output_root: Path
    metadata_path: Path


class RuntimeMigrationConflict(ValueError):
    def __init__(self, conflicts: list[dict[str, str]]):
        self.conflicts = conflicts
        paths = "、".join(item["relative_path"] for item in conflicts[:5])
        suffix = " 等" if len(conflicts) > 5 else ""
        super().__init__(f"目标环境存在内容不同的同名文件，迁移已停止: {paths}{suffix}")


def resolve_environment_runtime_space(
    runtime_data_root: str | Path,
    profile_key: str,
) -> EnvironmentRuntimeSpace:
    raw_base = Path(runtime_data_root).expanduser()
    if raw_base.is_symlink():
        raise ValueError("runtime_data 根目录不能是符号链接")
    base = raw_base.resolve()
    raw_key = str(profile_key or "").strip()
    if "/" in raw_key or "\\" in raw_key or raw_key in {".", ".."}:
        raise ValueError("环境 key 不能包含路径分隔符")
    key = normalize_profile_key(profile_key)
    environments_candidate = base / ENVIRONMENT_DIRECTORY_NAME
    if environments_candidate.is_symlink():
        raise ValueError(f"{ENVIRONMENT_DIRECTORY_NAME} 目录不能是符号链接")
    environments_root = environments_candidate.resolve()
    root_candidate = environments_candidate / key
    if root_candidate.is_symlink():
        raise ValueError("环境运行目录不能是符号链接")
    root = root_candidate.resolve()
    if root.parent != environments_root:
        raise ValueError("环境运行目录越界")
    return EnvironmentRuntimeSpace(
        runtime_data_root=base,
        profile_key=key,
        root=root,
        input_root=root / "input",
        source_sql_root=root / "source_sql",
        output_root=root / "output",
        metadata_path=root / "_environment.json",
    )


def ensure_environment_runtime_space(
    runtime_data_root: str | Path,
    profile_key: str,
    profile_name: str,
) -> EnvironmentRuntimeSpace:
    space = resolve_environment_runtime_space(runtime_data_root, profile_key)
    space.root.mkdir(parents=True, exist_ok=True)
    with _environment_lock(space.root):
        _ensure_environment_runtime_space_locked(space, profile_name)
    return space


def migrate_legacy_runtime_data(
    runtime_data_root: str | Path,
    profile_key: str,
    profile_name: str,
    legacy_roots: dict[str, str | Path],
) -> dict[str, Any]:
    """Transactionally copy legacy data into one explicitly selected environment."""
    space = resolve_environment_runtime_space(runtime_data_root, profile_key)
    space.root.mkdir(parents=True, exist_ok=True)
    normalized_sources = _normalize_legacy_roots(legacy_roots)
    _validate_migration_roots(space, normalized_sources)
    with _environment_lock(space.root):
        _ensure_environment_runtime_space_locked(space, profile_name)
        return _migrate_locked(space, profile_name, normalized_sources)


def _ensure_environment_runtime_space_locked(
    space: EnvironmentRuntimeSpace,
    profile_name: str,
) -> None:
    environments_root = space.runtime_data_root / ENVIRONMENT_DIRECTORY_NAME
    if environments_root.is_symlink():
        raise ValueError(f"{ENVIRONMENT_DIRECTORY_NAME} 目录不能是符号链接")
    _reject_symlinks_below(space.root, include_root=True)
    for dirname in RUNTIME_SUBDIRECTORIES:
        target = space.root / dirname
        if target.is_symlink():
            raise ValueError(f"环境运行子目录不能是符号链接: {dirname}")
        target.mkdir(parents=True, exist_ok=True)
    now = _utc_now()
    existing: dict[str, Any] = {}
    if space.metadata_path.exists():
        if space.metadata_path.is_symlink():
            raise ValueError("_environment.json 不能是符号链接")
        existing = json.loads(space.metadata_path.read_text(encoding="utf-8"))
    desired = {
        "environment_key": space.profile_key,
        "environment_name": str(profile_name or space.profile_key),
        "created_at": str(existing.get("created_at") or now),
        "updated_at": str(existing.get("updated_at") or now),
        "data_layout_version": RUNTIME_LAYOUT_VERSION,
    }
    stable_fields = ("environment_key", "environment_name", "created_at", "data_layout_version")
    if existing and all(existing.get(field) == desired[field] for field in stable_fields):
        return
    desired["updated_at"] = now
    _write_json_atomic(space.metadata_path, desired)


def _migrate_locked(
    space: EnvironmentRuntimeSpace,
    profile_name: str,
    normalized_sources: dict[str, Path],
) -> dict[str, Any]:
    migration_id = uuid.uuid4().hex
    staging_root = space.root / ".migration-staging" / migration_id
    file_plan: list[dict[str, Any]] = []
    conflicts: list[dict[str, str]] = []
    skipped = 0
    source_records: dict[str, dict[str, Any]] = {}
    created_targets: list[Path] = []
    created_directories: list[Path] = []
    staging_root.mkdir(parents=True, exist_ok=False)
    try:
        for category, source_root in normalized_sources.items():
            target_root = getattr(space, f"{category}_root")
            _reject_symlinks_below(source_root, include_root=True)
            _reject_symlinks_below(target_root, include_root=True)
            source_directories = list(_iter_directories_strict(source_root))
            source_files = list(_iter_files_strict(source_root))
            directory_items = [path.relative_to(source_root).as_posix() for path in source_directories]
            for source_directory in source_directories:
                relative = source_directory.relative_to(source_root)
                target_directory = target_root / relative
                _validate_target_path(target_root, target_directory)
                if target_directory.exists() and not target_directory.is_dir():
                    conflicts.append(
                        {
                            "category": category,
                            "relative_path": relative.as_posix(),
                            "source_sha256": "directory",
                            "target_sha256": "non-directory",
                        }
                    )
            source_items: list[dict[str, str]] = []
            for source_file in source_files:
                relative = source_file.relative_to(source_root)
                source_hash = _file_sha256(source_file)
                source_items.append({"path": relative.as_posix(), "sha256": source_hash})
                target_file = target_root / relative
                _validate_target_path(target_root, target_file)
                if target_file.exists():
                    target_hash = _file_sha256(target_file)
                    if target_hash == source_hash:
                        skipped += 1
                        continue
                    conflicts.append(_conflict(category, relative, source_hash, target_hash))
                    continue
                staged_file = staging_root / category / relative
                staged_file.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(source_file, staged_file, follow_symlinks=False)
                staged_hash = _file_sha256(staged_file)
                if staged_hash != source_hash:
                    raise RuntimeError(f"暂存文件校验失败: {category}/{relative.as_posix()}")
                file_plan.append(
                    {
                        "category": category,
                        "relative": relative,
                        "source": source_file,
                        "source_hash": source_hash,
                        "target_root": target_root,
                        "target": target_file,
                        "staged": staged_file,
                    }
                )
            source_records[category] = {
                "source": category,
                "target": f"runtime_data/{ENVIRONMENT_DIRECTORY_NAME}/{space.profile_key}/{category}",
                "file_count": len(source_items),
                "directory_count": len(directory_items),
                "sha256": _items_tree_sha256(source_items),
                "files": source_items,
                "directories": directory_items,
            }
        if conflicts:
            raise RuntimeMigrationConflict(conflicts)

        # Revalidate both sides after staging. This catches source mutation and
        # target files created by another process before anything is published.
        for item in file_plan:
            if item["source"].is_symlink() or _file_sha256(item["source"]) != item["source_hash"]:
                raise RuntimeError(
                    f"迁移期间源文件发生变化: {item['category']}/{item['relative'].as_posix()}"
                )
            target = item["target"]
            _validate_target_path(item["target_root"], target)
            if target.exists():
                target_hash = _file_sha256(target)
                raise RuntimeMigrationConflict(
                    [_conflict(item["category"], item["relative"], item["source_hash"], target_hash)]
                )

        # Publish a logical-path-only marker before any target becomes visible.
        # Consumers can treat its presence as "migration not yet complete";
        # success removes it only after the verified manifest is durable.
        _write_json_atomic(
            space.root / INCOMPLETE_MANIFEST_FILENAME,
            {
                "migration_id": migration_id,
                "environment_key": space.profile_key,
                "started_at": _utc_now(),
                "status": "in_progress",
                "planned_file_count": len(file_plan),
            },
        )
        for category, source_root in normalized_sources.items():
            target_root = getattr(space, f"{category}_root")
            for source_directory in _iter_directories_strict(source_root):
                target_directory = target_root / source_directory.relative_to(source_root)
                if not target_directory.exists():
                    target_directory.mkdir()
                    created_directories.append(target_directory)
        for item in file_plan:
            target = item["target"]
            target.parent.mkdir(parents=True, exist_ok=True)
            _validate_target_path(item["target_root"], target)
            try:
                # Hard-link publication is atomic and never overwrites an
                # existing target. Staging lives in the same environment tree.
                os.link(item["staged"], target, follow_symlinks=False)
            except FileExistsError:
                target_hash = _file_sha256(target) if target.is_file() and not target.is_symlink() else "invalid"
                raise RuntimeMigrationConflict(
                    [_conflict(item["category"], item["relative"], item["source_hash"], target_hash)]
                )
            created_targets.append(target)
            if _file_sha256(target) != item["source_hash"]:
                raise RuntimeError(
                    f"目标文件落位后校验失败: {item['category']}/{item['relative'].as_posix()}"
                )

        manifest = {
            "migration_id": migration_id,
            "environment_key": space.profile_key,
            "environment_name": str(profile_name or space.profile_key),
            "completed_at": _utc_now(),
            "status": "complete",
            "mode": "copy",
            "legacy_preserved": True,
            "sources": source_records,
            "copied_file_count": len(file_plan),
            "copied_directory_count": len(created_directories),
            "skipped_identical_file_count": skipped,
            "conflict_file_count": 0,
            "hash_verified": True,
        }
        _write_json_atomic(space.root / MIGRATION_MANIFEST_FILENAME, manifest)
        incomplete = space.root / INCOMPLETE_MANIFEST_FILENAME
        if incomplete.exists() and not incomplete.is_symlink():
            incomplete.unlink()
        return manifest
    except Exception as exc:
        rollback_errors: list[str] = []
        for target in reversed(created_targets):
            try:
                target.unlink()
            except FileNotFoundError:
                pass
            except Exception as rollback_exc:
                rollback_errors.append(str(rollback_exc))
        for directory in reversed(created_directories):
            try:
                directory.rmdir()
            except FileNotFoundError:
                pass
            except OSError:
                # A concurrent writer may have populated it; never remove
                # content that this migration did not create.
                pass
        incomplete = {
            "migration_id": migration_id,
            "environment_key": space.profile_key,
            "failed_at": _utc_now(),
            "status": "incomplete",
            "published_file_count_before_rollback": len(created_targets),
            "rollback_error_count": len(rollback_errors),
            "error_type": type(exc).__name__,
        }
        _write_json_atomic(space.root / INCOMPLETE_MANIFEST_FILENAME, incomplete)
        raise
    finally:
        shutil.rmtree(staging_root, ignore_errors=True)
        staging_parent = staging_root.parent
        try:
            staging_parent.rmdir()
        except OSError:
            pass


def _normalize_legacy_roots(legacy_roots: dict[str, str | Path]) -> dict[str, Path]:
    unknown = set(legacy_roots) - set(RUNTIME_SUBDIRECTORIES)
    if unknown:
        raise ValueError(f"不支持的历史目录类型: {', '.join(sorted(unknown))}")
    result: dict[str, Path] = {}
    for category in RUNTIME_SUBDIRECTORIES:
        value = legacy_roots.get(category)
        if value is None:
            continue
        raw_source = Path(value).expanduser()
        if raw_source.is_symlink():
            raise ValueError(f"历史目录不能是符号链接: {category}")
        source = raw_source.resolve()
        if source.exists() and not source.is_dir():
            raise ValueError(f"历史目录不是文件夹: {category}")
        result[category] = source
    return result


def _validate_migration_roots(
    space: EnvironmentRuntimeSpace,
    sources: dict[str, Path],
) -> None:
    """Reject source/target overlap before staging can make the source tree grow."""
    environment_root = space.root.resolve()
    for category, source in sources.items():
        source_root = source.resolve()
        if source_root == environment_root:
            raise ValueError(f"历史目录不能与环境运行目录相同: {category}")
        if environment_root.is_relative_to(source_root):
            raise ValueError(f"历史目录不能包含环境运行目录: {category}")
        if source_root.is_relative_to(environment_root):
            raise ValueError(f"历史目录不能位于环境运行目录内: {category}")


def _iter_files_strict(root: Path) -> Iterable[Path]:
    if not root.exists():
        return ()
    paths: list[Path] = []
    for path in sorted(root.rglob("*")):
        if path.is_symlink():
            raise ValueError(f"迁移目录中不允许符号链接: {path.relative_to(root).as_posix()}")
        resolved = path.resolve()
        if not resolved.is_relative_to(root):
            raise ValueError("迁移源路径越界")
        if path.is_file():
            paths.append(path)
    return paths


def _iter_directories_strict(root: Path) -> Iterable[Path]:
    if not root.exists():
        return ()
    paths: list[Path] = []
    for path in sorted(root.rglob("*"), key=lambda item: (len(item.parts), item.as_posix())):
        if path.is_symlink():
            raise ValueError(f"迁移目录中不允许符号链接: {path.relative_to(root).as_posix()}")
        resolved = path.resolve()
        if not resolved.is_relative_to(root):
            raise ValueError("迁移源路径越界")
        if path.is_dir():
            paths.append(path)
    return paths


def _reject_symlinks_below(root: Path, include_root: bool = False) -> None:
    if include_root and root.is_symlink():
        raise ValueError(f"路径不能是符号链接: {root.name}")
    if not root.exists():
        return
    for path in root.rglob("*"):
        if path.is_symlink():
            raise ValueError(f"路径中不允许符号链接: {path.relative_to(root).as_posix()}")


def _validate_target_path(target_root: Path, target: Path) -> None:
    root = target_root.resolve()
    if target_root.is_symlink():
        raise ValueError("目标根目录不能是符号链接")
    relative = target.relative_to(target_root)
    cursor = target_root
    for part in relative.parts[:-1]:
        cursor = cursor / part
        if cursor.is_symlink():
            raise ValueError(f"目标路径中不允许符号链接: {relative.as_posix()}")
    parent = target.parent.resolve()
    if parent != root and not parent.is_relative_to(root):
        raise ValueError("迁移目标路径越界")
    if target.is_symlink():
        raise ValueError(f"目标文件不能是符号链接: {relative.as_posix()}")


def _conflict(category: str, relative: Path, source_hash: str, target_hash: str) -> dict[str, str]:
    return {
        "category": category,
        "relative_path": relative.as_posix(),
        "source_sha256": source_hash,
        "target_sha256": target_hash,
    }


def _items_tree_sha256(items: Iterable[dict[str, str]]) -> str:
    digest = hashlib.sha256()
    for item in items:
        digest.update(item["path"].encode("utf-8"))
        digest.update(b"\0")
        digest.update(item["sha256"].encode("ascii"))
        digest.update(b"\n")
    return digest.hexdigest()


def _file_sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _write_json_atomic(path: Path, data: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    descriptor, temporary_name = tempfile.mkstemp(prefix=f".{path.name}.", suffix=".tmp", dir=path.parent)
    temporary = Path(temporary_name)
    try:
        with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
            json.dump(data, handle, ensure_ascii=False, indent=2)
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temporary, path)
    finally:
        try:
            temporary.unlink()
        except FileNotFoundError:
            pass


@contextmanager
def _environment_lock(environment_root: Path):
    key = str(environment_root.resolve())
    with _PROCESS_LOCKS_GUARD:
        process_lock = _PROCESS_LOCKS.setdefault(key, threading.Lock())
    with process_lock:
        lock_path = environment_root / ".runtime.lock"
        if lock_path.is_symlink():
            raise ValueError("环境锁文件不能是符号链接")
        lock_path.parent.mkdir(parents=True, exist_ok=True)
        with lock_path.open("a+b") as handle:
            _lock_file(handle)
            try:
                yield
            finally:
                _unlock_file(handle)


def _lock_file(handle) -> None:
    if os.name == "nt":
        import msvcrt

        handle.seek(0)
        if handle.seek(0, os.SEEK_END) == 0:
            handle.write(b"\0")
            handle.flush()
        handle.seek(0)
        msvcrt.locking(handle.fileno(), msvcrt.LK_LOCK, 1)
    else:
        import fcntl

        fcntl.flock(handle.fileno(), fcntl.LOCK_EX)


def _unlock_file(handle) -> None:
    if os.name == "nt":
        import msvcrt

        handle.seek(0)
        msvcrt.locking(handle.fileno(), msvcrt.LK_UNLCK, 1)
    else:
        import fcntl

        fcntl.flock(handle.fileno(), fcntl.LOCK_UN)


def _utc_now() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="seconds")
