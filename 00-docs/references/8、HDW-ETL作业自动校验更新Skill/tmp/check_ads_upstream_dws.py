import json
import re
from pathlib import Path


ROOT = Path(r"C:\Users\Administrator\Desktop\新版skill\BI-skills")
FILES = [
    ROOT / "app-indicator-table-list-fetcher" / "output" / "app_indicator_extract_logic.json",
    ROOT / "output" / "goal_sql_generation_logs" / "app_indicator_extract_logic_mappings.json",
    ROOT / "indicator-sql-generator" / "scripts" / "ODR-extract-standard.json",
]
TARGETS = [
    "ads_thr_ablt_trt_d",
    "ads_inp_ablt_fup_d",
    "ads_inp_ablt_fup_sch_d",
    "ads_inp_ablt_dis_d",
]
DWS_RE = re.compile(r"\bDWS_[A-Z0-9_]+\b", re.IGNORECASE)


def load_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def walk(obj, callback):
    if isinstance(obj, dict):
        callback(obj)
        for value in obj.values():
            walk(value, callback)
    elif isinstance(obj, list):
        for value in obj:
            walk(value, callback)


out = {target: {} for target in TARGETS}
for file in FILES:
    data = load_json(file)

    def handle(obj):
        target_table = str(
            obj.get("target_table")
            or obj.get("targetTable")
            or obj.get("tableName")
            or obj.get("table_name")
            or ""
        ).lower()
        text = json.dumps(obj, ensure_ascii=False)
        source_sql = str(
            obj.get("source_sql")
            or obj.get("sourceSql")
            or obj.get("sql")
            or obj.get("tableDataSql")
            or text
        )
        for target in TARGETS:
            if target_table == target or target.upper() in text.upper():
                dws_tables = sorted({x.lower() for x in DWS_RE.findall(source_sql)})
                out[target][file.name] = dws_tables

    walk(data, handle)

summary = {}
for target, by_file in out.items():
    all_dws = sorted({dws for values in by_file.values() for dws in values})
    summary[target] = {
        "uses_dws_restricted_turabl_d": "dws_restricted_turabl_d" in all_dws,
        "upstream_dws": all_dws,
        "sources": by_file,
    }

print(json.dumps(summary, ensure_ascii=False, indent=2))
