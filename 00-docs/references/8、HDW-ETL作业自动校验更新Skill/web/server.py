#!/usr/bin/env python3
"""Local Web console for the HDW-ETL debug-repair pipeline."""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import mimetypes
from pathlib import Path
import subprocess
import sys
import threading
import time
from typing import Any
from urllib.parse import parse_qs, urlparse
import uuid


ROOT = Path(__file__).resolve().parents[1]
WEB_ROOT = ROOT / "web"
STATIC_ROOT = WEB_ROOT / "static"
PIPELINE_SCRIPT = ROOT / "scripts" / "hdw_etl_debug_repair.py"
DEFAULT_HOST = "127.0.0.1"
DEFAULT_PORT = 8765
MAX_LOG_CHARS = 200_000


@dataclass
class JobRecord:
    id: str
    command: list[str]
    created_at: str
    status: str = "running"
    return_code: int | None = None
    finished_at: str | None = None
    log: str = ""
    output: dict[str, Any] | None = None
    error: str | None = None
    lock: threading.Lock = field(default_factory=threading.Lock, repr=False)

    def snapshot(self) -> dict[str, Any]:
        with self.lock:
            return {
                "id": self.id,
                "command": self.command,
                "createdAt": self.created_at,
                "status": self.status,
                "returnCode": self.return_code,
                "finishedAt": self.finished_at,
                "log": self.log,
                "output": self.output,
                "error": self.error,
            }


class JobStore:
    def __init__(self) -> None:
        self._jobs: dict[str, JobRecord] = {}
        self._lock = threading.Lock()

    def add(self, job: JobRecord) -> None:
        with self._lock:
            self._jobs[job.id] = job

    def get(self, job_id: str) -> JobRecord | None:
        with self._lock:
            return self._jobs.get(job_id)

    def list_recent(self) -> list[dict[str, Any]]:
        with self._lock:
            jobs = list(self._jobs.values())[-20:]
        return [job.snapshot() for job in reversed(jobs)]


JOBS = JobStore()


def text_value(data: dict[str, Any], key: str) -> str | None:
    value = data.get(key)
    if value is None:
        return None
    value = str(value).strip()
    return value or None


def bool_value(data: dict[str, Any], key: str) -> bool:
    return data.get(key) is True or str(data.get(key)).lower() in {"1", "true", "yes", "on"}


def repeated_text(data: dict[str, Any], key: str) -> list[str]:
    value = data.get(key)
    if value is None:
        return []
    if isinstance(value, list):
        return [str(item).strip() for item in value if str(item).strip()]
    return [item.strip() for item in str(value).replace("\n", ",").split(",") if item.strip()]


def append_option(command: list[str], option: str, value: str | None) -> None:
    if value:
        command.extend([option, value])


def build_pipeline_command(data: dict[str, Any]) -> list[str]:
    command = [sys.executable, "-B", str(PIPELINE_SCRIPT)]

    append_option(command, "--job-id", text_value(data, "jobId"))
    append_option(command, "--job-name", text_value(data, "jobName"))
    append_option(command, "--sql-dir", text_value(data, "sqlDir"))
    append_option(command, "--repair-dir", text_value(data, "repairDir"))
    append_option(command, "--profession", text_value(data, "profession"))
    append_option(command, "--config", text_value(data, "dfConfig"))
    append_option(command, "--db-config", text_value(data, "dbConfig"))
    append_option(command, "--db-connection", text_value(data, "dbConnection"))
    append_option(command, "--timestamp", text_value(data, "timestamp"))

    for transform_name in repeated_text(data, "transformNames"):
        command.extend(["--transform-name", transform_name])
    for indicator_code in repeated_text(data, "indicatorCodes"):
        command.extend(["--indicator-code", indicator_code])

    if bool_value(data, "skipRuntimeCheck"):
        command.append("--skip-runtime-check")
    if bool_value(data, "requireRuntimeCheck"):
        command.append("--require-runtime-check")
    if bool_value(data, "executeUpdate"):
        command.append("--execute-update")
    if bool_value(data, "executeDfDebug"):
        command.append("--execute-df-debug")

    if not (text_value(data, "sqlDir") or text_value(data, "jobId") or text_value(data, "jobName")):
        raise ValueError("必须填写父作业 ID/名称，或填写已有 SQL 导出目录")
    if bool_value(data, "executeUpdate") and not text_value(data, "repairDir"):
        raise ValueError("执行 DF 回写必须填写修复 SQL 目录")
    return command


def parse_json_from_log(log: str) -> dict[str, Any] | None:
    start = log.rfind("{")
    while start >= 0:
        candidate = log[start:].strip()
        try:
            parsed = json.loads(candidate)
        except json.JSONDecodeError:
            start = log.rfind("{", 0, start)
            continue
        if isinstance(parsed, dict):
            return parsed
        return None
    return None


def run_job(job: JobRecord) -> None:
    try:
        process = subprocess.Popen(
            job.command,
            cwd=str(ROOT),
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        assert process.stdout is not None
        for line in process.stdout:
            with job.lock:
                job.log = (job.log + line)[-MAX_LOG_CHARS:]
        return_code = process.wait()
        with job.lock:
            job.return_code = return_code
            job.finished_at = datetime.now().isoformat(timespec="seconds")
            job.status = "success" if return_code == 0 else "failed"
            job.output = parse_json_from_log(job.log)
    except Exception as exc:  # noqa: BLE001 - surface background worker failures to UI.
        with job.lock:
            job.status = "failed"
            job.return_code = -1
            job.finished_at = datetime.now().isoformat(timespec="seconds")
            job.error = str(exc)


def start_pipeline_job(data: dict[str, Any]) -> dict[str, Any]:
    command = build_pipeline_command(data)
    job = JobRecord(
        id=uuid.uuid4().hex,
        command=command,
        created_at=datetime.now().isoformat(timespec="seconds"),
    )
    JOBS.add(job)
    thread = threading.Thread(target=run_job, args=(job,), daemon=True)
    thread.start()
    return job.snapshot()


def safe_repo_path(raw_path: str) -> Path:
    target = Path(raw_path)
    if not target.is_absolute():
        target = ROOT / target
    resolved = target.resolve()
    allowed_roots = [ROOT.resolve(), (ROOT / "runs").resolve()]
    if not any(resolved == root or root in resolved.parents for root in allowed_roots):
        raise ValueError("path is outside repository")
    if not resolved.exists() or not resolved.is_file():
        raise FileNotFoundError(str(resolved))
    return resolved


class WebHandler(BaseHTTPRequestHandler):
    server_version = "HdwEtlDebugWeb/1.0"

    def log_message(self, format: str, *args: Any) -> None:
        sys.stderr.write("[%s] %s\n" % (self.log_date_time_string(), format % args))

    def send_json(self, status: int, value: Any) -> None:
        body = json.dumps(value, ensure_ascii=False, indent=2).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def send_text_file(self, path: Path) -> None:
        content_type = mimetypes.guess_type(str(path))[0] or "text/plain"
        body = path.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", content_type + ("; charset=utf-8" if content_type.startswith("text/") else ""))
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        parsed = urlparse(self.path)
        if parsed.path in {"/", "/index.html"}:
            self.send_text_file(STATIC_ROOT / "index.html")
            return
        if parsed.path == "/api/jobs":
            self.send_json(200, {"jobs": JOBS.list_recent()})
            return
        if parsed.path.startswith("/api/jobs/"):
            job_id = parsed.path.rsplit("/", 1)[-1]
            job = JOBS.get(job_id)
            if not job:
                self.send_json(404, {"error": "job not found"})
                return
            self.send_json(200, job.snapshot())
            return
        if parsed.path == "/api/file":
            path_values = parse_qs(parsed.query).get("path") or []
            if not path_values:
                self.send_json(400, {"error": "missing path"})
                return
            try:
                self.send_text_file(safe_repo_path(path_values[0]))
            except Exception as exc:  # noqa: BLE001 - return a readable UI error.
                self.send_json(400, {"error": str(exc)})
            return
        if parsed.path.startswith("/static/"):
            target = (STATIC_ROOT / parsed.path.removeprefix("/static/")).resolve()
            if STATIC_ROOT.resolve() == target or STATIC_ROOT.resolve() in target.parents:
                if target.exists() and target.is_file():
                    self.send_text_file(target)
                    return
        self.send_json(404, {"error": "not found"})

    def do_POST(self) -> None:
        if self.path != "/api/jobs":
            self.send_json(404, {"error": "not found"})
            return
        length = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(length).decode("utf-8") if length else "{}"
        try:
            data = json.loads(raw)
            self.send_json(200, start_pipeline_job(data))
        except Exception as exc:  # noqa: BLE001 - show validation failures in UI.
            self.send_json(400, {"error": str(exc)})


def main(argv: list[str] | None = None) -> int:
    import argparse
    import webbrowser

    parser = argparse.ArgumentParser(description="Start local HDW-ETL debug Web console")
    parser.add_argument("--host", default=DEFAULT_HOST)
    parser.add_argument("--port", type=int, default=DEFAULT_PORT)
    parser.add_argument("--no-browser", action="store_true")
    args = parser.parse_args(argv)

    server = ThreadingHTTPServer((args.host, args.port), WebHandler)
    url = f"http://{args.host}:{args.port}"
    print(json.dumps({"url": url, "root": str(ROOT)}, ensure_ascii=False, indent=2))
    if not args.no_browser:
        threading.Timer(0.8, lambda: webbrowser.open(url)).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nserver stopped")
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
