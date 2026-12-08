#!/usr/bin/env python3
"""Export visible DF transforms with a name suffix into one folder per theme."""

from __future__ import annotations

import argparse
from collections import defaultdict
from datetime import datetime
import json
from pathlib import Path
from typing import Any

import df_export_theme_visible_transform_sql as theme_export
import df_export_transform_sql as single_export
import df_job_client
from df_sql_encoding_guard import validate_sql_text_not_garbled


DEFAULT_OUT_ROOT = Path(__file__).resolve().parents[1] / "runs"


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8", newline="\n")


def list_theme_tree(session: single_export.AuthSession) -> list[dict[str, Any]]:
    response = single_export.request_json(
        session,
        "POST",
        "/dataIntegration/api/v1/dfDiJobGroupTheme/tree",
        {},
    )
    if not response.get("success", True):
        raise SystemExit(f"theme tree failed: {response}")
    return list(response.get("data") or [])


def theme_catalog(tree: list[dict[str, Any]]) -> tuple[list[dict[str, str]], dict[str, str]]:
    themes: list[dict[str, str]] = []
    group_to_theme: dict[str, str] = {}
    seen_theme_names: set[str] = set()
    for row in tree:
        name = str(row.get("themeName") or row.get("name") or "未分类")
        theme_id = str(row.get("id") or "")
        if name not in seen_theme_names:
            themes.append({"themeId": theme_id, "themeName": name})
            seen_theme_names.add(name)
        for group in row.get("dfDiJobGroupList") or []:
            if group.get("id") is not None:
                group_to_theme[str(group["id"])] = name
    return themes, group_to_theme


def parent_theme_name(parent: dict[str, Any], group_to_theme: dict[str, str]) -> str:
    return str(parent.get("jobThemeName") or group_to_theme.get(str(parent.get("jobGroupId"))) or "未分类")


def collect_matching_transforms(
    session: single_export.AuthSession,
    parents: list[dict[str, Any]],
    *,
    suffix: str,
    group_to_theme: dict[str, str],
) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for parent in parents:
        parent_id = str(parent["id"])
        theme_name = parent_theme_name(parent, group_to_theme)
        children = theme_export.list_visible_child_jobs(session, parent_id, job_type="transform")
        for child in children:
            child_name = str(child.get("jobName") or "")
            if not child_name.endswith(suffix):
                continue
            rows.append(
                {
                    "themeName": theme_name,
                    "parentId": parent_id,
                    "parentJobName": parent.get("jobName"),
                    "jobGroupId": parent.get("jobGroupId"),
                    "jobGroupName": parent.get("jobGroupName"),
                    "transformId": str(child["id"]),
                    "transformName": child_name,
                }
            )
    return rows


def duplicate_output_names(
    rows: list[dict[str, Any]],
    *,
    include_parent: bool = False,
) -> list[dict[str, Any]]:
    grouped: dict[tuple[str, ...], list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        key = [str(row["themeName"])]
        if include_parent:
            key.append(str(row.get("parentJobName") or row["parentId"]))
        key.append(str(row["transformName"]))
        grouped[tuple(key)].append(row)
    conflicts = []
    for key, items in grouped.items():
        ids = sorted({str(item["transformId"]) for item in items})
        if len(ids) > 1:
            conflicts.append(
                {
                    "themeName": key[0],
                    "parentJobName": key[1] if include_parent else None,
                    "transformName": key[-1],
                    "transformIds": ids,
                    "parents": sorted({str(item.get("parentJobName") or "") for item in items}),
                }
            )
    return conflicts


def export_all_themes_suffix_sql(
    session: single_export.AuthSession,
    *,
    out_dir: Path,
    suffix: str,
    layout: str,
) -> dict[str, Any]:
    tree = list_theme_tree(session)
    themes, group_to_theme = theme_catalog(tree)
    parents = theme_export.list_all_frontend_parent_jobs(session)
    matches = collect_matching_transforms(
        session,
        parents,
        suffix=suffix,
        group_to_theme=group_to_theme,
    )
    flat_conflicts = duplicate_output_names(matches)
    conflicts = duplicate_output_names(matches, include_parent=layout == "parent-subdir")
    out_dir.mkdir(parents=True, exist_ok=True)
    for theme in themes:
        (out_dir / single_export.safe_filename(theme["themeName"])).mkdir(parents=True, exist_ok=True)
    if any(row["themeName"] == "未分类" for row in matches):
        (out_dir / "未分类").mkdir(parents=True, exist_ok=True)

    manifest: dict[str, Any] = {
        "exportedAt": datetime.now().isoformat(timespec="seconds"),
        "outDir": str(out_dir),
        "suffix": suffix,
        "directoryLayout": (
            "<themeName>/<parentJobName>/<transformName>.sql"
            if layout == "parent-subdir"
            else "<themeName>/<transformName>.sql"
        ),
        "themeCount": len(themes),
        "parentJobCount": len(parents),
        "matchedTransformCount": len(matches),
        "themes": [],
        "transforms": [],
        "conflicts": conflicts,
        "flatLayoutConflicts": flat_conflicts,
        "skipped": [],
    }
    if conflicts:
        write_json(out_dir / "manifest.json", manifest)
        raise SystemExit(f"duplicate transform names would overwrite files: {out_dir / 'manifest.json'}")

    seen_ids: set[str] = set()
    theme_counts: dict[str, int] = defaultdict(int)
    for row in matches:
        transform_id = str(row["transformId"])
        if transform_id in seen_ids:
            continue
        seen_ids.add(transform_id)
        try:
            transform = single_export.get_job(session, transform_id)
            actual_name = str(transform.get("jobName") or row["transformName"])
            if not actual_name.endswith(suffix):
                raise ValueError(f"actual transform name does not end with {suffix}: {actual_name}")
            detail = json.loads(transform["jsonDetail"])
            scripts = single_export.extract_execute_scripts(detail)
            script_text = single_export.normalize_sql_newlines(single_export.script_text_for_file(scripts))
            validate_sql_text_not_garbled(script_text, context=f"export transform {actual_name}")
            theme_dir = out_dir / single_export.safe_filename(str(row["themeName"]))
            target_dir = theme_dir
            if layout == "parent-subdir":
                target_dir = theme_dir / single_export.safe_filename(str(row.get("parentJobName") or row["parentId"]))
            sql_path = target_dir / f"{single_export.safe_filename(actual_name)}.sql"
            sql_path.parent.mkdir(parents=True, exist_ok=True)
            single_export.write_sql_text(sql_path, script_text)
        except Exception as exc:  # noqa: BLE001 - retain a complete export report.
            manifest["skipped"].append({**row, "reason": str(exc)})
            continue
        theme_counts[str(row["themeName"])] += 1
        manifest["transforms"].append(
            {
                **row,
                "actualJobName": actual_name,
                "executeScriptCount": len(scripts),
                "file": str(sql_path),
                "chars": len(script_text),
                "bytes": len(script_text.encode("utf-8")),
                "empty": len(script_text) == 0,
            }
        )

    manifest["themes"] = [
        {
            **theme,
            "folder": str(out_dir / single_export.safe_filename(theme["themeName"])),
            "exportedTransformCount": theme_counts.get(theme["themeName"], 0),
        }
        for theme in themes
    ]
    manifest["exportedTransformCount"] = len(manifest["transforms"])
    manifest["emptyScriptCount"] = sum(1 for row in manifest["transforms"] if row["empty"])
    write_json(out_dir / "manifest.json", manifest)
    return manifest


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Export suffix-matched DF transforms into one folder per theme")
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--suffix", default="_60")
    parser.add_argument("--layout", choices=("flat", "parent-subdir"), default="flat")
    parser.add_argument("--out-dir")
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    session = single_export.build_login_session(args)
    stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    out_dir = Path(args.out_dir) if args.out_dir else DEFAULT_OUT_ROOT / f"df_all_themes{args.suffix}_sql_export_{stamp}"
    manifest = export_all_themes_suffix_sql(session, out_dir=out_dir, suffix=args.suffix, layout=args.layout)
    print(
        json.dumps(
            {
                "outDir": manifest["outDir"],
                "suffix": manifest["suffix"],
                "themeCount": manifest["themeCount"],
                "parentJobCount": manifest["parentJobCount"],
                "matchedTransforms": manifest["matchedTransformCount"],
                "exportedTransforms": manifest["exportedTransformCount"],
                "emptyScripts": manifest["emptyScriptCount"],
                "skipped": len(manifest["skipped"]),
                "manifest": str(out_dir / "manifest.json"),
            },
            ensure_ascii=False,
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
