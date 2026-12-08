from __future__ import annotations

import argparse
import json
import re
import shutil
from collections import Counter
from datetime import datetime
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_RECOMMENDATION = ROOT / "runs" / "tumor_all_98176_recommended_calibers_latest.json"


FLAG_EXPR_RE = re.compile(
    r"(?P<expr>CASE\b[\s\S]*?\bEND)\s+AS\s+(?P<field>[A-Z0-9_]*FLAG)\b",
    flags=re.IGNORECASE,
)


def read_text(path: Path) -> str:
    raw = path.read_bytes()
    try:
        return raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        return raw.decode("gb18030")


def write_text(path: Path, text: str) -> None:
    path.write_text(text, encoding="utf-8")


def field_expr_index(sql: str) -> dict[str, str]:
    result: dict[str, str] = {}
    for match in FLAG_EXPR_RE.finditer(sql):
        result[match.group("field").upper()] = match.group("expr")
    return result


def replace_target_expr(sql: str, target_field: str, replacement_expr: str) -> tuple[str, bool]:
    target = target_field.upper()
    changed = False

    def repl(match: re.Match) -> str:
        nonlocal changed
        field = match.group("field").upper()
        if field != target:
            return match.group(0)
        old = match.group("expr")
        changed = old.strip() != replacement_expr.strip()
        return f"{replacement_expr} AS {match.group('field')}"

    return FLAG_EXPR_RE.sub(repl, sql), changed


def comment_title(comment: str, field: str) -> str:
    first = (comment or "").strip().splitlines()[0].strip()
    return first or field


def add_missing_target_field(sql: str, target_field: str, candidate_field: str, replacement_expr: str, comment: str) -> tuple[str, int]:
    target = target_field.upper()
    candidate = candidate_field.upper()
    title = comment_title(comment, target)
    added = 0
    out_lines: list[str] = []
    for line in sql.splitlines():
        out_lines.append(line)
        stripped = line.strip()
        indent = line[: len(line) - len(line.lstrip())]
        upper = stripped.upper()

        if re.match(rf"^{re.escape(candidate)}\s+VARCHAR\(\s*8\s*\)\s*,", upper):
            out_lines.append(f"{indent}{target} varchar(8), -- {title}")
            added += 1
            continue

        if re.match(rf"^{re.escape(candidate)}\s*,", upper):
            out_lines.append(f"{indent}{target}, -- {title}")
            added += 1
            continue

        if re.match(rf"^F\.{re.escape(candidate)}\s+AS\s+{re.escape(candidate)}\s*,", upper):
            out_lines.append(f"{indent}f.{target} AS {target}, -- {title}")
            added += 1
            continue

        if re.search(rf"\bAS\s+{re.escape(candidate)}\s*,", upper) and stripped.upper().startswith("CASE "):
            out_lines.append(f"{indent}{replacement_expr} AS {target}, -- {title}")
            added += 1
            continue

    text = "\n".join(out_lines)
    if sql.endswith("\n"):
        text += "\n"
    return text, added


def load_mapping(path: Path) -> dict[str, list[dict]]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    by_table: dict[str, list[dict]] = {}
    for row in payload["rows"]:
        candidate = str(row.get("recommended_candidate_field") or "").strip().upper()
        target = str(row.get("hdw_flag_field") or "").strip().upper()
        table = str(row.get("hdw_table") or "").strip().upper()
        if not table or not target or not candidate:
            continue
        by_table.setdefault(table, []).append(
            {
                "target": target,
                "candidate": candidate,
                "fieldComment": row.get("field_comment") or "",
                "recommendation": row.get("recommendation") or "",
                "evidence": row.get("evidence") or "",
            }
        )
    return by_table


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source-dir", required=True)
    parser.add_argument("--out-dir", required=True)
    parser.add_argument("--recommendation", default=str(DEFAULT_RECOMMENDATION))
    parser.add_argument("--report", default="")
    args = parser.parse_args()

    source_dir = Path(args.source_dir)
    out_dir = Path(args.out_dir)
    recommendation_path = Path(args.recommendation)
    report_path = Path(args.report) if args.report else out_dir / "recommended_flag_fix_report.json"

    if out_dir.exists():
        shutil.rmtree(out_dir)
    shutil.copytree(source_dir, out_dir)

    by_table = load_mapping(recommendation_path)
    changes = []
    errors = []
    unchanged = []

    for sql_path in sorted(out_dir.glob("*.sql")):
        table = sql_path.stem.removesuffix("_60").upper()
        table_rows = by_table.get(table, [])
        if not table_rows:
            continue
        sql = read_text(sql_path)
        exprs = field_expr_index(sql)
        original_sql = sql
        for item in table_rows:
            target = item["target"]
            candidate = item["candidate"]
            candidate_expr = exprs.get(candidate)
            if not candidate_expr:
                errors.append(
                    {
                        "file": str(sql_path),
                        "table": table,
                        "target": target,
                        "candidate": candidate,
                        "error": "candidate expression not found in SQL",
                    }
                )
                continue
            if target not in exprs:
                sql, added = add_missing_target_field(
                    sql,
                    target,
                    candidate,
                    candidate_expr,
                    item.get("fieldComment") or item.get("field_comment") or item.get("recommendation") or target,
                )
                if added:
                    changes.append(
                        {
                            "file": str(sql_path),
                            "table": table,
                            "target": target,
                            "candidate": candidate,
                            "replacementExpr": " ".join(candidate_expr.split()),
                            "recommendation": item["recommendation"],
                            "evidence": item["evidence"],
                            "changeType": "add_missing_target_field",
                            "insertedOccurrences": added,
                        }
                    )
                    exprs = field_expr_index(sql)
                    continue
                errors.append(
                    {
                        "file": str(sql_path),
                        "table": table,
                        "target": target,
                        "candidate": candidate,
                        "error": "target expression not found in SQL and missing field could not be inserted",
                    }
                )
                continue
            sql, changed = replace_target_expr(sql, target, candidate_expr)
            if changed:
                changes.append(
                    {
                        "file": str(sql_path),
                        "table": table,
                        "target": target,
                        "candidate": candidate,
                        "replacementExpr": " ".join(candidate_expr.split()),
                        "recommendation": item["recommendation"],
                        "evidence": item["evidence"],
                        "changeType": "replace_existing_target_expr",
                    }
                )
            else:
                unchanged.append(
                    {
                        "file": str(sql_path),
                        "table": table,
                        "target": target,
                        "candidate": candidate,
                        "reason": "target expression already equals candidate expression",
                    }
                )
        if sql != original_sql:
            write_text(sql_path, sql)

    report = {
        "createdAt": datetime.now().isoformat(timespec="seconds"),
        "sourceDir": str(source_dir),
        "outDir": str(out_dir),
        "recommendation": str(recommendation_path),
        "requestedFlagCount": sum(len(rows) for rows in by_table.values()),
        "changedCount": len(changes),
        "unchangedCount": len(unchanged),
        "errorCount": len(errors),
        "changedByTable": dict(Counter(row["table"] for row in changes)),
        "changes": changes,
        "unchanged": unchanged,
        "errors": errors,
    }
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({k: report[k] for k in ["outDir", "requestedFlagCount", "changedCount", "unchangedCount", "errorCount", "changedByTable"]}, ensure_ascii=False, indent=2))
    if errors:
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
