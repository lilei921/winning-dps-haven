from __future__ import annotations

import json
import threading
import uuid
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path
from typing import Any


@dataclass(frozen=True)
class RunInfo:
    run_id: str
    path: Path


class RunStore:
    TERMINAL_STATUSES = {"success", "failed", "cancelled"}

    def __init__(self, root: str | Path, stale_running_seconds: int = 300):
        self.root = Path(root)
        self.root.mkdir(parents=True, exist_ok=True)
        self._lock = threading.Lock()
        self._active_run_ids: set[str] = set()
        self._started_at = datetime.now()
        self._stale_running_seconds = max(0, int(stale_running_seconds or 0))

    def create_run(self, label: str = "") -> RunInfo:
        run_label = str(label or "run")
        run_id = f"{datetime.now().strftime('%Y%m%d-%H%M%S')}-{uuid.uuid4().hex[:8]}"
        path = self.root / run_id
        path.mkdir(parents=True, exist_ok=False)
        progress = {
            "run_id": run_id,
            "label": run_label,
            "status": "pending",
            "percent": 0,
            "current_step": "等待开始",
            "totals": {},
            "created_at": datetime.now().isoformat(timespec="seconds"),
            "updated_at": datetime.now().isoformat(timespec="seconds"),
            "cancel_requested": False,
        }
        self._write_json(path / "progress.json", progress)
        self._active_run_ids.add(run_id)
        return RunInfo(run_id=run_id, path=path)

    def run_path(self, run_id: str) -> Path:
        path = self.root / run_id
        if not path.exists():
            raise FileNotFoundError(f"运行不存在: {run_id}")
        return path

    def update_progress(self, run_id: str, **updates: Any) -> dict[str, Any]:
        with self._lock:
            path = self.run_path(run_id)
            progress = self._read_json(path / "progress.json")
            progress.update(updates)
            progress["updated_at"] = datetime.now().isoformat(timespec="seconds")
            progress["cancel_requested"] = (path / "cancel.requested").exists()
            self._write_json(path / "progress.json", progress)
            if str(progress.get("status") or "") in self.TERMINAL_STATUSES:
                self._active_run_ids.discard(run_id)
            elif str(progress.get("status") or "") == "running":
                self._active_run_ids.add(run_id)
            return progress

    def read_progress(self, run_id: str) -> dict[str, Any]:
        with self._lock:
            path = self.run_path(run_id)
            progress = self._read_json(path / "progress.json")
            progress["cancel_requested"] = (path / "cancel.requested").exists()
            return self._normalize_stale_running_progress(path, progress)

    def append_log(self, run_id: str, message: str) -> None:
        path = self.run_path(run_id)
        line = f"{datetime.now().isoformat(timespec='seconds')} {message}\n"
        with self._lock:
            with (path / "run.log").open("a", encoding="utf-8") as handle:
                handle.write(line)

    def read_logs(self, run_id: str) -> str:
        with self._lock:
            path = self.run_path(run_id) / "run.log"
            return path.read_text(encoding="utf-8") if path.exists() else ""

    def request_cancel(self, run_id: str) -> None:
        path = self.run_path(run_id)
        (path / "cancel.requested").write_text("1", encoding="utf-8")
        self.update_progress(run_id, cancel_requested=True)

    def is_cancel_requested(self, run_id: str) -> bool:
        return (self.run_path(run_id) / "cancel.requested").exists()

    def list_runs(self, limit: int = 20) -> list[dict[str, Any]]:
        with self._lock:
            items = []
            for path in sorted(self.root.iterdir(), reverse=True):
                if not path.is_dir():
                    continue
                progress_path = path / "progress.json"
                if not progress_path.exists():
                    continue
                items.append(self._normalize_stale_running_progress(path, self._read_json(progress_path)))
                if len(items) >= limit:
                    break
            return items

    def _read_json(self, path: Path) -> dict[str, Any]:
        return json.loads(path.read_text(encoding="utf-8"))

    def _write_json(self, path: Path, data: dict[str, Any]) -> None:
        path.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")

    def _parse_datetime(self, value: str) -> datetime | None:
        try:
            return datetime.fromisoformat(str(value or ""))
        except ValueError:
            return None

    def _is_stale_running_progress(self, progress: dict[str, Any]) -> bool:
        if str(progress.get("status") or "") != "running":
            return False
        run_id = str(progress.get("run_id") or "")
        if run_id in self._active_run_ids:
            return False
        created_at = self._parse_datetime(str(progress.get("created_at") or ""))
        if created_at:
            started_at = self._started_at
            if created_at.tzinfo:
                started_at = started_at.replace(tzinfo=created_at.tzinfo)
            if created_at < started_at:
                return True
        updated_at = self._parse_datetime(str(progress.get("updated_at") or ""))
        if not updated_at:
            return True
        now = datetime.now(updated_at.tzinfo) if updated_at.tzinfo else datetime.now()
        return (now - updated_at).total_seconds() >= self._stale_running_seconds

    def _normalize_stale_running_progress(self, run_dir: Path, progress: dict[str, Any]) -> dict[str, Any]:
        if not self._is_stale_running_progress(progress):
            return progress
        message = "运行进程已结束或服务已重启，任务未正常写入完成状态"
        normalized = dict(progress)
        normalized.update(
            {
                "status": "failed",
                "percent": 100,
                "current_step": "运行中断",
                "error": message,
                "updated_at": datetime.now().isoformat(timespec="seconds"),
                "cancel_requested": (run_dir / "cancel.requested").exists(),
            }
        )
        self._write_json(run_dir / "progress.json", normalized)
        self._active_run_ids.discard(str(normalized.get("run_id") or ""))
        return normalized
