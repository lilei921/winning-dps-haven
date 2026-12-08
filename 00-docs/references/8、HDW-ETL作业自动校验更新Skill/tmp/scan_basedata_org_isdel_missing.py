import json
import re
import sys
import argparse
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_export_theme_visible_transform_sql as theme_export  # noqa: E402
import df_export_transform_sql as single_export  # noqa: E402

TARGET_PARENTS = {
    "肺脏移植技术_60",
    "护理专业_60",
    "疼痛专业_60",
    "临床检验专业_60",
}

JOIN_RE = re.compile(
    r"(?P<join>\b(?:left|right|inner|full|cross)?\s*join\s+public\.basedata_organization\s+(?:as\s+)?(?P<alias>[A-Za-z_][A-Za-z0-9_]*)\s+on\s*.*?)(?=\b(?:left|right|inner|full|cross)?\s*join\b|\bwhere\b|\bunion\b|\bgroup\s+by\b|\border\s+by\b|;|$)",
    re.IGNORECASE | re.DOTALL,
)


def compact(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


def has_alias_is_del(join_sql: str, alias: str) -> bool:
    alias_re = re.escape(alias)
    patterns = [
        rf"\b{alias_re}\s*\.\s*is_del\s*=\s*'0'",
        rf"\b{alias_re}\s*\.\s*is_del\s*=\s*0\b",
        rf"\bcoalesce\s*\(\s*{alias_re}\s*\.\s*is_del\s*,\s*'?0'?\s*\)\s*=\s*'?0'?",
    ]
    return any(re.search(pattern, join_sql, re.IGNORECASE) for pattern in patterns)


def find_missing_org_is_del(script_text: str) -> list[dict[str, str]]:
    rows = []
    for match in JOIN_RE.finditer(script_text):
        join_sql = match.group("join")
        alias = match.group("alias")
        if not has_alias_is_del(join_sql, alias):
            rows.append({"alias": alias, "joinSql": compact(join_sql)[:1200]})
    return rows


def login_session():
    cli = parse_args()
    args = type("Args", (), {})()
    args.config = cli.config
    args.base_url = cli.base_url
    args.user_id = None
    args.org_id = None
    args.password_env = None
    args.encrypted_password = None
    args.tokey = None
    args.locale = None
    return single_export.build_login_session(args)


def parse_args():
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", default=str(ROOT / "config" / "df_login_config.json"))
    parser.add_argument("--base-url")
    return parser.parse_args()


def main() -> int:
    session = login_session()
    parents = theme_export.list_frontend_parent_jobs(session, theme_name="专科质控", page_size=50)
    selected = [
        parent
        for parent in parents
        if parent.get("jobName") in TARGET_PARENTS or parent.get("jobGroupName") in TARGET_PARENTS
    ]
    parent_by_name = {parent.get("jobName"): parent for parent in selected}
    found_names = set(parent_by_name)
    missing_parents = sorted(TARGET_PARENTS - found_names)

    problem_rows = []
    scanned_children = []
    for parent in sorted(selected, key=lambda item: item.get("jobName") or ""):
        parent_id = str(parent["id"])
        children = theme_export.list_visible_child_jobs(session, parent_id, job_type="transform")
        for order, child in enumerate(children, start=1):
            transform = single_export.get_job(session, str(child["id"]))
            detail = json.loads(transform["jsonDetail"])
            child_missing = []
            for script in single_export.extract_execute_scripts(detail):
                missing = find_missing_org_is_del(script.get("script") or "")
                for item in missing:
                    child_missing.append(
                        {
                            "scriptPath": script.get("scriptPath"),
                            "alias": item["alias"],
                            "joinSql": item["joinSql"],
                        }
                    )
            scanned_children.append(
                {
                    "parentJobName": parent.get("jobName"),
                    "childTransformId": str(child["id"]),
                    "childTransformName": child.get("jobName"),
                    "missingCount": len(child_missing),
                }
            )
            if child_missing:
                problem_rows.append(
                    {
                        "parentJobName": parent.get("jobName"),
                        "childTransformId": str(child["id"]),
                        "childTransformName": child.get("jobName"),
                        "missingCount": len(child_missing),
                        "missingJoins": child_missing,
                    }
                )

    out_dir = ROOT / "runs" / "basedata_organization_isdel_scan_20260706"
    out_dir.mkdir(parents=True, exist_ok=True)
    report = {
        "targetParents": sorted(TARGET_PARENTS),
        "foundParentCount": len(selected),
        "missingParents": missing_parents,
        "scannedChildTransformCount": len(scanned_children),
        "problemChildTransformCount": len(problem_rows),
        "problemRows": problem_rows,
        "scannedChildren": scanned_children,
    }
    (out_dir / "report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(report, ensure_ascii=True, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
