import json
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RUN = ROOT / "runs" / "basedata_org_isdel_fix_20260706"

EXPORT_DIRS = {
    "clinical_lab": RUN / "exports" / "clinical_lab",
    "nursing": RUN / "exports" / "nursing",
    "pain": RUN / "exports" / "pain",
    "lung": RUN / "exports" / "lung",
}

ORG_JOIN_RE = re.compile(
    r"\b(?:left|right|inner|full|cross)?\s*join\s+public\.basedata_organization\s+(?:as\s+)?(?P<alias>[A-Za-z_][A-Za-z0-9_]*)\s+on\b",
    re.IGNORECASE,
)
NEXT_CLAUSE_RE = re.compile(
    r"(?im)^\s*(?:left|right|inner|full|cross)?\s*join\b|^\s*where\b|^\s*union\b|^\s*group\s+by\b|^\s*order\s+by\b|^\s*having\b|^\s*\)\s+[A-Za-z_][A-Za-z0-9_]*\b"
)


def alias_has_is_del(block: str, alias: str) -> bool:
    alias_re = re.escape(alias)
    return bool(
        re.search(rf"\b{alias_re}\s*\.\s*is_del\s*=\s*'0'", block, re.IGNORECASE)
        or re.search(rf"\b{alias_re}\s*\.\s*is_del\s*=\s*0\b", block, re.IGNORECASE)
    )


def find_insert_pos(text: str, start: int) -> int:
    match = NEXT_CLAUSE_RE.search(text, start)
    end = match.start() if match else len(text)
    while end > start and text[end - 1] in " \t\r\n":
        end -= 1
    return end


def add_condition_to_block(text: str, start: int, end: int, alias: str) -> tuple[str, int]:
    block = text[start:end]
    condition = f" AND {alias}.is_del = '0'"
    if "--" in block:
        comment_pos = block.find("--")
        insert_pos = start + comment_pos
        while insert_pos > start and text[insert_pos - 1] in " \t":
            insert_pos -= 1
    else:
        insert_pos = end
    return text[:insert_pos] + condition + text[insert_pos:], len(condition)


def fix_sql(text: str) -> tuple[str, list[dict[str, str]]]:
    pos = 0
    changes: list[dict[str, str]] = []
    while True:
        match = ORG_JOIN_RE.search(text, pos)
        if not match:
            break
        alias = match.group("alias")
        end = find_insert_pos(text, match.end())
        block = text[match.start():end]
        if not alias_has_is_del(block, alias):
            text, added_len = add_condition_to_block(text, match.start(), end, alias)
            changes.append({"alias": alias, "snippet": re.sub(r"\s+", " ", block).strip()[:300]})
            pos = end + added_len
        else:
            pos = end
    return text, changes


def load_json(path: Path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write_json(path: Path, value) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def main() -> int:
    report = load_json(ROOT / "runs" / "basedata_organization_isdel_scan_20260706" / "report.json")
    problem_actual_names = {row["childTransformName"] for row in report["problemRows"]}

    out_root = RUN / "fixed_source"
    if out_root.exists():
        shutil.rmtree(out_root)
    out_root.mkdir(parents=True)

    summary = []
    blocked = []
    for key, export_dir in EXPORT_DIRS.items():
        manifest = load_json(export_dir / "manifest.json")
        fixed_manifest = dict(manifest)
        fixed_manifest["transforms"] = []
        fixed_manifest["sourceExportDir"] = str(export_dir)
        fixed_manifest["fixRule"] = "Add alias.is_del = '0' to public.basedata_organization joins missing the condition."
        source_dir = out_root / key
        source_dir.mkdir(parents=True)
        for item in manifest["transforms"]:
            actual_name = item.get("actualJobName") or item.get("transformName")
            if actual_name not in problem_actual_names:
                continue
            src_path = Path(item["file"])
            if not src_path.is_absolute():
                src_path = ROOT / src_path
            text = src_path.read_text(encoding="utf-8")
            fixed, changes = fix_sql(text)
            if not changes:
                blocked.append({"parentKey": key, "actualJobName": actual_name, "reason": "no missing join fixed"})
                continue
            dest_path = source_dir / Path(item["file"]).name
            dest_path.write_text(fixed, encoding="utf-8")
            fixed_item = dict(item)
            fixed_item["file"] = str(dest_path)
            fixed_manifest["transforms"].append(fixed_item)
            summary.append(
                {
                    "parentKey": key,
                    "transformName": item.get("transformName"),
                    "actualJobName": actual_name,
                    "transformId": item.get("transformId"),
                    "fixedJoinCount": len(changes),
                    "sqlFile": str(dest_path),
                }
            )
        write_json(source_dir / "manifest.json", fixed_manifest)

    write_json(RUN / "fix_summary.json", {"fixed": summary, "blocked": blocked})
    print(json.dumps({"fixedCount": len(summary), "blocked": blocked, "summary": summary}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
