import argparse
import json
from pathlib import Path


CANVAS_KEYS = ("画布目录", "画布名称", "canvas", "canvasName", "canvas_name")
CODE_KEYS = ("指标口径代码", "indicator_code", "indicatorCode", "code", "指标编码")
NAME_KEYS = ("指标口径名称", "指标名称", "indicator_name", "indicatorName", "name")
SQL_KEYS = ("执行SQL", "统计sql", "计算sql", "sql", "sql_middle")


def load_json(path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except UnicodeDecodeError:
        return json.loads(path.read_text(encoding="utf-8-sig"))


def get_any(obj, keys):
    if not isinstance(obj, dict):
        return None
    for key in keys:
        if key in obj and obj[key] not in (None, "", [], {}):
            return obj[key]
    return None


def contains_target(obj, table, codes):
    if isinstance(obj, str):
        low = obj.lower()
        return table in low or any(code.lower() in low for code in codes)
    if isinstance(obj, dict):
        return any(contains_target(v, table, codes) for v in obj.values())
    if isinstance(obj, list):
        return any(contains_target(v, table, codes) for v in obj)
    return False


def walk(obj, table, codes, parents=None, path="$"):
    parents = parents or []
    rows = []
    if isinstance(obj, dict):
        local = {
            "canvas": get_any(obj, CANVAS_KEYS),
            "code": get_any(obj, CODE_KEYS),
            "name": get_any(obj, NAME_KEYS),
        }
        sql = get_any(obj, SQL_KEYS)
        if contains_target(obj, table, codes):
            merged = {}
            for parent in parents[-6:]:
                for key, value in parent.items():
                    if value and key not in merged:
                        merged[key] = value
            for key, value in local.items():
                if value:
                    merged[key] = value
            if sql and table in str(sql).lower():
                merged["uses_table"] = True
            elif any(code.lower() in str(obj).lower() for code in codes):
                merged["uses_code"] = True
            if merged:
                merged["path"] = path
                rows.append(merged)
        next_parents = parents + ([local] if any(local.values()) else [])
        for key, value in obj.items():
            rows.extend(walk(value, table, codes, next_parents, f"{path}.{key}"))
    elif isinstance(obj, list):
        for index, value in enumerate(obj):
            rows.extend(walk(value, table, codes, parents, f"{path}[{index}]"))
    return rows


def scan_json_files(root, table, codes):
    candidates = []
    for path in root.rglob("*.json"):
        parts = set(path.parts)
        if ".tmp_pg8000" in parts or "node_modules" in parts:
            continue
        name = str(path)
        if not any(
            marker in name
            for marker in (
                "canvas-indicator-statistics",
                "goal_sql_generation_logs",
                "indicator-sql-generator",
                "bi-delivery-assistant",
            )
        ):
            continue
        candidates.append(path)

    out = []
    for path in candidates:
        try:
            data = load_json(path)
        except Exception:
            continue
        rows = walk(data, table, codes)
        if rows:
            out.append({"file": str(path), "rows": rows[:50], "row_count": len(rows)})
    return out


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", required=True)
    parser.add_argument("--table", required=True)
    parser.add_argument("--codes", required=True)
    args = parser.parse_args()

    root = Path(args.root)
    codes = [x.strip() for x in args.codes.split(",") if x.strip()]
    files = scan_json_files(root, args.table.lower(), codes)

    canvas_by_code = {}
    table_canvas = set()
    for file_item in files:
        for row in file_item["rows"]:
            canvas = row.get("canvas")
            code = row.get("code")
            if row.get("uses_table") and canvas:
                table_canvas.add(str(canvas))
            if code and str(code) in codes and canvas:
                canvas_by_code.setdefault(str(code), set()).add(str(canvas))

    result = {
        "table": args.table,
        "codes": codes,
        "table_canvas": sorted(table_canvas),
        "canvas_by_code": {k: sorted(v) for k, v in sorted(canvas_by_code.items())},
        "files_with_hits": files,
    }
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
