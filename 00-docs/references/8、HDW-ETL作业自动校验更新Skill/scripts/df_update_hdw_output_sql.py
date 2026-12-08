#!/usr/bin/env python3
"""Prepare and optionally update DF ExecuteScript SQL from HDW generator output."""

from __future__ import annotations

import argparse
from datetime import datetime
import json
from pathlib import Path
from typing import Any

import df_export_transform_sql
import df_job_client
import df_update_transform_sql


DEFAULT_RUNS_DIR = Path(__file__).resolve().parents[1] / "runs"


def read_sql_text(path: Path) -> str:
    raw = path.read_bytes()
    try:
        text = raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        text = raw.decode("gb18030")
    return df_export_transform_sql.normalize_sql_newlines(text)


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def safe_stamp(value: str | None) -> str:
    return value or datetime.now().strftime("%Y%m%d_%H%M%S")


def collect_generated_sql(output_dir: Path, recursive: bool) -> dict[str, Path]:
    pattern = "**/*.sql" if recursive else "*.sql"
    files: dict[str, Path] = {}
    for path in sorted(output_dir.glob(pattern)):
        if path.name.lower() == "manifest.json":
            continue
        files[path.stem.upper()] = path
    return files


def candidate_stems(name: str, strip_suffixes: list[str]) -> list[str]:
    stems = [name]
    for suffix in strip_suffixes:
        if suffix and name.endswith(suffix):
            stems.append(name[: -len(suffix)])
    return list(dict.fromkeys(stem.upper() for stem in stems if stem))


def prepare_source_dir(
    *,
    session: df_export_transform_sql.AuthSession,
    output_dir: Path,
    runs_dir: Path,
    job_id: str | None,
    job_name: str | None,
    source_dir: Path | None,
    stamp: str | None,
    strip_suffixes: list[str],
    transform_names: list[str] | None,
    recursive: bool,
) -> dict[str, Any]:
    parent = df_export_transform_sql.resolve_parent_job(session, job_id=job_id, job_name=job_name)
    stamp_value = safe_stamp(stamp)
    export_dir = runs_dir / f"{df_export_transform_sql.safe_filename(parent['jobName'])}_sql_export_{stamp_value}"
    exported = df_export_transform_sql.export_transform_sql(session, parent, export_dir)
    manifest = json.loads((Path(exported["outDir"]) / "manifest.json").read_text(encoding="utf-8-sig"))

    requested = set(transform_names or [])
    if requested:
        manifest["transforms"] = [item for item in manifest.get("transforms", []) if item.get("transformName") in requested]
        found = {item.get("transformName") for item in manifest.get("transforms", [])}
        missing_requested = sorted(requested - found)
        if missing_requested:
            raise SystemExit(f"transform name not found in DF manifest: {', '.join(missing_requested)}")

    prepared_dir = source_dir or runs_dir / f"{df_export_transform_sql.safe_filename(parent['jobName'])}_hdw_sql_source_{stamp_value}"
    prepared_dir.mkdir(parents=True, exist_ok=True)
    write_json(prepared_dir / "manifest.json", manifest)

    generated = collect_generated_sql(output_dir, recursive)
    copied = []
    missing = []
    for item in manifest.get("transforms", []):
        transform_name = str(item["transformName"])
        names = [transform_name]
        if item.get("actualJobName"):
            names.append(str(item["actualJobName"]))

        matched_path = None
        tried: list[str] = []
        for name in names:
            for stem in candidate_stems(name, strip_suffixes):
                tried.append(stem)
                if stem in generated:
                    matched_path = generated[stem]
                    break
            if matched_path:
                break

        if not matched_path:
            missing.append({"transformName": transform_name, "tried": sorted(set(tried))})
            continue

        target_path = prepared_dir / f"{transform_name}.sql"
        df_export_transform_sql.write_sql_text(target_path, read_sql_text(matched_path))
        copied.append(
            {
                "transformName": transform_name,
                "transformId": str(item["transformId"]),
                "sourceSql": str(matched_path),
                "preparedSql": str(target_path),
                "chars": len(read_sql_text(matched_path)),
            }
        )

    if missing:
        write_json(prepared_dir / "missing_sql.json", missing)
        raise SystemExit(f"missing generated SQL for {len(missing)} transform(s): {prepared_dir / 'missing_sql.json'}")

    summary = {
        "preparedAt": datetime.now().isoformat(timespec="seconds"),
        "parent": manifest.get("parent"),
        "outputDir": str(output_dir),
        "sourceDir": str(prepared_dir),
        "manifest": str(prepared_dir / "manifest.json"),
        "copied": copied,
    }
    write_json(prepared_dir / "prepare_result.json", summary)
    return summary


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Map HDW generator output SQL to DF transform SQL files, then dry-run or execute an update"
    )
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--output-dir", required=True, help="HDW generator output directory containing <target_table>.sql")
    parser.add_argument("--job-id", help="parent DF job id")
    parser.add_argument("--job-name", help="parent DF job name")
    parser.add_argument("--runs-dir", default=str(DEFAULT_RUNS_DIR))
    parser.add_argument("--source-dir", help="prepared source-dir to create; defaults to runs/<job>_hdw_sql_source_<stamp>")
    parser.add_argument("--strip-suffix", action="append", default=["_60"], help="DF transform suffix to strip when matching")
    parser.add_argument("--transform-name", action="append", dest="transform_names", help="only update selected transform")
    parser.add_argument("--recursive", action="store_true", help="search output-dir recursively for SQL files")
    parser.add_argument("--stamp", help="timestamp suffix for export/source/update directories")
    parser.add_argument("--execute", action="store_true", help="save to DF after backup and plan; without it only dry-runs")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    if not args.job_id and not args.job_name:
        raise SystemExit("one of --job-id or --job-name is required")

    session = df_export_transform_sql.build_login_session(args)
    runs_dir = Path(args.runs_dir)
    source_dir = Path(args.source_dir) if args.source_dir else None
    prepared = prepare_source_dir(
        session=session,
        output_dir=Path(args.output_dir),
        runs_dir=runs_dir,
        job_id=args.job_id,
        job_name=args.job_name,
        source_dir=source_dir,
        stamp=args.stamp,
        strip_suffixes=args.strip_suffix,
        transform_names=args.transform_names,
        recursive=args.recursive,
    )

    plan = df_update_transform_sql.create_update_plan(
        session,
        source_dir=Path(prepared["sourceDir"]),
        runs_dir=runs_dir,
        job_id=args.job_id,
        job_name=args.job_name,
        transform_names=args.transform_names,
        stamp=args.stamp,
    )

    output = {
        "dryRun": not args.execute,
        "parentJobName": plan["parent"]["jobName"],
        "preparedSourceDir": prepared["sourceDir"],
        "copied": len(prepared["copied"]),
        "backupDir": plan["backupDir"],
        "updateDir": plan["updateDir"],
        "planned": len(plan["planned"]),
        "changed": sum(1 for row in plan["planned"] if row["changed"]),
        "unchanged": sum(1 for row in plan["planned"] if not row["changed"]),
        "emptyScripts": [row["transformName"] for row in plan["planned"] if row["newEmpty"]],
        "skipped": plan["skipped"],
        "planFile": str(Path(plan["updateDir"]) / "update_plan.json"),
    }
    if args.execute:
        save_result = df_update_transform_sql.execute_update_plan(session, plan)
        verify_result = df_update_transform_sql.verify_update_plan(session, plan)
        output.update(
            {
                "saved": len(save_result["saved"]),
                "verified": len(verify_result["verified"]),
                "saveResult": str(Path(plan["updateDir"]) / "save_result.json"),
                "verifyResult": str(Path(plan["updateDir"]) / "verify_result.json"),
            }
        )

    print(json.dumps(output, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
