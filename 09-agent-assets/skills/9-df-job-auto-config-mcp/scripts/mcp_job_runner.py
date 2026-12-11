#!/usr/bin/env python3
"""Provision, repair, debug, and schedule new-page DataFactory jobs via df-96 MCP.

This runner is the MCP-native counterpart to `6-df-job-auto-config/scripts/new_page_job_runner.py`.
All DataFactory operations go through `df-96` MCP tools (zero legacy HTTP API calls,
zero third-party Python dependencies).

Modes:
- `--inspect-tools`: Read-only check of live `df-96` MCP tool schemas.
- `--dry-run`: Read-only metadata lookup + SQL parsing + payload build + validation preview.
- Default (write): Create/repair job shell + task graphs via `job_save` and `task_saveDf`.
- `--debug`: Trigger a real MCP debug run (`task_testDf`/`task_test`) and wait for terminal state.
- `--schedule`: Attach `BATCH` scheduling via `job_createSchedule`/`job_batchCreateSchedule` and verify.
"""

from __future__ import annotations

import argparse
import copy
import json
import re
import sys
import time
from pathlib import Path
from typing import Any

from df96_mcp_client import (
    Df96McpClient,
    DfBusinessError,
    McpError,
    detect_dirty_state_conflict,
    unwrap_data,
)


DEFAULT_PRODUCT_ID = "2"
DEFAULT_SOURCE_SYS_ID = "335479274865948672"
DEFAULT_SOURCE_SYS_VERSION = "V1.0"
DEFAULT_FIRM_ID = "102914335293440"
DEFAULT_SQL_INPUT_STEP_NAME = "\u811a\u672c\u8f93\u5165"
DEFAULT_TABLE_INPUT_STEP_NAME = "\u5e93\u8868\u8f93\u5165"
DEFAULT_TABLE_OUTPUT_STEP_NAME = "\u5e93\u8868\u8f93\u51fa"

REQUIRED_INSPECT_TOOLS = [
    "topic_tree",
    "product_list",
    "datasource_page",
    "datasource_getDetail",
    "meta_getSchemas",
    "meta_getTables",
    "meta_getColumns",
    "basic_genId",
    "job_page",
    "job_getDetail",
    "job_save",
    "task_getDetails",
    "task_getTaskDetail",
    "task_stepTemplate",
    "task_generateMapping",
    "task_saveDf",
    "task_testDf",
    "task_test",
    "task_debugLogs",
    "monitor_pageTaskInstance",
    "monitor_lastestTaskInstance",
    "log_getTaskLogs",
    "job_createSchedule",
    "job_batchCreateSchedule",
    "schedule_page",
    "schedule_getJob",
    "task_queryOrg",
]

TERMINAL_SUCCESS_STATES = {"SUCCESS", "SUCCEEDED", "7", "FINISH", "FINISHED"}
TERMINAL_FAILURE_STATES = {"FAILURE", "FAILED", "FAIL", "ERROR", "STOP", "STOPPED", "KILL", "KILLED", "6", "5"}


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Create, repair, debug, and schedule new-page DF jobs via df-96 MCP."
    )
    parser.add_argument("--mcp-config", help="Path to .mcp.json (auto-discovered by default)")
    parser.add_argument("--org-id", help="Target orgId (overrides Accept-system-org for this run)")
    parser.add_argument("--org-name", help="Target orgName (used only if --org-id is omitted)")
    parser.add_argument(
        "--inspect-tools",
        action="store_true",
        help="Read-only: inspect live df-96 MCP tool schemas and exit",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Read-only: resolve metadata, parse SQL, build payloads, and print summary without writing",
    )
    parser.add_argument("--dump-dir", help="Optional directory to save generated job/task JSON previews")

    parser.add_argument("--topic-name", help="Target topic name")
    parser.add_argument("--topic-parent-name", help="Optional parent topic name")
    parser.add_argument("--product-id", default=DEFAULT_PRODUCT_ID, help="ETL productId (default: 2)")
    parser.add_argument("--job-name", help="Target job name")
    parser.add_argument("--source-datasource", help="Source datasource name")
    parser.add_argument("--source-schema", help="Source schema name")
    parser.add_argument("--target-datasource", help="Target datasource name")
    parser.add_argument("--target-schema", help="Target schema name (defaults to public for HDW_greenplum)")
    parser.add_argument(
        "--target-table",
        action="append",
        dest="target_tables",
        help="Repeat once per target table",
    )
    parser.add_argument(
        "--input-mode",
        choices=("script", "table"),
        help="Extraction mode: 'table' defaults for single table without --sql-file; 'script' otherwise",
    )
    parser.add_argument("--sql-file", help="UTF-8 multi-target or single-target SELECT mapping SQL file")
    parser.add_argument(
        "--source-table",
        action="append",
        dest="source_tables",
        help="Explicit source table name(s) in table mode (same order as --target-table)",
    )
    parser.add_argument(
        "--source-table-prefix",
        default="",
        help="Optional source table naming prefix in table mode, e.g. 'WN_'",
    )
    parser.add_argument(
        "--where-string",
        help="Optional explicit incremental WHERE clause in table mode (overrides template alias rewrite)",
    )
    parser.add_argument("--template-job-name", help="Existing job name to clone DF task graph from")
    parser.add_argument("--template-task-name", help="Optional task name within template job")
    parser.add_argument("--template-file", help="Optional local JSON file containing a reference task detail")

    parser.add_argument("--debug", action="store_true", help="Run live MCP debug verification after saving")
    parser.add_argument("--debug-timeout", type=int, default=300, help="Debug poll timeout in seconds")
    parser.add_argument("--debug-poll-interval", type=float, default=3.0, help="Debug poll interval in seconds")

    parser.add_argument("--schedule", action="store_true", help="Attach scheduling after saving")
    parser.add_argument(
        "--schedule-mode",
        choices=("task", "batch"),
        default="task",
        help="'task' uses job_createSchedule per target task (safe default); 'batch' uses job_batchCreateSchedule",
    )
    parser.add_argument("--work-cluster", default="1", help="Schedule workCluster (default: 1)")
    parser.add_argument("--execution-mode", default="BATCH", help="Schedule executionMode (default: BATCH)")
    parser.add_argument("--schedule-cron", help="Optional cron expression applied via schedule_saveJob (remains OFFLINE)")
    parser.add_argument("--schedule-remark", help="Optional remark applied via schedule_saveJob (remains OFFLINE)")
    parser.add_argument("--page-size", type=int, default=100, help="Page size for MCP list lookups (df-96 max: 100)")
    parser.add_argument(
        "--retry-gateway-401",
        type=int,
        default=0,
        help="Explicit opt-in retry count ONLY for pre-business gateway 401 (e.g. broken half-node LB; default: 0)",
    )
    parser.add_argument("--verbose", action="store_true", help="Print step progress to stderr")
    return parser.parse_args(argv)


def _log(msg: str, enabled: bool) -> None:
    if enabled:
        print(f"[df-mcp-runner] {msg}", file=sys.stderr)


# ---------------------------------------------------------------------------
# SQL block parsing & outer SELECT ... FROM alias extraction
# ---------------------------------------------------------------------------

def _strip_sql_comments(sql: str) -> str:
    """Remove `--` line comments and `/* ... */` block comments outside string literals."""
    out: list[str] = []
    i = 0
    n = len(sql)
    in_single = False
    in_double = False
    while i < n:
        ch = sql[i]
        nxt = sql[i + 1] if i + 1 < n else ""
        if in_single:
            out.append(ch)
            if ch == "'":
                if nxt == "'":
                    out.append(nxt)
                    i += 2
                    continue
                in_single = False
            i += 1
            continue
        if in_double:
            out.append(ch)
            if ch == '"':
                if nxt == '"':
                    out.append(nxt)
                    i += 2
                    continue
                in_double = False
            i += 1
            continue
        if ch == "'":
            in_single = True
            out.append(ch)
            i += 1
            continue
        if ch == '"':
            in_double = True
            out.append(ch)
            i += 1
            continue
        if ch == "-" and nxt == "-":
            while i < n and sql[i] not in ("\r", "\n"):
                i += 1
            continue
        if ch == "/" and nxt == "*":
            i += 2
            while i + 1 < n and not (sql[i] == "*" and sql[i + 1] == "/"):
                i += 1
            i += 2
            out.append(" ")
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def parse_sql_blocks(sql_path: Path) -> dict[str, str]:
    """Parse one or more target-table SQL blocks from a UTF-8 mapping SQL file.

    Supported block markers:
    - `--- TARGET_TABLE: table_name ---` (preferred ASCII marker)
    - `--- 目标表：table_name ---` / `-- 目标表: public.table_name`
    - `-- ... public.table_name` (legacy comment marker)
    """
    text = sql_path.read_text(encoding="utf-8").lstrip("\ufeff")
    blocks: dict[str, str] = {}

    # 1. Unified explicit target-table markers (ASCII + Chinese + full/half-width colon)
    marker_re = re.compile(
        r"(?im)^\s*(?:---+|--)[\s]*?(?:TARGET_TABLE|目标表)\s*[:：]\s*(?:[A-Za-z0-9_]+\.)?([A-Za-z0-9_]+)\s*(?:---+)?\s*$"
    )
    matches = list(marker_re.finditer(text))
    if matches:
        for idx, match in enumerate(matches):
            end = matches[idx + 1].start() if idx + 1 < len(matches) else len(text)
            segment = text[match.end() : end]
            q_start = re.search(r"(?im)^\s*(SELECT|WITH)\b", segment)
            if not q_start:
                continue
            query = segment[q_start.start() :].strip()
            semi = query.rfind(";")
            if semi >= 0:
                query = query[: semi + 1]
            blocks[match.group(1).lower()] = query
        return blocks

    # 2. Legacy `-- ... public.table_name` comment blocks
    lines = text.splitlines()
    i = 0
    while i < len(lines):
        line = lines[i]
        if "public." in line and "," not in line and line.lstrip().startswith("--"):
            table_name = line.split("public.", 1)[1].strip().split()[0].lower()
            j = i + 1
            while j < len(lines) and not re.match(r"(?i)^(SELECT|WITH)\b", lines[j].lstrip()):
                j += 1
            query_lines: list[str] = []
            while j < len(lines):
                query_lines.append(lines[j])
                if lines[j].rstrip().endswith(";"):
                    break
                j += 1
            if query_lines:
                blocks[table_name] = "\n".join(query_lines).strip()
            i = j
        i += 1
    return blocks


def _is_word_boundary(text: str, start: int, end: int) -> bool:
    prev_ok = start == 0 or not (text[start - 1].isalnum() or text[start - 1] == "_")
    next_ok = end >= len(text) or not (text[end].isalnum() or text[end] == "_")
    return prev_ok and next_ok


def find_outer_select_pos(cleaned_sql: str) -> int:
    """Locate the top-level main SELECT keyword, skipping any leading CTE WITH (...) blocks."""
    depth = 0
    in_single = False
    in_double = False
    n = len(cleaned_sql)
    i = 0
    while i < n:
        ch = cleaned_sql[i]
        nxt = cleaned_sql[i + 1] if i + 1 < n else ""
        if in_single:
            if ch == "'":
                if nxt == "'":
                    i += 2
                    continue
                in_single = False
            i += 1
            continue
        if in_double:
            if ch == '"':
                if nxt == '"':
                    i += 2
                    continue
                in_double = False
            i += 1
            continue
        if ch == "'":
            in_single = True
            i += 1
            continue
        if ch == '"':
            in_double = True
            i += 1
            continue
        if ch == "(":
            depth += 1
            i += 1
            continue
        if ch == ")":
            depth -= 1
            i += 1
            continue
        if (
            depth == 0
            and cleaned_sql[i : i + 6].upper() == "SELECT"
            and _is_word_boundary(cleaned_sql, i, i + 6)
        ):
            return i
        i += 1
    raise McpError("SQL block does not contain a top-level SELECT")


def find_top_level_from(cleaned_sql: str, start: int) -> int:
    """Locate the outer top-level FROM matching the outer SELECT (ignoring subqueries/OUTER APPLY)."""
    depth = 0
    in_single = False
    in_double = False
    n = len(cleaned_sql)
    i = start
    while i < n:
        ch = cleaned_sql[i]
        nxt = cleaned_sql[i + 1] if i + 1 < n else ""
        if in_single:
            if ch == "'":
                if nxt == "'":
                    i += 2
                    continue
                in_single = False
            i += 1
            continue
        if in_double:
            if ch == '"':
                if nxt == '"':
                    i += 2
                    continue
                in_double = False
            i += 1
            continue
        if ch == "'":
            in_single = True
            i += 1
            continue
        if ch == '"':
            in_double = True
            i += 1
            continue
        if ch == "(":
            depth += 1
            i += 1
            continue
        if ch == ")":
            depth -= 1
            i += 1
            continue
        if (
            depth == 0
            and cleaned_sql[i : i + 4].upper() == "FROM"
            and _is_word_boundary(cleaned_sql, i, i + 4)
        ):
            return i
        i += 1
    raise McpError("Failed to locate top-level FROM in SQL block")


def split_top_level_csv(select_list: str) -> list[str]:
    """Split SELECT projection list on top-level commas only."""
    items: list[str] = []
    buf: list[str] = []
    depth = 0
    in_single = False
    in_double = False
    n = len(select_list)
    i = 0
    while i < n:
        ch = select_list[i]
        nxt = select_list[i + 1] if i + 1 < n else ""
        if in_single:
            buf.append(ch)
            if ch == "'":
                if nxt == "'":
                    buf.append(nxt)
                    i += 2
                    continue
                in_single = False
            i += 1
            continue
        if in_double:
            buf.append(ch)
            if ch == '"':
                if nxt == '"':
                    buf.append(nxt)
                    i += 2
                    continue
                in_double = False
            i += 1
            continue
        if ch == "'":
            in_single = True
            buf.append(ch)
            i += 1
            continue
        if ch == '"':
            in_double = True
            buf.append(ch)
            i += 1
            continue
        if ch == "(":
            depth += 1
            buf.append(ch)
            i += 1
            continue
        if ch == ")":
            depth -= 1
            buf.append(ch)
            i += 1
            continue
        if ch == "," and depth == 0:
            item = "".join(buf).strip()
            if item:
                items.append(item)
            buf = []
            i += 1
            continue
        buf.append(ch)
        i += 1
    tail = "".join(buf).strip()
    if tail:
        items.append(tail)
    return items


def extract_sql_aliases(query: str) -> list[str]:
    """Extract lowercase output column aliases from the outer SELECT list."""
    cleaned = _strip_sql_comments(query)
    select_pos = find_outer_select_pos(cleaned)
    start = select_pos + len("SELECT")
    # Strip optional DISTINCT / TOP N modifier right after SELECT
    rest = cleaned[start:]
    mod_match = re.match(r"(?i)^\s*(?:DISTINCT|ALL)\b", rest)
    if mod_match:
        start += mod_match.end()
    from_pos = find_top_level_from(cleaned, start)
    select_list = cleaned[start:from_pos]
    items = split_top_level_csv(select_list)
    if not items:
        raise McpError("SQL SELECT list is empty")

    aliases: list[str] = []
    for item in items:
        as_match = re.search(r'(?i)\bAS\s+"?([A-Za-z_][A-Za-z0-9_]*)"?\s*$', item)
        if as_match:
            aliases.append(as_match.group(1).lower())
            continue
        bare_match = re.search(r'"?([A-Za-z_][A-Za-z0-9_]*)"?\s*$', item)
        if bare_match:
            aliases.append(bare_match.group(1).lower())
            continue
        raise McpError(f"Failed to parse output alias from SQL item: {item}")
    return aliases


def rewrite_where_clause(
    where_string: str | None,
    old_aliases: list[str],
    new_table_name: str,
) -> str | None:
    """Rewrite table alias prefixes in TableInput.whereString for cloned table-input tasks."""
    if not where_string:
        return where_string
    rewritten = where_string
    for old in old_aliases:
        if not old or old.lower() == new_table_name.lower():
            continue
        rewritten = re.sub(
            rf"(?<![A-Za-z0-9_]){re.escape(old)}\.",
            f"{new_table_name}.",
            rewritten,
            flags=re.IGNORECASE,
        )
    return rewritten


def contains_mojibake_question_marks(original: str, persisted: str) -> bool:
    """Detect Chinese characters degraded into `??` after persistence."""
    has_non_ascii = any(ord(ch) > 127 for ch in (original or ""))
    if not has_non_ascii:
        return False
    return "??" in (persisted or "") and "??" not in (original or "")


# ---------------------------------------------------------------------------
# MCP Job Runner
# ---------------------------------------------------------------------------

class McpJobRunner:
    """End-to-end new-page DF job runner powered exclusively by df-96 MCP."""

    def __init__(self, args: argparse.Namespace, client: Df96McpClient) -> None:
        self.args = args
        self.client = client
        self.org_id: str = str(args.org_id) if args.org_id else ""
        self.org_name: str = args.org_name or ""
        self.topic: dict[str, Any] = {}
        self.source_ds: dict[str, Any] = {}
        self.target_ds: dict[str, Any] = {}
        self._id_pool: list[str] = []
        self._dry_run_seq = 0
        self._table_cache: dict[tuple[str, str], list[dict[str, Any]]] = {}

    def resolve_org(self) -> tuple[str, str]:
        """Resolve orgId from explicit --org-id or `.mcp.json` Accept-system-org header.

        Note: Live `df-96` `task_queryOrg` queries hospital dictionary codes (requires dbId+token),
        not DataFactory system org IDs.
        """
        if not self.org_id:
            header_org = self.client.headers.get("Accept-system-org")
            if header_org:
                self.org_id = str(header_org)
        if not self.org_id:
            raise McpError(
                "orgId is required: pass --org-id or configure Accept-system-org in .mcp.json."
            )
        self.client.headers["Accept-system-org"] = self.org_id
        return self.org_id, self.org_name

    def resolve_topic(self) -> dict[str, Any]:
        raw = unwrap_data(
            self.client.call_tool(
                "topic_tree",
                {"orgId": self.org_id},
            )
        )
        roots = raw if isinstance(raw, list) else []
        topic_name = self.args.topic_name
        parent_name = self.args.topic_parent_name

        def get_children(node: dict[str, Any]) -> list[dict[str, Any]]:
            return list(node.get("childes") or node.get("children") or [])

        def search_tree(nodes: list[dict[str, Any]], target: str) -> dict[str, Any] | None:
            for node in nodes:
                if node.get("topicName") == target or node.get("name") == target:
                    return node
                child_hit = search_tree(get_children(node), target)
                if child_hit:
                    return child_hit
            return None

        if parent_name:
            parent = search_tree(roots, parent_name)
            if not parent:
                raise McpError(f"Topic parent not found via topic_tree: {parent_name}")
            match = search_tree(get_children(parent), topic_name)
        else:
            match = search_tree(roots, topic_name)

        if not match:
            raise McpError(f"Topic not found via topic_tree: {topic_name}")
        self.topic = match
        return match

    def resolve_datasource(self, name: str) -> dict[str, Any]:
        raw = unwrap_data(
            self.client.call_tool(
                "datasource_page",
                {
                    "pageIndex": 1,
                    "pageSize": min(self.args.page_size, 100),
                    "name": name,
                    "orgId": self.org_id,
                },
                aliases={"pageNum": ["pageIndex"], "searchKey": ["name"]},
            )
        )
        rows = raw if isinstance(raw, list) else []
        match = next(
            (r for r in rows if (r.get("name") or r.get("datasourceName")) == name),
            None,
        )
        if not match:
            raise McpError(f"Datasource not found via datasource_page: {name}")
        ds_id = str(match.get("datasourceId") or match.get("id"))
        return {
            **match,
            "datasourceId": ds_id,
            "name": match.get("name") or match.get("datasourceName") or name,
        }

    def list_jobs(self, search_key: str) -> list[dict[str, Any]]:
        raw = unwrap_data(
            self.client.call_tool(
                "job_page",
                {
                    "pageIndex": 1,
                    "pageSize": min(self.args.page_size, 100),
                    "searchKey": search_key,
                    "orgId": self.org_id,
                },
                aliases={"pageNum": ["pageIndex"], "jobName": ["searchKey"]},
            )
        )
        return raw if isinstance(raw, list) else []

    def get_job_detail(self, job_id: str) -> dict[str, Any]:
        raw = unwrap_data(
            self.client.call_tool(
                "job_getDetail",
                {"jobId": str(job_id), "id": str(job_id), "orgId": self.org_id},
            )
        )
        if isinstance(raw, list):
            raw = raw[0] if raw else None
        if not isinstance(raw, dict) or not raw.get("id"):
            raise McpError(
                f"job_getDetail returned empty/invalid job for id={job_id} "
                "(check whether this ID is a scheduleTask ID rather than a jobId)"
            )
        return raw

    def get_task_details(self, job: dict[str, Any]) -> list[dict[str, Any]]:
        raw = unwrap_data(
            self.client.call_tool(
                "task_getDetails",
                {
                    "jobId": str(job["id"]),
                    "etlType": job.get("etlType", 0),
                    "orgId": str(job.get("orgId") or self.org_id),
                },
                raw_payload=job,
            )
        )
        return raw if isinstance(raw, list) else []

    def get_task_detail(self, task: dict[str, Any], job_id: str) -> dict[str, Any]:
        raw = unwrap_data(
            self.client.call_tool(
                "task_getTaskDetail",
                {
                    "taskId": str(task["id"]),
                    "id": str(task["id"]),
                    "taskType": task.get("taskType") or "DF",
                    "jobId": str(job_id),
                    "orgId": str(task.get("orgId") or self.org_id),
                },
                raw_payload=task,
            )
        )
        if not isinstance(raw, dict):
            raise McpError(f"task_getTaskDetail did not return a dict for task={task.get('taskName')}")
        return raw

    def next_id(self) -> str:
        if self.args.dry_run:
            self._dry_run_seq += 1
            return f"dryrun_id_{self._dry_run_seq}"
        if not self._id_pool:
            raw = unwrap_data(self.client.call_tool("basic_genId", {}))
            if isinstance(raw, list):
                self._id_pool.extend(str(item) for item in raw)
            elif isinstance(raw, dict):
                val = raw.get("id") or raw.get("data")
                if val is None:
                    raise McpError(f"Unexpected basic_genId payload: {raw}")
                self._id_pool.append(str(val))
            elif raw is not None:
                self._id_pool.append(str(raw))
            else:
                raise McpError("basic_genId returned empty value")
        return self._id_pool.pop()

    def exact_table(self, datasource_id: str, schema_name: str, table_name: str) -> dict[str, Any]:
        cache_key = (str(datasource_id), schema_name)
        if cache_key not in self._table_cache:
            raw = unwrap_data(
                self.client.call_tool(
                    "meta_getTables",
                    {
                        "datasourceId": str(datasource_id),
                        "schemaName": schema_name,
                        "orgId": self.org_id,
                    },
                )
            )
            self._table_cache[cache_key] = raw if isinstance(raw, list) else []
        rows = self._table_cache[cache_key]
        match = next(
            (r for r in rows if str(r.get("tableName") or "").lower() == table_name.lower()),
            None,
        )
        if not match:
            raise McpError(
                f"Table not found via meta_getTables: {schema_name}.{table_name} "
                f"(datasourceId={datasource_id}). Confirm schema/table name instead of guessing."
            )
        return match

    def table_columns(
        self,
        datasource_id: str,
        schema_name: str,
        table_row: dict[str, Any],
    ) -> list[dict[str, Any]]:
        table_name = str(table_row.get("tableName") or "")
        raw = unwrap_data(
            self.client.call_tool(
                "meta_getColumns",
                {
                    "datasourceId": str(datasource_id),
                    "schemaName": schema_name,
                    "tableName": table_name,
                    "orgId": self.org_id,
                },
                raw_payload=table_row,
            )
        )
        rows = raw if isinstance(raw, list) else []
        if not rows:
            raise McpError(f"meta_getColumns returned 0 columns for {schema_name}.{table_name}")
        return sorted(rows, key=lambda r: r.get("position", 0))

    def new_task_shell(self, table_name: str) -> dict[str, Any]:
        return {
            "id": None,
            "orgId": self.org_id,
            "taskName": table_name,
            "tableId": None,
            "tableName": table_name,
            "schemaName": self.args.target_schema,
            "tableComment": "",
            "sourceDatasourceId": self.source_ds["datasourceId"],
            "targetDatasourceId": self.target_ds["datasourceId"],
            "releaseState": "OFFLINE",
            "isPublished": 0,
            "useJson": 0,
            "isDel": 0,
            "qualityRule": 1,
            "operateType": "ADD",
            "topicId": self.topic["id"],
            "productId": str(self.args.product_id),
            "scheduleTasks": [],
            "sourceSchemaName": self.args.source_schema,
            "existFlag": False,
            "isReplaceTgt": 0,
            "isReplaceSrc": 0,
            "scheduleState": 0,
            "taskType": "DF",
            "type": "DF",
        }

    def _call_job_save(self, payload: dict[str, Any]) -> Any:
        try:
            return unwrap_data(
                self.client.call_tool(
                    "job_save",
                    {"orgId": self.org_id},
                    raw_payload=payload,
                    confirmed=True,
                )
            )
        except McpError as exc:
            dirty = detect_dirty_state_conflict(str(exc), self.args.target_tables or [])
            if dirty:
                raise McpError(
                    json.dumps(
                        {
                            "blocked": "backend_dirty_state",
                            "jobId": payload.get("id"),
                            "jobName": payload.get("jobName"),
                            **dirty,
                            "rawError": str(exc),
                            "action": "Stop retrying blind creation; preserve shell and ask admin to clear DF backend state.",
                        },
                        ensure_ascii=False,
                    )
                ) from exc
            raise

    def find_or_create_job(self) -> tuple[dict[str, Any], list[dict[str, Any]], dict[str, Any]]:
        """Find exact job in target org+topic, append missing task shells, or create new shell."""
        matches = [
            row
            for row in self.list_jobs(self.args.job_name)
            if row.get("jobName") == self.args.job_name
            and str(row.get("topicId")) == str(self.topic["id"])
            and (not row.get("orgId") or str(row.get("orgId")) == self.org_id)
        ]

        if matches:
            job = self.get_job_detail(str(matches[0]["id"]))
            tasks = self.get_task_details(job)
            existing_lower = {
                str(t.get("taskName") or t.get("tableName") or "").lower()
                for t in tasks
            }
            missing = [t for t in self.args.target_tables if t.lower() not in existing_lower]
            if not missing:
                return job, tasks, {"action": "reuse_existing_job", "appendedTasks": []}

            payload = copy.deepcopy(job)
            payload["tasks"] = [copy.deepcopy(t) for t in tasks]
            payload["tasks"].extend(self.new_task_shell(name) for name in missing)

            if self.args.dry_run:
                simulated_tasks = list(tasks)
                for name in missing:
                    shell = self.new_task_shell(name)
                    shell["id"] = self.next_id()
                    shell["tableId"] = self.next_id()
                    shell["createTime"] = "DRY_RUN_TIMESTAMP"
                    shell["updateTime"] = "DRY_RUN_TIMESTAMP"
                    simulated_tasks.append(shell)
                return job, simulated_tasks, {
                    "action": "dry_run_append_tasks",
                    "appendedTasks": missing,
                    "jobSavePayload": payload,
                }

            self._call_job_save(payload)
            job = self.get_job_detail(str(job["id"]))
            tasks = self.get_task_details(job)
            return job, tasks, {"action": "appended_tasks", "appendedTasks": missing}

        payload = {
            "id": None,
            "orgId": self.org_id,
            "jobName": self.args.job_name,
            "topicId": self.topic["id"],
            "productId": str(self.args.product_id),
            "targetDatasourceId": self.target_ds["datasourceId"],
            "targetSchemaName": self.args.target_schema,
            "sourceDatasourceId": self.source_ds["datasourceId"],
            "sourceSchemaName": self.args.source_schema,
            "sourceSysId": DEFAULT_SOURCE_SYS_ID,
            "sourceSysVersion": DEFAULT_SOURCE_SYS_VERSION,
            "firmId": DEFAULT_FIRM_ID,
            "releaseState": "OFFLINE",
            "etlType": 0,
            "isPublished": 0,
            "isDel": 0,
            "tasks": [self.new_task_shell(name) for name in self.args.target_tables],
            "executionModes": [],
            "scheduleJobs": [],
            "existFlag": False,
            "isReplaceTgt": 0,
            "isReplaceSrc": 0,
            "scheduleState": 0,
        }

        if self.args.dry_run:
            sim_job = copy.deepcopy(payload)
            sim_job["id"] = self.next_id()
            sim_tasks = []
            for shell in sim_job["tasks"]:
                shell["id"] = self.next_id()
                shell["tableId"] = self.next_id()
                shell["createTime"] = "DRY_RUN_TIMESTAMP"
                shell["updateTime"] = "DRY_RUN_TIMESTAMP"
                sim_tasks.append(shell)
            return sim_job, sim_tasks, {
                "action": "dry_run_create_job",
                "jobSavePayload": payload,
            }

        saved = self._call_job_save(payload)
        saved_id = saved.get("id") if isinstance(saved, dict) else None
        if not saved_id:
            # Re-query by exact name if job_save returned a scalar/status object
            refound = [
                row
                for row in self.list_jobs(self.args.job_name)
                if row.get("jobName") == self.args.job_name
                and str(row.get("topicId")) == str(self.topic["id"])
            ]
            if not refound:
                raise McpError(f"job_save returned no job id and job_page could not locate '{self.args.job_name}'")
            saved_id = refound[0]["id"]

        job = self.get_job_detail(str(saved_id))
        if contains_mojibake_question_marks(self.args.job_name, str(job.get("jobName") or "")):
            job["jobName"] = self.args.job_name
            self._call_job_save(job)
            job = self.get_job_detail(str(saved_id))
            if contains_mojibake_question_marks(self.args.job_name, str(job.get("jobName") or "")):
                raise McpError(f"Chinese jobName still corrupted after repair: {job.get('jobName')}")
        tasks = self.get_task_details(job)
        return job, tasks, {"action": "created_job", "appendedTasks": list(self.args.target_tables)}

    def match_task_row(self, tasks: list[dict[str, Any]], table_name: str) -> dict[str, Any]:
        target_lower = table_name.lower()
        for task in tasks:
            if str(task.get("taskName") or "").lower() == target_lower:
                return task
        for task in tasks:
            if str(task.get("tableName") or "").lower() == target_lower:
                return task
        available = [t.get("taskName") or t.get("tableName") for t in tasks]
        raise McpError(f"Task shell not found for target table '{table_name}'; available={available}")

    def find_template(self, input_mode: str) -> dict[str, Any]:
        expected_input_type = "SqlInput" if input_mode == "script" else "TableInput"
        if self.args.template_file:
            detail = json.loads(Path(self.args.template_file).read_text(encoding="utf-8"))
            self._assert_template_shape(detail, expected_input_type)
            return detail

        candidates = self.list_jobs(self.args.template_job_name or "")
        if self.args.template_job_name:
            candidates = [r for r in candidates if r.get("jobName") == self.args.template_job_name]

        for job_row in candidates:
            if job_row.get("etlType") not in (None, 0):
                continue
            try:
                tasks = self.get_task_details({**job_row, "etlType": 0})
            except McpError:
                continue
            for task in tasks:
                if self.args.template_task_name and task.get("taskName") != self.args.template_task_name:
                    continue
                try:
                    detail = self.get_task_detail(task, str(job_row["id"]))
                except McpError:
                    continue
                step_types = {step.get("stepType") for step in (detail.get("stepList") or [])}
                if {expected_input_type, "TableOutput"}.issubset(step_types) and detail.get("hopList"):
                    return detail

        raise McpError(
            f"No reusable '{expected_input_type} -> TableOutput' template task was found via MCP. "
            "Pass --template-job-name (and optionally --template-task-name) or --template-file."
        )

    @staticmethod
    def _assert_template_shape(detail: dict[str, Any], expected_input_type: str) -> None:
        step_types = {step.get("stepType") for step in (detail.get("stepList") or [])}
        if not {expected_input_type, "TableOutput"}.issubset(step_types) or not detail.get("hopList"):
            raise McpError(
                f"Template does not contain required '{expected_input_type} -> TableOutput' graph; "
                f"found stepTypes={sorted(str(x) for x in step_types)}"
            )

    def build_script_task_payload(
        self,
        job: dict[str, Any],
        task: dict[str, Any],
        shell: dict[str, Any],
        query: str,
        aliases: list[str],
        target_columns: list[dict[str, Any]],
        template_detail: dict[str, Any],
    ) -> tuple[dict[str, Any], list[str]]:
        tpl_src = next(s for s in template_detail["stepList"] if s.get("stepType") == "SqlInput")
        tpl_out = next(s for s in template_detail["stepList"] if s.get("stepType") == "TableOutput")
        tpl_hop = template_detail["hopList"][0]

        src_step_id = self.next_id()
        out_step_id = self.next_id()
        hop_id = self.next_id()
        src_table_id = self.next_id()

        colmap = {str(col["columnName"]).lower(): col for col in target_columns}
        source_columns: list[dict[str, Any]] = []
        for position, alias in enumerate(aliases):
            target = colmap.get(alias)
            source_columns.append(
                {
                    "id": self.next_id(),
                    "orgId": self.org_id,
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
                    "createTime": task.get("createTime"),
                    "remark": None,
                    "tableAlias": None,
                    "compareResult": None,
                    "compareDetails": [],
                }
            )

        source_map = {row["columnName"]: row for row in source_columns}
        output_columns: list[dict[str, Any]] = []
        mappings: list[dict[str, Any]] = []
        unmapped_targets: list[str] = []

        for column in target_columns:
            alias = str(column["columnName"]).lower()
            cloned = copy.deepcopy(column)
            cloned.update(
                {
                    "id": self.next_id(),
                    "orgId": self.org_id,
                    "jobId": job["id"],
                    "taskId": task["id"],
                    "tableId": task["tableId"],
                    "tableName": task["tableName"],
                    "createTime": task.get("createTime"),
                }
            )
            output_columns.append(cloned)
            source = source_map.get(alias)
            if not source:
                unmapped_targets.append(column["columnName"])
            mappings.append(
                {
                    "id": self.next_id(),
                    "orgId": self.org_id,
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
                    "createTime": task.get("createTime"),
                    "updateTime": task.get("updateTime"),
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
                "orgId": self.org_id,
                "jobId": job["id"],
                "taskId": task["id"],
                "stepCode": f"SqlInput_auto_{src_step_id}",
                "stepName": DEFAULT_SQL_INPUT_STEP_NAME,
                "operateType": None,
                "datasourceId": self.source_ds["datasourceId"],
                "tableId": src_table_id,
                "schemaName": self.args.source_schema,
                "tableName": "sqlTable",
                "logicTableName": "sqlTable",
                "tableAlias": "sqlTable",
                "sqlScript": query,
                "createTime": task.get("createTime"),
                "updateTime": task.get("updateTime"),
                "mappings": [],
                "columns": source_columns,
            }
        )
        source_step["table"] = copy.deepcopy(tpl_src.get("table") or {})
        source_step["table"].update(
            {
                "id": src_table_id,
                "orgId": self.org_id,
                "jobId": job["id"],
                "stepId": src_step_id,
                "taskId": task["id"],
                "tableName": "sqlTable",
                "tableAlias": "sqlTable",
                "schemaName": self.args.source_schema,
                "datasourceId": self.source_ds["datasourceId"],
                "createTime": task.get("createTime"),
                "updateTime": task.get("updateTime"),
            }
        )

        output_step = copy.deepcopy(tpl_out)
        output_step.update(
            {
                "id": out_step_id,
                "orgId": self.org_id,
                "jobId": job["id"],
                "taskId": task["id"],
                "stepCode": f"TableOutput_auto_{out_step_id}",
                "stepName": DEFAULT_TABLE_OUTPUT_STEP_NAME,
                "operateType": "merge",
                "datasourceId": self.target_ds["datasourceId"],
                "tableId": task["tableId"],
                "schemaName": self.args.target_schema,
                "tableName": task["tableName"],
                "logicTableName": task["tableName"],
                "tableAlias": task["tableName"],
                "createTime": task.get("createTime"),
                "updateTime": task.get("updateTime"),
                "columns": output_columns,
                "mappings": mappings,
            }
        )
        output_step["table"] = copy.deepcopy(tpl_out.get("table") or {})
        output_step["table"].update(
            {
                "id": task["tableId"],
                "orgId": self.org_id,
                "jobId": job["id"],
                "stepId": out_step_id,
                "taskId": task["id"],
                "tableName": task["tableName"],
                "tableAlias": task["tableName"],
                "schemaName": self.args.target_schema,
                "datasourceId": self.target_ds["datasourceId"],
                "createTime": task.get("createTime"),
                "updateTime": task.get("updateTime"),
            }
        )

        hop = copy.deepcopy(tpl_hop)
        hop.update(
            {
                "id": hop_id,
                "orgId": self.org_id,
                "jobId": job["id"],
                "taskId": task["id"],
                "fromStepId": src_step_id,
                "toStepId": out_step_id,
                "createTime": task.get("createTime"),
            }
        )

        payload = copy.deepcopy(shell)
        payload.update(
            {
                "orgId": self.org_id,
                "jobId": job["id"],
                "taskId": task["id"],
                "id": task["id"],
                "taskName": task["taskName"],
                "tableId": task["tableId"],
                "tableName": task["tableName"],
                "schemaName": self.args.target_schema,
                "sourceDatasourceId": self.source_ds["datasourceId"],
                "targetDatasourceId": self.target_ds["datasourceId"],
                "sourceSchemaName": self.args.source_schema,
                "taskType": "DF",
                "type": "DF",
                "stepList": [source_step, output_step],
                "hopList": [hop],
            }
        )
        return payload, unmapped_targets

    def build_table_task_payload(
        self,
        job: dict[str, Any],
        task: dict[str, Any],
        shell: dict[str, Any],
        source_table_row: dict[str, Any],
        source_raw_columns: list[dict[str, Any]],
        target_columns: list[dict[str, Any]],
        template_detail: dict[str, Any],
    ) -> tuple[dict[str, Any], list[str], str | None]:
        tpl_src = next(s for s in template_detail["stepList"] if s.get("stepType") == "TableInput")
        tpl_out = next(s for s in template_detail["stepList"] if s.get("stepType") == "TableOutput")
        tpl_hop = template_detail["hopList"][0]

        src_step_id = self.next_id()
        out_step_id = self.next_id()
        hop_id = self.next_id()
        src_table_id = self.next_id()
        real_source_table = str(source_table_row["tableName"])

        old_aliases = [
            str(x)
            for x in (
                tpl_src.get("tableAlias"),
                tpl_src.get("tableName"),
                tpl_src.get("logicTableName"),
            )
            if x
        ]
        new_where = (
            self.args.where_string
            if self.args.where_string is not None
            else rewrite_where_clause(tpl_src.get("whereString"), old_aliases, real_source_table)
        )

        source_columns: list[dict[str, Any]] = []
        for col in source_raw_columns:
            cloned = copy.deepcopy(col)
            cloned.update(
                {
                    "id": self.next_id(),
                    "orgId": self.org_id,
                    "jobId": job["id"],
                    "taskId": task["id"],
                    "tableId": src_table_id,
                    "tableName": real_source_table,
                    "createTime": task.get("createTime"),
                }
            )
            source_columns.append(cloned)

        source_map = {str(row["columnName"]).lower(): row for row in source_columns}
        output_columns: list[dict[str, Any]] = []
        mappings: list[dict[str, Any]] = []
        unmapped_targets: list[str] = []

        for column in target_columns:
            alias = str(column["columnName"]).lower()
            cloned = copy.deepcopy(column)
            cloned.update(
                {
                    "id": self.next_id(),
                    "orgId": self.org_id,
                    "jobId": job["id"],
                    "taskId": task["id"],
                    "tableId": task["tableId"],
                    "tableName": task["tableName"],
                    "createTime": task.get("createTime"),
                }
            )
            output_columns.append(cloned)
            source = source_map.get(alias)
            if not source:
                unmapped_targets.append(column["columnName"])
            mappings.append(
                {
                    "id": self.next_id(),
                    "orgId": self.org_id,
                    "taskId": task["id"],
                    "stepId": out_step_id,
                    "targetTableId": task["tableId"],
                    "targetColumnName": column["columnName"],
                    "isPrimarykey": column.get("isPrimarykey", 0),
                    "lockType": 0,
                    "sourceType": "field",
                    "sourceStepId": src_step_id if source else None,
                    "sourceTableId": src_table_id if source else None,
                    "sourceColumnName": source["columnName"] if source else None,
                    "sourceColumnAlias": None,
                    "sourceColumnType": (source or {}).get("columnType", column.get("columnType")),
                    "sourceColumnPrecision": (source or {}).get("columnPrecision", column.get("columnPrecision")),
                    "sourceColumnScale": (source or {}).get("columnScale", column.get("columnScale")),
                    "isCheck": 1,
                    "isDel": 0,
                    "createTime": task.get("createTime"),
                    "updateTime": task.get("updateTime"),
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
                "orgId": self.org_id,
                "jobId": job["id"],
                "taskId": task["id"],
                "stepCode": f"TableInput_auto_{src_step_id}",
                "stepName": DEFAULT_TABLE_INPUT_STEP_NAME,
                "operateType": None,
                "datasourceId": self.source_ds["datasourceId"],
                "tableId": src_table_id,
                "schemaName": self.args.source_schema,
                "tableName": real_source_table,
                "logicTableName": real_source_table,
                "tableAlias": real_source_table,
                "whereString": new_where,
                "createTime": task.get("createTime"),
                "updateTime": task.get("updateTime"),
                "mappings": [],
                "columns": source_columns,
            }
        )
        source_step["table"] = copy.deepcopy(tpl_src.get("table") or {})
        source_step["table"].update(
            {
                "id": src_table_id,
                "orgId": self.org_id,
                "jobId": job["id"],
                "stepId": src_step_id,
                "taskId": task["id"],
                "tableName": real_source_table,
                "tableAlias": real_source_table,
                "schemaName": self.args.source_schema,
                "datasourceId": self.source_ds["datasourceId"],
                "createTime": task.get("createTime"),
                "updateTime": task.get("updateTime"),
            }
        )

        output_step = copy.deepcopy(tpl_out)
        output_step.update(
            {
                "id": out_step_id,
                "orgId": self.org_id,
                "jobId": job["id"],
                "taskId": task["id"],
                "stepCode": f"TableOutput_auto_{out_step_id}",
                "stepName": DEFAULT_TABLE_OUTPUT_STEP_NAME,
                "operateType": "merge",
                "datasourceId": self.target_ds["datasourceId"],
                "tableId": task["tableId"],
                "schemaName": self.args.target_schema,
                "tableName": task["tableName"],
                "logicTableName": task["tableName"],
                "tableAlias": task["tableName"],
                "createTime": task.get("createTime"),
                "updateTime": task.get("updateTime"),
                "columns": output_columns,
                "mappings": mappings,
            }
        )
        output_step["table"] = copy.deepcopy(tpl_out.get("table") or {})
        output_step["table"].update(
            {
                "id": task["tableId"],
                "orgId": self.org_id,
                "jobId": job["id"],
                "stepId": out_step_id,
                "taskId": task["id"],
                "tableName": task["tableName"],
                "tableAlias": task["tableName"],
                "schemaName": self.args.target_schema,
                "datasourceId": self.target_ds["datasourceId"],
                "createTime": task.get("createTime"),
                "updateTime": task.get("updateTime"),
            }
        )

        hop = copy.deepcopy(tpl_hop)
        hop.update(
            {
                "id": hop_id,
                "orgId": self.org_id,
                "jobId": job["id"],
                "taskId": task["id"],
                "fromStepId": src_step_id,
                "toStepId": out_step_id,
                "createTime": task.get("createTime"),
            }
        )

        payload = copy.deepcopy(shell)
        payload.update(
            {
                "orgId": self.org_id,
                "jobId": job["id"],
                "taskId": task["id"],
                "id": task["id"],
                "taskName": task["taskName"],
                "tableId": task["tableId"],
                "tableName": task["tableName"],
                "schemaName": self.args.target_schema,
                "sourceDatasourceId": self.source_ds["datasourceId"],
                "targetDatasourceId": self.target_ds["datasourceId"],
                "sourceSchemaName": self.args.source_schema,
                "taskType": "DF",
                "type": "DF",
                "stepList": [source_step, output_step],
                "hopList": [hop],
            }
        )
        return payload, unmapped_targets, new_where

    def verify_persisted_graph(
        self,
        persisted: dict[str, Any],
        *,
        input_mode: str,
        expected_source_cols: int,
        expected_target_cols: int,
        expected_query: str | None = None,
        forbidden_template_tables: list[str] | None = None,
    ) -> dict[str, Any]:
        """Validate graph semantics independent of `stepList` array ordering."""
        expected_input_type = "SqlInput" if input_mode == "script" else "TableInput"
        steps = persisted.get("stepList") or []
        hops = persisted.get("hopList") or []

        input_step = next((s for s in steps if s.get("stepType") == expected_input_type), None)
        output_step = next((s for s in steps if s.get("stepType") == "TableOutput"), None)
        if not input_step or not output_step:
            raise McpError(
                f"Graph verification failed for task '{persisted.get('taskName')}': "
                f"missing {expected_input_type} or TableOutput in stepList"
            )

        valid_hop = next(
            (
                h
                for h in hops
                if str(h.get("fromStepId")) == str(input_step.get("id"))
                and str(h.get("toStepId")) == str(output_step.get("id"))
            ),
            None,
        )
        if not valid_hop:
            raise McpError(
                f"Graph verification failed for task '{persisted.get('taskName')}': "
                f"no hop connecting {input_step.get('id')} -> {output_step.get('id')}"
            )

        src_cols = len(input_step.get("columns") or [])
        tgt_cols = len(output_step.get("columns") or [])
        mappings = output_step.get("mappings") or []
        mapped_count = sum(1 for m in mappings if m.get("sourceColumnName"))

        if src_cols != expected_source_cols or tgt_cols != expected_target_cols or len(mappings) != expected_target_cols:
            raise McpError(
                json.dumps(
                    {
                        "taskGraphVerificationFailed": {
                            "taskName": persisted.get("taskName"),
                            "sourceColumns": src_cols,
                            "expectedSourceColumns": expected_source_cols,
                            "targetColumns": tgt_cols,
                            "expectedTargetColumns": expected_target_cols,
                            "mappingRows": len(mappings),
                        }
                    },
                    ensure_ascii=False,
                )
            )

        if input_mode == "script" and expected_query is not None:
            persisted_sql = str(input_step.get("sqlScript") or "")
            if not persisted_sql.strip():
                raise McpError(f"Persisted SqlInput.sqlScript is empty for task '{persisted.get('taskName')}'")
            if contains_mojibake_question_marks(expected_query, persisted_sql):
                raise McpError(
                    f"Chinese characters corrupted into '??' in persisted sqlScript for task '{persisted.get('taskName')}'"
                )

        if input_mode == "table" and forbidden_template_tables:
            where_val = str(input_step.get("whereString") or "")
            current_table = str(input_step.get("tableName") or "")
            for old_tbl in forbidden_template_tables:
                if old_tbl and old_tbl.lower() != current_table.lower() and re.search(
                    rf"(?<![A-Za-z0-9_]){re.escape(old_tbl)}\.",
                    where_val,
                    flags=re.IGNORECASE,
                ):
                    raise McpError(
                        f"Leftover template table '{old_tbl}' found in TableInput.whereString: {where_val}"
                    )

        return {
            "taskId": persisted.get("id") or persisted.get("taskId"),
            "taskName": persisted.get("taskName"),
            "inputMode": input_mode,
            "stepTypes": [s.get("stepType") for s in steps],
            "hopCount": len(hops),
            "hopDirectionValid": True,
            "sourceColumns": src_cols,
            "targetColumns": tgt_cols,
            "mappingRows": len(mappings),
            "mappedColumns": mapped_count,
            "whereString": input_step.get("whereString") if input_mode == "table" else None,
        }

    def save_and_verify_task(
        self,
        job: dict[str, Any],
        task: dict[str, Any],
        payload: dict[str, Any],
        *,
        input_mode: str,
        expected_source_cols: int,
        expected_target_cols: int,
        unmapped_targets: list[str],
        expected_query: str | None = None,
        forbidden_template_tables: list[str] | None = None,
    ) -> dict[str, Any]:
        if self.args.dump_dir:
            dump_root = Path(self.args.dump_dir)
            dump_root.mkdir(parents=True, exist_ok=True)
            (dump_root / f"task_{task['taskName']}.json").write_text(
                json.dumps(payload, ensure_ascii=False, indent=2),
                encoding="utf-8",
            )

        if self.args.dry_run:
            summary = self.verify_persisted_graph(
                payload,
                input_mode=input_mode,
                expected_source_cols=expected_source_cols,
                expected_target_cols=expected_target_cols,
                expected_query=expected_query,
                forbidden_template_tables=forbidden_template_tables,
            )
            summary["unmappedTargets"] = unmapped_targets
            summary["dryRun"] = True
            return summary

        self.client.call_tool(
            "task_saveDf",
            {"jobId": str(job["id"]), "taskId": str(task["id"]), "orgId": self.org_id},
            raw_payload=payload,
            confirmed=True,
        )
        persisted = self.get_task_detail(task, str(job["id"]))
        summary = self.verify_persisted_graph(
            persisted,
            input_mode=input_mode,
            expected_source_cols=expected_source_cols,
            expected_target_cols=expected_target_cols,
            expected_query=expected_query,
            forbidden_template_tables=forbidden_template_tables,
        )
        summary["unmappedTargets"] = unmapped_targets
        return summary

    def _list_task_instances(
        self,
        task_id: str,
        job_id: str,
        task_detail: dict[str, Any] | None = None,
    ) -> list[dict[str, Any]]:
        # Fast path verified on live df-96: task_debugLogs takes TaskDetail JSON and returns quickly
        if task_detail is not None and self.client.has_tool("task_debugLogs"):
            try:
                raw_dbg = unwrap_data(
                    self.client.call_tool(
                        "task_debugLogs",
                        {"orgId": self.org_id},
                        raw_payload=task_detail,
                        allow_business_error=True,
                    )
                )
                if isinstance(raw_dbg, list) and raw_dbg:
                    return raw_dbg
            except McpError:
                pass

        if self.client.has_tool("monitor_pageTaskInstance"):
            page_set: dict[str, Any] = {"index": 1, "size": 20, "sort": "DESC", "field": "id"}
            if str(job_id).isdigit():
                page_set["etlJobId"] = int(job_id)
            if str(task_id).isdigit():
                page_set["etlTaskId"] = int(task_id)
            raw = unwrap_data(
                self.client.call_tool(
                    "monitor_pageTaskInstance",
                    {
                        "pageSet": page_set,
                        "pageIndex": 1,
                        "pageSize": 20,
                        "taskId": str(task_id),
                        "jobId": str(job_id),
                        "orgId": self.org_id,
                    },
                    aliases={"pageNum": ["pageIndex"]},
                )
            )
            return raw if isinstance(raw, list) else []
        return []

    def _fetch_debug_logs(
        self,
        instance_id: str,
        task_id: str,
        task_detail: dict[str, Any] | None = None,
    ) -> str:
        if instance_id and str(instance_id).isdigit() and self.client.has_tool("read_job_log"):
            try:
                chunks: list[str] = []
                skip = 0
                for _ in range(20):
                    raw = self.client.call_tool(
                        "read_job_log",
                        {"taskInstanceId": int(instance_id), "skipLineNum": skip, "limit": 2000},
                        allow_business_error=True,
                    )
                    data = unwrap_data(raw)
                    msg = data.get("message", "") if isinstance(data, dict) else (data if isinstance(data, str) else "")
                    line_num = data.get("lineNum") if isinstance(data, dict) else None
                    if not msg:
                        break
                    chunks.append(msg)
                    line_count = len(msg.splitlines())
                    if line_count == 0 or line_num == 0:
                        break
                    skip += line_count
                full_text = "\n".join(chunks)
                if full_text:
                    return full_text[-2000:] if len(full_text) > 2000 else full_text
            except McpError:
                pass

        if task_detail is not None and self.client.has_tool("task_debugLogs"):
            try:
                raw = self.client.call_tool(
                    "task_debugLogs",
                    {"orgId": self.org_id},
                    raw_payload=task_detail,
                    allow_business_error=True,
                )
                data = unwrap_data(raw)
                if data:
                    return data[:2000] if isinstance(data, str) else json.dumps(data, ensure_ascii=False)[:2000]
            except McpError:
                pass

        if self.client.has_tool("log_getTaskLogs"):
            try:
                page_set: dict[str, Any] = {"index": 1, "size": 10, "sort": "DESC", "field": "id"}
                if str(task_id).isdigit():
                    page_set["etlTaskId"] = int(task_id)
                raw = self.client.call_tool(
                    "log_getTaskLogs",
                    {"pageSet": page_set, "taskInstanceId": str(instance_id)},
                    allow_business_error=True,
                )
                data = unwrap_data(raw)
                if data:
                    return data[:2000] if isinstance(data, str) else json.dumps(data, ensure_ascii=False)[:2000]
            except McpError:
                pass
        return ""

    def debug_task(self, job: dict[str, Any], task: dict[str, Any]) -> dict[str, Any]:
        """Trigger a fresh MCP debug run and follow only the newly created instance."""
        if self.args.dry_run:
            return {"status": "SKIPPED_DRY_RUN"}

        task_id = str(task["id"])
        job_id = str(job["id"])
        detail = self.get_task_detail(task, job_id)
        before_ids = {
            str(item.get("id") or item.get("instanceId") or item.get("taskInstanceId"))
            for item in self._list_task_instances(task_id, job_id, detail)
            if item.get("id") or item.get("instanceId") or item.get("taskInstanceId")
        }

        test_tool = "task_testDf" if self.client.has_tool("task_testDf") else "task_test"
        trigger_resp = unwrap_data(
            self.client.call_tool(
                test_tool,
                {
                    "taskId": task_id,
                    "jobId": job_id,
                    "taskType": "DF",
                    "orgId": self.org_id,
                },
                raw_payload=detail,
                confirmed=True,
            )
        )

        # Note: Live df-96 `task_testDf` returns a command/trigger ID in `data` (not the taskInstanceId).
        # Identify the new task instance reliably by diffing against `before_ids`.
        hint_instance_id: str | None = None
        if isinstance(trigger_resp, dict):
            cand_id = trigger_resp.get("taskInstanceId") or trigger_resp.get("instanceId")
            if cand_id and str(cand_id) not in before_ids:
                hint_instance_id = str(cand_id)

        new_instance_id: str | None = None
        deadline = time.monotonic() + self.args.debug_timeout
        final_row: dict[str, Any] | None = None
        while time.monotonic() < deadline:
            instances = self._list_task_instances(task_id, job_id, detail)
            target_row = None
            for row in instances:
                rid = str(row.get("id") or row.get("instanceId") or row.get("taskInstanceId") or "")
                if not rid or rid in before_ids:
                    continue
                if new_instance_id:
                    if rid == new_instance_id:
                        target_row = row
                        break
                elif hint_instance_id and rid == hint_instance_id:
                    new_instance_id = rid
                    target_row = row
                    break
            if target_row is None and not new_instance_id:
                for row in instances:
                    rid = str(row.get("id") or row.get("instanceId") or row.get("taskInstanceId") or "")
                    if rid and rid not in before_ids:
                        new_instance_id = rid
                        target_row = row
                        break
            if target_row is not None:
                state = str(
                    target_row.get("state")
                    or target_row.get("status")
                    or target_row.get("taskState")
                    or ""
                ).upper()
                if state in TERMINAL_SUCCESS_STATES or state in TERMINAL_FAILURE_STATES:
                    final_row = target_row
                    break
            time.sleep(self.args.debug_poll_interval)

        if final_row is None:
            raise McpError(
                f"Debug run for task '{task['taskName']}' timed out after {self.args.debug_timeout}s "
                f"(instanceId={new_instance_id}). Inspect DF monitor state before retrying."
            )

        state = str(
            final_row.get("state") or final_row.get("status") or final_row.get("taskState") or ""
        ).upper()
        log_excerpt = self._fetch_debug_logs(new_instance_id or "", task_id, detail)
        read_rows = final_row.get("readCount") or final_row.get("readRows")
        write_rows = final_row.get("writeCount") or final_row.get("writeRows")
        if read_rows is None or write_rows is None:
            metrics_match = re.search(
                r"select-count:\s*(\d+)\s+insert-count:\s*(\d+)",
                log_excerpt or "",
                flags=re.IGNORECASE,
            )
            if metrics_match:
                if read_rows is None:
                    read_rows = int(metrics_match.group(1))
                if write_rows is None:
                    write_rows = int(metrics_match.group(2))
        read_rows = int(read_rows or 0)
        write_rows = int(write_rows or 0)

        result = {
            "instanceId": new_instance_id,
            "state": state,
            "readRows": read_rows,
            "writeRows": write_rows,
            "validationLevel": (
                "execution_only_0_rows"
                if state in TERMINAL_SUCCESS_STATES and int(write_rows or 0) == 0 and int(read_rows or 0) == 0
                else ("passed_with_rows" if state in TERMINAL_SUCCESS_STATES else "failed")
            ),
            "logExcerpt": log_excerpt,
        }
        if state in TERMINAL_FAILURE_STATES:
            raise DfBusinessError(
                f"Debug failed for task '{task['taskName']}' (instance={new_instance_id}, state={state})",
                payload=result,
            )
        return result

    def schedule_tasks(self, job: dict[str, Any], task_names: list[str]) -> dict[str, Any]:
        mode = self.args.execution_mode.upper()
        if mode == "STREAM":
            mode = "STREAMING"
        if self.args.dry_run:
            return {
                "dryRun": True,
                "mode": mode,
                "scheduleMode": self.args.schedule_mode,
                "tasks": task_names,
            }

        if self.args.schedule_mode == "batch":
            resp = self.client.call_tool(
                "job_batchCreateSchedule",
                {
                    "jobIds": [str(job["id"])],
                    "executionModes": [mode],
                    "workCluster": str(self.args.work_cluster),
                    "orgId": self.org_id,
                },
                confirmed=True,
            )
            return {"mode": mode, "scheduleMode": "batch", "response": resp}

        tasks = self.get_task_details(job)
        requested = {name.lower() for name in task_names}
        readback_mode = "STREAM" if mode == "STREAMING" else mode
        results = []
        for task in tasks:
            if str(task.get("taskName") or "").lower() not in requested:
                continue
            existing_modes = {row.get("taskExecuteType") for row in (task.get("scheduleTasks") or [])}
            if readback_mode in existing_modes:
                results.append({"taskName": task.get("taskName"), "skipped": True, "mode": readback_mode})
                continue
            payload = copy.deepcopy(job)
            payload["tasks"] = [task]
            payload["executionModes"] = [mode]
            payload["workCluster"] = str(self.args.work_cluster)
            resp = self.client.call_tool(
                "job_createSchedule",
                {
                    "jobId": str(job["id"]),
                    "taskId": str(task["id"]),
                    "executionModes": [mode],
                    "workCluster": str(self.args.work_cluster),
                    "orgId": self.org_id,
                },
                raw_payload=payload,
                confirmed=True,
            )
            results.append({"taskName": task.get("taskName"), "mode": mode, "response": resp})
        return {"mode": mode, "scheduleMode": "task", "tasks": results}

    def verify_schedule_state(self, job: dict[str, Any], task_names: list[str]) -> dict[str, Any]:
        if self.args.dry_run:
            return {"dryRun": True}
        page_job = next(
            (r for r in self.list_jobs(self.args.job_name) if str(r.get("id")) == str(job["id"])),
            None,
        )
        tasks = self.get_task_details(job)
        per_task_counts = {}
        missing_schedule_tasks = []
        for name in task_names:
            task = self.match_task_row(tasks, name)
            count = len(task.get("scheduleTasks") or [])
            per_task_counts[name] = count
            if count == 0:
                missing_schedule_tasks.append(name)

        schedule_center_rows: list[Any] = []
        schedule_saved: list[dict[str, Any]] = []
        if self.client.has_tool("schedule_page"):
            try:
                # Live df-96 finding: omit `etlJobId` on `schedule_page` (can hang); filter client-side by jobId.
                page_set: dict[str, Any] = {
                    "index": 1,
                    "size": 20,
                    "searchKey": self.args.job_name,
                }
                raw_sc = unwrap_data(
                    self.client.call_tool(
                        "schedule_page",
                        {
                            "pageSet": page_set,
                            "pageIndex": 1,
                            "pageSize": 20,
                            "searchKey": self.args.job_name,
                            "orgId": self.org_id,
                        },
                        aliases={"pageNum": ["pageIndex"], "jobName": ["searchKey"]},
                    )
                )
                if isinstance(raw_sc, list):
                    schedule_center_rows = [
                        row
                        for row in raw_sc
                        if str(row.get("jobId") or "") == str(job["id"])
                        or row.get("name") == self.args.job_name
                    ]
            except McpError:
                pass

        if (
            (getattr(self.args, "schedule_cron", None) or getattr(self.args, "schedule_remark", None))
            and schedule_center_rows
            and self.client.has_tool("schedule_getJob")
            and self.client.has_tool("schedule_saveJob")
        ):
            for sc in schedule_center_rows:
                if not sc.get("id"):
                    continue
                sc_detail = self.client.call_tool(
                    "schedule_getJob",
                    {"jobDto": {"id": int(sc["id"])}},
                )
                if isinstance(sc_detail, dict) and sc_detail.get("id"):
                    edit_dto = copy.deepcopy(sc_detail)
                    if getattr(self.args, "schedule_cron", None):
                        edit_dto["crontab"] = self.args.schedule_cron
                    if getattr(self.args, "schedule_remark", None):
                        edit_dto["remark"] = self.args.schedule_remark
                    # Keep offline by default; never auto-publish schedule without explicit authorization.
                    edit_dto.setdefault("releaseState", "OFFLINE")
                    self.client.call_tool(
                        "schedule_saveJob",
                        {"jobDto": edit_dto, "confirmed": True},
                    )
                    schedule_saved.append(
                        {
                            "scheduleJobId": str(edit_dto["id"]),
                            "crontab": edit_dto.get("crontab"),
                            "remark": edit_dto.get("remark"),
                            "releaseState": edit_dto.get("releaseState"),
                        }
                    )

        return {
            "scheduleState": (page_job or {}).get("scheduleState"),
            "scheduleJobs": len((page_job or {}).get("scheduleJobs") or []),
            "perTaskScheduleCount": per_task_counts,
            "missingScheduleTasks": missing_schedule_tasks,
            "scheduleCenterMatches": len(schedule_center_rows),
            "scheduleFormUpdates": schedule_saved,
        }

    def run(self) -> dict[str, Any]:
        if self.args.inspect_tools:
            return self.client.inspect_tools(REQUIRED_INSPECT_TOOLS)

        # Validate required provisioning inputs
        for req_field in ("topic_name", "job_name", "source_datasource", "source_schema", "target_datasource", "target_tables"):
            if not getattr(self.args, req_field, None):
                raise McpError(f"Missing required argument: --{req_field.replace('_', '-')}")

        if not self.args.target_schema:
            if self.args.target_datasource == "HDW_greenplum":
                self.args.target_schema = "public"
            else:
                raise McpError(
                    "--target-schema is required (only HDW_greenplum defaults safely to 'public')."
                )

        input_mode = self.args.input_mode
        if not input_mode:
            input_mode = "script" if self.args.sql_file or len(self.args.target_tables) > 1 else "table"

        sql_blocks: dict[str, str] = {}
        if input_mode == "script":
            if not self.args.sql_file:
                raise McpError("--sql-file is required in script input mode")
            sql_blocks = parse_sql_blocks(Path(self.args.sql_file))
            missing_sql = [t for t in self.args.target_tables if t.lower() not in sql_blocks]
            if missing_sql:
                raise McpError(f"Missing SQL blocks for target tables: {', '.join(missing_sql)}")

        _log("Resolving org, topic, and datasources via df-96 MCP...", self.args.verbose)
        self.resolve_org()
        self.resolve_topic()
        self.source_ds = self.resolve_datasource(self.args.source_datasource)
        self.target_ds = self.resolve_datasource(self.args.target_datasource)

        _log("Finding or creating job shell...", self.args.verbose)
        job, tasks, job_action = self.find_or_create_job()

        if self.args.dump_dir and "jobSavePayload" in job_action:
            dump_root = Path(self.args.dump_dir)
            dump_root.mkdir(parents=True, exist_ok=True)
            (dump_root / "job_save.json").write_text(
                json.dumps(job_action["jobSavePayload"], ensure_ascii=False, indent=2),
                encoding="utf-8",
            )

        _log(f"Locating {input_mode}-input template task...", self.args.verbose)
        template_detail = self.find_template(input_mode)

        task_summaries = []
        for idx, target_name in enumerate(self.args.target_tables):
            task = self.match_task_row(tasks, target_name)
            shell = (
                copy.deepcopy(task)
                if self.args.dry_run and str(task.get("id", "")).startswith("dryrun_id_")
                else self.get_task_detail(task, str(job["id"]))
            )
            target_table_row = self.exact_table(
                self.target_ds["datasourceId"],
                self.args.target_schema,
                target_name,
            )
            target_columns = self.table_columns(
                self.target_ds["datasourceId"],
                self.args.target_schema,
                target_table_row,
            )

            if input_mode == "script":
                query = sql_blocks[target_name.lower()]
                aliases = extract_sql_aliases(query)
                payload, unmapped = self.build_script_task_payload(
                    job, task, shell, query, aliases, target_columns, template_detail
                )
                summary = self.save_and_verify_task(
                    job,
                    task,
                    payload,
                    input_mode="script",
                    expected_source_cols=len(aliases),
                    expected_target_cols=len(target_columns),
                    unmapped_targets=unmapped,
                    expected_query=query,
                )
            else:
                if self.args.source_tables and idx < len(self.args.source_tables):
                    src_name_lookup = self.args.source_tables[idx]
                elif self.args.source_table_prefix:
                    src_name_lookup = f"{self.args.source_table_prefix}{target_name.upper()}"
                else:
                    src_name_lookup = target_name
                src_table_row = self.exact_table(
                    self.source_ds["datasourceId"],
                    self.args.source_schema,
                    src_name_lookup,
                )
                src_columns = self.table_columns(
                    self.source_ds["datasourceId"],
                    self.args.source_schema,
                    src_table_row,
                )
                tpl_src = next(s for s in template_detail["stepList"] if s.get("stepType") == "TableInput")
                forbidden = [
                    str(x)
                    for x in (tpl_src.get("tableAlias"), tpl_src.get("tableName"))
                    if x
                ]
                payload, unmapped, _ = self.build_table_task_payload(
                    job, task, shell, src_table_row, src_columns, target_columns, template_detail
                )
                summary = self.save_and_verify_task(
                    job,
                    task,
                    payload,
                    input_mode="table",
                    expected_source_cols=len(src_columns),
                    expected_target_cols=len(target_columns),
                    unmapped_targets=unmapped,
                    forbidden_template_tables=forbidden,
                )

            if self.args.debug:
                _log(f"Running live MCP debug for task '{task['taskName']}'...", self.args.verbose)
                summary["debug"] = self.debug_task(job, task)
            task_summaries.append(summary)

        schedule_result = None
        schedule_verify = None
        if self.args.schedule:
            _log("Attaching scheduling via df-96 MCP...", self.args.verbose)
            schedule_result = self.schedule_tasks(job, list(self.args.target_tables))
            schedule_verify = self.verify_schedule_state(job, list(self.args.target_tables))

        return {
            "dryRun": bool(self.args.dry_run),
            "jobId": job.get("id"),
            "jobName": job.get("jobName"),
            "jobAction": job_action.get("action"),
            "orgId": self.org_id,
            "orgName": self.org_name,
            "topicId": self.topic.get("id"),
            "topicName": self.topic.get("topicName") or self.args.topic_name,
            "inputMode": input_mode,
            "sourceDatasource": {
                "name": self.source_ds.get("name"),
                "datasourceId": self.source_ds.get("datasourceId"),
                "schema": self.args.source_schema,
            },
            "targetDatasource": {
                "name": self.target_ds.get("name"),
                "datasourceId": self.target_ds.get("datasourceId"),
                "schema": self.args.target_schema,
            },
            "tasks": task_summaries,
            "scheduleCreateResult": schedule_result,
            "scheduleVerification": schedule_verify,
        }


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    client = Df96McpClient.from_config(
        args.mcp_config,
        org_override=args.org_id,
        retry_gateway_401=args.retry_gateway_401,
    )
    client.connect()
    runner = McpJobRunner(args, client)
    summary = runner.run()
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except DfBusinessError as exc:
        print(
            json.dumps(
                {"error": str(exc), "details": exc.payload},
                ensure_ascii=False,
                indent=2,
            ),
            file=sys.stderr,
        )
        sys.exit(1)
    except McpError as exc:
        print(f"MCP error: {exc}", file=sys.stderr)
        sys.exit(1)
