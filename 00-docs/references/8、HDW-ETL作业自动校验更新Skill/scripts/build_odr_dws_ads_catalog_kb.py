#!/usr/bin/env python3
"""Build the ODR DWS/ADS task catalog knowledge base from Excel."""

from __future__ import annotations

import argparse
from collections import OrderedDict
import json
from pathlib import Path
from typing import Any

from openpyxl import load_workbook


DEFAULT_SOURCE = Path(r"C:\Users\Administrator\Desktop\ODR_DWS_ADS表清单.xlsx")
DEFAULT_OUT_DIR = Path(__file__).resolve().parents[1] / "references" / "odr-dws-ads-catalog"


def clean_cell(value: Any) -> str:
    if value is None:
        return ""
    return str(value).strip()


def dedupe_append(values: list[str], value: str) -> None:
    if value and value not in values:
        values.append(value)


def rows_from_sheet(workbook_path: Path, sheet_name: str) -> list[dict[str, str]]:
    workbook = load_workbook(workbook_path, data_only=True, read_only=True)
    if sheet_name not in workbook.sheetnames:
        raise SystemExit(f"missing sheet: {sheet_name}")
    sheet = workbook[sheet_name]
    headers = [clean_cell(cell) for cell in next(sheet.iter_rows(min_row=1, max_row=1, values_only=True))]
    rows: list[dict[str, str]] = []
    for raw in sheet.iter_rows(min_row=2, values_only=True):
        row = {headers[index]: clean_cell(value) for index, value in enumerate(raw) if index < len(headers)}
        if any(row.values()):
            rows.append(row)
    workbook.close()
    return rows


def write_json(path: Path, value: Any) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def build(source: Path, out_dir: Path) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)

    profession_rows = rows_from_sheet(source, "专业-ads表映射")
    dependency_rows = rows_from_sheet(source, "ads-dws映射")

    ads_dependency_index: OrderedDict[str, list[str]] = OrderedDict()
    for row in dependency_rows:
        ads_table = clean_cell(row.get("ads表")).lower()
        dws_table = clean_cell(row.get("dws表")).lower()
        if ads_table and dws_table:
            ads_dependency_index.setdefault(ads_table, [])
            dedupe_append(ads_dependency_index[ads_table], dws_table)

    profession_index: OrderedDict[str, dict[str, Any]] = OrderedDict()
    task_index: OrderedDict[str, dict[str, Any]] = OrderedDict()
    normalized_rows: list[dict[str, str]] = []

    for row in profession_rows:
        profession = clean_cell(row.get("专业"))
        ads_table = clean_cell(row.get("ADS表名")).lower()
        dws_table = clean_cell(row.get("DWS表名")).lower()
        if not profession or not ads_table:
            continue

        item = profession_index.setdefault(
            profession,
            {"profession": profession, "ads_tables": [], "dws_tables": []},
        )
        dedupe_append(item["ads_tables"], ads_table)
        dedupe_append(item["dws_tables"], dws_table)
        for dep_dws in ads_dependency_index.get(ads_table, []):
            dedupe_append(item["dws_tables"], dep_dws)

        task_index.setdefault(
            ads_table,
            {"task_name": ads_table, "task_type": "ads", "professions": [], "depends_on_dws": []},
        )
        dedupe_append(task_index[ads_table]["professions"], profession)
        for dep_dws in ads_dependency_index.get(ads_table, []):
            dedupe_append(task_index[ads_table]["depends_on_dws"], dep_dws)
        if dws_table:
            dedupe_append(task_index[ads_table]["depends_on_dws"], dws_table)
            task_index.setdefault(
                dws_table,
                {"task_name": dws_table, "task_type": "dws", "professions": [], "used_by_ads": []},
            )
            dedupe_append(task_index[dws_table]["professions"], profession)
            dedupe_append(task_index[dws_table]["used_by_ads"], ads_table)

        normalized_rows.append(
            {"profession": profession, "ads_table": ads_table, "dws_table": dws_table}
        )

    for ads_table, dws_tables in ads_dependency_index.items():
        task_index.setdefault(
            ads_table,
            {"task_name": ads_table, "task_type": "ads", "professions": [], "depends_on_dws": []},
        )
        for dws_table in dws_tables:
            dedupe_append(task_index[ads_table]["depends_on_dws"], dws_table)
            task_index.setdefault(
                dws_table,
                {"task_name": dws_table, "task_type": "dws", "professions": [], "used_by_ads": []},
            )
            dedupe_append(task_index[dws_table]["used_by_ads"], ads_table)

    rows_path = out_dir / "odr_dws_ads_catalog.rows.jsonl"
    with rows_path.open("w", encoding="utf-8") as handle:
        for row in normalized_rows:
            handle.write(json.dumps(row, ensure_ascii=False) + "\n")

    write_json(out_dir / "odr_dws_ads_catalog.profession_index.json", profession_index)
    write_json(out_dir / "odr_dws_ads_catalog.ads_dependency_index.json", ads_dependency_index)
    write_json(out_dir / "odr_dws_ads_catalog.task_index.json", task_index)

    metadata = {
        "source_file": str(source),
        "profession_count": len(profession_index),
        "profession_ads_dws_row_count": len(normalized_rows),
        "ads_dws_dependency_row_count": sum(len(values) for values in ads_dependency_index.values()),
        "ads_task_count": sum(1 for item in task_index.values() if item["task_type"] == "ads"),
        "dws_task_count": sum(1 for item in task_index.values() if item["task_type"] == "dws"),
        "files": {
            "rows_jsonl": rows_path.name,
            "profession_index": "odr_dws_ads_catalog.profession_index.json",
            "ads_dependency_index": "odr_dws_ads_catalog.ads_dependency_index.json",
            "task_index": "odr_dws_ads_catalog.task_index.json",
            "readme": "README.md",
        },
    }
    write_json(out_dir / "metadata.json", metadata)

    readme = f"""# ODR DWS/ADS Task Catalog

来源文件：`{source}`

该知识库内置 `ODR_DWS_ADS表清单.xlsx` 的专业、ADS 表、DWS 表及 ADS->DWS 依赖关系，用于海豚调度重跑 ODR DWS/ADS 任务。

## 使用规则

- 用户要求重跑某个专业 DWS/ADS 作业时，先按 `odr_dws_ads_catalog.profession_index.json` 定位专业。
- 执行顺序固定为先 DWS、后 ADS。
- 同名任务只执行一次。
- ADS 的依赖 DWS 以 `odr_dws_ads_catalog.ads_dependency_index.json` 为准，并合并专业映射表中的 DWS。
- 找不到专业或任务时，不猜测任务名，输出清单缺口。

## 统计

- 专业数：{metadata["profession_count"]}
- 专业映射行数：{metadata["profession_ads_dws_row_count"]}
- ADS->DWS 依赖数：{metadata["ads_dws_dependency_row_count"]}
- ADS 任务数：{metadata["ads_task_count"]}
- DWS 任务数：{metadata["dws_task_count"]}
"""
    (out_dir / "README.md").write_text(readme, encoding="utf-8")
    return metadata


def main() -> int:
    parser = argparse.ArgumentParser(description="Build ODR DWS/ADS task catalog KB")
    parser.add_argument("--source", default=str(DEFAULT_SOURCE))
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    args = parser.parse_args()

    metadata = build(Path(args.source), Path(args.out_dir))
    print(json.dumps(metadata, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
