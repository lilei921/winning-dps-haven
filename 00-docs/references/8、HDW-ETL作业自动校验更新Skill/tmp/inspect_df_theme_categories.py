import argparse
import json
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_export_transform_sql as df  # noqa: E402


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def fetch_all_parent_jobs(session: df.AuthSession) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for page_num in range(1, 1000):
        response = df.request_json(
            session,
            "POST",
            "/dataIntegration/api/v1/dfDiJob/list",
            {
                "pageNum": page_num,
                "pageSize": 200,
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
            raise SystemExit(f"job list failed: {response}")
        data = response.get("data") or []
        rows.extend(data)
        if len(data) < 200:
            break
    return rows


def flatten_tree(tree: dict[str, Any]) -> list[dict[str, Any]]:
    result: list[dict[str, Any]] = []
    for theme in tree.get("data") or []:
        theme_id = theme.get("id")
        theme_name = theme.get("themeName") or theme.get("name")
        for group in theme.get("dfDiJobGroupList") or []:
            result.append(
                {
                    "themeId": str(theme_id) if theme_id is not None else None,
                    "themeName": theme_name,
                    "jobGroupId": str(group.get("id")) if group.get("id") is not None else None,
                    "jobGroupName": group.get("jobGroupName") or group.get("name"),
                    "raw": group,
                }
            )
    return result


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True)
    parser.add_argument("--base-url")
    parser.add_argument("--out-dir", required=True)
    args = parser.parse_args()
    session = df.build_login_session(args)
    out_dir = Path(args.out_dir)
    tree = df.request_json(session, "POST", "/dataIntegration/api/v1/dfDiJobGroupTheme/tree", {})
    jobs = fetch_all_parent_jobs(session)
    groups = flatten_tree(tree)
    job_summary = [
        {
            "id": str(row.get("id")),
            "jobName": row.get("jobName"),
            "jobThemeName": row.get("jobThemeName"),
            "jobGroupId": str(row.get("jobGroupId")) if row.get("jobGroupId") is not None else None,
            "jobGroupName": row.get("jobGroupName"),
            "parentId": row.get("parentId"),
            "jobType": row.get("jobType"),
        }
        for row in jobs
    ]
    write_json(out_dir / "tree_raw.json", tree)
    write_json(out_dir / "groups.json", groups)
    write_json(out_dir / "parent_jobs.json", job_summary)
    print(
        json.dumps(
            {
                "outDir": str(out_dir),
                "themeCount": len(tree.get("data") or []),
                "groupCount": len(groups),
                "parentJobCount": len(job_summary),
                "themes": [
                    {
                        "id": str(theme.get("id")),
                        "name": theme.get("themeName") or theme.get("name"),
                        "groupCount": len(theme.get("dfDiJobGroupList") or []),
                    }
                    for theme in tree.get("data") or []
                ],
            },
            ensure_ascii=False,
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
