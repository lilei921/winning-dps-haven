import argparse
import json
from pathlib import Path


KEYS = (
    "profession",
    "professionName",
    "profession_name",
    "canvas",
    "canvasName",
    "canvas_name",
    "indicatorCode",
    "indicator_code",
    "indicatorNo",
    "indicator_no",
    "code",
    "指标编码",
    "indicatorName",
    "indicator_name",
    "name",
    "指标名称",
    "title",
    "sql",
    "atomicCode",
    "atomic_code",
    "atomicName",
    "atomic_name",
)


def load_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def compact(obj):
    if not isinstance(obj, dict):
        return {}
    return {k: obj.get(k) for k in KEYS if k in obj and obj.get(k) not in (None, "", [], {})}


def has_target(obj, target):
    if isinstance(obj, str):
        return target in obj.lower()
    if isinstance(obj, dict):
        return any(has_target(v, target) for v in obj.values())
    if isinstance(obj, list):
        return any(has_target(v, target) for v in obj)
    return False


def walk(obj, target, parents=None, path="$"):
    parents = parents or []
    hits = []
    if isinstance(obj, dict):
        local = compact(obj)
        next_parents = parents + ([local] if local else [])
        if has_target(obj, target):
            merged = {}
            for p in parents[-5:]:
                merged.update({k: v for k, v in p.items() if k not in merged})
            merged.update(local)
            hits.append({"path": path, "fields": merged})
        for k, v in obj.items():
            hits.extend(walk(v, target, next_parents, f"{path}.{k}"))
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            hits.extend(walk(v, target, parents, f"{path}[{i}]"))
    return hits


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", required=True)
    parser.add_argument("--table", required=True)
    args = parser.parse_args()

    root = Path(args.root)
    target = args.table.lower()
    files = [
        root / "indicator-sql-generator" / "scripts" / "indicators-list.json",
        root / "indicator-sql-generator" / "scripts" / "indicators-list-all.json",
        root / "indicator-sql-generator" / "scripts" / "indicators-list-all2.json",
        root / "indicator-sql-generator" / "scripts" / "indicators-list-full.json",
    ]
    result = []
    for file in files:
        if not file.exists():
            continue
        data = load_json(file)
        hits = walk(data, target)
        seen = set()
        unique = []
        for h in hits:
            # Drop raw SQL from dedupe and output size if present.
            fields = {k: v for k, v in h["fields"].items() if k.lower() != "sql"}
            key = json.dumps(fields, ensure_ascii=False, sort_keys=True)
            if key in seen:
                continue
            seen.add(key)
            unique.append({"path": h["path"], "fields": fields})
        result.append({"file": str(file), "hit_count": len(hits), "unique_count": len(unique), "hits": unique[:100]})
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
