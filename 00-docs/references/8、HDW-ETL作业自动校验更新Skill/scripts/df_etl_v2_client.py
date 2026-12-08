#!/usr/bin/env python3
"""DataFactory ETL v2 API client (job / task / step model).

The 2026+ DataFactory build served as ``/webui-integration`` no longer exposes
``/dataIntegration/api/v1/dfDiJob/*``. It exposes a job/task model instead:

* ``POST /dataintegration/api/v1/job/pageEtlJob``   -> job list
* ``POST /dataintegration/api/v1/job/getJobDetail`` -> job + ``tasks[]`` (needs ``id`` + ``orgId``)
* ``POST /dataintegration/api/v1/task/getTaskDetail`` -> task + ``stepList[]`` (+ ``hopList[]``)
* ``POST /dataintegration/api/v1/task/saveTaskDf``  -> save a DF task

SQL for a script step lives in ``stepList[i].sqlScript`` where
``stepType == "ExecuteScript"``.

This module only implements transport, lookup and transformation helpers; it has
no CLI and never writes unless the caller explicitly invokes ``save_task_df``.
"""

from __future__ import annotations

import argparse
import copy
from dataclasses import dataclass, field
import json
import os
import urllib.error
import urllib.request
from typing import Any, Callable

import df_job_client


API_PREFIX = "/dataintegration"
JOB_LIST_PATH = f"{API_PREFIX}/api/v1/job/pageEtlJob"
JOB_DETAIL_PATH = f"{API_PREFIX}/api/v1/job/getJobDetail"
TASK_DETAIL_PATH = f"{API_PREFIX}/api/v1/task/getTaskDetail"
TASK_SAVE_DF_PATH = f"{API_PREFIX}/api/v1/task/saveTaskDf"

EXECUTE_SCRIPT_STEP = "ExecuteScript"
DEFAULT_PAGE_SIZE = 1000
DEFAULT_TIMEOUT = 90

Transport = Callable[[str, dict[str, str], bytes], Any]


class EtlV2Error(RuntimeError):
    """Raised for transport, API-envelope or contract errors."""


@dataclass
class V2Session:
    base_url: str
    headers: dict[str, str]
    org_id: str
    user_id: str = ""
    transport: Transport | None = field(default=None, repr=False)


def error_message(response: dict[str, Any]) -> str:
    detail = response.get("errorDetail")
    if isinstance(detail, dict):
        for key in ("message", "code", "detailMsg"):
            value = detail.get(key)
            if value:
                return str(value)
    for key in ("warnMsg", "message"):
        value = response.get(key)
        if value:
            return str(value)
    return "unknown DataFactory error"


def _http_post(url: str, headers: dict[str, str], body: bytes) -> Any:
    request = urllib.request.Request(url, data=body, headers=headers, method="POST")
    try:
        with urllib.request.urlopen(request, timeout=DEFAULT_TIMEOUT) as response:
            raw = response.read().decode("utf-8")
    except urllib.error.HTTPError as exc:
        raw = exc.read().decode("utf-8", errors="replace")
        raise EtlV2Error(f"HTTP {exc.code} for {url}: {raw[:400]}") from exc
    except urllib.error.URLError as exc:
        raise EtlV2Error(f"connection failed for {url}: {exc.reason}") from exc
    return json.loads(raw)


def post(session: V2Session, path: str, payload: dict[str, Any]) -> Any:
    """POST a JSON payload and unwrap ``data``; raise EtlV2Error on failure."""
    body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    transport = session.transport or _http_post
    response = transport(session.base_url.rstrip("/") + path, session.headers, body)
    if not isinstance(response, dict):
        raise EtlV2Error(f"unexpected response for {path}: {str(response)[:200]}")
    if not response.get("success"):
        raise EtlV2Error(f"{path} failed: {error_message(response)}")
    return response.get("data")


def resolve_password(settings: dict[str, Any]) -> tuple[str, bool]:
    """Return (password, already_encrypted) following the legacy client rules."""
    if settings.get("encrypted_password"):
        return str(settings["encrypted_password"]), True
    if settings.get("password_env"):
        value = os.environ.get(str(settings["password_env"]))
        if value is None:
            raise SystemExit(f"environment variable {settings['password_env']} is not set")
        return value, False
    if settings.get("password"):
        return str(settings["password"]), False
    raise SystemExit("password missing in login config; set password, password_env or --password-env")


def build_session(args: argparse.Namespace) -> V2Session:
    """Log in through the portal service and return an authenticated session."""
    config_path = getattr(args, "config", None) or str(df_job_client.DEFAULT_CONFIG_PATH)
    config = df_job_client.load_login_config(config_path, required=True)
    settings = df_job_client.resolve_login_settings(args, config)
    password, password_is_encrypted = resolve_password(settings)
    payload = df_job_client.build_login_payload(
        user_id=settings["user_id"],
        password=password,
        org_id=settings["org_id"],
        password_is_encrypted=password_is_encrypted,
    )
    result = df_job_client.request_json(
        "POST",
        settings["base_url"].rstrip("/") + df_job_client.LOGIN_ENDPOINT,
        headers={"Content-Type": "application/json", "X-LOCALE": settings["locale"]},
        data=payload,
    )
    env = df_job_client.extract_login_auth_env(
        result,
        org_id=settings["org_id"],
        tokey=settings["tokey"],
        locale=settings["locale"],
    )
    headers = df_job_client.build_headers(
        env["DF_TOKEN"],
        tokey=env.get("DF_TOKEY", "datafactory"),
        ticket=env.get("DF_TICKET"),
        accept_system_org=env.get("DF_ACCEPT_SYSTEM_ORG"),
        locale=env.get("DF_LOCALE", df_job_client.DEFAULT_LOCALE),
    )
    return V2Session(
        base_url=settings["base_url"].rstrip("/"),
        headers=headers,
        org_id=str(env.get("DF_ACCEPT_SYSTEM_ORG") or settings["org_id"]),
        user_id=str(settings["user_id"]),
    )


def session_from_env(args: argparse.Namespace) -> V2Session:
    """Build a session from DF_* environment variables instead of logging in."""
    base_url = getattr(args, "base_url", None) or df_job_client.DEFAULT_BASE_URL
    return V2Session(
        base_url=str(base_url).rstrip("/"),
        headers=df_job_client.auth_headers_from_env(),
        org_id=str(os.environ.get("DF_ACCEPT_SYSTEM_ORG") or ""),
        user_id="",
    )


def list_jobs(session: V2Session) -> list[dict[str, Any]]:
    """Return every ETL job visible to the current org.

    The v2 endpoint ignores ``queryParams`` and pagination, so filtering is done
    locally by the callers.
    """
    data = post(
        session,
        JOB_LIST_PATH,
        {"pageNum": 1, "pageSize": DEFAULT_PAGE_SIZE, "queryParams": {}},
    )
    if isinstance(data, list):
        return [row for row in data if isinstance(row, dict)]
    if isinstance(data, dict):
        for key in ("records", "rows", "list", "data"):
            rows = data.get(key)
            if isinstance(rows, list):
                return [row for row in rows if isinstance(row, dict)]
    return []


def get_job(session: V2Session, job_id: str | int) -> dict[str, Any]:
    """Fetch a job including its ``tasks[]``.

    ``orgId`` is mandatory: without it the endpoint returns an empty job with
    ``tasks=[]``, and sending ``jobId`` instead of ``id`` fails with
    ``非隶属机构，无操作权限``.
    """
    payload = {"id": str(job_id)}
    if session.org_id:
        payload["orgId"] = session.org_id
    data = post(session, JOB_DETAIL_PATH, payload)
    if not isinstance(data, dict) or not data.get("id"):
        raise EtlV2Error(f"job detail is empty for id={job_id}")
    return data


def get_task(session: V2Session, task_id: str | int) -> dict[str, Any]:
    payload = {"id": str(task_id)}
    if session.org_id:
        payload["orgId"] = session.org_id
    data = post(session, TASK_DETAIL_PATH, payload)
    if not isinstance(data, dict) or not data.get("id"):
        raise EtlV2Error(f"task detail is empty for id={task_id}")
    return data


def find_job(
    session: V2Session,
    *,
    job_id: str | int | None = None,
    job_name: str | None = None,
) -> dict[str, Any]:
    if job_id:
        job = get_job(session, job_id)
        if job_name and job.get("jobName") != job_name:
            raise EtlV2Error(
                f"job name mismatch: expected {job_name!r}, got {job.get('jobName')!r}"
            )
        return job
    if not job_name:
        raise EtlV2Error("either job_id or job_name is required")
    matches = [row for row in list_jobs(session) if row.get("jobName") == job_name]
    if not matches:
        raise EtlV2Error(f"job not found by exact name: {job_name}")
    if len(matches) > 1:
        ids = ", ".join(str(row.get("id")) for row in matches)
        raise EtlV2Error(f"multiple jobs share the name {job_name!r}: {ids}; pass --job-id")
    return get_job(session, matches[0]["id"])


def job_tasks(job: dict[str, Any]) -> list[dict[str, Any]]:
    tasks = job.get("tasks")
    if isinstance(tasks, list):
        return [task for task in tasks if isinstance(task, dict)]
    return []


def execute_script_steps(task_detail: dict[str, Any]) -> list[dict[str, Any]]:
    steps = task_detail.get("stepList")
    found: list[dict[str, Any]] = []
    if isinstance(steps, list):
        for step in steps:
            if isinstance(step, dict) and step.get("stepType") == EXECUTE_SCRIPT_STEP:
                found.append(step)
    return found


def step_script_path(task_detail: dict[str, Any], step: dict[str, Any]) -> str:
    steps = task_detail.get("stepList") or []
    for index, candidate in enumerate(steps):
        if candidate is step:
            return f"stepList[{index}].sqlScript"
    return "stepList[].sqlScript"


def script_text_for_steps(task_detail: dict[str, Any]) -> str:
    """Concatenate ExecuteScript SQL for a task, mirroring the dfDiJob exporter."""
    steps = task_detail.get("stepList") or []
    scripts: list[dict[str, Any]] = []
    for index, step in enumerate(steps):
        if not isinstance(step, dict) or step.get("stepType") != EXECUTE_SCRIPT_STEP:
            continue
        scripts.append(
            {
                "index": index,
                "name": step.get("stepName") or step.get("tableName") or f"step_{index}",
                "script": step.get("sqlScript") or "",
            }
        )
    if not scripts:
        return ""
    if len(scripts) == 1:
        return str(scripts[0]["script"])
    parts: list[str] = []
    for item in scripts:
        parts.append(f"-- ===== ExecuteScript: {item['name']} =====")
        parts.append(str(item["script"]))
    return "\n\n".join(parts)


def apply_sql_to_task(task_detail: dict[str, Any], sql_text: str) -> dict[str, Any]:
    """Return a copy of the task detail whose single ExecuteScript step holds ``sql_text``."""
    steps = task_detail.get("stepList") or []
    indexes = [
        index
        for index, step in enumerate(steps)
        if isinstance(step, dict) and step.get("stepType") == EXECUTE_SCRIPT_STEP
    ]
    if not indexes:
        raise EtlV2Error(f"task {task_detail.get('taskName')} has no ExecuteScript step")
    if len(indexes) > 1:
        raise EtlV2Error(
            f"task {task_detail.get('taskName')} has {len(indexes)} ExecuteScript steps; refusing to guess"
        )
    payload = copy.deepcopy(task_detail)
    payload["stepList"][indexes[0]]["sqlScript"] = sql_text
    return payload


def save_task_df(session: V2Session, task_payload: dict[str, Any]) -> Any:
    """POST ``saveTaskDf``; this is a real write and must stay behind user confirmation."""
    if not task_payload.get("id"):
        raise EtlV2Error("refusing to save a task payload without id")
    return post(session, TASK_SAVE_DF_PATH, task_payload)


def describe_task(task: dict[str, Any]) -> dict[str, Any]:
    return {
        "taskId": task.get("id"),
        "taskName": task.get("taskName"),
        "taskType": task.get("taskType"),
        "tableName": task.get("tableName"),
        "releaseState": task.get("releaseState"),
        "orgId": task.get("orgId"),
        "updateTime": task.get("updateTime"),
    }
