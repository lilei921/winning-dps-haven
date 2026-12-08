from __future__ import annotations

import argparse
import json
from collections import defaultdict
from datetime import datetime
from pathlib import Path
from typing import Any

import pandas as pd


MAIN_SHEET = "完整合并"
SUMMARY_SHEET = "汇总"


def clean_value(value: Any) -> str:
    if pd.isna(value):
        return ""
    text = str(value).strip()
    if text.endswith(".0") and text[:-2].isdigit():
        return text[:-2]
    return text


def normalize_code(value: str) -> str:
    return clean_value(value).lower()


def normalize_table(value: str) -> str:
    return clean_value(value).lower()


def normalize_field(value: str) -> str:
    return clean_value(value).lower()


def write_json(path: Path, payload: Any) -> None:
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")


def value_counts_as_int(series: pd.Series) -> dict[str, int]:
    counts = series.fillna("").astype(str).str.strip().value_counts()
    return {str(key): int(value) for key, value in counts.items()}


def main() -> None:
    parser = argparse.ArgumentParser(description="Build local KB from modifier_hdw_full_columns workbook")
    parser.add_argument(
        "--source",
        default=r"C:\Users\Administrator\Desktop\modifier_hdw_full_columns_20260611.xlsx",
        help="Path to modifier_hdw_full_columns_*.xlsx",
    )
    parser.add_argument(
        "--out-dir",
        default=str(Path(__file__).resolve().parents[1]),
        help="Output reference directory",
    )
    args = parser.parse_args()

    source = Path(args.source)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    df = pd.read_excel(source, sheet_name=MAIN_SHEET, dtype=str).fillna("")
    summary_df = pd.read_excel(source, sheet_name=SUMMARY_SHEET, dtype=str).fillna("")

    records = []
    table_index: dict[str, list[int]] = defaultdict(list)
    target_field_index: dict[str, list[int]] = defaultdict(list)
    code_index: dict[str, list[int]] = defaultdict(list)
    source_field_index: dict[str, list[int]] = defaultdict(list)
    source_table_index: dict[str, list[int]] = defaultdict(list)

    for idx, row in df.iterrows():
        record = {
            "row_id": int(idx) + 1,
            "code": clean_value(row.get("代码", "")),
            "name_cn": clean_value(row.get("中文名", "")),
            "category": clean_value(row.get("类别", "")),
            "dependency_expression": clean_value(row.get("依赖表达式/口径说明", "")),
            "business_description": clean_value(row.get("业务描述", "")),
            "hdw_table_name": clean_value(row.get("HDW表名称", "")),
            "target_field": clean_value(row.get("目标字段", "")),
            "target_field_comment": clean_value(row.get("目标字段注释", "")),
            "business_domain_cn": clean_value(row.get("业务域中文名", "")),
            "source_table_name": clean_value(row.get("表名", "")),
            "source_table_cn": clean_value(row.get("表中文名", "")),
            "source_field_name": clean_value(row.get("字段名", "")),
            "source_field_description": clean_value(row.get("字段描述", "")),
            "can_output_data": clean_value(row.get("是否可出数据", "")),
            "relation_source": clean_value(row.get("关联来源", "")),
        }
        records.append(record)
        row_id = record["row_id"]

        if record["hdw_table_name"]:
            table_index[normalize_table(record["hdw_table_name"])].append(row_id)
        if record["target_field"]:
            key = f"{normalize_table(record['hdw_table_name'])}.{normalize_field(record['target_field'])}"
            target_field_index[key].append(row_id)
            target_field_index[normalize_field(record["target_field"])].append(row_id)
        if record["code"]:
            code_index[normalize_code(record["code"])].append(row_id)
        if record["source_table_name"]:
            source_table_index[normalize_table(record["source_table_name"])].append(row_id)
        if record["source_table_name"] or record["source_field_name"]:
            key = f"{normalize_table(record['source_table_name'])}.{normalize_field(record['source_field_name'])}"
            source_field_index[key].append(row_id)
            if record["source_field_name"]:
                source_field_index[normalize_field(record["source_field_name"])].append(row_id)

    records_path = out_dir / "modifier_hdw_full_columns.records.jsonl"
    with records_path.open("w", encoding="utf-8", newline="\n") as handle:
        for record in records:
            handle.write(json.dumps(record, ensure_ascii=False) + "\n")

    summary = {
        clean_value(row.get("指标", "")): clean_value(row.get("数量", ""))
        for _, row in summary_df.iterrows()
        if clean_value(row.get("指标", ""))
    }

    stats = {
        "record_count": len(records),
        "hdw_table_count": len(table_index),
        "target_field_key_count": len(target_field_index),
        "code_count": len(code_index),
        "source_table_count": len(source_table_index),
        "source_field_key_count": len(source_field_index),
        "relation_source_counts": value_counts_as_int(df["关联来源"]),
        "category_counts": value_counts_as_int(df["类别"]),
        "summary_sheet": summary,
    }

    write_json(out_dir / "modifier_hdw_full_columns.table_index.json", dict(sorted(table_index.items())))
    write_json(out_dir / "modifier_hdw_full_columns.target_field_index.json", dict(sorted(target_field_index.items())))
    write_json(out_dir / "modifier_hdw_full_columns.code_index.json", dict(sorted(code_index.items())))
    write_json(out_dir / "modifier_hdw_full_columns.source_table_index.json", dict(sorted(source_table_index.items())))
    write_json(out_dir / "modifier_hdw_full_columns.source_field_index.json", dict(sorted(source_field_index.items())))
    write_json(
        out_dir / "metadata.json",
        {
            "name": "modifier_hdw_full_columns",
            "source_file": str(source),
            "main_sheet": MAIN_SHEET,
            "summary_sheet": SUMMARY_SHEET,
            "built_at": datetime.now().isoformat(timespec="seconds"),
            "columns": list(df.columns),
            "outputs": {
                "records": records_path.name,
                "table_index": "modifier_hdw_full_columns.table_index.json",
                "target_field_index": "modifier_hdw_full_columns.target_field_index.json",
                "code_index": "modifier_hdw_full_columns.code_index.json",
                "source_table_index": "modifier_hdw_full_columns.source_table_index.json",
                "source_field_index": "modifier_hdw_full_columns.source_field_index.json",
            },
            "stats": stats,
        },
    )

    print(json.dumps({"out_dir": str(out_dir), "stats": stats}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
