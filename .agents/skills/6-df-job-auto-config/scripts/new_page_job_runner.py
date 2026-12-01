#!/usr/bin/env python3
"""Provision new-page DataFactory script-input jobs end-to-end.

This helper targets `/webui-datafactory/dataIntegrationJob` jobs backed by the
`/dataintegration` API family. It is designed for the common "one parent job,
many script-input child tasks" flow used by the skill.
"""

from __future__ import annotations

import argparse
import copy
import json
import re
from pathlib import Path
from typing import Any

import df_job_client as df


GET_SYS_ORGS_ENDPOINT = "/portalService/portal/login/getHospitalInfo"
DATASOURCE_LIST_ENDPOINT = "/portalService/dfDiDatasource/list"
GET_TOPIC_TREE_ENDPOINT = "/dataintegration/api/v1/basic/getTopicTree"
GET_TABLES_ENDPOINT = "/dataintegration/api/v1/basic/getTables"
GET_COLUMNS_ENDPOINT = "/dataintegration/api/v1/basic/getColumns"
GET_ID_ENDPOINT = "/dataintegration/api/v1/basic/getId"
PAGE_ETL_JOB_ENDPOINT = "/dataintegration/api/v1/job/pageEtlJob"
GET_JOB_DETAILS_ENDPOINT = "/dataintegration/api/v1/job/getJobDetails"
SAVE_JOB_ENDPOINT = "/dataintegration/api/v1/job/saveJob"
GET_TASK_DETAILS_ENDPOINT = "/dataintegration/api/v1/task/getTaskDetails"
GET_TASK_DETAIL_ENDPOINT = "/dataintegration/api/v1/task/getTaskDetail"
SAVE_TASK_DF_ENDPOINT = "/dataintegration/api/v1/task/saveTaskDf"
BATCH_CREATE_SCHEDULE_ENDPOINT = "/dataintegration/api/v1/job/batchCreateSchedule"
CREATE_SCHEDULE_ENDPOINT = "/dataintegration/api/v1/job/createSchedule"


DEFAULT_PRODUCT_ID = "2"
DEFAULT_SOURCE_SYS_ID = "335479274865948672"
DEFAULT_SOURCE_SYS_VERSION = "V1.0"
DEFAULT_FIRM_ID = "102914335293440"
DEFAULT_SQL_INPUT_STEP_NAME = "\u811a\u672c\u8f93\u5165"
DEFAULT_TABLE_OUTPUT_STEP_NAME = "\u5e93\u8868\u8f93\u51fa"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Create or repair new-page script-input DF jobs from a multi-target SQL file."
    )
    parser.add_argument("--config", default=str(df.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--org-id")
    parser.add_argument("--org-name")
    parser.add_argument("--topic-name", required=True)
    parser.add_argument("--topic-parent-name")
    parser.add_argument("--job-name", required=True)
    parser.add_argument("--source-datasource", required=True)
    parser.add_argument("--source-schema", required=True)
    parser.add_argument("--target-datasource", required=True)
    parser.add_argument("--target-schema", required=True)
    parser.add_argument(
        "--target-table",
        action="append",
        dest="target_tables",
        required=True,
        help="Repeat once per target table, for example --target-table medtech_lis_report",
    )
    parser.add_argument("--sql-file", required=True)
    parser.add_argument("--template-job-name")
    parser.add_argument("--template-task-name")
    parser.add_argument("--schedule", action="store_true")
    parser.add_argument("--work-cluster", default="1")
    parser.add_argument("--execution-mode", default="BATCH")
    parser.add_argument("--page-size", type=int, default=500)
    parser.add_argument("--verbose", action="store_true")
    return parser.parse_args()


def log(message: str, *, enabled: bool) -> None:
    if enabled:
        print(message)


class Runner:
    def __init__(self, args: argparse.Namespace) -> None:
        self.args = args
        self.config = df.load_login_config(args.config, required=True)
        self.base_url = df.resolve_base_url(args, self.config).rstrip("/")
        self.headers: dict[str, str] | None = None
        self.org: dict[str, Any] | None = None
        self.topic: dict[str, Any] | None = None
        self.source_ds: dict[str, Any] | None = None
        self.target_ds: dict[str, Any] | None = None
        self.id_pool: list[str] = []

    def request(self, endpoint: str, payload: dict[str, Any] | None = None) -> Any:
        if self.headers is None:
            raise SystemExit("auth headers are not initialized")
        return df.request_json(
            "POST",
            self.base_url + endpoint,
            headers=self.headers,
            data=payload,
        )

    def login(self) -> None:
        settings = df.resolve_login_settings(argparse.Namespace(**vars(self.args)), self.config)
        password = settings["encrypted_password"]
        encrypted = True
        if not password:
            if settings["password_env"]:
                password = self._required_env(settings["password_env"])
            elif settings["password"]:
                password = settings["password"]
            else:
                raise SystemExit("password or password_env is required in login config")
            encrypted = False

        payload = df.build_login_payload(
            user_id=settings["user_id"],
            password=password,
            org_id=settings["org_id"],
            password_is_encrypted=encrypted,
        )
        raw = df.request_json(
            "POST",
            self.base_url + df.LOGIN_ENDPOINT,
            headers={"Content-Type": "application/json", "X-LOCALE": settings["locale"]},
            data=payload,
        )
        env = df.extract_login_auth_env(
            raw,
            org_id=settings["org_id"],
            tokey=settings["tokey"],
            locale=settings["locale"],
        )
        self.headers = df.build_headers(
            env["DF_TOKEN"],
            tokey=env["DF_TOKEY"],
            ticket=env.get("DF_TICKET"),
            accept_system_org=self.args.org_id or env.get("DF_ACCEPT_SYSTEM_ORG"),
            locale=env["DF_LOCALE"],
        )

    def _required_env(self, name: str) -> str:
        import os

        value = os.environ.get(name)
        if value is None:
            raise SystemExit(f"environment variable {name} is not set")
        return value

    def resolve_org(self) -> dict[str, Any]:
        hospitals = df.request_json(
            "POST",
            self.base_url + GET_SYS_ORGS_ENDPOINT,
            headers={"Content-Type": "application/json", "X-LOCALE": self.headers["X-LOCALE"]},
            data=df.build_hospital_info_payload(self.config["user_id"]),
        )
        rows = hospitals.get("data", [])
        if self.args.org_id:
            match = next((row for row in rows if str(row.get("dataId")) == str(self.args.org_id)), None)
        else:
            match = next((row for row in rows if row.get("dataName") == self.args.org_name), None)
        if not match:
            raise SystemExit("target org not found")
        self.org = match
        self.headers["Accept-system-org"] = str(match["dataId"])
        return match

    def resolve_datasource(self, name: str) -> dict[str, Any]:
        result = self.request(DATASOURCE_LIST_ENDPOINT, {"pageNum": 1, "pageSize": 500})
        rows = result.get("data", [])
        match = next((row for row in rows if row.get("name") == name), None)
        if not match:
            raise SystemExit(f"datasource not found: {name}")
        return match

    def resolve_topic(self) -> dict[str, Any]:
        result = self.request(GET_TOPIC_TREE_ENDPOINT, {})
        roots = result.get("data", [])
        topic_name = self.args.topic_name
        parent_name = self.args.topic_parent_name
        if parent_name:
            parent = next((row for row in roots if row.get("topicName") == parent_name), None)
            if not parent:
                raise SystemExit(f"topic parent not found: {parent_name}")
            match = next((row for row in parent.get("childes", []) if row.get("topicName") == topic_name), None)
        else:
            match = None
            for root in roots:
                if root.get("topicName") == topic_name:
                    match = root
                    break
                match = next((row for row in root.get("childes", []) if row.get("topicName") == topic_name), match)
                if match:
                    break
        if not match:
            raise SystemExit(f"topic not found: {topic_name}")
        self.topic = match
        return match

    def list_jobs(self, name_like: str) -> list[dict[str, Any]]:
        payload = {
            "pageNum": 1,
            "pageSize": self.args.page_size,
            "queryParams": {
                "F_isDel_eq": 0,
                "F_jobType_eq": "job",
                "F_parentId_isEmpty": None,
                "F_jobName_like": name_like,
                "ORDER_createTime_desc": "0",
            },
        }
        result = self.request(PAGE_ETL_JOB_ENDPOINT, payload)
        return result.get("data", [])

    def get_job_detail(self, job_id: str) -> dict[str, Any]:
        rows = self.request(GET_JOB_DETAILS_ENDPOINT, {"id": job_id}).get("data", [])
        if not rows:
            raise SystemExit(f"job detail not found: {job_id}")
        return rows[0]

    def get_task_details(self, job: dict[str, Any]) -> list[dict[str, Any]]:
        return self.request(GET_TASK_DETAILS_ENDPOINT, job).get("data", [])

    def get_task_detail(self, task: dict[str, Any]) -> dict[str, Any]:
        data = self.request(GET_TASK_DETAIL_ENDPOINT, task).get("data")
        if not isinstance(data, dict):
            raise SystemExit(f"task detail not found: {task.get('taskName')}")
        return data

    def next_id(self) -> str:
        if not self.id_pool:
            self.id_pool.extend(self.request(GET_ID_ENDPOINT, {}).get("data") for _ in range(200))
        return self.id_pool.pop()

    def exact_table(self, datasource_id: str, schema_name: str, table_name: str) -> dict[str, Any]:
        rows = self.request(
            GET_TABLES_ENDPOINT,
            {
                "datasourceId": datasource_id,
                "schemaName": schema_name,
                "pageNum": 1,
                "pageSize": 5000,
            },
        ).get("data", [])
        match = next((row for row in rows if (row.get("tableName") or "").lower() == table_name.lower()), None)
        if not match:
            raise SystemExit(f"target table not found: {schema_name}.{table_name}")
        return match

    def table_columns(self, table_row: dict[str, Any]) -> list[dict[str, Any]]:
        rows = self.request(GET_COLUMNS_ENDPOINT, table_row).get("data", [])
        return sorted(rows, key=lambda row: row.get("position", 0))

    def new_task_shell(self, table_name: str) -> dict[str, Any]:
        return {
            "id": None,
            "orgId": str(self.org["dataId"]),
            "taskName": table_name,
            "tableId": None,
            "tableName": table_name,
            "schemaName": self.args.target_schema,
            "tableComment": "",
            "sourceDatasourceId": str(self.source_ds["datasourceId"]),
            "targetDatasourceId": str(self.target_ds["datasourceId"]),
            "releaseState": "OFFLINE",
            "isPublished": 0,
            "useJson": 0,
            "isDel": 0,
            "qualityRule": 1,
            "operateType": "ADD",
            "topicId": self.topic["id"],
            "productId": DEFAULT_PRODUCT_ID,
            "scheduleTasks": [],
            "sourceSchemaName": self.args.source_schema,
            "existFlag": False,
            "isReplaceTgt": 0,
            "isReplaceSrc": 0,
            "scheduleState": 0,
            "taskType": "DF",
            "type": "DF",
        }

    def find_or_create_job(self) -> tuple[dict[str, Any], list[dict[str, Any]]]:
        existing = [
            row
            for row in self.list_jobs(self.args.job_name)
            if row.get("jobName") == self.args.job_name and row.get("topicId") == self.topic["id"]
        ]
        if existing:
            job = self.get_job_detail(existing[0]["id"])
            tasks = self.get_task_details(job)
            existing_names = {task.get("taskName") for task in tasks}
            missing_names = [name for name in self.args.target_tables if name not in existing_names]
            if missing_names:
                payload = copy.deepcopy(job)
                payload["tasks"] = [copy.deepcopy(task) for task in tasks]
                payload["tasks"].extend(self.new_task_shell(name) for name in missing_names)
                saved = self.request(SAVE_JOB_ENDPOINT, payload).get("data")
                if not isinstance(saved, dict):
                    raise SystemExit("saveJob did not return a job object while appending tasks")
                job = self.get_job_detail(job["id"])
                tasks = self.get_task_details(job)
            return job, tasks

        payload = {
            "id": None,
            "orgId": str(self.org["dataId"]),
            "jobName": self.args.job_name,
            "topicId": self.topic["id"],
            "productId": DEFAULT_PRODUCT_ID,
            "targetDatasourceId": str(self.target_ds["datasourceId"]),
            "targetSchemaName": self.args.target_schema,
            "sourceDatasourceId": str(self.source_ds["datasourceId"]),
            "sourceSchemaName": self.args.source_schema,
            "sourceSysId": DEFAULT_SOURCE_SYS_ID,
            "sourceSysVersion": DEFAULT_SOURCE_SYS_VERSION,
            "firmId": DEFAULT_FIRM_ID,
            "releaseState": "OFFLINE",
            "etlType": 0,
            "isPublished": 0,
            "isDel": 0,
            "tasks": [],
            "executionModes": [],
            "scheduleJobs": [],
            "existFlag": False,
            "isReplaceTgt": 0,
            "isReplaceSrc": 0,
            "scheduleState": 0,
        }
        for table_name in self.args.target_tables:
            payload["tasks"].append(self.new_task_shell(table_name))

        saved = self.request(SAVE_JOB_ENDPOINT, payload).get("data")
        if not isinstance(saved, dict):
            raise SystemExit("saveJob did not return a job object")
        job = self.get_job_detail(saved["id"])
        if "?" in (job.get("jobName") or ""):
            job["jobName"] = self.args.job_name
            self.request(SAVE_JOB_ENDPOINT, job)
            job = self.get_job_detail(saved["id"])
        tasks = self.get_task_details(job)
        return job, tasks

    def find_template(self) -> tuple[dict[str, Any], dict[str, Any], dict[str, Any]]:
        if self.args.template_job_name:
            candidates = [
                row
                for row in self.list_jobs(self.args.template_job_name)
                if row.get("jobName") == self.args.template_job_name
            ]
        else:
            candidates = self.list_jobs("")

        for job_row in candidates:
            job = self.get_job_detail(job_row["id"])
            for task in self.get_task_details(job):
                if self.args.template_task_name and task.get("taskName") != self.args.template_task_name:
                    continue
                detail = self.get_task_detail(task)
                step_types = [step.get("stepType") for step in detail.get("stepList", [])]
                if step_types == ["SqlInput", "TableOutput"]:
                    return job, task, detail
        raise SystemExit("no usable script-input template task was found")

    def verify_shells(self, tasks: list[dict[str, Any]]) -> None:
        actual = {task.get("taskName") for task in tasks}
        expected = set(self.args.target_tables)
        missing = expected - actual
        if missing:
            raise SystemExit(
                f"task shell mismatch: missing {sorted(missing)}, available {sorted(actual)}"
            )

    def save_task_graph(
        self,
        job: dict[str, Any],
        task: dict[str, Any],
        query: str,
        aliases: list[str],
        target_columns: list[dict[str, Any]],
        template_detail: dict[str, Any],
    ) -> dict[str, Any]:
        shell = self.get_task_detail(task)
        tpl_src = next(step for step in template_detail["stepList"] if step.get("stepType") == "SqlInput")
        tpl_out = next(step for step in template_detail["stepList"] if step.get("stepType") == "TableOutput")
        tpl_hop = template_detail["hopList"][0]

        src_step_id = self.next_id()
        out_step_id = self.next_id()
        hop_id = self.next_id()
        src_table_id = self.next_id()

        colmap = {col["columnName"].lower(): col for col in target_columns}
        source_columns = []
        for position, alias in enumerate(aliases):
            target = colmap.get(alias)
            source_columns.append(
                {
                    "id": self.next_id(),
                    "orgId": str(self.org["dataId"]),
                    "jobId": job["id"],
                    "taskId": task["id"],
                    "tableId": src_table_id,
                    "tableName": "sqlTable",
                    "columnName": alias,
                    "columnComment": None,
                    "columnAlias": alias,
                    "columnType": (target or {}).get("columnType", "varchar"),
                    "columnJdbcType": (target or {}).get("columnJdbcType", 12),
                    "columnPrecision": (target or {}).get("columnPrecision", 2147483647),
                    "columnScale": (target or {}).get("columnScale", 0),
                    "isPrimarykey": 0,
                    "autoIncrement1": 0,
                    "notNull": 0,
                    "position": position,
                    "columnTypeFlink": (target or {}).get("columnTypeFlink", "STRING"),
                    "columnMin": None,
                    "columnMax": None,
                    "formerName": None,
                    "analysisNode": None,
                    "analysisNodeMap": None,
                    "sortNumber": None,
                    "checked": 1,
                    "defaultValue": None,
                    "createTime": task["createTime"],
                    "remark": None,
                    "tableAlias": None,
                    "compareResult": None,
                    "compareDetails": [],
                }
            )

        source_map = {row["columnName"]: row for row in source_columns}
        output_columns = []
        mappings = []
        for column in target_columns:
            alias = column["columnName"].lower()
            cloned = copy.deepcopy(column)
            cloned.update(
                {
                    "id": self.next_id(),
                    "orgId": str(self.org["dataId"]),
                    "jobId": job["id"],
                    "taskId": task["id"],
                    "tableId": task["tableId"],
                    "tableName": task["tableName"],
                    "createTime": task["createTime"],
                }
            )
            output_columns.append(cloned)
            source = source_map.get(alias)
            mappings.append(
                {
                    "id": self.next_id(),
                    "orgId": str(self.org["dataId"]),
                    "taskId": task["id"],
                    "stepId": out_step_id,
                    "targetTableId": task["tableId"],
                    "targetColumnName": column["columnName"],
                    "isPrimarykey": column.get("isPrimarykey", 0),
                    "lockType": 0,
                    "sourceType": "field",
                    "sourceStepId": src_step_id if source else None,
                    "sourceTableId": None,
                    "sourceColumnName": alias if source else None,
                    "sourceColumnAlias": None,
                    "sourceColumnType": (source or {}).get("columnType", column.get("columnType")),
                    "sourceColumnPrecision": (source or {}).get("columnPrecision", column.get("columnPrecision")),
                    "sourceColumnScale": (source or {}).get("columnScale", column.get("columnScale")),
                    "isCheck": 1,
                    "isDel": 0,
                    "createTime": task["createTime"],
                    "updateTime": task["updateTime"],
                    "targetColumnType": column.get("columnType"),
                    "targetColumnPrecision": column.get("columnPrecision"),
                    "targetColumnScale": column.get("columnScale"),
                    "notNull": column.get("notNull", 0),
                    "typeMismatch": 0,
                    "lengthMismatch": 0,
                    "notnullMismatch": 0,
                    "primaryKeyMismatch": 0,
                    "compareDetails": [],
                }
            )

        source_step = copy.deepcopy(tpl_src)
        source_step.update(
            {
                "id": src_step_id,
                "orgId": str(self.org["dataId"]),
                "jobId": job["id"],
                "taskId": task["id"],
                "stepCode": f"SqlInput_auto_{src_step_id}",
                "stepName": DEFAULT_SQL_INPUT_STEP_NAME,
                "datasourceId": str(self.source_ds["datasourceId"]),
                "tableId": src_table_id,
                "schemaName": self.args.source_schema,
                "tableName": "sqlTable",
                "logicTableName": "sqlTable",
                "tableAlias": "sqlTable",
                "sqlScript": query,
                "createTime": task["createTime"],
                "updateTime": task["updateTime"],
                "mappings": [],
                "columns": source_columns,
            }
        )
        source_step["table"] = copy.deepcopy(tpl_src["table"])
        source_step["table"].update(
            {
                "id": src_table_id,
                "orgId": str(self.org["dataId"]),
                "jobId": job["id"],
                "stepId": src_step_id,
                "taskId": task["id"],
                "tableName": "sqlTable",
                "tableAlias": "sqlTable",
                "schemaName": self.args.source_schema,
                "datasourceId": str(self.source_ds["datasourceId"]),
                "createTime": task["createTime"],
                "updateTime": task["updateTime"],
            }
        )

        output_step = copy.deepcopy(tpl_out)
        output_step.update(
            {
                "id": out_step_id,
                "orgId": str(self.org["dataId"]),
                "jobId": job["id"],
                "taskId": task["id"],
                "stepCode": f"TableOutput_auto_{out_step_id}",
                "stepName": DEFAULT_TABLE_OUTPUT_STEP_NAME,
                "datasourceId": str(self.target_ds["datasourceId"]),
                "tableId": task["tableId"],
                "schemaName": self.args.target_schema,
                "tableName": task["tableName"],
                "logicTableName": task["tableName"],
                "tableAlias": task["tableName"],
                "createTime": task["createTime"],
                "updateTime": task["updateTime"],
                "columns": output_columns,
                "mappings": mappings,
            }
        )
        output_step["table"] = copy.deepcopy(tpl_out["table"])
        output_step["table"].update(
            {
                "id": task["tableId"],
                "orgId": str(self.org["dataId"]),
                "jobId": job["id"],
                "stepId": out_step_id,
                "taskId": task["id"],
                "tableName": task["tableName"],
                "tableAlias": task["tableName"],
                "schemaName": self.args.target_schema,
                "datasourceId": str(self.target_ds["datasourceId"]),
                "createTime": task["createTime"],
                "updateTime": task["updateTime"],
            }
        )

        hop = copy.deepcopy(tpl_hop)
        hop.update(
            {
                "id": hop_id,
                "orgId": str(self.org["dataId"]),
                "jobId": job["id"],
                "taskId": task["id"],
                "fromStepId": src_step_id,
                "toStepId": out_step_id,
                "createTime": task["createTime"],
            }
        )

        shell.update(
            {
                "orgId": str(self.org["dataId"]),
                "jobId": job["id"],
                "taskId": task["id"],
                "id": task["id"],
                "taskName": task["taskName"],
                "tableId": task["tableId"],
                "tableName": task["tableName"],
                "schemaName": self.args.target_schema,
                "sourceDatasourceId": str(self.source_ds["datasourceId"]),
                "targetDatasourceId": str(self.target_ds["datasourceId"]),
                "sourceSchemaName": self.args.source_schema,
                "taskType": "DF",
                "type": "DF",
                "stepList": [source_step, output_step],
                "hopList": [hop],
            }
        )

        save = self.request(SAVE_TASK_DF_ENDPOINT, shell)
        if not save.get("success", False):
            raise SystemExit(json.dumps(save, ensure_ascii=False))
        verify = self.get_task_detail(task)
        verify_source = next(
            step for step in verify["stepList"] if step.get("stepType") == "SqlInput"
        )
        verify_output = next(
            step for step in verify["stepList"] if step.get("stepType") == "TableOutput"
        )
        result = {
            "taskId": task["id"],
            "taskName": task["taskName"],
            "stepTypes": [step.get("stepType") for step in verify["stepList"]],
            "hopCount": len(verify["hopList"]),
            "sourceColumns": len(verify_source.get("columns") or []),
            "targetColumns": len(verify_output.get("columns") or []),
            "mappingCount": len(verify_output.get("mappings") or []),
        }
        if (
            result["sourceColumns"] != len(aliases)
            or result["targetColumns"] != len(target_columns)
            or result["mappingCount"] != len(target_columns)
        ):
            raise SystemExit(json.dumps({"taskGraphVerificationFailed": result}, ensure_ascii=False))
        return result

    def schedule_job(self, job_id: str) -> dict[str, Any]:
        page_job = next((row for row in self.list_jobs(self.args.job_name) if row.get("id") == job_id), None)
        if not page_job:
            raise SystemExit("job disappeared before scheduling")
        payload = {
            "executionModes": [self.args.execution_mode],
            "workCluster": self.args.work_cluster,
            "jobList": [page_job],
        }
        return self.request(BATCH_CREATE_SCHEDULE_ENDPOINT, payload)

    def schedule_target_tasks(self, job: dict[str, Any], task_names: list[str]) -> dict[str, Any]:
        """Create schedule entries only for the requested child tasks.

        This keeps appended tasks from being automatically attached to realtime
        schedules that may exist for older siblings under the same job.
        """
        mode = self.args.execution_mode.upper()
        if mode == "STREAM":
            mode = "STREAMING"
        tasks = self.get_task_details(job)
        requested = {name.lower() for name in task_names}
        results = []
        for task in tasks:
            if (task.get("taskName") or "").lower() not in requested:
                continue
            existing_modes = {row.get("taskExecuteType") for row in task.get("scheduleTasks") or []}
            readback_mode = "STREAM" if mode == "STREAMING" else mode
            if readback_mode in existing_modes:
                results.append({"taskName": task.get("taskName"), "skipped": True, "mode": readback_mode})
                continue
            payload = copy.deepcopy(job)
            payload["tasks"] = [task]
            payload["executionModes"] = [mode]
            payload["workCluster"] = self.args.work_cluster
            response = self.request(CREATE_SCHEDULE_ENDPOINT, payload)
            results.append({"taskName": task.get("taskName"), "mode": mode, "response": response})
            if not response.get("success", False):
                raise SystemExit(json.dumps({"scheduleTaskFailed": results[-1]}, ensure_ascii=False))
        return {"mode": mode, "tasks": results}


def parse_sql_blocks(sql_path: Path) -> dict[str, str]:
    text = sql_path.read_text(encoding="utf-8").lstrip("\ufeff")
    lines = text.splitlines()
    blocks: dict[str, str] = {}
    i = 0
    while i < len(lines):
        line = lines[i]
        if "public." in line and "," not in line and line.lstrip().startswith("--"):
            table_name = line.split("public.", 1)[1].strip().lower()
            j = i + 1
            while j < len(lines) and not re.match(r"(?i)^(SELECT|WITH)\b", lines[j].lstrip()):
                j += 1
            query_lines: list[str] = []
            while j < len(lines):
                query_lines.append(lines[j])
                if lines[j].rstrip().endswith(";"):
                    break
                j += 1
            blocks[table_name] = "\n".join(query_lines)
            i = j
        i += 1

    ascii_marker = re.compile(r"(?im)^--- TARGET_TABLE:\s*([A-Za-z0-9_]+)\s*---\s*$")
    marker_matches = list(ascii_marker.finditer(text))
    for index, match in enumerate(marker_matches):
        block_end = marker_matches[index + 1].start() if index + 1 < len(marker_matches) else len(text)
        marked_text = text[match.end() : block_end]
        query_start = re.search(r"(?im)^(SELECT|WITH)\b", marked_text)
        if not query_start:
            continue
        query_text = marked_text[query_start.start() :].strip()
        query_end = query_text.rfind(";")
        if query_end >= 0:
            query_text = query_text[: query_end + 1]
        blocks[match.group(1).lower()] = query_text

    return blocks


def extract_sql_aliases(query: str) -> list[str]:
    cleaned = re.sub(r"(?m)---.*$", "", query)
    cleaned = re.sub(r"(?m)--[^\r\n]*$", "", cleaned)
    select_pos = cleaned.upper().find("SELECT")
    if select_pos < 0:
        raise SystemExit("SQL block does not contain SELECT")
    start = select_pos + len("SELECT")
    from_index = find_top_level_from(cleaned, start)
    select_list = cleaned[start:from_index]
    items = split_top_level_csv(select_list)
    aliases = []
    for item in items:
        match = re.search(r"(?i)\bAS\s+([A-Za-z_][A-Za-z0-9_]*)\s*$", item)
        if match:
            aliases.append(match.group(1).lower())
            continue
        match = re.search(r"([A-Za-z_][A-Za-z0-9_]*)\s*$", item)
        if match:
            aliases.append(match.group(1).lower())
            continue
        raise SystemExit(f"failed to parse alias from SQL item: {item}")
    return aliases


def find_top_level_from(text: str, start: int) -> int:
    depth = 0
    in_single = False
    in_double = False
    for index in range(start, len(text)):
        char = text[index]
        if in_single:
            if char == "'":
                in_single = False
            continue
        if in_double:
            if char == '"':
                in_double = False
            continue
        if char == "'":
            in_single = True
            continue
        if char == '"':
            in_double = True
            continue
        if char == "(":
            depth += 1
            continue
        if char == ")":
            depth -= 1
            continue
        if depth == 0 and text[index : index + 4].upper() == "FROM":
            prev_ok = index == 0 or not (text[index - 1].isalnum() or text[index - 1] == "_")
            next_pos = index + 4
            next_ok = next_pos >= len(text) or not (text[next_pos].isalnum() or text[next_pos] == "_")
            if prev_ok and next_ok:
                return index
    raise SystemExit("failed to locate top-level FROM in SQL block")


def split_top_level_csv(text: str) -> list[str]:
    items: list[str] = []
    buffer: list[str] = []
    depth = 0
    in_single = False
    in_double = False
    for char in text:
        if in_single:
            buffer.append(char)
            if char == "'":
                in_single = False
            continue
        if in_double:
            buffer.append(char)
            if char == '"':
                in_double = False
            continue
        if char == "'":
            in_single = True
            buffer.append(char)
            continue
        if char == '"':
            in_double = True
            buffer.append(char)
            continue
        if char == "(":
            depth += 1
            buffer.append(char)
            continue
        if char == ")":
            depth -= 1
            buffer.append(char)
            continue
        if char == "," and depth == 0:
            items.append("".join(buffer).strip())
            buffer = []
            continue
        buffer.append(char)
    if buffer:
        items.append("".join(buffer).strip())
    return items


def build_summary(
    runner: Runner,
    job: dict[str, Any],
    task_summaries: list[dict[str, Any]],
    schedule_result: dict[str, Any] | None,
) -> dict[str, Any]:
    page_job = next((row for row in runner.list_jobs(runner.args.job_name) if row.get("id") == job["id"]), None)
    detail = runner.get_job_detail(job["id"])
    tasks = runner.get_task_details(detail)
    return {
        "jobId": job["id"],
        "jobName": page_job.get("jobName") if page_job else detail.get("jobName"),
        "orgId": runner.org["dataId"],
        "orgName": runner.org["dataName"],
        "topicId": runner.topic["id"],
        "topicName": runner.topic["topicName"],
        "sourceDatasource": {
            "name": runner.source_ds["name"],
            "datasourceId": runner.source_ds["datasourceId"],
            "schema": runner.args.source_schema,
        },
        "targetDatasource": {
            "name": runner.target_ds["name"],
            "datasourceId": runner.target_ds["datasourceId"],
            "schema": runner.args.target_schema,
        },
        "scheduleState": (page_job or {}).get("scheduleState"),
        "scheduleJobs": len((page_job or {}).get("scheduleJobs") or []),
        "scheduleCreateResult": schedule_result,
        "tasks": [
            {
                **summary,
                "scheduleTasks": len(next(task for task in tasks if task["taskName"] == summary["taskName"]).get("scheduleTasks") or []),
            }
            for summary in task_summaries
        ],
    }


def main() -> None:
    args = parse_args()
    runner = Runner(args)
    runner.login()
    runner.resolve_org()
    runner.resolve_topic()
    runner.source_ds = runner.resolve_datasource(args.source_datasource)
    runner.target_ds = runner.resolve_datasource(args.target_datasource)

    sql_blocks = parse_sql_blocks(Path(args.sql_file))
    missing = [table for table in args.target_tables if table.lower() not in sql_blocks]
    if missing:
        raise SystemExit(f"missing SQL blocks for target tables: {', '.join(missing)}")

    job, tasks = runner.find_or_create_job()
    runner.verify_shells(tasks)
    _, _, template_detail = runner.find_template()

    task_summaries = []
    for task_name in args.target_tables:
        task = next(row for row in tasks if row["taskName"] == task_name)
        table_row = runner.exact_table(str(runner.target_ds["datasourceId"]), args.target_schema, task_name)
        target_columns = runner.table_columns(table_row)
        query = sql_blocks[task_name.lower()]
        aliases = extract_sql_aliases(query)
        task_summaries.append(
            runner.save_task_graph(
                job,
                task,
                query,
                aliases,
                target_columns,
                template_detail,
            )
        )

    schedule_result = (
        runner.schedule_target_tasks(job, [summary["taskName"] for summary in task_summaries])
        if args.schedule
        else None
    )
    summary = build_summary(runner, job, task_summaries, schedule_result)
    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
