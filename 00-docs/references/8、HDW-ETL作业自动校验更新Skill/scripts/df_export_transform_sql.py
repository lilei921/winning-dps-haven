#!/usr/bin/env python3
"""Export ExecuteScript SQL from a DataFactory parent job.

This helper is read-only: it only uses dfDiJob list/get APIs and writes local
files. It never calls DataFactory save endpoints.
"""

from __future__ import annotations

import argparse
from dataclasses import dataclass
from datetime import datetime
import json
import os
from pathlib import Path
import re
from typing import Any

import df_job_client
from df_sql_encoding_guard import validate_sql_text_not_garbled


DEFAULT_OUT_ROOT = Path(__file__).resolve().parents[1] / "runs"
INVALID_FILENAME_CHARS = re.compile(r'[<>:"/\\|?*\x00-\x1f]')
DOLLAR_QUOTE = re.compile(r"\$(?:[A-Za-z_][A-Za-z0-9_]*)?\$")


@dataclass(frozen=True)
class AuthSession:
    base_url: str
    headers: dict[str, str]


def safe_filename(value: str) -> str:
    name = INVALID_FILENAME_CHARS.sub("_", value).strip().rstrip(".")
    return name or "unnamed"


def normalize_sql_newlines(value: str) -> str:
    """Normalize standard and accidentally duplicated Windows line endings."""
    return re.sub(r"\r+\n", "\n", value).replace("\r", "\n")


def write_sql_text(path: Path, value: str) -> str:
    normalized = normalize_sql_newlines(value)
    path.write_text(normalized, encoding="utf-8", newline="\n")
    return normalized


def _scan_sql_line(
    line: str,
    state: str,
    dollar_tag: str | None,
    block_depth: int,
    pending_statement_end: bool = False,
) -> tuple[str, str | None, int, bool, int, int]:
    index = 0
    semicolon_count = 0
    embedded_statement_count = 0
    while index < len(line):
        if state == "single":
            if line[index] == "\\" and index + 1 < len(line):
                index += 2
            elif line.startswith("''", index):
                index += 2
            elif line[index] == "'":
                state = "normal"
                index += 1
            else:
                index += 1
        elif state == "double":
            if line.startswith('""', index):
                index += 2
            elif line[index] == '"':
                state = "normal"
                index += 1
            else:
                index += 1
        elif state == "block_comment":
            if line.startswith("/*", index):
                block_depth += 1
                index += 2
            elif line.startswith("*/", index):
                block_depth -= 1
                index += 2
                if block_depth == 0:
                    state = "normal"
            else:
                index += 1
        elif state == "dollar":
            assert dollar_tag is not None
            if line.startswith(dollar_tag, index):
                index += len(dollar_tag)
                dollar_tag = None
                state = "normal"
            else:
                index += 1
        else:
            if line.startswith("--", index):
                break
            if line.startswith("/*", index):
                state = "block_comment"
                block_depth = 1
                index += 2
                continue
            if line[index].isspace():
                index += 1
                continue
            if line[index] == ";":
                pending_statement_end = True
                semicolon_count += 1
                index += 1
                continue
            if line[index] == "'":
                if pending_statement_end:
                    embedded_statement_count += 1
                pending_statement_end = False
                state = "single"
                index += 1
                continue
            if line[index] == '"':
                if pending_statement_end:
                    embedded_statement_count += 1
                pending_statement_end = False
                state = "double"
                index += 1
                continue
            match = DOLLAR_QUOTE.match(line, index)
            if match:
                if pending_statement_end:
                    embedded_statement_count += 1
                pending_statement_end = False
                dollar_tag = match.group(0)
                state = "dollar"
                index = match.end()
                continue
            if pending_statement_end:
                embedded_statement_count += 1
            pending_statement_end = False
            index += 1
    return state, dollar_tag, block_depth, pending_statement_end, semicolon_count, embedded_statement_count


def remove_blank_lines_outside_sql_literals(value: str) -> tuple[str, dict[str, Any]]:
    """Remove blank-only lines while preserving blanks inside SQL literals/comments."""
    normalized = normalize_sql_newlines(value)
    had_terminal_newline = normalized.endswith("\n")
    lines = normalized.split("\n")
    if had_terminal_newline:
        lines.pop()

    kept: list[str] = []
    removed = 0
    protected = 0
    state = "normal"
    dollar_tag: str | None = None
    block_depth = 0
    for line in lines:
        if not line.strip():
            if state == "normal":
                removed += 1
                continue
            protected += 1
            kept.append(line)
            continue
        kept.append(line)
        state, dollar_tag, block_depth, _, _, _ = _scan_sql_line(line, state, dollar_tag, block_depth)

    cleaned = "\n".join(kept)
    if had_terminal_newline and cleaned:
        cleaned += "\n"
    return cleaned, {
        "removedBlankLines": removed,
        "protectedBlankLines": protected,
        "originalLineCount": len(lines),
        "cleanedLineCount": len(kept),
        "finalLexicalState": state,
    }


def format_sql_statement_spacing(value: str) -> tuple[str, dict[str, Any]]:
    """Keep exactly one external blank line after each line-ending SQL semicolon."""
    compact, compact_stats = remove_blank_lines_outside_sql_literals(value)
    had_terminal_newline = compact.endswith("\n")
    lines = compact.split("\n")
    if had_terminal_newline:
        lines.pop()

    formatted_lines: list[str] = []
    state = "normal"
    dollar_tag: str | None = None
    block_depth = 0
    pending_statement_end = False
    semicolon_count = 0
    embedded_statement_count = 0
    inserted_blank_lines = 0
    for line in lines:
        formatted_lines.append(line)
        (
            state,
            dollar_tag,
            block_depth,
            pending_statement_end,
            line_semicolons,
            line_embedded,
        ) = _scan_sql_line(line, state, dollar_tag, block_depth, pending_statement_end)
        semicolon_count += line_semicolons
        embedded_statement_count += line_embedded
        if pending_statement_end and state == "normal":
            formatted_lines.append("")
            inserted_blank_lines += 1
            pending_statement_end = False

    formatted = "\n".join(formatted_lines)
    if formatted_lines and (had_terminal_newline or formatted_lines[-1] == ""):
        formatted += "\n"
    return formatted, {
        **compact_stats,
        "insertedBlankLines": inserted_blank_lines,
        "statementSemicolonCount": semicolon_count,
        "embeddedStatementCount": embedded_statement_count,
        "finalLexicalState": state,
        "formattedLineCount": len(formatted_lines),
    }


def build_login_session(args: argparse.Namespace) -> AuthSession:
    config = df_job_client.load_login_config(args.config, required=True)
    settings = df_job_client.resolve_login_settings(args, config)
    if settings["encrypted_password"]:
        password = settings["encrypted_password"]
        password_is_encrypted = True
    elif settings["password_env"]:
        password = os.environ.get(settings["password_env"])
        if password is None:
            raise SystemExit(f"environment variable {settings['password_env']} is not set")
        password_is_encrypted = False
    elif settings["password"]:
        password = settings["password"]
        password_is_encrypted = False
    else:
        raise SystemExit("password missing in login config; use password or password_env")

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
    return AuthSession(settings["base_url"].rstrip("/"), headers)


def request_json(session: AuthSession, method: str, path: str, data: dict[str, Any] | None = None) -> Any:
    return df_job_client.request_json(
        method,
        session.base_url + path,
        headers=session.headers,
        data=data,
        timeout=90,
    )


def get_job(session: AuthSession, job_id: str) -> dict[str, Any]:
    response = request_json(session, "GET", f"/dataIntegration/api/v1/dfDiJob/get/{job_id}")
    if not response.get("success"):
        raise SystemExit(f"job fetch failed: {job_id}: {response}")
    return response["data"]


def resolve_parent_job(session: AuthSession, *, job_id: str | None, job_name: str | None) -> dict[str, Any]:
    if job_id:
        parent = get_job(session, job_id)
        if job_name and parent.get("jobName") != job_name:
            raise SystemExit(f"job name mismatch: expected {job_name}, got {parent.get('jobName')}")
        if parent.get("jobType") != "job":
            raise SystemExit(f"target is not a parent job: {parent.get('id')} {parent.get('jobType')}")
        return parent
    if not job_name:
        raise SystemExit("either --job-id or --job-name is required")
    response = request_json(
        session,
        "POST",
        "/dataIntegration/api/v1/dfDiJob/list",
        {
            "pageNum": 1,
            "pageSize": 100,
            "queryParams": {
                "F_isDel_eq": 0,
                "F_jobName_like": job_name,
                "ORDER_createTime_desc": "0",
            },
        },
    )
    rows = [
        row
        for row in response.get("data") or []
        if row.get("jobName") == job_name and row.get("jobType") == "job"
    ]
    if not rows:
        raise SystemExit(f"parent job not found: {job_name}")
    if len(rows) > 1:
        raise SystemExit(f"multiple parent jobs found with exact name: {job_name}")
    return get_job(session, str(rows[0]["id"]))


def extract_subtransforms(parent_detail: dict[str, Any]) -> list[dict[str, str]]:
    children: list[dict[str, str]] = []
    for index, step in enumerate(parent_detail.get("steps", []), start=1):
        data = step.get("data") or {}
        if data.get("type") != "SubTransform" or not data.get("jobId"):
            continue
        name = data.get("jobName") or data.get("name") or step.get("label") or f"transform_{index}"
        children.append(
            {
                "order": str(index),
                "jobId": str(data["jobId"]),
                "name": str(name),
            }
        )
    return children


def extract_execute_scripts(transform_detail: dict[str, Any]) -> list[dict[str, Any]]:
    scripts: list[dict[str, Any]] = []
    for index, step in enumerate(transform_detail.get("steps", [])):
        data = step.get("data") or {}
        if data.get("type") != "ExecuteScript":
            continue
        scripts.append(
            {
                "stepIndex": index,
                "stepName": data.get("name") or step.get("label"),
                "stepType": data.get("type"),
                "scriptPath": f"jsonDetail.steps[{index}].data.script",
                "script": data.get("script") or "",
            }
        )
    return scripts


def script_text_for_file(scripts: list[dict[str, Any]]) -> str:
    if not scripts:
        return ""
    if len(scripts) == 1:
        return str(scripts[0]["script"])
    parts = []
    for item in scripts:
        parts.append(f"-- ===== ExecuteScript: {item.get('stepName') or item['stepIndex']} =====")
        parts.append(str(item["script"]))
    return "\n\n".join(parts)


def export_transform_sql(
    session: AuthSession,
    parent: dict[str, Any],
    out_dir: Path,
    *,
    validate_encoding: bool = True,
) -> dict[str, Any]:
    parent_detail = json.loads(parent["jsonDetail"])
    children = extract_subtransforms(parent_detail)
    out_dir.mkdir(parents=True, exist_ok=True)
    manifest = {
        "exportedAt": datetime.now().isoformat(timespec="seconds"),
        "parent": {
            "id": parent.get("id"),
            "jobName": parent.get("jobName"),
            "jobType": parent.get("jobType"),
            "jobGroupId": parent.get("jobGroupId"),
        },
        "outDir": str(out_dir),
        "transforms": [],
        "skipped": [],
        "encodingWarnings": [],
    }
    used_names: dict[str, int] = {}
    for child in children:
        try:
            transform = get_job(session, child["jobId"])
        except SystemExit as exc:
            manifest["skipped"].append(
                {
                    "order": int(child["order"]),
                    "transformName": child["name"],
                    "transformId": child["jobId"],
                    "reason": str(exc),
                }
            )
            continue
        if not isinstance(transform, dict) or not transform.get("jsonDetail"):
            manifest["skipped"].append(
                {
                    "order": int(child["order"]),
                    "transformName": child["name"],
                    "transformId": child["jobId"],
                    "reason": "dfDiJob/get returned empty data or jsonDetail",
                }
            )
            continue
        detail = json.loads(transform["jsonDetail"])
        scripts = extract_execute_scripts(detail)
        script_text = normalize_sql_newlines(script_text_for_file(scripts))
        if validate_encoding:
            validate_sql_text_not_garbled(script_text, context=f"export transform {child['name']}")
        else:
            try:
                validate_sql_text_not_garbled(script_text, context=f"export transform {child['name']}")
            except Exception as exc:  # noqa: BLE001 - preserve backup even when old DF script is garbled.
                manifest["encodingWarnings"].append(
                    {
                        "transformName": child["name"],
                        "transformId": child["jobId"],
                        "warning": str(exc),
                    }
                )
        base_name = safe_filename(child["name"])
        count = used_names.get(base_name, 0) + 1
        used_names[base_name] = count
        file_stem = base_name if count == 1 else f"{base_name}_{count}"
        sql_path = out_dir / f"{file_stem}.sql"
        write_sql_text(sql_path, script_text)
        manifest["transforms"].append(
            {
                "order": int(child["order"]),
                "transformName": child["name"],
                "transformId": child["jobId"],
                "actualJobName": transform.get("jobName"),
                "executeScriptCount": len(scripts),
                "scriptPaths": [item["scriptPath"] for item in scripts],
                "file": str(sql_path),
                "bytes": len(script_text.encode("utf-8")),
                "chars": len(script_text),
                "empty": len(script_text) == 0,
            }
        )
    manifest_path = out_dir / "manifest.json"
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    return manifest


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Export DataFactory SubTransform ExecuteScript SQL files")
    parser.add_argument("--config", default=str(df_job_client.DEFAULT_CONFIG_PATH))
    parser.add_argument("--base-url")
    parser.add_argument("--user-id", "--username", dest="user_id")
    parser.add_argument("--org-id")
    parser.add_argument("--password-env")
    parser.add_argument("--encrypted-password")
    parser.add_argument("--tokey")
    parser.add_argument("--locale")
    parser.add_argument("--job-id", help="parent job id; safest when terminal encoding may affect Chinese names")
    parser.add_argument("--job-name", help="exact parent job name")
    parser.add_argument("--out-dir", help="output directory; defaults to runs/<parent-job-name>_sql_export")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    session = build_login_session(args)
    parent = resolve_parent_job(session, job_id=args.job_id, job_name=args.job_name)
    out_dir = Path(args.out_dir) if args.out_dir else DEFAULT_OUT_ROOT / f"{safe_filename(parent['jobName'])}_sql_export"
    manifest = export_transform_sql(session, parent, out_dir)
    print(
        json.dumps(
            {
                "outDir": manifest["outDir"],
                "parentJobName": manifest["parent"]["jobName"],
                "transformCount": len(manifest["transforms"]),
                "emptyScripts": [row["transformName"] for row in manifest["transforms"] if row["empty"]],
                "manifest": str(Path(manifest["outDir"]) / "manifest.json"),
            },
            ensure_ascii=False,
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
