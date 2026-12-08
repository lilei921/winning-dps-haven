import argparse
import json
from pathlib import Path


IMPORTANT_KEYS = (
    "profession",
    "profession_name",
    "professionalName",
    "canvas_name",
    "canvasName",
    "folder",
    "goal",
    "goal_name",
    "indicator_code",
    "indicatorCode",
    "indicator_no",
    "indicatorNo",
    "indicator_name",
    "indicatorName",
    "name",
    "table_name",
    "tableName",
    "target_table",
    "targetTable",
    "layer",
)


def load_json(path: Path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except UnicodeDecodeError:
        return json.loads(path.read_text(encoding="utf-8-sig"))


def walk(obj, target: str, path: str = "$", parents=None):
    parents = parents or []
    hits = []
    if isinstance(obj, dict):
        local = {k: obj.get(k) for k in IMPORTANT_KEYS if k in obj}
        next_parents = parents + ([local] if local else [])
        matched = False
        for value in obj.values():
            if isinstance(value, str) and target in value.lower():
                matched = True
                break
        if matched:
            hits.append({"path": path, "object": local, "parents": parents[-3:]})
        for key, value in obj.items():
            hits.extend(walk(value, target, f"{path}.{key}", next_parents))
    elif isinstance(obj, list):
        for i, value in enumerate(obj):
            hits.extend(walk(value, target, f"{path}[{i}]", parents))
    return hits


def summarize_hit(hit):
    merged = {}
    for parent in hit["parents"]:
        for key, value in parent.items():
            if value not in (None, "", [], {}) and key not in merged:
                merged[key] = value
    for key, value in hit["object"].items():
        if value not in (None, "", [], {}):
            merged[key] = value
    return merged


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", required=True)
    parser.add_argument("--table", required=True)
    args = parser.parse_args()

    root = Path(args.root)
    target = args.table.lower()
    files = [
        root / "app-indicator-table-list-fetcher" / "output" / "app_indicator_table_lists.json",
        root / "app-indicator-table-list-fetcher" / "output" / "app_indicator_extract_logic.json",
        root / "output" / "goal_sql_generation_logs" / "app_indicator_extract_logic_mappings.json",
        root / "indicator-sql-generator" / "scripts" / "ODR-extract-standard.json",
    ]

    result = []
    for file in files:
        if not file.exists():
            continue
        data = load_json(file)
        hits = walk(data, target)
        summarized = []
        seen = set()
        for hit in hits:
            item = summarize_hit(hit)
            key = json.dumps(item, ensure_ascii=False, sort_keys=True)
            if key in seen:
                continue
            seen.add(key)
            summarized.append(item)
        result.append(
            {
                "file": str(file),
                "hit_count": len(hits),
                "summary_count": len(summarized),
                "summaries": summarized[:50],
            }
        )

    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
