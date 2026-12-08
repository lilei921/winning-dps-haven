import json
from pathlib import Path


BASE = Path(r"C:\Users\Administrator\Desktop\新版skill\BI-skills\indicator-sql-generator\scripts")
FILES = [
    "indicators-list.json",
    "indicators-list-all.json",
    "indicators-list-all2.json",
    "indicators-list-full.json",
]
TARGET = "ads_restricted_turabl_busi_d"


def guess_fields(obj):
    keys = list(obj.keys())
    code = obj.get(keys[0]) if len(keys) > 0 else None
    name = obj.get(keys[1]) if len(keys) > 1 else None
    record_type = obj.get(keys[2]) if len(keys) > 2 else None
    fact_table = obj.get(keys[3]) if len(keys) > 3 else None
    value_field = obj.get(keys[4]) if len(keys) > 4 else None
    dims = obj.get(keys[5]) if len(keys) > 5 else None
    sql = obj.get(keys[6]) if len(keys) > 6 else None
    return {
        "code": code,
        "name_raw": name,
        "record_type_raw": record_type,
        "fact_table": fact_table,
        "value_field": value_field,
        "dims": dims,
        "sql": sql,
    }


rows = []
for file in FILES:
    data = json.loads((BASE / file).read_text(encoding="utf-8"))
    for index, obj in enumerate(data):
        if TARGET in json.dumps(obj, ensure_ascii=False).lower():
            item = guess_fields(obj)
            item["file"] = file
            item["index"] = index
            rows.append(item)

seen = set()
unique = []
for row in rows:
    key = (row["code"], row["value_field"], row["sql"])
    if key in seen:
        continue
    seen.add(key)
    unique.append(row)

print(json.dumps({"rows": rows, "unique": unique}, ensure_ascii=False, indent=2))
