import json
from pathlib import Path


BASE = Path(r"C:\Users\Administrator\Desktop\新版skill\BI-skills\indicator-sql-generator\scripts")
ITEMS = [
    ("indicators-list.json", 362),
    ("indicators-list-all.json", 636),
    ("indicators-list-all2.json", 876),
    ("indicators-list-full.json", 405),
]


for name, index in ITEMS:
    data = json.loads((BASE / name).read_text(encoding="utf-8"))
    obj = data[index]
    no_sql = {k: v for k, v in obj.items() if k.lower() != "sql"}
    print(f"FILE {name} INDEX {index}")
    print("KEYS", list(obj.keys()))
    print(json.dumps(no_sql, ensure_ascii=False, indent=2)[:6000])
