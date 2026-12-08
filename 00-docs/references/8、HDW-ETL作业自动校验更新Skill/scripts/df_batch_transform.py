#!/usr/bin/env python3
"""Batch-create DataFactory transform children and attach them to a parent job."""

from __future__ import annotations

import argparse
import copy
from dataclasses import dataclass
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import sys
from typing import Any
from uuid import uuid4

import df_job_client


DEFAULT_OUT_DIR = "/private/tmp/df_batch_transform"
DEFAULT_ALLOWED_UNMAPPED = ["lake_modified_at", "lake_del_flag"]
DEFAULT_INCREMENTAL_TIME_FIELD_CANDIDATES = [
    "db_last_update_date",
    "update_date",
    "last_update_date",
    "modified_at",
    "modified_time",
    "update_time",
    "timetemp",
]


@dataclass(frozen=True)
class BatchConfig:
    parent_id: str
    job_group_id: str
    sample_child_id: str
    source_db: dict[str, Any]
    target_db: dict[str, Any]
    tables: list[str]
    parent_name: str | None = None
    sample_parent_id: str | None = None
    base_url: str = df_job_client.DEFAULT_BASE_URL
    org_id: str = "1"
    base_transform_id: str | None = None
    out_dir: str = DEFAULT_OUT_DIR
    allowed_unmapped_target_columns: list[str] | None = None
    target_table_case: str = "lower"
    job_name_suffix: str = "定时同步"
    operate_type: str = "merge"
    child_spacing_y: int = 90
    incremental_where_enabled: bool = False
    incremental_time_field_candidates: list[str] | None = None
    force_incremental_time_field: str | None = None
    force_incremental_time_field_confirmed: bool = False

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> "BatchConfig":
        required = ["job_group_id", "sample_child_id", "source_db", "target_db", "tables"]
        missing = [key for key in required if data.get(key) in (None, "", [])]
        if not data.get("parent_id") and not data.get("parent_name"):
            missing.append("parent_id or parent_name")
        if missing:
            raise ValueError(f"missing batch config value(s): {', '.join(missing)}")
        if data.get("target_table_case", "lower") not in {"lower", "same"}:
            raise ValueError("target_table_case must be lower or same")
        force_field = normalize_force_incremental_field(data)
        tables = [str(table).strip() for table in data["tables"] if str(table).strip()]
        if not tables:
            raise ValueError("tables must not be empty")
        return cls(
            parent_id=str(data.get("parent_id") or ""),
            parent_name=data.get("parent_name"),
            sample_parent_id=str(data["sample_parent_id"]) if data.get("sample_parent_id") else None,
            job_group_id=str(data["job_group_id"]),
            sample_child_id=str(data["sample_child_id"]),
            source_db=dict(data["source_db"]),
            target_db=dict(data["target_db"]),
            tables=tables,
            base_url=str(data.get("base_url") or df_job_client.DEFAULT_BASE_URL).rstrip("/"),
            org_id=str(data.get("org_id") or "1"),
            base_transform_id=str(data["base_transform_id"]) if data.get("base_transform_id") else None,
            out_dir=str(data.get("out_dir") or DEFAULT_OUT_DIR),
            allowed_unmapped_target_columns=list(
                data.get("allowed_unmapped_target_columns") or DEFAULT_ALLOWED_UNMAPPED
            ),
            target_table_case=str(data.get("target_table_case") or "lower"),
            job_name_suffix=str(data.get("job_name_suffix") or "定时同步"),
            operate_type=str(data.get("operate_type") or "merge"),
            child_spacing_y=int(data.get("child_spacing_y") or 90),
            incremental_where_enabled=bool(data.get("incremental_where_enabled", False)),
            incremental_time_field_candidates=list(
                data.get("incremental_time_field_candidates") or DEFAULT_INCREMENTAL_TIME_FIELD_CANDIDATES
            ),
            force_incremental_time_field=force_field,
            force_incremental_time_field_confirmed=bool(data.get("force_incremental_time_field_confirmed", False)),
        )

    @property
    def out_path(self) -> Path:
        return Path(self.out_dir)

    @property
    def allowed_unmapped(self) -> set[str]:
        return {str(name).lower() for name in (self.allowed_unmapped_target_columns or [])}

    def job_name_for(self, table: str) -> str:
        return f"{table}{self.job_name_suffix}"

    def target_table_for(self, table: str) -> str:
        return table.lower() if self.target_table_case == "lower" else table

    @property
    def incremental_candidates(self) -> list[str]:
        return [str(name).lower() for name in (self.incremental_time_field_candidates or [])]

    @property
    def forced_incremental_field(self) -> str | None:
        return self.force_incremental_time_field.lower() if self.force_incremental_time_field else None


@dataclass(frozen=True)
class ExistingIncrementalConfig:
    parent_id: str = ""
    parent_name: str | None = None
    base_url: str = df_job_client.DEFAULT_BASE_URL
    out_dir: str = DEFAULT_OUT_DIR
    incremental_time_field_candidates: list[str] | None = None
    force_incremental_time_field: str | None = None
    force_incremental_time_field_confirmed: bool = False

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> "ExistingIncrementalConfig":
        if not data.get("parent_id") and not data.get("parent_name"):
            raise ValueError("missing existing incremental config value: parent_id or parent_name")
        force_field = normalize_force_incremental_field(data)
        return cls(
            parent_id=str(data.get("parent_id") or ""),
            parent_name=data.get("parent_name"),
            base_url=str(data.get("base_url") or df_job_client.DEFAULT_BASE_URL).rstrip("/"),
            out_dir=str(data.get("out_dir") or DEFAULT_OUT_DIR),
            incremental_time_field_candidates=list(
                data.get("incremental_time_field_candidates") or DEFAULT_INCREMENTAL_TIME_FIELD_CANDIDATES
            ),
            force_incremental_time_field=force_field,
            force_incremental_time_field_confirmed=bool(data.get("force_incremental_time_field_confirmed", False)),
        )

    @property
    def out_path(self) -> Path:
        return Path(self.out_dir)

    @property
    def incremental_candidates(self) -> list[str]:
        return [str(name).lower() for name in (self.incremental_time_field_candidates or [])]

    @property
    def forced_incremental_field(self) -> str | None:
        return self.force_incremental_time_field.lower() if self.force_incremental_time_field else None


def normalize_force_incremental_field(data: dict[str, Any]) -> str | None:
    field = str(data.get("force_incremental_time_field") or "").strip()
    if not field:
        return None
    if not data.get("force_incremental_time_field_confirmed"):
        raise ValueError("force_incremental_time_field requires force_incremental_time_field_confirmed=true")
    return field


def load_batch_config(path: str | os.PathLike[str]) -> BatchConfig:
    with open(path, "r", encoding="utf-8") as handle:
        return BatchConfig.from_dict(json.load(handle))


def load_existing_incremental_config(path: str | os.PathLike[str]) -> ExistingIncrementalConfig:
    with open(path, "r", encoding="utf-8") as handle:
        return ExistingIncrementalConfig.from_dict(json.load(handle))


def db_summary(db_config: dict[str, Any]) -> dict[str, Any]:
    return {
        "dbName": db_config.get("dbName"),
        "dbId": db_config.get("dbId"),
        "dbType": db_config.get("dbType"),
        "schema": db_config.get("schema"),
        "schemaId": db_config.get("schemaId"),
        "ip": db_config.get("ip"),
        "port": db_config.get("port"),
        "clusterId": db_config.get("clusterId"),
    }


def summarize_job_group_theme(tree_response: dict[str, Any], job_group_id: str) -> dict[str, Any]:
    for theme in tree_response.get("data") or []:
        theme_id = theme.get("id")
        theme_name = theme.get("themeName") or theme.get("name")
        for group in theme.get("dfDiJobGroupList") or []:
            if str(group.get("id")) == str(job_group_id):
                return {
                    "found": True,
                    "themeId": str(theme_id) if theme_id is not None else None,
                    "themeName": theme_name,
                    "jobGroupId": str(group.get("id")),
                    "jobGroupName": group.get("jobGroupName") or group.get("name"),
                }
    return {
        "found": False,
        "themeId": None,
        "themeName": None,
        "jobGroupId": str(job_group_id),
        "jobGroupName": None,
    }


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def request_json(
    config: BatchConfig | ExistingIncrementalConfig,
    method: str,
    path: str,
    data: dict[str, Any] | None = None,
) -> Any:
    return df_job_client.request_json(
        method,
        config.base_url.rstrip("/") + path,
        headers=df_job_client.auth_headers_from_env(),
        data=data,
        timeout=90,
    )


def column_payload(db_config: dict[str, Any], table_name: str) -> dict[str, Any]:
    return {
        "clusterId": str(db_config.get("clusterId", "1")),
        "collectType": "column",
        "dsId": str(db_config["dbId"]),
        "schema": str(db_config["schema"]),
        "tableName": table_name,
        "useCache": True,
    }


def list_job_payload(name_like: str) -> dict[str, Any]:
    return {
        "pageNum": 1,
        "pageSize": 50,
        "queryParams": {
            "F_isDel_eq": 0,
            "F_jobName_like": name_like,
            "ORDER_createTime_desc": "0",
        },
    }


def next_row(counter: list[int]) -> str:
    counter[0] += 1
    return f"row_{counter[0]}"


def fresh_ports() -> list[dict[str, str]]:
    return [{"group": group, "id": str(uuid4())} for group in ["top", "right", "bottom", "left"]]


def port_id(node: dict[str, Any], group: str) -> str:
    return next(item["id"] for item in node["ports"]["items"] if item["group"] == group)


def utc_code(prefix: str) -> str:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"
    return f"{prefix}_winningAdmin_{now}"


def prepare_column(raw: dict[str, Any], table: str, counter: list[int]) -> dict[str, Any]:
    column = {
        "asName": raw["columnName"],
        "tableAsName": table,
        "tableCode": table,
        "tableName": table,
        "columnType": raw.get("columnType"),
        "autoincrement": raw.get("autoincrement", False),
        "notNull": raw.get("notNull", False),
        "columnSize": raw.get("columnSize"),
        "columnAccuracy": raw.get("columnAccuracy"),
        "pk": raw.get("pk", False),
        "columnName": raw["columnName"],
        "checked": True,
        "formerName": raw["columnName"],
        "_X_ROW_KEY": next_row(counter),
    }
    if raw.get("columnTypeFlink") is not None:
        column["columnTypeFlink"] = raw["columnTypeFlink"]
    if raw.get("description") is not None:
        column["description"] = raw["description"]
    return column


def select_incremental_time_field(columns: list[dict[str, Any]], candidates: list[str]) -> str | None:
    column_by_lower = {str(column.get("columnName", "")).lower(): column for column in columns}
    for candidate in candidates:
        column = column_by_lower.get(str(candidate).lower())
        if column:
            return str(column["columnName"])
    return None


def resolve_incremental_time_field(
    columns: list[dict[str, Any]],
    candidates: list[str],
    force_field: str | None = None,
) -> tuple[str | None, bool]:
    field = select_incremental_time_field(columns, candidates)
    if field:
        return field, False
    if force_field:
        return force_field, True
    return None, False


def build_incremental_where_string(table_alias: str, column_name: str) -> str:
    return f"binary_time({table_alias}.{column_name}) BETWEEN ${{lowerbound}} \nAND ${{upperbound}}"


def build_child_payload(
    *,
    table: str,
    source_columns: list[dict[str, Any]],
    target_columns: list[dict[str, Any]],
    config: BatchConfig,
    sample_detail: dict[str, Any],
) -> dict[str, Any]:
    target_table = config.target_table_for(table)
    counter = [90000]
    source_prepared = [prepare_column(column, table, counter) for column in source_columns]
    target_prepared = [prepare_column(column, target_table, counter) for column in target_columns]
    source_by_lower = {column["columnName"].lower(): column for column in source_prepared}
    mapping = []
    for target in target_prepared:
        source = source_by_lower.get(target["columnName"].lower())
        if source:
            source_map = copy.deepcopy(source)
            source_map.update(
                {
                    "columnName": f"{table}.{source['columnName']}",
                    "select": f"{table}.{source['columnName']}",
                    "type": "field",
                    "lockType": False,
                    "has": "",
                }
            )
        else:
            source_map = {"pk": False, "lockType": False}
        mapping.append(
            {
                "target": copy.deepcopy(target),
                "source": source_map,
                "_X_ROW_KEY": next_row(counter),
                "warning": False,
            }
        )

    detail = copy.deepcopy(sample_detail)
    input_node, output_node = detail["steps"][0], detail["steps"][1]
    input_node["id"] = str(uuid4())
    output_node["id"] = str(uuid4())
    input_node["ports"]["items"] = fresh_ports()
    output_node["ports"]["items"] = fresh_ports()
    input_node["position"] = {"x": 120, "y": 220}
    output_node["position"] = {"x": 440, "y": 220}
    input_node["data"].update(
        {
            "id": input_node["id"],
            "code": utc_code("TableInput"),
            "sourceType": 1,
            "clusterId": str(config.source_db["clusterId"]),
            "dbId": str(config.source_db["dbId"]),
            "dbName": str(config.source_db["dbName"]),
            "dbType": str(config.source_db["dbType"]),
            "schema": str(config.source_db["schema"]),
            "schemaId": str(config.source_db.get("schemaId", config.source_db["schema"])),
            "tableName": table,
            "tableCode": table,
            "asName": table,
            "tableColumns": [],
            "columns": source_prepared,
            "lookUp": False,
            "sourceList": [],
            "title": None,
            "children": None,
            "_X_ROW_KEY": next_row(counter),
            "port": config.source_db.get("port"),
            "ip": config.source_db.get("ip"),
            "sourceName": str(config.source_db["dbName"]),
        }
    )
    input_node["data"].pop("whereString", None)
    if config.incremental_where_enabled:
        incremental_field, _forced = resolve_incremental_time_field(
            source_prepared,
            config.incremental_candidates,
            config.forced_incremental_field,
        )
        if incremental_field:
            input_alias = str(input_node["data"].get("asName") or table)
            input_node["data"]["whereString"] = build_incremental_where_string(input_alias, incremental_field)
    output_node["data"].update(
        {
            "id": output_node["id"],
            "code": utc_code("TableOutput"),
            "dbId": str(config.target_db["dbId"]),
            "dbName": str(config.target_db["dbName"]),
            "clusterId": str(config.target_db["clusterId"]),
            "dbType": str(config.target_db["dbType"]),
            "tableName": target_table,
            "tableCode": target_table,
            "asName": target_table,
            "tableColumns": [],
            "sourceType": 1,
            "operateType": config.operate_type,
            "columns": target_prepared,
            "schema": str(config.target_db["schema"]),
            "schemaId": str(config.target_db.get("schemaId", config.target_db["schema"])),
            "mapping": mapping,
            "inputTable": {"columns": []},
            "sourceList": [],
            "title": None,
            "children": None,
            "_X_ROW_KEY": next_row(counter),
            "port": config.target_db.get("port"),
            "ip": config.target_db.get("ip"),
            "sourceName": str(config.target_db["dbName"]),
            "sourceNodeType": "TableInput",
        }
    )
    detail["hops"] = [
        {
            "id": str(uuid4()),
            "shape": "edge",
            "source": {"cell": input_node["id"], "port": port_id(input_node, "right")},
            "target": {"cell": output_node["id"], "port": port_id(output_node, "left")},
            "zIndex": 3,
        }
    ]
    detail.setdefault("meta", [])
    parent_id = config.parent_id
    created_parent_path = config.out_path / "created_parent.json"
    if not parent_id and created_parent_path.exists():
        parent_id = read_json(created_parent_path)["id"]
    return df_job_client.build_job_payload(
        job_name=config.job_name_for(table),
        job_group_id=config.job_group_id,
        job_type="transform",
        parent_id=parent_id or None,
        json_detail=json.dumps(detail, ensure_ascii=False, separators=(",", ":")),
    )


def moving_inventory_tables(job_detail: dict[str, Any]) -> set[str]:
    tables: set[str] = set()
    detail = json.loads(job_detail["jsonDetail"])
    for step in detail.get("steps", []):
        if step.get("data", {}).get("type") == "MovingInventory":
            for row in step.get("data", {}).get("tables", []) or []:
                if isinstance(row, dict):
                    table = row.get("tableCode") or row.get("tableName") or row.get("sourceTableName")
                    if table:
                        tables.add(str(table))
    return tables


def parent_subtransforms(parent_detail: dict[str, Any]) -> dict[str, str]:
    detail = json.loads(parent_detail["jsonDetail"])
    result = {}
    for step in detail.get("steps", []):
        if step.get("data", {}).get("type") == "SubTransform":
            name = step.get("data", {}).get("jobName")
            job_id = step.get("data", {}).get("jobId")
            if name:
                result[str(name)] = str(job_id) if job_id else ""
    return result


def start_end_from_template(sample_parent_detail: dict[str, Any]) -> tuple[dict[str, Any], dict[str, Any]]:
    start = copy.deepcopy(
        next(step for step in sample_parent_detail["steps"] if step.get("data", {}).get("type") == "Start")
    )
    end = copy.deepcopy(
        next(step for step in sample_parent_detail["steps"] if step.get("data", {}).get("type") == "End")
    )
    for node, node_type, label, position in [
        (start, "Start", "开始", {"x": 100, "y": 240}),
        (end, "End", "结束", {"x": 660, "y": 240}),
    ]:
        node["id"] = str(uuid4())
        node["label"] = label
        node["position"] = position
        node["ports"]["items"] = fresh_ports()
        node.setdefault("data", {})
        node["data"].update(
            {
                "id": node["id"],
                "name": label,
                "code": utc_code(node_type),
                "type": node_type,
                "sourceType": 1,
                "description": None,
            }
        )
    return start, end


def build_parent_skeleton_payload(
    *,
    config: BatchConfig,
    sample_parent_detail: dict[str, Any],
) -> dict[str, Any]:
    if not config.parent_name:
        raise ValueError("parent_name is required to create parent skeleton")
    start, end = start_end_from_template(sample_parent_detail)
    detail = {"ver": "2.02", "steps": [start, end], "hops": []}
    return df_job_client.build_job_payload(
        job_name=config.parent_name,
        job_group_id=config.job_group_id,
        job_type="job",
        json_detail=json.dumps(detail, ensure_ascii=False, separators=(",", ":")),
    )


def summarize_table_metadata(
    *,
    table: str,
    source_response: dict[str, Any],
    target_response: dict[str, Any],
    config: BatchConfig,
    base_tables: set[str] | None,
    parent_children: dict[str, str],
    existing_job_names: set[str],
) -> dict[str, Any]:
    source_columns = source_response.get("data") or []
    target_columns = target_response.get("data") or []
    source_names = {str(column.get("columnName", "")).lower() for column in source_columns}
    job_name = config.job_name_for(table)
    return {
        "table": table,
        "target": config.target_table_for(table),
        "jobName": job_name,
        "sourceSuccess": source_response.get("success"),
        "targetSuccess": target_response.get("success"),
        "sourceColumns": len(source_columns),
        "targetColumns": len(target_columns),
        "mapping": len(target_columns),
        "unmappedTargetColumns": [
            column.get("columnName")
            for column in target_columns
            if str(column.get("columnName", "")).lower() not in source_names
        ],
        "sourceMissingFlinkType": [
            column.get("columnName") for column in source_columns if column.get("columnTypeFlink") is None
        ],
        "baseTransformHasTable": True if base_tables is None else table in base_tables,
        "alreadyInParent": job_name in parent_children,
        "existingJobWithName": job_name in existing_job_names,
    }


def validate_metadata_summary(summary: list[dict[str, Any]], config: BatchConfig) -> None:
    failures = []
    for row in summary:
        unexpected_unmapped = {
            str(column).lower()
            for column in row.get("unmappedTargetColumns", [])
        } - config.allowed_unmapped
        reasons = []
        if not row.get("sourceSuccess"):
            reasons.append("source metadata failed")
        if not row.get("targetSuccess"):
            reasons.append("target metadata failed")
        if row.get("sourceColumns", 0) == 0:
            reasons.append("source columns empty")
        if row.get("targetColumns", 0) == 0:
            reasons.append("target columns empty")
        if not row.get("baseTransformHasTable", True):
            reasons.append("not present in base transform")
        if unexpected_unmapped:
            reasons.append(f"unexpected unmapped target columns: {sorted(unexpected_unmapped)}")
        if reasons:
            failures.append({"table": row.get("table"), "reasons": reasons})
    if failures:
        raise ValueError(json.dumps(failures, ensure_ascii=False))


def fetch_metadata(config: BatchConfig) -> None:
    out_dir = config.out_path
    out_dir.mkdir(parents=True, exist_ok=True)
    group_tree = request_json(config, "POST", "/dataIntegration/api/v1/dfDiJobGroupTheme/tree", {})
    job_group = summarize_job_group_theme(group_tree, config.job_group_id)
    write_json(out_dir / "job_group_summary.json", job_group)
    write_json(
        out_dir / "db_summary.json",
        {
            "sourceDb": db_summary(config.source_db),
            "targetDb": db_summary(config.target_db),
        },
    )
    parent = None
    if config.parent_id:
        parent = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{config.parent_id}")
        if not parent.get("success"):
            raise SystemExit(f"parent fetch failed: {parent}")
        if config.parent_name and parent.get("data", {}).get("jobName") != config.parent_name:
            raise SystemExit(
                f"parent name mismatch: expected {config.parent_name}, got {parent.get('data', {}).get('jobName')}"
            )
        write_json(out_dir / "parent_before.json", parent)
    elif config.parent_name:
        existing_parent = request_json(
            config,
            "POST",
            "/dataIntegration/api/v1/dfDiJob/list",
            {
                "pageNum": 1,
                "pageSize": 50,
                "queryParams": {
                    "F_isDel_eq": 0,
                    "F_jobType_eq": "job",
                    "F_parentId_isEmpty": None,
                    "F_jobName_like": config.parent_name,
                    "ORDER_createTime_desc": "0",
                },
            },
        )
        write_json(out_dir / "existing_parent.json", existing_parent)
        exact = [
            row
            for row in existing_parent.get("data") or []
            if row.get("jobName") == config.parent_name and row.get("jobType") == "job"
        ]
        if exact:
            raise SystemExit(f"parent already exists: {exact[0].get('id')} {config.parent_name}")
    sample_child = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{config.sample_child_id}")
    if not sample_child.get("success"):
        raise SystemExit(f"sample child fetch failed: {sample_child}")
    write_json(out_dir / "sample_child.json", sample_child)
    if config.sample_parent_id:
        sample_parent = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{config.sample_parent_id}")
        if not sample_parent.get("success"):
            raise SystemExit(f"sample parent fetch failed: {sample_parent}")
        write_json(out_dir / "sample_parent.json", sample_parent)

    base_tables = None
    if config.base_transform_id:
        base_transform = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{config.base_transform_id}")
        if not base_transform.get("success"):
            raise SystemExit(f"base transform fetch failed: {base_transform}")
        write_json(out_dir / "base_transform.json", base_transform)
        base_tables = moving_inventory_tables(base_transform["data"])

    parent_children = parent_subtransforms(parent["data"]) if parent else {}
    summary = []
    for table in config.tables:
        target_table = config.target_table_for(table)
        existing = request_json(
            config,
            "POST",
            "/dataIntegration/api/v1/dfDiJob/list",
            list_job_payload(config.job_name_for(table)),
        )
        existing_names = {row.get("jobName") for row in existing.get("data") or []}
        source = request_json(
            config,
            "POST",
            "/dataIntegration/api/v1/MetaData/realtime/job",
            column_payload(config.source_db, table),
        )
        target = request_json(
            config,
            "POST",
            "/dataIntegration/api/v1/MetaData/realtime/job",
            column_payload(config.target_db, target_table),
        )
        write_json(out_dir / f"existing_{safe_name(table)}.json", existing)
        write_json(out_dir / f"cols_source_{safe_name(table)}.json", source)
        write_json(out_dir / f"cols_target_{safe_name(target_table)}.json", target)
        summary.append(
            summarize_table_metadata(
                table=table,
                source_response=source,
                target_response=target,
                config=config,
                base_tables=base_tables,
                parent_children=parent_children,
                existing_job_names=existing_names,
            )
        )
    write_json(out_dir / "metadata_summary.json", summary)
    print_json(
        {
            "jobGroup": job_group,
            "sourceDb": db_summary(config.source_db),
            "targetDb": db_summary(config.target_db),
            "tables": len(config.tables),
            "summary": summary,
        }
    )


def safe_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_.-]+", "_", value)


def generate_payloads(config: BatchConfig) -> None:
    summary = read_json(config.out_path / "metadata_summary.json")
    try:
        validate_metadata_summary(summary, config)
    except ValueError as exc:
        write_json(config.out_path / "precheck_failures.json", json.loads(str(exc)))
        raise SystemExit(f"precheck failed: {config.out_path / 'precheck_failures.json'}") from exc
    sample_detail = json.loads(read_json(config.out_path / "sample_child.json")["data"]["jsonDetail"])
    payload_dir = config.out_path / "payloads"
    payload_dir.mkdir(parents=True, exist_ok=True)
    generated = []
    skipped = []
    for row in summary:
        if row["alreadyInParent"] or row["existingJobWithName"]:
            skipped.append(
                {
                    "table": row["table"],
                    "jobName": row["jobName"],
                    "reason": "already_exists",
                    "alreadyInParent": row["alreadyInParent"],
                    "existingJobWithName": row["existingJobWithName"],
                }
            )
            continue
        table = row["table"]
        target_table = config.target_table_for(table)
        payload = build_child_payload(
            table=table,
            source_columns=read_json(config.out_path / f"cols_source_{safe_name(table)}.json").get("data") or [],
            target_columns=read_json(config.out_path / f"cols_target_{safe_name(target_table)}.json").get("data") or [],
            config=config,
            sample_detail=sample_detail,
        )
        path = payload_dir / f"child_{safe_name(table)}.json"
        write_json(path, payload)
        generated.append(
            {
                "table": table,
                "jobName": row["jobName"],
                "payload": str(path),
                "sourceColumns": row["sourceColumns"],
                "targetColumns": row["targetColumns"],
                "unmappedTargetColumns": row["unmappedTargetColumns"],
            }
        )
    write_json(config.out_path / "generated_children.json", {"generated": generated, "skipped": skipped})
    print_json({"generated": len(generated), "skipped": skipped})


def request_preview(config: BatchConfig, payload: dict[str, Any]) -> dict[str, Any]:
    return {
        "method": "POST",
        "url": config.base_url.rstrip("/") + "/dataIntegration/api/v1/dfDiJob/save",
        "headers": {
            "Content-Type": "application/json",
            "X-LOCALE": os.environ.get("DF_LOCALE", df_job_client.DEFAULT_LOCALE),
            "Authorization": f"{os.environ.get('DF_TOKEY', 'datafactory')}@<DF_TOKEN>",
            "ticket": "<DF_TICKET optional>",
            "Accept-system-org": "<DF_ACCEPT_SYSTEM_ORG optional>",
        },
        "payload": payload,
    }


def dry_run(config: BatchConfig) -> None:
    generated_path = config.out_path / "generated_children.json"
    generated = read_json(generated_path)["generated"] if generated_path.exists() else []
    child_requests = [
        {
            "table": item["table"],
            "jobName": item["jobName"],
            "payload": item["payload"],
            "request": request_preview(config, read_json(Path(item["payload"]))),
        }
        for item in generated
    ]
    parent_payload_path = config.out_path / "parent_update_payload.json"
    parent_request = None
    if parent_payload_path.exists():
        parent_request = {
            "payload": str(parent_payload_path),
            "request": request_preview(config, read_json(parent_payload_path)),
        }
    print_json({"dryRun": True, "children": child_requests, "parent": parent_request})


def save_children(config: BatchConfig) -> None:
    generated = read_json(config.out_path / "generated_children.json")["generated"]
    created_parent_path = config.out_path / "created_parent.json"
    parent_id = config.parent_id
    if not parent_id and created_parent_path.exists():
        parent_id = read_json(created_parent_path)["id"]
    saved = []
    for item in generated:
        payload = read_json(Path(item["payload"]))
        if parent_id:
            payload["parentId"] = parent_id
        response = request_json(config, "POST", "/dataIntegration/api/v1/dfDiJob/save", payload)
        write_json(config.out_path / "responses" / f"save_child_{safe_name(item['table'])}.json", response)
        if not response.get("success") or not response.get("data", {}).get("id"):
            write_json(config.out_path / "save_children_failed.json", {"failed": item, "response": response, "saved": saved})
            raise SystemExit(f"child save failed: {config.out_path / 'save_children_failed.json'}")
        saved.append(
            {
                "table": item["table"],
                "jobName": response["data"]["jobName"],
                "jobId": response["data"]["id"],
            }
        )
    write_json(config.out_path / "saved_children.json", saved)
    print_json({"saved": len(saved), "children": saved})


def generate_parent_skeleton(config: BatchConfig) -> None:
    sample_parent_path = config.out_path / "sample_parent.json"
    if sample_parent_path.exists():
        sample_parent_detail = json.loads(read_json(sample_parent_path)["data"]["jsonDetail"])
    else:
        parent_path = config.out_path / "parent_before.json"
        if not parent_path.exists():
            raise SystemExit("sample_parent.json or parent_before.json is required to generate a parent skeleton")
        sample_parent_detail = json.loads(read_json(parent_path)["data"]["jsonDetail"])
    payload = build_parent_skeleton_payload(config=config, sample_parent_detail=sample_parent_detail)
    write_json(config.out_path / "parent_skeleton_payload.json", payload)
    print_json({"payload": str(config.out_path / "parent_skeleton_payload.json"), "jobName": payload["jobName"]})


def save_parent_skeleton(config: BatchConfig) -> None:
    payload_path = config.out_path / "parent_skeleton_payload.json"
    if not payload_path.exists():
        generate_parent_skeleton(config)
    response = request_json(config, "POST", "/dataIntegration/api/v1/dfDiJob/save", read_json(payload_path))
    write_json(config.out_path / "parent_skeleton_response.json", response)
    if not response.get("success") or not response.get("data", {}).get("id"):
        raise SystemExit(f"parent skeleton save failed: {config.out_path / 'parent_skeleton_response.json'}")
    created = {
        "id": response["data"]["id"],
        "jobName": response["data"]["jobName"],
    }
    write_json(config.out_path / "created_parent.json", created)
    print_json({"ok": True, "parentId": created["id"], "jobName": created["jobName"]})


def append_children_to_parent_detail(
    *,
    parent_detail: dict[str, Any],
    saved_children: list[dict[str, Any]],
    config: BatchConfig,
    template_parent_detail: dict[str, Any] | None = None,
) -> dict[str, Any]:
    detail = copy.deepcopy(parent_detail)
    sub_nodes = [
        step
        for step in detail["steps"]
        if step.get("data", {}).get("type") == "SubTransform"
    ]
    parent_had_sub_nodes = bool(sub_nodes)
    if not sub_nodes:
        if template_parent_detail is None:
            raise ValueError("parent detail has no SubTransform template node")
        sub_nodes = [
            step
            for step in template_parent_detail["steps"]
            if step.get("data", {}).get("type") == "SubTransform"
        ]
        if not sub_nodes:
            raise ValueError("template parent detail has no SubTransform node")
    template = copy.deepcopy(sub_nodes[0])
    start_node = next(step for step in detail["steps"] if step.get("data", {}).get("type") == "Start")
    end_node = next(step for step in detail["steps"] if step.get("data", {}).get("type") == "End")
    existing_job_names = {step.get("data", {}).get("jobName") for step in sub_nodes}
    max_y = max([node.get("position", {}).get("y", 240) for node in sub_nodes] or [240])
    insert_index = detail["steps"].index(end_node) if not parent_had_sub_nodes else None
    for idx, child in enumerate(saved_children, start=1):
        if child["jobName"] in existing_job_names:
            continue
        node = copy.deepcopy(template)
        node["id"] = str(uuid4())
        node["position"] = {
            "x": template.get("position", {}).get("x", 380),
            "y": max_y + idx * config.child_spacing_y,
        }
        node["ports"]["items"] = fresh_ports()
        node["data"].update(
            {
                "id": node["id"],
                "name": child["jobName"],
                "code": utc_code("SubTransform"),
                "jobId": child["jobId"],
                "srefId": f"new_{int(datetime.now().timestamp() * 1000)}",
                "jobName": child["jobName"],
                "jobType": "transform",
            }
        )
        if "steps" in node["data"]:
            for row_idx, step in enumerate(node["data"]["steps"], start=1):
                step["_X_ROW_KEY"] = f"row_batch_{safe_name(child['table'])}_{row_idx}"
        if insert_index is None:
            detail["steps"].append(node)
        else:
            detail["steps"].insert(insert_index, node)
            insert_index += 1
        detail["hops"].extend(
            [
                {
                    "id": str(uuid4()),
                    "shape": "edge",
                    "source": {"cell": start_node["id"], "port": port_id(start_node, "right")},
                    "target": {"cell": node["id"], "port": port_id(node, "left")},
                    "zIndex": 3,
                },
                {
                    "id": str(uuid4()),
                    "shape": "edge",
                    "source": {"cell": node["id"], "port": port_id(node, "right")},
                    "target": {"cell": end_node["id"], "port": port_id(end_node, "left")},
                    "zIndex": 3,
                },
            ]
        )
        existing_job_names.add(child["jobName"])
    return detail


def build_parent_payload(config: BatchConfig) -> dict[str, Any]:
    parent_id = config.parent_id
    created_parent_path = config.out_path / "created_parent.json"
    if not parent_id and created_parent_path.exists():
        parent_id = read_json(created_parent_path)["id"]
    if not parent_id:
        raise SystemExit("parent_id is required; run save-parent-skeleton first or set parent_id in config")
    parent = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{parent_id}")["data"]
    parent_detail = json.loads(parent["jsonDetail"])
    saved_children = read_json(config.out_path / "saved_children.json")
    template_parent_detail = None
    sample_parent_path = config.out_path / "sample_parent.json"
    if sample_parent_path.exists():
        template_parent_detail = json.loads(read_json(sample_parent_path)["data"]["jsonDetail"])
    updated_detail = append_children_to_parent_detail(
        parent_detail=parent_detail,
        saved_children=saved_children,
        config=config,
        template_parent_detail=template_parent_detail,
    )
    payload = dict(parent)
    payload["jsonDetail"] = json.dumps(updated_detail, ensure_ascii=False, separators=(",", ":"))
    payload["jobExtra"] = parent.get("jobExtra") or "{}"
    return payload


def generate_parent(config: BatchConfig) -> None:
    payload = build_parent_payload(config)
    write_json(config.out_path / "parent_update_payload.json", payload)
    detail = json.loads(payload["jsonDetail"])
    print_json({"payload": str(config.out_path / "parent_update_payload.json"), "steps": len(detail["steps"]), "hops": len(detail["hops"])})


def save_parent(config: BatchConfig) -> None:
    payload_path = config.out_path / "parent_update_payload.json"
    if not payload_path.exists():
        generate_parent(config)
    response = request_json(config, "POST", "/dataIntegration/api/v1/dfDiJob/save", read_json(payload_path))
    write_json(config.out_path / "parent_update_response.json", response)
    if not response.get("success"):
        raise SystemExit(f"parent save failed: {config.out_path / 'parent_update_response.json'}")
    print_json({"ok": True, "parentId": response.get("data", {}).get("id")})


def verify(config: BatchConfig) -> None:
    parent_id = config.parent_id
    created_parent_path = config.out_path / "created_parent.json"
    if not parent_id and created_parent_path.exists():
        parent_id = read_json(created_parent_path)["id"]
    if not parent_id:
        raise SystemExit("parent_id is required for verify")
    parent = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{parent_id}")["data"]
    parent_detail = json.loads(parent["jsonDetail"])
    sub_transforms = [
        {
            "jobId": step.get("data", {}).get("jobId"),
            "jobName": step.get("data", {}).get("jobName"),
        }
        for step in parent_detail["steps"]
        if step.get("data", {}).get("type") == "SubTransform"
    ]
    saved_path = config.out_path / "saved_children.json"
    saved = read_json(saved_path) if saved_path.exists() else []
    child_details = []
    for child in saved:
        detail_resp = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{child['jobId']}")["data"]
        detail = json.loads(detail_resp["jsonDetail"])
        input_data = detail["steps"][0]["data"]
        output_data = detail["steps"][1]["data"]
        child_details.append(
            {
                "jobId": child["jobId"],
                "jobName": child["jobName"],
                "childParentId": detail_resp["parentId"],
                "inputDb": input_data["dbName"],
                "inputTable": input_data["tableCode"],
                "inputColumns": len(input_data["columns"]),
                "outputDb": output_data["dbName"],
                "outputTable": output_data["tableCode"],
                "outputColumns": len(output_data["columns"]),
                "operateType": output_data.get("operateType"),
                "mapping": len(output_data["mapping"]),
                "unmappedTargets": [
                    row["target"]["columnName"]
                    for row in output_data["mapping"]
                    if not row.get("source", {}).get("columnName")
                ],
            }
        )
    result = {
        "parentId": parent["id"],
        "parentJobName": parent["jobName"],
        "parentUpdateTime": parent["updateTime"],
        "parentSteps": len(parent_detail["steps"]),
        "parentHops": len(parent_detail["hops"]),
        "subTransformCount": len(sub_transforms),
        "subTransforms": sub_transforms,
        "savedChildren": child_details,
    }
    write_json(config.out_path / "verify_result.json", result)
    print_json(result)


def table_input_step(detail: dict[str, Any]) -> dict[str, Any]:
    return next(step for step in detail["steps"] if step.get("data", {}).get("type") == "TableInput")


def resolve_existing_parent(config: ExistingIncrementalConfig) -> dict[str, Any]:
    if config.parent_id:
        parent = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{config.parent_id}")
        if not parent.get("success"):
            raise SystemExit(f"parent fetch failed: {parent}")
        if config.parent_name and parent.get("data", {}).get("jobName") != config.parent_name:
            raise SystemExit(
                f"parent name mismatch: expected {config.parent_name}, got {parent.get('data', {}).get('jobName')}"
            )
        return parent["data"]
    parent_list = request_json(
        config,
        "POST",
        "/dataIntegration/api/v1/dfDiJob/list",
        {
            "pageNum": 1,
            "pageSize": 50,
            "queryParams": {
                "F_isDel_eq": 0,
                "F_jobType_eq": "job",
                "F_parentId_isEmpty": None,
                "F_jobName_like": config.parent_name,
                "ORDER_createTime_desc": "0",
            },
        },
    )
    write_json(config.out_path / "parent_list.json", parent_list)
    exact = [
        row
        for row in parent_list.get("data") or []
        if row.get("jobName") == config.parent_name and row.get("jobType") == "job"
    ]
    if not exact:
        raise SystemExit(f"parent not found: {config.parent_name}")
    if len(exact) > 1:
        raise SystemExit(f"multiple exact parents found: {config.parent_name}")
    parent = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{exact[0]['id']}")
    if not parent.get("success"):
        raise SystemExit(f"parent fetch failed: {parent}")
    return parent["data"]


def fetch_existing_children(config: ExistingIncrementalConfig) -> None:
    config.out_path.mkdir(parents=True, exist_ok=True)
    parent = resolve_existing_parent(config)
    write_json(config.out_path / "parent.json", {"success": True, "data": parent})
    detail = json.loads(parent["jsonDetail"])
    children = [
        {"jobId": step.get("data", {}).get("jobId"), "jobName": step.get("data", {}).get("jobName")}
        for step in detail.get("steps", [])
        if step.get("data", {}).get("type") == "SubTransform"
    ]
    for child in children:
        if not child["jobId"]:
            continue
        response = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{child['jobId']}")
        if not response.get("success"):
            raise SystemExit(f"child fetch failed: {child}: {response}")
        write_json(config.out_path / f"child_{child['jobId']}.json", response)
    result = {
        "outDir": str(config.out_path),
        "parentId": parent["id"],
        "parentJobName": parent["jobName"],
        "subTransformCount": len(children),
        "children": children,
    }
    write_json(config.out_path / "existing_children_fetch_result.json", result)
    print_json(result)


def existing_child_paths(config: ExistingIncrementalConfig) -> list[Path]:
    return sorted(config.out_path.glob("child_*.json"))


def load_existing_child(path: Path) -> dict[str, Any]:
    return read_json(path)["data"]


def build_existing_incremental_plan(config: ExistingIncrementalConfig) -> dict[str, Any]:
    update = []
    already = []
    missing = []
    no_table_input = []
    for path in existing_child_paths(config):
        job = load_existing_child(path)
        detail = json.loads(job["jsonDetail"])
        try:
            input_data = table_input_step(detail)["data"]
        except StopIteration:
            no_table_input.append({"jobId": job["id"], "jobName": job["jobName"]})
            continue
        table = input_data["tableName"]
        table_alias = str(input_data.get("asName") or table)
        field, forced = resolve_incremental_time_field(
            input_data.get("columns") or [],
            config.incremental_candidates,
            config.forced_incremental_field,
        )
        expected = build_incremental_where_string(table_alias, field) if field else None
        row = {
            "jobId": job["id"],
            "jobName": job["jobName"],
            "table": table,
            "tableAlias": table_alias,
            "field": field,
            "forced": forced,
            "currentWhereString": input_data.get("whereString"),
            "expectedWhereString": expected,
        }
        if not field:
            missing.append(row)
        elif input_data.get("whereString") == expected:
            already.append(row)
        else:
            update.append(row)
    return {"update": update, "already": already, "missing": missing, "noTableInput": no_table_input}


def generate_existing_incremental(config: ExistingIncrementalConfig) -> None:
    payload_dir = config.out_path / "incremental_payloads"
    payload_dir.mkdir(parents=True, exist_ok=True)
    plan = build_existing_incremental_plan(config)
    generated = []
    for item in plan["update"]:
        job = load_existing_child(config.out_path / f"child_{item['jobId']}.json")
        detail = json.loads(job["jsonDetail"])
        table_input_step(detail)["data"]["whereString"] = item["expectedWhereString"]
        payload = dict(job)
        payload["jsonDetail"] = json.dumps(detail, ensure_ascii=False, separators=(",", ":"))
        payload["jobExtra"] = payload.get("jobExtra") or "{}"
        payload_path = payload_dir / f"child_{item['jobId']}.json"
        write_json(payload_path, payload)
        generated.append({**item, "payload": str(payload_path)})
    result = {**plan, "generated": generated}
    write_json(config.out_path / "incremental_plan.json", result)
    print_json(result)


def dry_run_existing_incremental(config: ExistingIncrementalConfig) -> None:
    plan_path = config.out_path / "incremental_plan.json"
    plan = read_json(plan_path) if plan_path.exists() else build_existing_incremental_plan(config)
    result = {
        "dryRun": True,
        "willSave": [
            {
                "jobId": item["jobId"],
                "jobName": item["jobName"],
                "table": item["table"],
                "field": item.get("field"),
                "forced": item.get("forced", False),
                "expectedWhereString": item["expectedWhereString"],
                "payload": item.get("payload"),
            }
            for item in plan.get("generated", [])
        ],
        "already": plan.get("already", []),
        "missing": plan.get("missing", []),
        "noTableInput": plan.get("noTableInput", []),
    }
    print_json(result)


def save_existing_incremental(config: ExistingIncrementalConfig) -> None:
    plan = read_json(config.out_path / "incremental_plan.json")
    saved = []
    failed = []
    for item in plan["generated"]:
        response = request_json(
            config,
            "POST",
            "/dataIntegration/api/v1/dfDiJob/save",
            read_json(Path(item["payload"])),
        )
        row = {
            "jobId": item["jobId"],
            "jobName": item["jobName"],
            "success": response.get("success"),
            "savedId": response.get("data", {}).get("id") if isinstance(response.get("data"), dict) else None,
            "updateTime": response.get("data", {}).get("updateTime") if isinstance(response.get("data"), dict) else None,
            "errorDetail": response.get("errorDetail"),
        }
        if response.get("success"):
            saved.append(row)
        else:
            failed.append(row)
    result = {"saved": saved, "failed": failed}
    write_json(config.out_path / "incremental_save_result.json", result)
    if failed:
        raise SystemExit(f"save failed: {config.out_path / 'incremental_save_result.json'}")
    print_json(result)


def verify_existing_incremental(config: ExistingIncrementalConfig) -> None:
    plan = read_json(config.out_path / "incremental_plan.json")
    checked = []
    mismatched = []
    for item in plan["generated"] + plan["already"]:
        response = request_json(config, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{item['jobId']}")
        if not response.get("success"):
            raise SystemExit(f"child fetch failed during verify: {item['jobId']}: {response}")
        job = response["data"]
        detail = json.loads(job["jsonDetail"])
        input_data = table_input_step(detail)["data"]
        row = {
            "jobId": item["jobId"],
            "jobName": item["jobName"],
            "table": input_data.get("tableName"),
            "field": item.get("field"),
            "forced": item.get("forced", False),
            "whereString": input_data.get("whereString"),
            "expectedWhereString": item["expectedWhereString"],
        }
        if row["whereString"] == row["expectedWhereString"]:
            checked.append(row)
        else:
            mismatched.append(row)
    result = {
        "checked": checked,
        "mismatched": mismatched,
        "missing": plan["missing"],
        "noTableInput": plan.get("noTableInput", []),
    }
    write_json(config.out_path / "incremental_verify_result.json", result)
    if mismatched:
        raise SystemExit(f"verify mismatched: {config.out_path / 'incremental_verify_result.json'}")
    print_json(result)


def print_json(value: Any) -> None:
    print(json.dumps(value, ensure_ascii=False, indent=2))


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Batch-create DataFactory TableInput -> TableOutput transforms")
    parser.add_argument("--config", default="config/df_batch_transform.json")
    subparsers = parser.add_subparsers(dest="command", required=True)
    commands = {
        "fetch": fetch_metadata,
        "generate": generate_payloads,
        "dry-run": dry_run,
        "generate-parent-skeleton": generate_parent_skeleton,
        "save-parent-skeleton": save_parent_skeleton,
        "save-children": save_children,
        "generate-parent": generate_parent,
        "save-parent": save_parent,
        "verify": verify,
    }
    existing_incremental_commands = {
        "fetch-existing-children": fetch_existing_children,
        "generate-existing-incremental": generate_existing_incremental,
        "dry-run-existing-incremental": dry_run_existing_incremental,
        "save-existing-incremental": save_existing_incremental,
        "verify-existing-incremental": verify_existing_incremental,
    }
    for name, func in commands.items():
        subparser = subparsers.add_parser(name)
        subparser.set_defaults(func=func)
    for name, func in existing_incremental_commands.items():
        subparser = subparsers.add_parser(name)
        subparser.set_defaults(func=func, existing_incremental=True)
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    if getattr(args, "existing_incremental", False):
        config = load_existing_incremental_config(args.config)
    else:
        config = load_batch_config(args.config)
    args.func(config)
    return 0


if __name__ == "__main__":
    sys.exit(main())
