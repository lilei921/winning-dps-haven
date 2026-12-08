from __future__ import annotations

import argparse
import json
import re
from collections import defaultdict
from datetime import datetime
from pathlib import Path
from typing import Any

import pandas as pd


PLAN_SHEET = "标签数据来源方案"
ANCHOR_SHEET = "源表锚点约定"


def clean_value(value: Any) -> str:
    if pd.isna(value):
        return ""
    text = str(value).strip()
    if text.endswith(".0") and text[:-2].isdigit():
        return text[:-2]
    return text


def normalize_key(value: str) -> str:
    return clean_value(value).lower()


def split_steps(text: str) -> list[str]:
    text = clean_value(text)
    if not text:
        return []
    parts = re.split(r"(?=①|②|③|④|⑤|⑥|⑦|⑧|⑨|⑩)", text)
    return [part.strip() for part in parts if part.strip()]


def extract_logical_tables(text: str, known_tables: set[str]) -> list[str]:
    upper_text = clean_value(text).upper()
    found = []
    for table in sorted(known_tables):
        if table and table.upper() in upper_text:
            found.append(table)
    return found


def write_json(path: Path, payload: Any) -> None:
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")


def write_jsonl(path: Path, rows: list[dict[str, Any]]) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as handle:
        for row in rows:
            handle.write(json.dumps(row, ensure_ascii=False) + "\n")


def main() -> None:
    parser = argparse.ArgumentParser(description="Build KB from 标签数据来源与判定方案 workbook")
    parser.add_argument(
        "--source",
        default=r"C:\Users\Administrator\Desktop\标签数据来源与判定方案_V2.xlsx",
        help="Path to 标签数据来源与判定方案_*.xlsx",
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

    plan_df = pd.read_excel(source, sheet_name=PLAN_SHEET, dtype=str).fillna("")
    anchor_df = pd.read_excel(source, sheet_name=ANCHOR_SHEET, dtype=str).fillna("")

    anchors = []
    anchor_index: dict[str, int] = {}
    for idx, row in anchor_df.iterrows():
        anchor = {
            "row_id": int(idx) + 1,
            "logical_table_name": clean_value(row.get("逻辑表名", "")),
            "source_system": clean_value(row.get("来源系统(全称/映射码)", "")),
            "key_fields_and_time_anchors": clean_value(row.get("关键字段(含时间锚点)", "")),
        }
        anchors.append(anchor)
        if anchor["logical_table_name"]:
            anchor_index[normalize_key(anchor["logical_table_name"])] = anchor["row_id"]

    known_tables = {anchor["logical_table_name"] for anchor in anchors if anchor["logical_table_name"]}

    records = []
    code_index: dict[str, list[int]] = defaultdict(list)
    category_index: dict[str, list[int]] = defaultdict(list)
    bucket_index: dict[str, list[int]] = defaultdict(list)
    acquisition_method_index: dict[str, list[int]] = defaultdict(list)
    department_index: dict[str, list[int]] = defaultdict(list)
    logical_table_index: dict[str, list[int]] = defaultdict(list)

    for idx, row in plan_df.iterrows():
        data_landing = clean_value(row.get("数据落点（系统→文书/报告→段落/字段）", ""))
        executable_standard = clean_value(row.get("可落地判定标准与取数来源（按①②③拆分）", ""))
        related_logical_tables = sorted(
            set(extract_logical_tables(data_landing, known_tables) + extract_logical_tables(executable_standard, known_tables))
        )
        departments = [
            item.strip()
            for item in re.split(r"[、,，;；]", clean_value(row.get("需沟通科室", "")))
            if item.strip()
        ]
        record = {
            "row_id": int(idx) + 1,
            "tag_code": clean_value(row.get("标签代码", "")),
            "tag_name_cn": clean_value(row.get("标签中文名", "")),
            "category": clean_value(row.get("类别", "")),
            "bucket": clean_value(row.get("分桶", "")),
            "data_acquisition_method": clean_value(row.get("数据获取方式", "")),
            "medical_judgement_original": clean_value(row.get("医学判定标准（原文）", "")),
            "guideline_basis": clean_value(row.get("依据规范/指南", "")),
            "data_landing": data_landing,
            "data_landing_steps": split_steps(data_landing),
            "executable_standard_and_sources": executable_standard,
            "executable_standard_steps": split_steps(executable_standard),
            "departments_to_communicate": departments,
            "improvement_suggestion": clean_value(row.get("建议（结构化节点/病历模板/系统改造）", "")),
            "related_logical_tables": related_logical_tables,
        }
        records.append(record)
        row_id = record["row_id"]

        if record["tag_code"]:
            code_index[normalize_key(record["tag_code"])].append(row_id)
        if record["category"]:
            category_index[normalize_key(record["category"])].append(row_id)
        if record["bucket"]:
            bucket_index[normalize_key(record["bucket"])].append(row_id)
        if record["data_acquisition_method"]:
            acquisition_method_index[normalize_key(record["data_acquisition_method"])].append(row_id)
        for dept in departments:
            department_index[normalize_key(dept)].append(row_id)
        for table in related_logical_tables:
            logical_table_index[normalize_key(table)].append(row_id)

    write_jsonl(out_dir / "tag_data_source_decision_plan.records.jsonl", records)
    write_jsonl(out_dir / "tag_data_source_decision_plan.source_anchors.jsonl", anchors)
    write_json(out_dir / "tag_data_source_decision_plan.code_index.json", dict(sorted(code_index.items())))
    write_json(out_dir / "tag_data_source_decision_plan.category_index.json", dict(sorted(category_index.items())))
    write_json(out_dir / "tag_data_source_decision_plan.bucket_index.json", dict(sorted(bucket_index.items())))
    write_json(out_dir / "tag_data_source_decision_plan.acquisition_method_index.json", dict(sorted(acquisition_method_index.items())))
    write_json(out_dir / "tag_data_source_decision_plan.department_index.json", dict(sorted(department_index.items())))
    write_json(out_dir / "tag_data_source_decision_plan.logical_table_index.json", dict(sorted(logical_table_index.items())))
    write_json(out_dir / "tag_data_source_decision_plan.source_anchor_index.json", dict(sorted(anchor_index.items())))

    stats = {
        "record_count": len(records),
        "source_anchor_count": len(anchors),
        "tag_code_count": len(code_index),
        "category_counts": {str(k): int(v) for k, v in plan_df["类别"].fillna("").astype(str).str.strip().value_counts().items()},
        "bucket_counts": {str(k): int(v) for k, v in plan_df["分桶"].fillna("").astype(str).str.strip().value_counts().items()},
        "data_acquisition_method_counts": {
            str(k): int(v) for k, v in plan_df["数据获取方式"].fillna("").astype(str).str.strip().value_counts().items()
        },
        "logical_table_index_count": len(logical_table_index),
    }

    write_json(
        out_dir / "metadata.json",
        {
            "name": "tag_data_source_decision_plan",
            "source_file": str(source),
            "plan_sheet": PLAN_SHEET,
            "anchor_sheet": ANCHOR_SHEET,
            "built_at": datetime.now().isoformat(timespec="seconds"),
            "plan_columns": list(plan_df.columns),
            "anchor_columns": list(anchor_df.columns),
            "outputs": {
                "records": "tag_data_source_decision_plan.records.jsonl",
                "source_anchors": "tag_data_source_decision_plan.source_anchors.jsonl",
                "code_index": "tag_data_source_decision_plan.code_index.json",
                "category_index": "tag_data_source_decision_plan.category_index.json",
                "bucket_index": "tag_data_source_decision_plan.bucket_index.json",
                "acquisition_method_index": "tag_data_source_decision_plan.acquisition_method_index.json",
                "department_index": "tag_data_source_decision_plan.department_index.json",
                "logical_table_index": "tag_data_source_decision_plan.logical_table_index.json",
                "source_anchor_index": "tag_data_source_decision_plan.source_anchor_index.json",
            },
            "stats": stats,
        },
    )

    print(json.dumps({"out_dir": str(out_dir), "stats": stats}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
