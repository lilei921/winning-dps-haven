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
FIELDS = [
    "tur_bal_followup_1year_qty",
    "tur_bal_serious_complication_qty",
    "tur_bal_followup_3year_qty",
    "tur_bal_followup_6month_qty",
    "tur_bal_followup_5year_qty",
    "tur_bal_followup_2year_qty",
    "tur_bal_focus_control_qty",
    "tur_bal_inpat_days",
    "tur_abl_30_dead_qty",
    "tur_bal_treat_fit_qty",
    "tur_bal_treat_comp_ease_qty",
    "tur_bal_treat_complication_qty",
    "tur_abl_treat_qty",
    "plan_tur_abl_treat_qty",
]


rows = []
for name in FILES:
    data = json.loads((BASE / name).read_text(encoding="utf-8"))
    for index, obj in enumerate(data):
        raw = json.dumps(obj, ensure_ascii=False).lower()
        if TARGET not in raw:
            continue
        keys = list(obj.keys())
        code = obj.get(keys[0]) if len(keys) > 0 else ""
        value_field = obj.get(keys[4]) if len(keys) > 4 else ""
        dims = obj.get(keys[5]) if len(keys) > 5 else ""
        sql = obj.get(keys[6]) if len(keys) > 6 else ""
        rows.append(
            {
                "code": code,
                "value_field": value_field,
                "dims": dims,
                "file": name,
                "index": index,
                "sql": sql,
            }
        )

unique = {}
for row in rows:
    code = row["code"]
    item = unique.setdefault(
        code,
        {
            "code": code,
            "value_fields": set(),
            "dims": set(),
            "files": set(),
            "indexes": [],
        },
    )
    if row["value_field"]:
        item["value_fields"].add(str(row["value_field"]))
    for field in FIELDS:
        if field in row["sql"]:
            item["value_fields"].add(field)
    if row["dims"]:
        item["dims"].add(str(row["dims"]))
    item["files"].add(row["file"])
    item["indexes"].append(row["index"])

out = []
for code in sorted(unique):
    item = unique[code]
    out.append(
        {
            "code": code,
            "value_fields": sorted(item["value_fields"]),
            "dims": sorted(item["dims"]),
            "files": sorted(item["files"]),
            "indexes": item["indexes"],
        }
    )

print(
    json.dumps(
        {
            "row_count": len(rows),
            "unique_code_count": len(out),
            "indicators": out,
        },
        ensure_ascii=False,
        indent=2,
    )
)
