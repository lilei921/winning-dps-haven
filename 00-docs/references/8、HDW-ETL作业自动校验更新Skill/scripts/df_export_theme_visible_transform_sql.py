#!/usr/bin/env python3
"""Export SQL scripts for frontend-visible DataFactory child transforms by theme.

This helper is read-only. It mirrors the processdesign page:

- parent jobs come from dfDiJob/list with jobType=job
- visible child transforms come from dfDiJob/list with parentId=<parent id>

It intentionally does not parse parent jsonDetail SubTransform nodes to decide
visibility, because that graph can contain hidden/dependency transforms.
"""

from __future__ import annotations

import argparse
from datetime import datetime
import json
from pathlib import Path
from typing import Any

import df_export_transform_sql as single_export
import df_job_client
from df_sql_encoding_guard import validate_sql_text_not_garbled


DEFAULT_THEME = "\u4e13\u79d1\u8d28\u63a7"
DEFAULT_OUT_ROOT = Path(__file__).resolve().parents[1] / "runs"


def request_json(
    session: single_export.AuthSession,
    method: str,
    path: str,
    data: dict[str, Any] | None = None,
) -> Any:
    return single_export.request_json(session, method, path, data)


def list_all_frontend_parent_jobs(
    session: single_export.AuthSession,
    *,
    page_size: int = 15,
) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for page_num in range(1, 1000):
        response = request_json(
            session,
            "POST",
            "/dataIntegration/api/v1/dfDiJob/list",
            {
                "pageNum": page_num,
                "pageSize": page_size,
                "queryParams": {
                    "F_isDel_eq": 0,
                    "F_jobType_eq": "job",
                    "F_parentId_isEmpty": None,
                    "F_jobName_like": "",
                    "ORDER_createTime_desc": "0",
                },
            },
        )
        if not response.get("success", True):
            raise SystemExit(f"parent job list failed: {response}")
        data = response.get("data") or []
        if not data:
            break
        rows.extend(data)
        if len(data) < page_size:
            break
    return rows


def list_frontend_parent_jobs(
    session: single_export.AuthSession,
    *,
    theme_name: str,
    page_size: int = 15,
) -> list[dict[str, Any]]:
    return [
        row
        for row in list_all_frontend_parent_jobs(session, page_size=page_size)
        if row.get("jobThemeName") == theme_name
    ]


def sort_frontend_children(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    def as_int(value: Any) -> int:
        try:
            return int(value or 0)
        except (TypeError, ValueError):
            return 0

    return sorted(rows, key=lambda row: (as_int(row.get("masterId")), as_int(row.get("id"))))


def list_visible_child_jobs(
    session: single_export.AuthSession,
    parent_id: str,
    *,
    job_type: str,
) -> list[dict[str, Any]]:
    response = request_json(
        session,
        "POST",
        "/dataIntegration/api/v1/dfDiJob/list",
        {
            "pageNum": 1,
            "pageSize": 10000,
            "queryParams": {
                "F_isDel_eq": 0,
                "F_jobType_eq": job_type,
                "F_parentId_eq": parent_id,
            },
        },
    )
    if not response.get("success", True):
        raise SystemExit(f"child {job_type} list failed for parent {parent_id}: {response}")
    return sort_frontend_children(response.get("data") or [])


def group_folder_name(parent: dict[str, Any]) -> str:
    group_name = str(parent.get("jobGroupName") or parent.get("jobName") or "未分组")
    return single_export.safe_filename(group_name)


def unique_sql_path(folder: Path, transform_name: str, used: dict[Path, int]) -> Path:
    base = single_export.safe_filename(transform_name)
    candidate = folder / f"{base}.sql"
    count = used.get(candidate, 0)
    if count == 0:
        used[candidate] = 1
        return candidate
    while True:
        count += 1
        candidate = folder / f"{base}_{count}.sql"
        if candidate not in used:
            used[candidate] = 1
            return candidate


def export_visible_theme_sql(
    session: single_export.AuthSession,
    *,
    theme_name: str,
    out_dir: Path,
) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    parents = list_frontend_parent_jobs(session, theme_name=theme_name)
    manifest: dict[str, Any] = {
        "exportedAt": datetime.now().isoformat(timespec="seconds"),
        "themeName": theme_name,
        "visibilityRule": "frontend processdesign tree: dfDiJob/list parent rows + dfDiJob/list child transforms by parentId",
        "outDir": str(out_dir),
        "parentJobCount": len(parents),
        "transformCount": 0,
        "emptyScriptCount": 0,
        "parents": [],
        "transforms": [],
        "skippedVisibleChildJobs": [],
        "skippedVisibleTransforms": [],
    }
    used_paths: dict[Path, int] = {}

    for parent in parents:
        parent_id = str(parent["id"])
        folder = out_dir / group_folder_name(parent)
        folder.mkdir(parents=True, exist_ok=True)

        visible_child_jobs = list_visible_child_jobs(session, parent_id, job_type="job")
        visible_transforms = list_visible_child_jobs(session, parent_id, job_type="transform")
        manifest["skippedVisibleChildJobs"].extend(
            {
                "parentId": parent_id,
                "parentJobName": parent.get("jobName"),
                "childJobId": row.get("id"),
                "childJobName": row.get("jobName"),
                "reason": "frontend child is jobType=job, not a transform script",
            }
            for row in visible_child_jobs
        )
        manifest["parents"].append(
            {
                "id": parent_id,
                "jobName": parent.get("jobName"),
                "jobGroupId": parent.get("jobGroupId"),
                "jobGroupName": parent.get("jobGroupName"),
                "folder": str(folder),
                "visibleTransformCount": len(visible_transforms),
                "visibleChildJobCount": len(visible_child_jobs),
            }
        )

        for order, child in enumerate(visible_transforms, start=1):
            try:
                transform = single_export.get_job(session, str(child["id"]))
                if not isinstance(transform, dict) or not transform.get("jsonDetail"):
                    raise ValueError("dfDiJob/get returned empty data or jsonDetail")
            except Exception as exc:
                manifest["skippedVisibleTransforms"].append(
                    {
                        "parentId": parent_id,
                        "parentJobName": parent.get("jobName"),
                        "jobGroupName": parent.get("jobGroupName"),
                        "orderInFrontendChildList": order,
                        "transformId": str(child["id"]),
                        "transformName": child.get("jobName"),
                        "reason": str(exc),
                    }
                )
                continue
            detail = json.loads(transform["jsonDetail"])
            scripts = single_export.extract_execute_scripts(detail)
            script_text = single_export.normalize_sql_newlines(single_export.script_text_for_file(scripts))
            validate_sql_text_not_garbled(
                script_text,
                context=f"export visible transform {child.get('jobName') or child['id']}",
            )
            sql_path = unique_sql_path(folder, str(child.get("jobName") or child["id"]), used_paths)
            single_export.write_sql_text(sql_path, script_text)
            row = {
                "parentId": parent_id,
                "parentJobName": parent.get("jobName"),
                "jobGroupName": parent.get("jobGroupName"),
                "orderInFrontendChildList": order,
                "transformId": str(child["id"]),
                "transformName": child.get("jobName"),
                "actualJobName": transform.get("jobName"),
                "executeScriptCount": len(scripts),
                "scriptPaths": [item["scriptPath"] for item in scripts],
                "file": str(sql_path),
                "bytes": len(script_text.encode("utf-8")),
                "chars": len(script_text),
                "empty": len(script_text) == 0,
            }
            manifest["transforms"].append(row)
            manifest["transformCount"] += 1
            if row["empty"]:
                manifest["emptyScriptCount"] += 1

    (out_dir / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    return manifest


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Export frontend-visible DataFactory transform SQL files by theme")
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--theme-name", default=DEFAULT_THEME)
    parser.add_argument("--out-dir")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    session = single_export.build_login_session(args)
    stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    default_dir = DEFAULT_OUT_ROOT / f"{single_export.safe_filename(args.theme_name)}_visible_transform_sql_export_{stamp}"
    out_dir = Path(args.out_dir) if args.out_dir else default_dir
    manifest = export_visible_theme_sql(session, theme_name=args.theme_name, out_dir=out_dir)
    print(
        json.dumps(
            {
                "outDir": manifest["outDir"],
                "themeName": manifest["themeName"],
                "parentJobCount": manifest["parentJobCount"],
                "transformCount": manifest["transformCount"],
                "emptyScriptCount": manifest["emptyScriptCount"],
                "skippedVisibleChildJobCount": len(manifest["skippedVisibleChildJobs"]),
                "skippedVisibleTransformCount": len(manifest.get("skippedVisibleTransforms", [])),
                "manifest": str(out_dir / "manifest.json"),
            },
            ensure_ascii=False,
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
