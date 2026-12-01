#!/usr/bin/env python
# -*- coding: utf-8 -*-

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path


if sys.stdout.encoding != "utf-8":
    sys.stdout.reconfigure(encoding="utf-8")


SKILLS_ROOT = Path(r"C:\Users\shiyi\.codex\skills")


def resolve_skill_file(*relative_parts: str, skill_name: str | None = None, skill_glob: str | None = None) -> Path:
    if skill_name:
        skill_dir = SKILLS_ROOT / skill_name
        candidate = skill_dir.joinpath(*relative_parts)
        if candidate.exists():
            return candidate
    if skill_glob:
        for skill_dir in sorted(SKILLS_ROOT.glob(skill_glob)):
            candidate = skill_dir.joinpath(*relative_parts)
            if candidate.exists():
                return candidate
    raise RuntimeError(
        f"could not resolve skill file for skill_name={skill_name!r}, skill_glob={skill_glob!r}, parts={relative_parts!r}"
    )


PIPELINE_ROOT = SKILLS_ROOT / "data-platform-pipeline"
FILE_TO_MD = resolve_skill_file("file_to_md.py", skill_name="file-to-md")
DF_RUNNER = resolve_skill_file("scripts", "new_page_job_runner.py", skill_glob="DF*Skill")
SQL_MAPPING = resolve_skill_file("sql_mapping_universal.py", skill_name="sql-mapping")
REQUIREMENT_BUNDLE = PIPELINE_ROOT / "scripts" / "requirement_bundle.js"


def run_command(command):
    return subprocess.run(
        command,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        check=False,
    )


def parse_json_output(text):
    text = (text or "").strip()
    if not text:
        return None
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        start = text.find("{")
        end = text.rfind("}")
        if start != -1 and end != -1 and end > start:
            return json.loads(text[start : end + 1])
    return None


def load_json(file_path: Path):
    return json.loads(file_path.read_text(encoding="utf-8"))


def read_text_auto(file_path: Path) -> str:
    raw = file_path.read_bytes()
    if raw.startswith(b"\xff\xfe") or raw.startswith(b"\xfe\xff"):
        return raw.decode("utf-16")
    if raw.startswith(b"\xef\xbb\xbf"):
        return raw.decode("utf-8-sig")
    for encoding in ("utf-8", "gb18030", "utf-16"):
        try:
            return raw.decode(encoding)
        except UnicodeDecodeError:
            continue
    return raw.decode("utf-8", errors="replace")


def ensure_existing_file(file_path: str | None, label: str) -> Path | None:
    if not file_path:
        return None
    path = Path(file_path)
    if not path.exists():
        raise RuntimeError(f"{label} not found: {path}")
    return path


def apply_config_overrides(args, parser):
    if not getattr(args, "config", None):
        return args

    config_data = load_json(Path(args.config))
    valid_keys = {action.dest for action in parser._actions if action.dest != "help"}
    for key, value in config_data.items():
        if key not in valid_keys:
            continue
        current = getattr(args, key, None)
        if key == "target_tables":
            if not current and value:
                setattr(args, key, value)
            continue
        if current in (None, False):
            setattr(args, key, value)
    return args


def normalize_doc(input_path, output_path):
    if input_path.suffix.lower() in {".sql", ".txt"}:
        text = read_text_auto(input_path)
        output_path.write_text(
            f"# {input_path.stem}\n\n> Converted from: {input_path}\n\n```{input_path.suffix.lower().lstrip('.')}\n{text}\n```\n",
            encoding="utf-8",
        )
        return output_path

    command = [
        sys.executable,
        str(FILE_TO_MD),
        "--input",
        str(input_path),
        "--output",
        str(output_path),
    ]
    result = run_command(command)
    if result.returncode != 0:
        raise RuntimeError(result.stderr or result.stdout or f"normalize failed: {input_path}")
    return output_path


def find_existing_mapping(output_dir: Path):
    candidates = []
    for pattern in ("mapping*.sql", "*mapping*.sql", "映射SQL_*.sql", "映射*.sql", "鏄犲皠SQL_*.sql"):
        candidates.extend(output_dir.glob(pattern))
    candidates = sorted(
        {str(path.resolve()).lower(): path for path in candidates}.values(),
        key=lambda p: p.stat().st_mtime,
        reverse=True,
    )
    return candidates[0] if candidates else None


def choose_target_doc(output_dir: Path):
    preference = [".xlsx", ".xls", ".docx", ".pdf", ".sql", ".md", ".txt"]
    logs_dir = output_dir / ".logs"
    download_summary = logs_dir / "download-summary.json"
    if not download_summary.exists():
        return None, "missing"

    downloaded = []
    data = load_json(download_summary)
    for item in data.get("downloaded", []):
        local_path = Path(item["localPath"])
        if local_path.exists():
            downloaded.append(local_path)

    for suffix in preference:
        for file_path in downloaded:
            if file_path.suffix.lower() == suffix:
                return file_path, "downloaded"
    return None, "missing"


def infer_target_tables(output_dir: Path, explicit_tables):
    if explicit_tables:
        return explicit_tables, "provided"

    logs_dir = output_dir / ".logs"
    execution_summary = logs_dir / "execution-summary.json"
    if execution_summary.exists():
        data = load_json(execution_summary)
        tables = data.get("targetTables") or []
        if tables:
            return tables, "execution-summary"

    download_summary = logs_dir / "download-summary.json"
    if download_summary.exists():
        data = load_json(download_summary)
        for item in data.get("downloaded", []):
            local_path = Path(item["localPath"])
            if not local_path.exists() or local_path.suffix.lower() != ".sql":
                continue
            text = read_text_auto(local_path)
            tables = []
            for match in re.finditer(
                r'create\s+table\s+(?:if\s+not\s+exists\s+)?(?:["\']?[\w]+["\']?\.)?["\']?([\w]+)["\']?\s*\(',
                text,
                re.IGNORECASE,
            ):
                tables.append(match.group(1))
            tables = list(dict.fromkeys(tables))
            if tables:
                return tables, "downloaded-sql"

    return [], "missing"


def maybe_generate_mapping(source_doc: Path, target_doc: Path, output_dir: Path):
    if source_doc.suffix.lower() != ".docx" or target_doc.suffix.lower() != ".docx":
        return None, "skipped-generator-requires-docx-source-and-target"

    mapping_path = output_dir / f"mapping_{source_doc.stem}_to_{target_doc.stem}.sql"
    command = [
        sys.executable,
        str(SQL_MAPPING),
        "--source",
        str(source_doc),
        "--target",
        str(target_doc),
        "--output",
        str(mapping_path),
    ]
    result = run_command(command)
    if result.returncode != 0:
        raise RuntimeError(result.stderr or result.stdout or "mapping generation failed")
    return mapping_path, "generated"


def run_df_stage(args, mapping_sql: Path):
    command = [
        sys.executable,
        str(DF_RUNNER),
        "--org-name",
        args.org_name,
        "--topic-parent-name",
        args.topic_parent_name,
        "--topic-name",
        args.topic_name,
        "--job-name",
        args.job_name,
        "--source-datasource",
        args.source_datasource,
        "--source-schema",
        args.source_schema,
        "--target-datasource",
        args.target_datasource,
        "--target-schema",
        args.target_schema,
        "--sql-file",
        str(mapping_sql),
    ]
    for table in args.resolved_target_tables:
        command.extend(["--target-table", table])
    if args.schedule:
        command.append("--schedule")

    result = run_command(command)
    if result.returncode != 0:
        raise RuntimeError(result.stderr or result.stdout or "DF runner failed")
    return {
        "returncode": result.returncode,
        "stdout": result.stdout.strip(),
        "stderr": result.stderr.strip(),
        "json": parse_json_output(result.stdout),
    }


def build_parser():
    parser = argparse.ArgumentParser(
        description="Run the data-platform requirement pipeline without any auto-rest step."
    )
    parser.add_argument("--config")
    parser.add_argument("--work-item-id", type=int)
    parser.add_argument("--output-root", default=r"D:\Get-tfs-file")
    parser.add_argument("--source-doc")
    parser.add_argument("--target-doc")
    parser.add_argument("--mapping-sql")
    parser.add_argument("--target-table", dest="target_tables", action="append")
    parser.add_argument("--target-schema", default="public")
    parser.add_argument("--ddl-file-hint")
    parser.add_argument("--org-name")
    parser.add_argument("--topic-parent-name")
    parser.add_argument("--topic-name")
    parser.add_argument("--job-name")
    parser.add_argument("--source-datasource")
    parser.add_argument("--source-schema")
    parser.add_argument("--target-datasource")
    parser.add_argument("--schedule", action="store_true")
    return parser


def main():
    parser = build_parser()
    args = apply_config_overrides(parser.parse_args(), parser)

    if not args.work_item_id:
        raise RuntimeError("missing work_item_id, provide --work-item-id or config.work_item_id")
    if not args.source_doc:
        raise RuntimeError("missing source_doc, provide --source-doc or config.source_doc")

    output_dir = Path(args.output_root) / str(args.work_item_id)
    logs_dir = output_dir / ".logs"
    output_dir.mkdir(parents=True, exist_ok=True)
    logs_dir.mkdir(parents=True, exist_ok=True)

    target_doc_source = "provided" if args.target_doc else "auto"
    target_table_source = "provided" if args.target_tables else "auto"

    requirement_command = [
        "node",
        str(REQUIREMENT_BUNDLE),
        "--work-item-id",
        str(args.work_item_id),
        "--output-dir",
        str(output_dir),
        "--target-schema",
        args.target_schema,
    ]
    for table in args.target_tables or []:
        requirement_command.extend(["--target-table", table])
    if args.ddl_file_hint:
        requirement_command.extend(["--ddl-file-hint", args.ddl_file_hint])

    requirement_result = run_command(requirement_command)
    if requirement_result.returncode != 0:
        raise RuntimeError(
            requirement_result.stderr or requirement_result.stdout or "requirement stage failed"
        )

    args.resolved_target_tables, target_table_source = infer_target_tables(output_dir, args.target_tables)
    if not args.resolved_target_tables:
        raise RuntimeError("could not resolve target tables from explicit input or requirement outputs")

    source_doc = ensure_existing_file(args.source_doc, "source_doc")
    source_md = output_dir / f"source-{source_doc.stem}.md"
    normalize_doc(source_doc, source_md)

    target_doc = ensure_existing_file(args.target_doc, "target_doc") if args.target_doc else None
    if not target_doc:
        target_doc, target_doc_source = choose_target_doc(output_dir)

    target_md = None
    if target_doc:
        target_md = output_dir / f"target-{target_doc.stem}.md"
        normalize_doc(target_doc, target_md)

    mapping_path = ensure_existing_file(args.mapping_sql, "mapping_sql") if args.mapping_sql else None
    mapping_status = "provided" if mapping_path else "missing"
    if not mapping_path:
        existing = find_existing_mapping(output_dir)
        if existing:
            mapping_path = existing
            mapping_status = "reused-existing"
    if not mapping_path and source_doc and target_doc:
        generated, mapping_status = maybe_generate_mapping(source_doc, target_doc, output_dir)
        mapping_path = generated

    df_result = None
    required_df_fields = [
        args.org_name,
        args.topic_parent_name,
        args.topic_name,
        args.job_name,
        args.source_datasource,
        args.source_schema,
        args.target_datasource,
    ]
    df_skip_reason = None
    if mapping_path and all(required_df_fields):
        df_result = run_df_stage(args, mapping_path)
    elif not mapping_path:
        df_skip_reason = "mapping-sql-unavailable"
    else:
        missing_fields = [
            name
            for name, value in (
                ("org_name", args.org_name),
                ("topic_parent_name", args.topic_parent_name),
                ("topic_name", args.topic_name),
                ("job_name", args.job_name),
                ("source_datasource", args.source_datasource),
                ("source_schema", args.source_schema),
                ("target_datasource", args.target_datasource),
            )
            if not value
        ]
        df_skip_reason = f"missing-df-inputs: {', '.join(missing_fields)}"

    summary = {
        "workItemId": args.work_item_id,
        "outputDir": str(output_dir),
        "requirementStage": {
            "returncode": requirement_result.returncode,
            "stdout": requirement_result.stdout.strip(),
            "stderr": requirement_result.stderr.strip(),
            "json": parse_json_output(requirement_result.stdout),
        },
        "normalizedFiles": {
            "sourceMd": str(source_md) if source_md else None,
            "targetMd": str(target_md) if target_md else None,
        },
        "resolvedInputs": {
            "sourceDoc": str(source_doc),
            "targetDoc": str(target_doc) if target_doc else None,
            "targetDocSource": target_doc_source,
            "targetTables": args.resolved_target_tables,
            "targetTableSource": target_table_source,
        },
        "mapping": {
            "status": mapping_status,
            "path": str(mapping_path) if mapping_path else None,
            "dfSqlSource": str(mapping_path) if mapping_path else None,
        },
        "dfStage": df_result,
        "dfSkipReason": df_skip_reason,
        "autoRestIncluded": False,
    }

    summary_path = logs_dir / "pipeline-summary.json"
    summary_path.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
