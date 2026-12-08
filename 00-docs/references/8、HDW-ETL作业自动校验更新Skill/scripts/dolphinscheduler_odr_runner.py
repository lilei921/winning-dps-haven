#!/usr/bin/env python3
"""Run ODR DWS/ADS DolphinScheduler tasks by specialty."""

from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import datetime as dt
from dataclasses import dataclass, field
import fnmatch
import json
import os
from pathlib import Path
import time
from typing import Any, Protocol
import urllib.error
import urllib.parse
import urllib.request


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_CONFIG_PATH = ROOT / "config" / "dolphinscheduler_config.json"
DEFAULT_CATALOG_DIR = ROOT / "references" / "odr-dws-ads-catalog"
MAX_PARALLEL_TASKS_PER_PHASE = 5


@dataclass
class TaskPlan:
    profession: str
    dws_tasks: list[str]
    ads_tasks: list[str]

    @property
    def ordered_tasks(self) -> list[str]:
        return unique_preserve([*self.dws_tasks, *self.ads_tasks])


@dataclass
class TaskRunResult:
    task_name: str
    task_type: str
    status: str
    instance_id: str | None = None
    message: str = ""


@dataclass
class ExecutionReport:
    profession: str
    parameters: dict[str, str]
    dws_tasks: list[str]
    ads_tasks: list[str]
    results: list[TaskRunResult] = field(default_factory=list)

    @property
    def success_tasks(self) -> list[str]:
        return [item.task_name for item in self.results if item.status == "success"]

    @property
    def failed_tasks(self) -> list[str]:
        return [item.task_name for item in self.results if item.status != "success"]

    def as_dict(self) -> dict[str, Any]:
        return {
            "profession": self.profession,
            "parameters": self.parameters,
            "dwsTasks": self.dws_tasks,
            "adsTasks": self.ads_tasks,
            "successTasks": self.success_tasks,
            "failedTasks": self.failed_tasks,
            "results": [item.__dict__ for item in self.results],
        }


class TaskRunner(Protocol):
    def run_task(self, task_name: str, parameters: dict[str, str]) -> TaskRunResult:
        ...


def unique_preserve(values: list[str]) -> list[str]:
    result: list[str] = []
    for value in values:
        if value and value not in result:
            result.append(value)
    return result


def load_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def load_catalog(catalog_dir: Path | str = DEFAULT_CATALOG_DIR) -> dict[str, Any]:
    base = Path(catalog_dir)
    return {
        "profession_index": load_json(base / "odr_dws_ads_catalog.profession_index.json"),
        "task_index": load_json(base / "odr_dws_ads_catalog.task_index.json")
        if (base / "odr_dws_ads_catalog.task_index.json").exists()
        else {},
    }


def build_task_plan(catalog: dict[str, Any], profession: str) -> TaskPlan:
    profession_index = catalog["profession_index"]
    if profession not in profession_index:
        choices = "、".join(profession_index.keys())
        raise SystemExit(f"profession not found in ODR catalog: {profession}; available: {choices}")
    item = profession_index[profession]
    return TaskPlan(
        profession=profession,
        dws_tasks=unique_preserve(list(item.get("dws_tables", []))),
        ads_tasks=unique_preserve(list(item.get("ads_tables", []))),
    )


def build_task_parameters(
    *,
    dt_value: str | None,
    flag_value: str | int | None,
    today: dt.date | None = None,
) -> dict[str, str]:
    if dt_value:
        normalized_dt = str(dt_value).strip()
    else:
        normalized_dt = ((today or dt.date.today()) - dt.timedelta(days=1)).strftime("%Y%m%d")
    if len(normalized_dt) != 8 or not normalized_dt.isdigit():
        raise SystemExit("dt must use yyyyMMdd format, for example 20260614")
    return {"dt": normalized_dt, "flag": str(0 if flag_value in (None, "") else flag_value)}


def build_start_process_payload(
    *,
    config: dict[str, Any],
    process_definition_code: str,
    task_code: str,
    parameters: dict[str, str],
) -> dict[str, Any]:
    # DolphinScheduler 3.1.8 frontend submits startParams as a JSON object string.
    # A property-list array or globalParams is accepted by the API but ignored at runtime.
    return {
        "processDefinitionCode": process_definition_code,
        "scheduleTime": "",
        "taskDependType": config.get("task_depend_type", "TASK_ONLY"),
        "failureStrategy": config.get("failure_strategy", "CONTINUE"),
        "warningType": config.get("warning_type", "NONE"),
        "warningGroupId": config.get("warning_group_id", 0),
        "execType": config.get("exec_type", "START_PROCESS"),
        "runMode": config.get("run_mode", "RUN_MODE_SERIAL"),
        "processInstancePriority": config.get("process_instance_priority", "MEDIUM"),
        "workerGroup": config.get("worker_group", "default"),
        "tenantCode": config.get("tenant_code", "default"),
        "environmentCode": config.get("environment_code", -1),
        "expectedParallelismNumber": config.get("expected_parallelism_number", 1),
        "startNodeList": task_code,
        "startParams": json.dumps(parameters, ensure_ascii=False, separators=(",", ":")),
    }


def load_config(path: Path | str = DEFAULT_CONFIG_PATH) -> dict[str, Any]:
    config_path = Path(path)
    if not config_path.exists():
        raise SystemExit(f"DolphinScheduler config not found: {config_path}")
    config = load_json(config_path)
    if not isinstance(config, dict):
        raise SystemExit(f"DolphinScheduler config must be a JSON object: {config_path}")
    return config


def execute_task_plan(
    client: TaskRunner,
    plan: TaskPlan,
    parameters: dict[str, str],
) -> ExecutionReport:
    prepare = getattr(client, "prepare_for_parallel_execution", None)
    if callable(prepare):
        prepare()

    report = ExecutionReport(
        profession=plan.profession,
        parameters=dict(parameters),
        dws_tasks=unique_preserve(plan.dws_tasks),
        ads_tasks=unique_preserve(plan.ads_tasks),
    )
    report.results.extend(run_task_phase(client, report.dws_tasks, parameters))
    report.results.extend(run_task_phase(client, report.ads_tasks, parameters))
    return report


def run_task_phase(
    client: TaskRunner,
    task_names: list[str],
    parameters: dict[str, str],
    *,
    max_parallel_tasks: int = MAX_PARALLEL_TASKS_PER_PHASE,
) -> list[TaskRunResult]:
    if not task_names:
        return []

    worker_count = max(1, min(max_parallel_tasks, len(task_names)))
    results: list[TaskRunResult | None] = [None] * len(task_names)
    with ThreadPoolExecutor(max_workers=worker_count) as executor:
        futures = {
            executor.submit(run_task_safely, client, task_name, parameters): index
            for index, task_name in enumerate(task_names)
        }
        for future in as_completed(futures):
            results[futures[future]] = future.result()

    return [result for result in results if result is not None]


def run_task_safely(client: TaskRunner, task_name: str, parameters: dict[str, str]) -> TaskRunResult:
    try:
        return client.run_task(task_name, parameters)
    except Exception as exc:
        return TaskRunResult(
            task_name=task_name,
            task_type="dws" if task_name.startswith("dws_") else "ads",
            status="failed",
            message=str(exc),
        )


class DolphinSchedulerClient:
    def __init__(self, config: dict[str, Any]):
        self.config = config
        self.base_url = str(config["base_url"]).rstrip("/")
        self.username = str(config["username"])
        self.password = str(config["password"])
        self.project_name = str(config.get("project_name", "测试-ODR"))
        self.workflow_name_pattern = str(config.get("workflow_name_pattern", "ODR60_GA2604_ALL_口径前置_*"))
        self.token: str | None = None
        self.session_id: str | None = None
        self.cookies: dict[str, str] = {}
        self.project_code: str | None = None
        self.task_locations: dict[str, dict[str, Any]] = {}

    def prepare_for_parallel_execution(self) -> None:
        if not self.token and not self.cookies:
            self.login()
        self.resolve_task_locations()

    def endpoint(self, key: str) -> str:
        defaults = {
            "login": "/login",
            "projects": "/projects/list",
            "process_definitions": "/projects/{project_code}/process-definition",
            "process_definition": "/projects/{project_code}/process-definition/{process_definition_code}",
            "process_definition_tasks": "/projects/{project_code}/process-definition/{process_definition_code}/tasks",
            "start_process": "/projects/{project_code}/executors/start-process-instance",
            "process_instance": "/projects/{project_code}/process-instances/{process_instance_id}",
            "task_instances": "/projects/{project_code}/task-instances",
        }
        return str(self.config.get("endpoints", {}).get(key, defaults[key]))

    def request_json(
        self,
        path: str,
        *,
        data: dict[str, Any] | None = None,
        method: str = "POST",
        form: bool = False,
    ) -> Any:
        url = self.base_url + path
        if method.upper() == "GET" and data:
            separator = "&" if "?" in url else "?"
            url = url + separator + urllib.parse.urlencode(data)
            data = None
        headers = {"Accept": "application/json"}
        if self.token:
            headers["token"] = self.token
        if self.session_id:
            headers["sessionId"] = self.session_id
        if self.cookies:
            headers["Cookie"] = "; ".join(f"{key}={value}" for key, value in self.cookies.items())

        body: bytes | None = None
        if data is not None:
            if form:
                body = urllib.parse.urlencode(data).encode("utf-8")
                headers["Content-Type"] = "application/x-www-form-urlencoded"
            else:
                body = json.dumps(data, ensure_ascii=False).encode("utf-8")
                headers["Content-Type"] = "application/json"

        request = urllib.request.Request(url, data=body, headers=headers, method=method)
        try:
            with urllib.request.urlopen(request, timeout=int(self.config.get("request_timeout_seconds", 30))) as response:
                for header in response.headers.get_all("Set-Cookie", []):
                    cookie = header.split(";", 1)[0]
                    if "=" in cookie:
                        key, value = cookie.split("=", 1)
                        self.cookies[key] = value
                raw = response.read().decode("utf-8")
        except urllib.error.HTTPError as exc:
            detail = exc.read().decode("utf-8", errors="replace")
            raise SystemExit(f"DolphinScheduler HTTP {exc.code}: {detail}") from exc
        except urllib.error.URLError as exc:
            raise SystemExit(f"DolphinScheduler request failed: {exc}") from exc
        return json.loads(raw) if raw else {}

    @staticmethod
    def payload_data(response: Any) -> Any:
        if isinstance(response, dict) and "data" in response:
            return response["data"]
        return response

    def login(self) -> None:
        response = self.request_json(
            self.endpoint("login"),
            data={"userName": self.username, "userPassword": self.password},
            form=bool(self.config.get("login_as_form", True)),
        )
        data = self.payload_data(response)
        if isinstance(data, dict):
            session_id = data.get("sessionId")
            if session_id:
                self.session_id = str(session_id)
            token = data.get("token") or data.get("accessToken")
            if token:
                self.token = str(token)

    def ensure_project_code(self) -> str:
        if self.project_code:
            return self.project_code
        configured_project_code = self.config.get("project_code")
        if configured_project_code:
            self.project_code = str(configured_project_code)
            return self.project_code
        response = self.request_json(self.endpoint("projects"), method="GET")
        data = self.payload_data(response)
        projects = data if isinstance(data, list) else data.get("totalList") or data.get("list") or []
        for project in projects:
            if str(project.get("name") or project.get("projectName")) == self.project_name:
                self.project_code = str(project.get("code") or project.get("id"))
                return self.project_code
        raise SystemExit(f"DolphinScheduler project not found: {self.project_name}")

    def matching_process_definitions(self) -> list[dict[str, Any]]:
        project_code = self.ensure_project_code()
        configured_process_code = self.config.get("process_definition_code")
        if configured_process_code:
            return [
                {
                    "code": str(configured_process_code),
                    "name": str(self.config.get("process_definition_name") or self.workflow_name_pattern),
                }
            ]
        path = self.endpoint("process_definitions").format(project_code=project_code)
        response = self.request_json(path, data={"pageNo": 1, "pageSize": 200, "searchVal": ""}, method="GET")
        data = self.payload_data(response)
        definitions = data.get("totalList") or data.get("list") or data if isinstance(data, dict) else data
        matches = []
        for definition in definitions or []:
            if isinstance(definition, dict) and isinstance(definition.get("processDefinition"), dict):
                definition = definition["processDefinition"]
            name = str(definition.get("name") or definition.get("processDefinitionName") or "")
            if fnmatch.fnmatch(name, self.workflow_name_pattern):
                matches.append(definition)
        if not matches:
            raise SystemExit(f"workflow not found by pattern: {self.workflow_name_pattern}")
        return matches

    def resolve_task_locations(self) -> dict[str, dict[str, Any]]:
        if self.task_locations:
            return self.task_locations
        project_code = self.ensure_project_code()
        for definition in self.matching_process_definitions():
            process_code = str(definition.get("code") or definition.get("id"))
            process_name = str(definition.get("name") or definition.get("processDefinitionName") or "")
            path = self.endpoint("process_definition").format(
                project_code=project_code,
                process_definition_code=process_code,
            )
            task_path = self.endpoint("process_definition_tasks").format(
                project_code=project_code,
                process_definition_code=process_code,
            )
            tasks = self.payload_data(self.request_json(task_path, method="GET"))
            if not tasks:
                detail = self.payload_data(self.request_json(path, method="GET"))
                tasks = detail.get("taskDefinitionList") or detail.get("taskDefinitionJson") or []
            if isinstance(tasks, str):
                tasks = json.loads(tasks)
            for task in tasks or []:
                task_name = str(task.get("name") or task.get("taskName") or "")
                if not task_name:
                    continue
                self.task_locations[task_name.lower()] = {
                    "task_name": task_name,
                    "task_code": str(task.get("code") or task.get("id")),
                    "process_definition_code": process_code,
                    "process_definition_name": process_name,
                    "project_code": project_code,
                }
        return self.task_locations

    def run_task(self, task_name: str, parameters: dict[str, str]) -> TaskRunResult:
        if not self.token and not self.cookies:
            self.login()
        location = self.resolve_task_locations().get(task_name.lower())
        if not location:
            return TaskRunResult(
                task_name=task_name,
                task_type="dws" if task_name.startswith("dws_") else "ads",
                status="failed",
                message="task not found in matching DolphinScheduler workflows",
            )

        project_code = location["project_code"]
        path = self.endpoint("start_process").format(project_code=project_code)
        previous_task_instance = self.latest_task_instance(project_code, task_name)
        previous_task_instance_id = str(previous_task_instance.get("id") or "") if previous_task_instance else ""
        payload = build_start_process_payload(
            config=self.config,
            process_definition_code=location["process_definition_code"],
            task_code=location["task_code"],
            parameters=parameters,
        )
        response = self.request_json(path, data=payload, form=True)
        data = self.payload_data(response)
        instance_id = ""
        if isinstance(data, dict):
            instance_id = str(data.get("processInstanceId") or data.get("processInstanceCode") or data.get("id") or "")
        else:
            instance_id = str(data or "")
        if instance_id:
            status = self.wait_for_instance(project_code, instance_id)
        else:
            status, instance_id = self.wait_for_latest_task_instance(
                project_code,
                task_name,
                previous_task_instance_id,
            )
        return TaskRunResult(
            task_name=task_name,
            task_type="dws" if task_name.startswith("dws_") else "ads",
            status=status,
            instance_id=instance_id or None,
        )

    def latest_task_instance(self, project_code: str, task_name: str) -> dict[str, Any] | None:
        path = self.endpoint("task_instances").format(project_code=project_code)
        data = self.payload_data(
            self.request_json(
                path,
                data={"pageNo": 1, "pageSize": 1, "searchVal": task_name},
                method="GET",
            )
        )
        instances = data.get("totalList") or data.get("list") or data if isinstance(data, dict) else data
        if not instances:
            return None
        return instances[0]

    def wait_for_latest_task_instance(
        self,
        project_code: str,
        task_name: str,
        previous_task_instance_id: str,
    ) -> tuple[str, str]:
        deadline = time.time() + int(self.config.get("poll_timeout_seconds", 3600))
        interval = int(self.config.get("poll_interval_seconds", 10))
        while time.time() < deadline:
            latest = self.latest_task_instance(project_code, task_name)
            if latest and str(latest.get("id") or "") != previous_task_instance_id:
                state = str(latest.get("state") or latest.get("status") or "").upper()
                instance_id = str(latest.get("processInstanceId") or latest.get("processInstanceCode") or "")
                if state in {"SUCCESS", "SUCCESSFUL", "FINISH", "FINISHED"}:
                    return "success", instance_id
                if state in {"FAILURE", "FAILED", "KILL", "KILLED", "STOP", "STOPPED"}:
                    return "failed", instance_id
            time.sleep(interval)
        return "timeout", ""

    def wait_for_instance(self, project_code: str, instance_id: str) -> str:
        if not self.config.get("poll_instance_status", True):
            return "submitted"
        deadline = time.time() + int(self.config.get("poll_timeout_seconds", 3600))
        interval = int(self.config.get("poll_interval_seconds", 10))
        path = self.endpoint("process_instance").format(
            project_code=project_code,
            process_instance_id=instance_id,
        )
        while time.time() < deadline:
            data = self.payload_data(self.request_json(path, method="GET"))
            state = str(data.get("state") or data.get("stateDesc") or data.get("status") or "").upper()
            if state in {"SUCCESS", "SUCCESSFUL", "FINISH", "FINISHED"}:
                return "success"
            if state in {"FAILURE", "FAILED", "KILL", "KILLED", "STOP", "STOPPED"}:
                return "failed"
            time.sleep(interval)
        return "timeout"


def main() -> int:
    parser = argparse.ArgumentParser(description="Run ODR DWS/ADS DolphinScheduler tasks by specialty")
    parser.add_argument("profession")
    parser.add_argument("--dt", dest="dt_value")
    parser.add_argument("--flag", dest="flag_value", default="0")
    parser.add_argument("--config", default=str(DEFAULT_CONFIG_PATH))
    parser.add_argument("--catalog-dir", default=str(DEFAULT_CATALOG_DIR))
    parser.add_argument("--execute", action="store_true")
    args = parser.parse_args()

    catalog = load_catalog(args.catalog_dir)
    plan = build_task_plan(catalog, args.profession)
    parameters = build_task_parameters(dt_value=args.dt_value, flag_value=args.flag_value)

    if not args.execute:
        print(
            json.dumps(
                {
                    "dryRun": True,
                    "profession": plan.profession,
                    "parameters": parameters,
                    "dwsTasks": plan.dws_tasks,
                    "adsTasks": plan.ads_tasks,
                    "orderedTasks": plan.ordered_tasks,
                },
                ensure_ascii=False,
                indent=2,
            )
        )
        return 0

    client = DolphinSchedulerClient(load_config(args.config))
    report = execute_task_plan(client, plan, parameters)
    print(json.dumps(report.as_dict(), ensure_ascii=False, indent=2))
    return 0 if not report.failed_tasks else 2


if __name__ == "__main__":
    raise SystemExit(main())
