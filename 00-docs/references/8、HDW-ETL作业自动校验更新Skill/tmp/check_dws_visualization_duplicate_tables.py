import argparse
import csv
import json as json_lib
import json
import re
import zipfile
from collections import defaultdict
from pathlib import Path


FILENAME_TABLE_RE = re.compile(r"^(?P<table>dws_[A-Za-z0-9_]+?)(?:_(?:SQL|可视化)_|$)", re.IGNORECASE)
SQL_TABLE_RE = re.compile(
    r"\b(?:insert\s+into|delete\s+from|truncate\s+table|create\s+(?:temp(?:orary)?\s+)?table)\s+"
    r"(?:if\s+(?:not\s+)?exists\s+)?"
    r"(?:(?:public|dws|ads|tmp|odr|hdw|@ODR_SCHEMA|@HDW_SCHEMA)\.)?"
    r"(?P<table>dws_[A-Za-z0-9_]+)\b",
    re.IGNORECASE,
)


def decode_bytes(data):
    for encoding in ("utf-8-sig", "utf-8", "gb18030"):
        try:
            return data.decode(encoding), encoding
        except UnicodeDecodeError:
            continue
    return data.decode("utf-8", errors="replace"), "utf-8-replace"


def table_from_filename(path):
    match = FILENAME_TABLE_RE.search(path.stem)
    if match:
        return match.group("table").lower()
    stem = re.split(r"_(?:SQL|可视化)_", path.stem, flags=re.IGNORECASE)[0]
    return stem.lower() if stem.lower().startswith("dws_") else ""


def collect_table_names_from_json(obj):
    names = set()
    if isinstance(obj, dict):
        for key, value in obj.items():
            if key == "tableName" and isinstance(value, str) and value.lower().startswith("dws_"):
                names.add(value.lower())
            else:
                names.update(collect_table_names_from_json(value))
    elif isinstance(obj, list):
        for item in obj:
            names.update(collect_table_names_from_json(item))
    return names


def inspect_zip(path):
    sql_tables = set()
    sql_entries = []
    json_tables = set()
    json_entries = []
    decode_warnings = []
    with zipfile.ZipFile(path) as zf:
        for info in zf.infolist():
            if info.is_dir():
                continue
            entry_name = info.filename
            suffix = Path(entry_name).suffix.lower()
            if suffix not in {".sql", ".txt", ".json"}:
                continue
            text, encoding = decode_bytes(zf.read(info))
            if encoding == "utf-8-replace":
                decode_warnings.append(entry_name)
            if suffix == ".json":
                json_entries.append(entry_name)
                try:
                    json_tables.update(collect_table_names_from_json(json_lib.loads(text)))
                except json_lib.JSONDecodeError:
                    pass
            else:
                sql_entries.append(entry_name)
            for match in SQL_TABLE_RE.finditer(text):
                sql_tables.add(match.group("table").lower())
    return sorted(sql_tables), sql_entries, sorted(json_tables), json_entries, decode_warnings


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dir", required=True, help="DWS visualization zip directory")
    parser.add_argument("--out", required=True, help="Output directory for inventory and summary")
    args = parser.parse_args()

    root = Path(args.dir)
    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    rows = []
    filename_index = defaultdict(list)
    sql_index = defaultdict(list)
    json_index = defaultdict(list)
    mismatches = []
    errors = []

    for zip_path in sorted(root.glob("*.zip")):
        table_name = table_from_filename(zip_path)
        try:
            sql_tables, sql_entries, json_tables, json_entries, decode_warnings = inspect_zip(zip_path)
        except Exception as exc:  # noqa: BLE001
            sql_tables, sql_entries, json_tables, json_entries, decode_warnings = [], [], [], [], []
            errors.append({"file": zip_path.name, "error": str(exc)})

        if table_name:
            filename_index[table_name].append(zip_path.name)
        for table in sql_tables:
            sql_index[table].append(zip_path.name)
        for table in json_tables:
            json_index[table].append(zip_path.name)

        authoritative_tables = json_tables or sql_tables
        sql_non_tmp_tables = [t for t in authoritative_tables if not t.startswith("dws_tmp_")]
        if table_name and sql_non_tmp_tables and table_name not in sql_non_tmp_tables:
            mismatches.append(
                {
                    "file": zip_path.name,
                    "table_from_filename": table_name,
                    "tables_seen_in_sql": sql_non_tmp_tables,
                }
            )

        rows.append(
            {
                "file": zip_path.name,
                "table_from_filename": table_name,
                "tables_seen_in_json": ";".join(json_tables),
                "tables_seen_in_sql": ";".join(sql_tables),
                "json_entry_count": len(json_entries),
                "sql_entry_count": len(sql_entries),
                "decode_warning_entries": ";".join(decode_warnings),
            }
        )

    filename_duplicates = {
        table: files for table, files in sorted(filename_index.items()) if len(files) > 1
    }
    sql_duplicates = {
        table: sorted(set(files))
        for table, files in sorted(sql_index.items())
        if len(set(files)) > 1
    }
    json_duplicates = {
        table: sorted(set(files))
        for table, files in sorted(json_index.items())
        if len(set(files)) > 1
    }

    inventory_csv = out_dir / "dws_visualization_table_inventory.csv"
    with inventory_csv.open("w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(
            f,
            fieldnames=[
                "file",
                "table_from_filename",
                "tables_seen_in_json",
                "tables_seen_in_sql",
                "json_entry_count",
                "sql_entry_count",
                "decode_warning_entries",
            ],
        )
        writer.writeheader()
        writer.writerows(rows)

    summary = {
        "directory": str(root),
        "zip_count": len(rows),
        "filename_table_count": len(filename_index),
        "filename_duplicate_count": len(filename_duplicates),
        "filename_duplicates": filename_duplicates,
        "sql_table_count": len(sql_index),
        "sql_duplicate_count": len(sql_duplicates),
        "sql_duplicates": sql_duplicates,
        "json_table_count": len(json_index),
        "json_duplicate_count": len(json_duplicates),
        "json_duplicates": json_duplicates,
        "mismatch_count": len(mismatches),
        "mismatches": mismatches,
        "error_count": len(errors),
        "errors": errors,
        "inventory_csv": str(inventory_csv),
    }
    summary_json = out_dir / "summary.json"
    summary_json.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")

    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
