#!/usr/bin/env python3
"""Offline unit & local Mock-MCP integration tests for df-job-auto-config-mcp."""

from __future__ import annotations

import copy
import json
import sys
import tempfile
import threading
import unittest
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from typing import Any

SCRIPTS_DIR = Path(__file__).resolve().parents[1] / "scripts"
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

import df96_mcp_client as mcp
import mcp_job_runner as runner_mod


def _make_tool_def(name: str, properties: dict[str, Any], required: list[str] | None = None) -> dict[str, Any]:
    return {
        "name": name,
        "description": f"Mock tool {name}",
        "inputSchema": {
            "type": "object",
            "properties": properties,
            "required": required or [],
        },
    }


MOCK_TOOLS = [
    _make_tool_def("topic_tree", {"orgId": {"type": "string"}}),
    _make_tool_def("product_list", {"orgId": {"type": "string"}}),
    _make_tool_def(
        "datasource_page",
        {"pageIndex": {"type": "integer"}, "pageSize": {"type": "integer"}, "name": {"type": "string"}, "orgId": {"type": "string"}},
        ["pageIndex", "pageSize"],
    ),
    _make_tool_def("datasource_getDetail", {"datasourceId": {"type": "string"}}),
    _make_tool_def("meta_getSchemas", {"datasourceId": {"type": "string"}}),
    _make_tool_def("meta_getTables", {"datasourceId": {"type": "string"}, "schemaName": {"type": "string"}}, ["datasourceId", "schemaName"]),
    _make_tool_def(
        "meta_getColumns",
        {"datasourceId": {"type": "string"}, "schemaName": {"type": "string"}, "tableName": {"type": "string"}},
        ["datasourceId", "schemaName", "tableName"],
    ),
    _make_tool_def("basic_genId", {}),
    _make_tool_def(
        "job_page",
        {"pageIndex": {"type": "integer"}, "pageSize": {"type": "integer"}, "searchKey": {"type": "string"}, "orgId": {"type": "string"}},
        ["pageIndex", "pageSize"],
    ),
    _make_tool_def("job_getDetail", {"jobId": {"type": "string"}, "orgId": {"type": "string"}}, ["jobId"]),
    # Matches live df-96 schema: jobJson string + confirmed boolean
    _make_tool_def("job_save", {"jobJson": {"type": "string"}, "confirmed": {"type": "boolean"}, "orgId": {"type": "string"}}, ["jobJson", "confirmed"]),
    _make_tool_def("task_getDetails", {"etlType": {"type": "integer"}, "jobId": {"type": "string"}, "orgId": {"type": "string"}}, ["jobId", "etlType"]),
    _make_tool_def(
        "task_getTaskDetail",
        {"taskId": {"type": "string"}, "taskType": {"type": "string"}, "jobId": {"type": "string"}, "orgId": {"type": "string"}},
        ["taskId", "taskType"],
    ),
    _make_tool_def("task_stepTemplate", {"taskId": {"type": "string"}, "jobId": {"type": "string"}, "orgId": {"type": "string"}}, ["taskId", "jobId"]),
    _make_tool_def("task_generateMapping", {"taskJson": {"type": "string"}, "orgId": {"type": "string"}}, ["taskJson"]),
    _make_tool_def("task_saveDf", {"taskJson": {"type": "string"}, "confirmed": {"type": "boolean"}, "orgId": {"type": "string"}}, ["taskJson", "confirmed"]),
    _make_tool_def("task_testDf", {"taskJson": {"type": "string"}, "confirmed": {"type": "boolean"}, "orgId": {"type": "string"}}, ["taskJson", "confirmed"]),
    _make_tool_def("task_test", {"taskJson": {"type": "string"}, "confirmed": {"type": "boolean"}, "orgId": {"type": "string"}}, ["taskJson", "confirmed"]),
    _make_tool_def("task_debugLogs", {"taskJson": {"type": "string"}, "orgId": {"type": "string"}}, ["taskJson"]),
    _make_tool_def("monitor_pageTaskInstance", {"pageSet": {"type": "object"}}, ["pageSet"]),
    _make_tool_def("monitor_lastestTaskInstance", {"topicId": {"type": "string"}, "executionMode": {"type": "string"}}, ["topicId", "executionMode"]),
    _make_tool_def("log_getTaskLogs", {"pageSet": {"type": "object"}}, ["pageSet"]),
    _make_tool_def("job_createSchedule", {"jobJson": {"type": "string"}, "confirmed": {"type": "boolean"}, "orgId": {"type": "string"}}, ["jobJson", "confirmed"]),
    _make_tool_def(
        "job_batchCreateSchedule",
        {"jobIds": {"type": "array"}, "workCluster": {"type": "string"}, "executionModes": {"type": "array"}, "confirmed": {"type": "boolean"}, "orgId": {"type": "string"}},
        ["jobIds", "workCluster", "executionModes", "confirmed"],
    ),
    _make_tool_def("schedule_page", {"pageSet": {"type": "object"}}, ["pageSet"]),
    _make_tool_def("schedule_getJob", {"jobDto": {"type": "object"}}, ["jobDto"]),
    _make_tool_def("schedule_saveJob", {"jobDto": {"type": "object"}, "confirmed": {"type": "boolean"}}, ["jobDto", "confirmed"]),
    _make_tool_def("task_queryOrg", {"dbId": {"type": "string"}, "token": {"type": "string"}, "orgId": {"type": "string"}}, ["dbId", "token"]),
]


class MockDf96State:
    """In-memory mock DF backend exposed over real HTTP/SSE MCP JSON-RPC."""

    def __init__(self) -> None:
        self.calls: list[tuple[str, dict[str, Any]]] = []
        self.write_calls: list[str] = []
        self.id_seq = 9000
        self.use_sse = True
        self.reverse_step_order_on_readback = True
        self.corrupt_chinese_sql = False
        self.inject_dirty_state_error = False
        self.debug_rows = (12, 12)
        self.last_org_header = ""

        self.orgs = [{"orgId": "49001", "orgName": "卫宁5X"}]
        self.topics = [
            {
                "id": "topic_root",
                "topicName": "5xHIS+WiNEX",
                "childes": [{"id": "topic_blood", "topicName": "输血信息", "childes": []}],
            }
        ]
        self.datasources = [
            {"datasourceId": "ds_src", "name": "检验50"},
            {"datasourceId": "ds_tgt", "name": "HDW_greenplum"},
        ]
        self.tables = {
            ("ds_tgt", "public"): [
                {"tableName": "medtech_lis_report"},
                {"tableName": "medtech_lis_report_result"},
            ],
            ("ds_src", "WINDBA"): [
                {"tableName": "WN_MEDTECH_LIS_REPORT"},
            ],
        }
        self.columns = {
            ("ds_tgt", "public", "medtech_lis_report"): [
                {"columnName": "report_id", "columnType": "varchar", "columnJdbcType": 12, "columnPrecision": 64, "columnScale": 0, "isPrimarykey": 1, "notNull": 1, "position": 0},
                {"columnName": "patient_name", "columnType": "varchar", "columnJdbcType": 12, "columnPrecision": 128, "columnScale": 0, "isPrimarykey": 0, "notNull": 0, "position": 1},
                {"columnName": "unmapped_extra", "columnType": "varchar", "columnJdbcType": 12, "columnPrecision": 64, "columnScale": 0, "isPrimarykey": 0, "notNull": 0, "position": 2},
            ],
            ("ds_tgt", "public", "medtech_lis_report_result"): [
                {"columnName": "result_id", "columnType": "varchar", "columnJdbcType": 12, "columnPrecision": 64, "columnScale": 0, "isPrimarykey": 1, "notNull": 1, "position": 0},
                {"columnName": "item_value", "columnType": "varchar", "columnJdbcType": 12, "columnPrecision": 255, "columnScale": 0, "isPrimarykey": 0, "notNull": 0, "position": 1},
            ],
            ("ds_src", "WINDBA", "WN_MEDTECH_LIS_REPORT"): [
                {"columnName": "REPORT_ID", "columnType": "varchar", "columnJdbcType": 12, "columnPrecision": 64, "columnScale": 0, "isPrimarykey": 1, "notNull": 1, "position": 0},
                {"columnName": "PATIENT_NAME", "columnType": "varchar", "columnJdbcType": 12, "columnPrecision": 128, "columnScale": 0, "isPrimarykey": 0, "notNull": 0, "position": 1},
            ],
        }
        self.jobs: dict[str, dict[str, Any]] = {
            "tpl_job_script": {
                "id": "tpl_job_script",
                "orgId": "49001",
                "jobName": "模板-脚本抽取",
                "topicId": "topic_blood",
                "etlType": 0,
                "scheduleState": 0,
                "scheduleJobs": [],
            },
            "tpl_job_table": {
                "id": "tpl_job_table",
                "orgId": "49001",
                "jobName": "模板-表抽取",
                "topicId": "topic_blood",
                "etlType": 0,
                "scheduleState": 0,
                "scheduleJobs": [],
            },
        }
        self.tasks_by_job: dict[str, list[dict[str, Any]]] = {
            "tpl_job_script": [
                {
                    "id": "tpl_task_script",
                    "orgId": "49001",
                    "jobId": "tpl_job_script",
                    "taskName": "tpl_script_tbl",
                    "tableName": "tpl_script_tbl",
                    "tableId": "tpl_tbl_id_1",
                    "taskType": "DF",
                    "createTime": "2026-12-01 00:00:00",
                    "updateTime": "2026-12-01 00:00:00",
                    "scheduleTasks": [],
                }
            ],
            "tpl_job_table": [
                {
                    "id": "tpl_task_table",
                    "orgId": "49001",
                    "jobId": "tpl_job_table",
                    "taskName": "tpl_table_tbl",
                    "tableName": "tpl_table_tbl",
                    "tableId": "tpl_tbl_id_2",
                    "taskType": "DF",
                    "createTime": "2026-12-01 00:00:00",
                    "updateTime": "2026-12-01 00:00:00",
                    "scheduleTasks": [],
                }
            ],
        }
        self.task_details: dict[str, dict[str, Any]] = {
            "tpl_task_script": {
                "id": "tpl_task_script",
                "taskId": "tpl_task_script",
                "jobId": "tpl_job_script",
                "taskName": "tpl_script_tbl",
                "tableName": "tpl_script_tbl",
                "tableId": "tpl_tbl_id_1",
                "createTime": "2026-12-01 00:00:00",
                "stepList": [
                    {"id": "s1", "stepType": "SqlInput", "table": {"id": "t1"}, "columns": [], "mappings": []},
                    {"id": "s2", "stepType": "TableOutput", "operateType": "merge", "table": {"id": "t2"}, "columns": [], "mappings": []},
                ],
                "hopList": [{"id": "h1", "fromStepId": "s1", "toStepId": "s2"}],
            },
            "tpl_task_table": {
                "id": "tpl_task_table",
                "taskId": "tpl_task_table",
                "jobId": "tpl_job_table",
                "taskName": "tpl_table_tbl",
                "tableName": "tpl_table_tbl",
                "tableId": "tpl_tbl_id_2",
                "createTime": "2026-12-01 00:00:00",
                "stepList": [
                    {
                        "id": "ts1",
                        "stepType": "TableInput",
                        "tableName": "WN_OLD_TEMPLATE",
                        "logicTableName": "WN_OLD_TEMPLATE",
                        "tableAlias": "WN_OLD_TEMPLATE",
                        "whereString": "WN_OLD_TEMPLATE.MODIFIED_AT BETWEEN ${lowerbound} AND ${upperbound}",
                        "table": {"id": "tt1"},
                        "columns": [],
                        "mappings": [],
                    },
                    {"id": "ts2", "stepType": "TableOutput", "operateType": "merge", "table": {"id": "tt2"}, "columns": [], "mappings": []},
                ],
                "hopList": [{"id": "th1", "fromStepId": "ts1", "toStepId": "ts2"}],
            },
        }
        self.instances: dict[str, list[dict[str, Any]]] = {}
        self.schedules: list[dict[str, Any]] = []

    def next_id(self) -> str:
        self.id_seq += 1
        return str(self.id_seq)

    def handle_tool(self, name: str, args: dict[str, Any]) -> Any:
        self.calls.append((name, copy.deepcopy(args)))
        if name in ("job_save", "task_saveDf", "task_testDf", "job_createSchedule", "job_batchCreateSchedule"):
            self.write_calls.append(name)

        if name == "task_queryOrg":
            return {"success": True, "data": self.orgs}
        if name == "topic_tree":
            return {"success": True, "data": self.topics}
        if name == "datasource_page":
            target = args.get("name") or ""
            rows = [d for d in self.datasources if not target or target in d["name"]]
            return {"content": rows}
        if name == "meta_getTables":
            return self.tables.get((str(args["datasourceId"]), str(args["schemaName"])), [])
        if name == "meta_getColumns":
            return self.columns.get(
                (str(args["datasourceId"]), str(args["schemaName"]), str(args["tableName"])),
                [],
            )
        if name == "basic_genId":
            return {"success": True, "data": self.next_id()}
        if name == "job_page":
            key = args.get("searchKey") or ""
            rows = [j for j in self.jobs.values() if not key or key in j["jobName"]]
            return {"content": rows}
        if name == "job_getDetail":
            return self.jobs.get(str(args["jobId"])) or {}
        if name == "job_save":
            if self.inject_dirty_state_error:
                return {
                    "success": False,
                    "message": "Duplicate key CheckTableVo{tableName='cli_diag_system_mapping', schemaName='ods'}",
                }
            payload = json.loads(args["jobJson"])
            job_id = str(payload.get("id") or self.next_id())
            job_obj = copy.deepcopy(payload)
            job_obj["id"] = job_id
            raw_tasks = job_obj.pop("tasks", [])
            self.jobs[job_id] = job_obj
            saved_tasks = []
            for t in raw_tasks:
                t_copy = copy.deepcopy(t)
                if not t_copy.get("id"):
                    t_copy["id"] = self.next_id()
                if not t_copy.get("tableId"):
                    t_copy["tableId"] = self.next_id()
                t_copy["jobId"] = job_id
                t_copy.setdefault("createTime", "2026-12-09 13:00:00")
                t_copy.setdefault("updateTime", "2026-12-09 13:00:00")
                t_copy["operateType"] = "NONE"
                saved_tasks.append(t_copy)
                self.task_details.setdefault(
                    t_copy["id"],
                    {**copy.deepcopy(t_copy), "stepList": [], "hopList": []},
                )
            self.tasks_by_job[job_id] = saved_tasks
            return {"success": True, "data": job_obj}
        if name == "task_getDetails":
            return self.tasks_by_job.get(str(args["jobId"]), [])
        if name == "task_getTaskDetail":
            detail = copy.deepcopy(self.task_details.get(str(args["taskId"]), {}))
            if self.reverse_step_order_on_readback and len(detail.get("stepList") or []) == 2:
                detail["stepList"] = list(reversed(detail["stepList"]))
            return detail
        if name == "task_saveDf":
            payload = json.loads(args["taskJson"])
            for step in payload.get("stepList") or []:
                if step.get("stepType") == "SqlInput":
                    for col in step.get("columns") or []:
                        if col.get("autoIncrement1") is None:
                            return {"success": False, "message": "null value in column auto_increment_1"}
                    if self.corrupt_chinese_sql:
                        step["sqlScript"] = "SELECT '????' AS patient_name FROM t"
            self.task_details[str(payload["id"])] = copy.deepcopy(payload)
            return {"success": True, "data": {"id": payload["id"]}}
        if name == "monitor_pageTaskInstance":
            ps = args.get("pageSet") or {}
            tid = str(ps.get("etlTaskId") or "")
            return {"content": self.instances.get(tid, [])}
        if name == "task_testDf":
            payload = json.loads(args["taskJson"])
            tid = str(payload["id"])
            inst_id = self.next_id()
            self.instances.setdefault(tid, []).insert(
                0,
                {
                    "id": inst_id,
                    "state": "SUCCESS",
                    "readCount": self.debug_rows[0],
                    "writeCount": self.debug_rows[1],
                },
            )
            return {"success": True, "data": {"instanceId": inst_id}}
        if name == "task_debugLogs":
            payload = json.loads(args["taskJson"])
            tid = str(payload["id"])
            return self.instances.get(tid, [])
        if name == "job_createSchedule":
            payload = json.loads(args["jobJson"])
            job_id = str(payload["id"])
            mode = (payload.get("executionModes") or ["BATCH"])[0]
            self.jobs[job_id]["scheduleState"] = 1
            self.jobs[job_id]["scheduleJobs"] = [{"executionMode": mode, "crontab": "0 0 2 * * ?"}]
            target_tid = str(payload["tasks"][0]["id"])
            for t in self.tasks_by_job.get(job_id, []):
                if str(t["id"]) == target_tid:
                    t.setdefault("scheduleTasks", []).append({"taskExecuteType": mode})
            self.schedules.append({"id": self.next_id(), "jobId": job_id, "name": self.jobs[job_id]["jobName"], "jobName": self.jobs[job_id]["jobName"], "executionMode": mode, "releaseState": "OFFLINE"})
            return {"success": True, "data": "ok"}
        if name == "schedule_page":
            ps = args.get("pageSet") or {}
            key = ps.get("searchKey") or ""
            return {"content": [s for s in self.schedules if not key or key in s["jobName"]]}
        if name == "schedule_getJob":
            sid = str((args.get("jobDto") or {}).get("id"))
            return next((s for s in self.schedules if str(s["id"]) == sid), {})
        if name == "schedule_saveJob":
            dto = args.get("jobDto") or {}
            for s in self.schedules:
                if str(s["id"]) == str(dto.get("id")):
                    s.update(dto)
                    return s
            return dto
        return {"success": True, "data": None}


def start_mock_mcp_server(state: MockDf96State) -> tuple[HTTPServer, str]:
    class Handler(BaseHTTPRequestHandler):
        def log_message(self, format: str, *args: Any) -> None:
            return

        def do_POST(self) -> None:
            length = int(self.headers.get("Content-Length", "0"))
            raw = self.rfile.read(length).decode("utf-8")
            req = json.loads(raw)
            state.last_org_header = self.headers.get("Accept-system-org", "")
            method = req.get("method")
            req_id = req.get("id")

            if method == "notifications/initialized":
                self.send_response(202)
                self.end_headers()
                return

            if method == "initialize":
                rpc = {
                    "jsonrpc": "2.0",
                    "id": req_id,
                    "result": {
                        "protocolVersion": mcp.PROTOCOL_VERSION,
                        "serverInfo": {"name": "mock-df-96", "version": "1.0"},
                        "capabilities": {"tools": {}},
                    },
                }
            elif method == "tools/list":
                cursor = (req.get("params") or {}).get("cursor")
                if not cursor:
                    rpc = {
                        "jsonrpc": "2.0",
                        "id": req_id,
                        "result": {"tools": MOCK_TOOLS[:10], "nextCursor": "page2"},
                    }
                else:
                    rpc = {
                        "jsonrpc": "2.0",
                        "id": req_id,
                        "result": {"tools": MOCK_TOOLS[10:]},
                    }
            elif method == "tools/call":
                params = req.get("params") or {}
                out = state.handle_tool(params["name"], params.get("arguments") or {})
                rpc = {
                    "jsonrpc": "2.0",
                    "id": req_id,
                    "result": {
                        "content": [{"type": "text", "text": json.dumps(out, ensure_ascii=False)}],
                        "isError": False,
                    },
                }
            else:
                rpc = {"jsonrpc": "2.0", "id": req_id, "error": {"code": -32601, "message": "unknown method"}}

            self.send_response(200)
            self.send_header("mcp-session-id", "mock-sess-42")
            if state.use_sse:
                self.send_header("Content-Type", "text/event-stream; charset=utf-8")
                self.end_headers()
                payload = f"event: message\ndata: {json.dumps(rpc, ensure_ascii=False)}\n\n"
                self.wfile.write(payload.encode("utf-8"))
            else:
                self.send_header("Content-Type", "application/json; charset=utf-8")
                self.end_headers()
                self.wfile.write(json.dumps(rpc, ensure_ascii=False).encode("utf-8"))

    server = HTTPServer(("127.0.0.1", 0), Handler)
    port = server.server_address[1]
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    return server, f"http://127.0.0.1:{port}/dataintegration/mcp"


class SqlParsingTests(unittest.TestCase):
    def test_parse_ascii_and_chinese_markers(self) -> None:
        sql_text = """
--- TARGET_TABLE: medtech_lis_report ---
-- 中文注释
SELECT
    a.id AS report_id,
    (SELECT TOP 1 x.name FROM sub_table x WHERE x.id = a.id) AS patient_name -- 含子查询FROM
FROM dbo.lis_report a
OUTER APPLY (SELECT y.code FROM dbo.dict y WHERE y.id = a.id) d;

--- 目标表：public.medtech_lis_report_result ---
WITH base AS (
    SELECT r.id AS raw_id, r.val FROM dbo.lis_res r
)
SELECT
    raw_id AS result_id,
    COALESCE(val, '阴性') AS item_value
FROM base;
"""
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "mapping.sql"
            p.write_text(sql_text, encoding="utf-8")
            blocks = runner_mod.parse_sql_blocks(p)
            self.assertEqual(set(blocks.keys()), {"medtech_lis_report", "medtech_lis_report_result"})
            self.assertEqual(
                runner_mod.extract_sql_aliases(blocks["medtech_lis_report"]),
                ["report_id", "patient_name"],
            )
            self.assertEqual(
                runner_mod.extract_sql_aliases(blocks["medtech_lis_report_result"]),
                ["result_id", "item_value"],
            )

    def test_dirty_state_conflict_detection(self) -> None:
        err = "Duplicate key CheckTableVo{tableName='cli_diag_system_mapping', schemaName='ods'}"
        conflict = mcp.detect_dirty_state_conflict(err, ["medtech_lis_report"])
        self.assertIsNotNone(conflict)
        assert conflict is not None
        self.assertEqual(conflict["conflictTable"], "cli_diag_system_mapping")
        # Not treated as unrelated dirty state when table IS in requested targets
        self.assertIsNone(mcp.detect_dirty_state_conflict(err, ["cli_diag_system_mapping"]))

    def test_gateway_http_200_auth_failure_raises_clear_error(self) -> None:
        raw = json.dumps(
            {
                "blockInWarn": False,
                "errorDetail": {"code": "401", "message": "请求访问：/mcp，认证失败，无法访问系统资源"},
                "success": False,
            },
            ensure_ascii=False,
        )
        with self.assertRaises(mcp.McpError) as ctx:
            mcp.parse_rpc_response(raw, expected_id=1)
        self.assertIn("401", str(ctx.exception))
        self.assertIn("认证失败", str(ctx.exception))

    def test_gateway_401_retry_is_opt_in(self) -> None:
        raw_401 = json.dumps(
            {
                "success": False,
                "errorDetail": {"code": "401", "message": "401:认证失败"},
            },
            ensure_ascii=False,
        )
        raw_ok = json.dumps({"jsonrpc": "2.0", "id": 1, "result": {"ok": True}})

        calls = 0

        def fake_post(self_client: Any, payload: dict[str, Any], *, expect_response: bool = True) -> tuple[str, dict[str, str]]:
            nonlocal calls
            calls += 1
            return (raw_401 if calls == 1 else raw_ok), {}

        client_no_retry = mcp.Df96McpClient("http://mock", {}, retry_gateway_401=0)
        client_no_retry._post = fake_post.__get__(client_no_retry, mcp.Df96McpClient)  # type: ignore[method-assign]
        with self.assertRaises(mcp.GatewayAuthError):
            client_no_retry._post_rpc({"jsonrpc": "2.0", "id": 1, "method": "tools/list"}, expected_id=1)

        calls = 0
        client_retry = mcp.Df96McpClient("http://mock", {}, retry_gateway_401=2)
        client_retry._post = fake_post.__get__(client_retry, mcp.Df96McpClient)  # type: ignore[method-assign]
        rpc, _ = client_retry._post_rpc({"jsonrpc": "2.0", "id": 1, "method": "tools/list"}, expected_id=1)
        self.assertEqual(rpc["result"], {"ok": True})
        self.assertEqual(calls, 2)


class EndToEndMockMcpTests(unittest.TestCase):
    def setUp(self) -> None:
        self.state = MockDf96State()
        self.server, self.url = start_mock_mcp_server(self.state)
        self.tmp = tempfile.TemporaryDirectory()
        self.tmp_path = Path(self.tmp.name)
        self.mcp_cfg = self.tmp_path / ".mcp.json"
        self.mcp_cfg.write_text(
            json.dumps(
                {
                    "mcpServers": {
                        "df-96": {
                            "type": "http",
                            "url": self.url,
                            "headers": {
                                "Authorization": "secret-token-should-not-leak",
                                "Accept-system-org": "default-org",
                            },
                        }
                    }
                }
            ),
            encoding="utf-8",
        )
        self.sql_file = self.tmp_path / "mapping.sql"
        self.sql_file.write_text(
            """--- TARGET_TABLE: medtech_lis_report ---
SELECT
    r.id AS report_id,
    COALESCE(r.pat_name, '未知患者') AS patient_name
FROM dbo.lis_report r;

--- TARGET_TABLE: medtech_lis_report_result ---
SELECT
    d.id AS result_id,
    d.val AS item_value
FROM dbo.lis_detail d;
""",
            encoding="utf-8",
        )

    def tearDown(self) -> None:
        self.server.shutdown()
        self.server.server_close()
        self.tmp.cleanup()

    def _run_args(self, argv: list[str]) -> dict[str, Any]:
        args = runner_mod.parse_args(["--mcp-config", str(self.mcp_cfg), *argv])
        client = mcp.Df96McpClient.from_config(args.mcp_config, org_override=args.org_id)
        client.connect()
        self.assertEqual(client.session_id, "mock-sess-42")
        return runner_mod.McpJobRunner(args, client).run()

    def test_inspect_tools(self) -> None:
        report = self._run_args(["--inspect-tools", "--org-id", "49001"])
        self.assertEqual(report["missing"], [])
        self.assertEqual(report["totalRegisteredTools"], len(MOCK_TOOLS))
        self.assertIn("jobJson", report["tools"]["job_save"]["properties"])
        self.assertEqual(self.state.last_org_header, "49001")

    def test_dry_run_makes_zero_writes_and_dumps_preview(self) -> None:
        dump_dir = self.tmp_path / "preview"
        result = self._run_args(
            [
                "--dry-run",
                "--org-id", "49001",
                "--topic-parent-name", "5xHIS+WiNEX",
                "--topic-name", "输血信息",
                "--job-name", "5X-血型鉴定MCP测试",
                "--source-datasource", "检验50",
                "--source-schema", "dbo",
                "--target-datasource", "HDW_greenplum",
                "--target-table", "medtech_lis_report",
                "--target-table", "medtech_lis_report_result",
                "--sql-file", str(self.sql_file),
                "--dump-dir", str(dump_dir),
            ]
        )
        self.assertTrue(result["dryRun"])
        self.assertEqual(self.state.write_calls, [])
        self.assertTrue((dump_dir / "job_save.json").is_file())
        self.assertTrue((dump_dir / "task_medtech_lis_report.json").is_file())
        self.assertEqual(result["tasks"][0]["unmappedTargets"], ["unmapped_extra"])

    def test_script_mode_full_lifecycle_with_debug_and_schedule(self) -> None:
        self.state.use_sse = False  # Also verify plain JSON MCP response path
        result = self._run_args(
            [
                "--org-id", "49001",
                "--topic-parent-name", "5xHIS+WiNEX",
                "--topic-name", "输血信息",
                "--job-name", "5X-血型鉴定MCP测试",
                "--source-datasource", "检验50",
                "--source-schema", "dbo",
                "--target-datasource", "HDW_greenplum",
                "--target-table", "medtech_lis_report",
                "--target-table", "medtech_lis_report_result",
                "--sql-file", str(self.sql_file),
                "--debug",
                "--debug-poll-interval", "0.01",
                "--schedule",
                "--schedule-cron", "0 0 2 * * ?",
                "--schedule-remark", "nightly",
            ]
        )
        self.assertFalse(result["dryRun"])
        self.assertEqual(result["jobName"], "5X-血型鉴定MCP测试")
        self.assertEqual(len(result["tasks"]), 2)
        # Reversed stepList order still validated properly via hop direction
        self.assertTrue(result["tasks"][0]["hopDirectionValid"])
        self.assertEqual(result["tasks"][0]["mappedColumns"], 2)
        self.assertEqual(result["tasks"][0]["unmappedTargets"], ["unmapped_extra"])
        self.assertEqual(result["tasks"][0]["debug"]["validationLevel"], "passed_with_rows")
        self.assertEqual(result["scheduleVerification"]["scheduleState"], 1)
        self.assertEqual(result["scheduleVerification"]["missingScheduleTasks"], [])
        self.assertEqual(result["scheduleVerification"]["scheduleCenterMatches"], 2)
        self.assertEqual(result["scheduleVerification"]["scheduleFormUpdates"][0]["crontab"], "0 0 2 * * ?")
        self.assertEqual(result["scheduleVerification"]["scheduleFormUpdates"][0]["releaseState"], "OFFLINE")

    def test_table_mode_rewrites_where_string_and_preserves_uppercase(self) -> None:
        result = self._run_args(
            [
                "--org-id", "49001",
                "--topic-name", "输血信息",
                "--job-name", "60-单表同步MCP测试",
                "--source-datasource", "检验50",
                "--source-schema", "WINDBA",
                "--target-datasource", "HDW_greenplum",
                "--target-table", "medtech_lis_report",
                "--input-mode", "table",
                "--source-table-prefix", "WN_",
            ]
        )
        task_summary = result["tasks"][0]
        self.assertEqual(task_summary["inputMode"], "table")
        self.assertIn("WN_MEDTECH_LIS_REPORT.MODIFIED_AT", task_summary["whereString"])
        self.assertNotIn("WN_OLD_TEMPLATE", task_summary["whereString"])

    def test_detects_chinese_mojibake_in_persisted_sql(self) -> None:
        self.state.corrupt_chinese_sql = True
        with self.assertRaises(mcp.McpError) as ctx:
            self._run_args(
                [
                    "--org-id", "49001",
                    "--topic-name", "输血信息",
                    "--job-name", "5X-乱码校验测试",
                    "--source-datasource", "检验50",
                    "--source-schema", "dbo",
                    "--target-datasource", "HDW_greenplum",
                    "--target-table", "medtech_lis_report",
                    "--sql-file", str(self.sql_file),
                ]
            )
        self.assertIn("corrupted", str(ctx.exception))

    def test_stops_on_backend_dirty_state_conflict(self) -> None:
        self.state.inject_dirty_state_error = True
        with self.assertRaises(mcp.McpError) as ctx:
            self._run_args(
                [
                    "--org-id", "49001",
                    "--topic-name", "输血信息",
                    "--job-name", "5X-脏状态测试",
                    "--source-datasource", "检验50",
                    "--source-schema", "dbo",
                    "--target-datasource", "HDW_greenplum",
                    "--target-table", "medtech_lis_report",
                    "--sql-file", str(self.sql_file),
                ]
            )
        self.assertIn("backend_dirty_state", str(ctx.exception))
        self.assertIn("cli_diag_system_mapping", str(ctx.exception))

    def test_zero_row_debug_marked_execution_only(self) -> None:
        self.state.debug_rows = (0, 0)
        result = self._run_args(
            [
                "--org-id", "49001",
                "--topic-name", "输血信息",
                "--job-name", "5X-零行调试测试",
                "--source-datasource", "检验50",
                "--source-schema", "dbo",
                "--target-datasource", "HDW_greenplum",
                "--target-table", "medtech_lis_report",
                "--sql-file", str(self.sql_file),
                "--debug",
                "--debug-poll-interval", "0.01",
            ]
        )
        self.assertEqual(result["tasks"][0]["debug"]["validationLevel"], "execution_only_0_rows")

    def test_schema_adapter_handles_custom_json_field_and_missing_required(self) -> None:
        client = mcp.Df96McpClient(self.url, {})
        client._tools = {
            "custom_save": _make_tool_def(
                "custom_save",
                {"taskDfJson": {"type": "string"}, "confirmed": {"type": "boolean"}},
                ["taskDfJson", "confirmed"],
            ),
            "strict_tool": _make_tool_def(
                "strict_tool",
                {"mustHave": {"type": "string"}},
                ["mustHave"],
            ),
        }
        adapted = client.adapt_arguments("custom_save", {}, raw_payload={"id": "1"}, confirmed=True)
        self.assertEqual(json.loads(adapted["taskDfJson"]), {"id": "1"})
        self.assertTrue(adapted["confirmed"])
        with self.assertRaises(mcp.McpSchemaMismatchError):
            client.adapt_arguments("strict_tool", {})

    def test_debug_handles_command_id_and_parses_flink_metrics_from_read_job_log(self) -> None:
        # Simulate live df-96 behavior: task_testDf returns a command ID (not taskInstanceId),
        # task_debugLogs omits readCount/writeCount, and read_job_log contains Flink metrics.
        client = mcp.Df96McpClient.from_config(self.mcp_cfg, org_override="49001")
        client.connect()
        client._tools = {
            **{t["name"]: t for t in MOCK_TOOLS},
            "read_job_log": _make_tool_def(
                "read_job_log",
                {"taskInstanceId": {"type": "integer"}, "skipLineNum": {"type": "integer"}, "limit": {"type": "integer"}},
                ["taskInstanceId", "skipLineNum", "limit"],
            ),
        }
        orig_call = client.call_tool

        def patched_call(tool_name: str, candidates: Any = None, **kwargs: Any) -> Any:
            if tool_name == "task_testDf":
                orig_call(tool_name, candidates, **kwargs)
                return {"status": "SUCCESS", "data": 999999999}  # Different command ID
            if tool_name == "task_debugLogs":
                rows = orig_call(tool_name, candidates, **kwargs)
                return [{"id": r["id"], "state": r["state"]} for r in rows]
            if tool_name == "read_job_log":
                return {
                    "lineNum": 2,
                    "message": "metrics select-count: 7   insert-count: 7   select-count-adjusted: false\nSend task execute status: SUCCESS",
                }
            return orig_call(tool_name, candidates, **kwargs)

        client.call_tool = patched_call  # type: ignore[method-assign]
        args = runner_mod.parse_args(
            [
                "--mcp-config", str(self.mcp_cfg),
                "--org-id", "49001",
                "--topic-name", "输血信息",
                "--job-name", "5X-命令ID与Flink日志测试",
                "--source-datasource", "检验50",
                "--source-schema", "dbo",
                "--target-datasource", "HDW_greenplum",
                "--target-table", "medtech_lis_report",
                "--sql-file", str(self.sql_file),
                "--debug", "--debug-poll-interval", "0.01",
            ]
        )
        res = runner_mod.McpJobRunner(args, client).run()
        dbg = res["tasks"][0]["debug"]
        self.assertEqual(dbg["state"], "SUCCESS")
        self.assertEqual(dbg["readRows"], 7)
        self.assertEqual(dbg["writeRows"], 7)
        self.assertEqual(dbg["validationLevel"], "passed_with_rows")


if __name__ == "__main__":
    unittest.main()
