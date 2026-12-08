import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEV_FIXED_ROOT = ROOT / "runs" / "basedata_org_isdel_fix_20260706" / "fixed_source"
PROD_RUN = ROOT / "runs" / "basedata_org_isdel_prod_update_20260706"

PARENTS = {
    "clinical_lab": {
        "prod_export": PROD_RUN / "exports" / "clinical_lab",
        "dev_fixed": DEV_FIXED_ROOT / "clinical_lab",
    },
    "nursing": {
        "prod_export": PROD_RUN / "exports" / "nursing",
        "dev_fixed": DEV_FIXED_ROOT / "nursing",
    },
    "pain": {
        "prod_export": PROD_RUN / "exports" / "pain",
        "dev_fixed": DEV_FIXED_ROOT / "pain",
    },
    "lung": {
        "prod_export": PROD_RUN / "exports" / "lung",
        "dev_fixed": DEV_FIXED_ROOT / "lung",
    },
}


def load_json(path: Path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write_json(path: Path, value) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def index_sql_files(source_dir: Path) -> dict[str, Path]:
    return {p.stem: p for p in source_dir.glob("*.sql")}


def main() -> int:
    out_root = PROD_RUN / "sources"
    if out_root.exists():
        shutil.rmtree(out_root)
    out_root.mkdir(parents=True)

    summary = []
    blocked = []
    for key, cfg in PARENTS.items():
        prod_manifest = load_json(cfg["prod_export"] / "manifest.json")
        dev_sql = index_sql_files(cfg["dev_fixed"])
        source_dir = out_root / key
        source_dir.mkdir(parents=True)
        selected = []
        for item in prod_manifest["transforms"]:
            candidates = [
                str(item.get("actualJobName") or ""),
                str(item.get("transformName") or ""),
            ]
            sql_path = None
            matched_by = None
            for candidate in candidates:
                if candidate and candidate in dev_sql:
                    sql_path = dev_sql[candidate]
                    matched_by = candidate
                    break
            if not sql_path:
                continue
            dest = source_dir / f"{item.get('actualJobName') or item.get('transformName')}.sql"
            shutil.copyfile(sql_path, dest)
            copied = dict(item)
            copied["file"] = str(dest)
            selected.append(copied)
            summary.append(
                {
                    "parentKey": key,
                    "transformName": item.get("transformName"),
                    "actualJobName": item.get("actualJobName"),
                    "prodTransformId": item.get("transformId"),
                    "matchedBy": matched_by,
                    "sqlFile": str(dest),
                }
            )
        fixed_manifest = dict(prod_manifest)
        fixed_manifest["transforms"] = selected
        fixed_manifest["sourceDevFixedRoot"] = str(cfg["dev_fixed"])
        write_json(source_dir / "manifest.json", fixed_manifest)
        if not selected:
            blocked.append({"parentKey": key, "reason": "no prod transforms matched fixed SQL"})

    result = {"matchedCount": len(summary), "blocked": blocked, "matched": summary}
    write_json(PROD_RUN / "prod_update_source_summary.json", result)
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0 if len(summary) == 24 and not blocked else 1


if __name__ == "__main__":
    raise SystemExit(main())
