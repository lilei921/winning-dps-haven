#!/usr/bin/env python3
"""Build a local KB from the HDW FLAG atomic semantics CSV."""

from __future__ import annotations

import argparse
import csv
from collections import Counter, defaultdict
from datetime import datetime
import json
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUT_DIR = ROOT / "references" / "hdw-flag-atomic-semantics"
EXPECTED_HEADERS = [
    "业务域中文名",
    "表名",
    "表中文名",
    "字段名",
    "字段描述",
    "主键",
    "类型（长度）",
    "必填",
    "原子语义",
    "脚本判定逻辑",
]


def default_source() -> Path:
    desktop = Path.home() / "Desktop"
    matches = [path for path in sorted(desktop.glob("HDW_FLAG_*.csv")) if path.is_file()]
    if not matches:
        raise FileNotFoundError("Cannot find HDW_FLAG atomic semantics CSV on Desktop")
    return matches[0]


def parse_semantic_map(value: str) -> dict[str, str]:
    result: dict[str, str] = {}
    for part in (value or "").split(";"):
        part = part.strip()
        if not part or ":" not in part:
            continue
        key, item_value = part.split(":", 1)
        key = key.strip()
        item_value = item_value.strip()
        if key and item_value:
            result[key] = item_value
    return result


def classify_logic(atomic_semantics: str, script_logic: str, field_description: str) -> list[str]:
    text = f"{atomic_semantics};{script_logic};{field_description}"
    labels: list[str] = []
    if "EXISTS" in text:
        labels.append("exists")
    if "∈" in text or " IN " in text:
        labels.append("set_match")
    if "ICD" in text:
        labels.append("icd")
    if "诊断" in text:
        labels.append("diagnosis")
    if "检查" in text or "RIS" in text or "影像" in text:
        labels.append("exam")
    if "检验" in text or "LIS" in text:
        labels.append("lab")
    if "手术" in text:
        labels.append("surgery")
    if "医嘱" in text:
        labels.append("order")
    if "用药" in text or "药" in text:
        labels.append("medication")
    if "时间" in text or "<=" in text or ">=" in text or "小时" in text or "分钟" in text:
        labels.append("time_window")
    if "AND" in text or "且" in text or "与" in text:
        labels.append("and_combo")
    if "OR" in text or "或" in text:
        labels.append("or_combo")
    if "98175" in field_description and "98176" in field_description:
        labels.append("binary_98175_98176")
    return labels


def normalize_row(row: dict[str, str], source: Path, row_number: int) -> dict[str, Any]:
    semantic_map = parse_semantic_map(row["原子语义"])
    logic_patterns = classify_logic(row["原子语义"], row["脚本判定逻辑"], row["字段描述"])
    table_name = row["表名"].strip()
    field_name = row["字段名"].strip()
    return {
        "source_file": str(source),
        "row_number": row_number,
        "business_domain": row["业务域中文名"].strip(),
        "table_name": table_name,
        "table_comment": row["表中文名"].strip(),
        "field_name": field_name,
        "field_description": row["字段描述"].strip(),
        "is_primary_key": row["主键"].strip() == "是",
        "data_type": row["类型（长度）"].strip(),
        "is_required": row["必填"].strip() == "是",
        "atomic_semantics": row["原子语义"].strip(),
        "semantic_map": semantic_map,
        "script_judgement_logic": row["脚本判定逻辑"].strip(),
        "logic_patterns": logic_patterns,
        "qualified_field_name": f"{table_name}.{field_name}",
    }


def read_rows(source: Path) -> list[dict[str, Any]]:
    with source.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        if reader.fieldnames != EXPECTED_HEADERS:
            raise ValueError(f"Unexpected CSV headers: {reader.fieldnames}")
        return [normalize_row(row, source, row_number) for row_number, row in enumerate(reader, 2)]


def build_indexes(rows: list[dict[str, Any]]) -> tuple[dict[str, Any], dict[str, Any], dict[str, Any]]:
    table_index: dict[str, dict[str, Any]] = {}
    field_index: dict[str, dict[str, Any]] = {}
    semantic_key_index: dict[str, dict[str, Any]] = defaultdict(lambda: {"values": Counter(), "fields": []})

    for row in rows:
        table_key = row["table_name"].lower()
        field_key = f"{row['table_name']}.{row['field_name']}".lower()
        table = table_index.setdefault(
            table_key,
            {
                "business_domains": [],
                "table_name": row["table_name"],
                "table_comment": row["table_comment"],
                "field_count": 0,
                "fields": [],
            },
        )
        if row["business_domain"] not in table["business_domains"]:
            table["business_domains"].append(row["business_domain"])
        table["field_count"] += 1
        table["fields"].append(
            {
                "field_name": row["field_name"],
                "field_description": row["field_description"],
                "data_type": row["data_type"],
                "is_required": row["is_required"],
                "atomic_semantics": row["atomic_semantics"],
                "semantic_map": row["semantic_map"],
                "script_judgement_logic": row["script_judgement_logic"],
                "logic_patterns": row["logic_patterns"],
            }
        )
        field_index[field_key] = row
        for key, value in row["semantic_map"].items():
            semantic_key_index[key]["values"][value] += 1
            semantic_key_index[key]["fields"].append(
                {
                    "table_name": row["table_name"],
                    "field_name": row["field_name"],
                    "business_domain": row["business_domain"],
                    "value": value,
                }
            )

    semantic_key_json = {
        key: {"values": dict(value["values"].most_common()), "fields": value["fields"]}
        for key, value in sorted(semantic_key_index.items())
    }
    return dict(sorted(table_index.items())), dict(sorted(field_index.items())), semantic_key_json


def target_overlap(rows: list[dict[str, Any]]) -> dict[str, int] | None:
    target_index_path = ROOT / "references" / "hdw-target-table-structure" / "hdw_target_table_structure.table_index.json"
    if not target_index_path.exists():
        return None
    target_tables_data = json.loads(target_index_path.read_text(encoding="utf-8"))
    target_tables: set[str] = set()
    target_fields: set[tuple[str, str]] = set()
    target_flag_fields: set[tuple[str, str]] = set()
    for table in target_tables_data:
        table_name = table["table_name"].lower()
        target_tables.add(table_name)
        for field in table.get("fields", []):
            field_name = field["column_name"].lower()
            key = (table_name, field_name)
            target_fields.add(key)
            if field_name.endswith("_flag") or "flag" in field_name:
                target_flag_fields.add(key)
    csv_tables = {row["table_name"].lower() for row in rows}
    csv_fields = {(row["table_name"].lower(), row["field_name"].lower()) for row in rows}
    return {
        "target_table_count": len(target_tables),
        "target_field_count": len(target_fields),
        "target_flag_field_count": len(target_flag_fields),
        "overlap_table_count": len(csv_tables & target_tables),
        "overlap_field_count": len(csv_fields & target_fields),
        "covered_target_flag_field_count": len(csv_fields & target_flag_fields),
    }


def write_json(path: Path, value: Any) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def write_jsonl(path: Path, rows: list[dict[str, Any]]) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as handle:
        for row in rows:
            handle.write(json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n")


def write_readme(out_dir: Path, source: Path, metadata: dict[str, Any], top_domains: list[tuple[str, int]], top_tables: list[tuple[str, int]]) -> None:
    text = f"""# HDW FLAG 原子语义标准层

来源文件：`{source}`  
生成时间：`{metadata["generated_at"]}`

## 用途

该知识库来自 `HDW_FLAG_原子语义.csv`，作为后续所有专业 FLAG 校验修复的“原子语义标准层”。它用于解释每个 HDW `*_FLAG` 字段的业务对象、判定主题、取值类型、数据来源、原子判断条件和脚本判定逻辑。

使用它时要注意：本知识库定义“应该如何判定”，但不单独证明 SQL 可执行。生成或修复 SQL 前，仍必须结合 ODS schema manifest、ODS 字段结构、业务系统数据字典和实际数据库样本确认来源已落地。

## 文件说明

- `hdw_flag_atomic_semantics.rows.jsonl`：逐 FLAG 原子语义明细，一行一个字段。
- `hdw_flag_atomic_semantics.table_index.json`：按表名索引字段语义。
- `hdw_flag_atomic_semantics.field_index.json`：按 `table.field` 精确反查原子语义和脚本判定逻辑。
- `hdw_flag_atomic_semantics.semantic_key_index.json`：按原子语义键反查，例如 `业务对象`、`判定主题`、`数据来源`、`判定逻辑`。
- `metadata.json`：规模、覆盖范围、逻辑模式分布和与 HDW 目标结构的重合情况。

## 规模

- FLAG 行数：{metadata["row_count"]}
- 业务域数量：{metadata["business_domain_count"]}
- 表数量：{metadata["table_count"]}
- 表字段数量：{metadata["field_count"]}
- FLAG 字段数量：{metadata["flag_field_count"]}

## 校验修复使用顺序

1. 根据目标表和 FLAG 字段读取 `hdw_flag_atomic_semantics.field_index.json`。
2. 对照 `atomic_semantics` 和 `script_judgement_logic` 判断当前 SQL 是否符合标准语义。
3. 将标准语义拆成数据来源、诊断/检查/检验/医嘱/手术/时间窗口/组合逻辑等依赖。
4. 通过 `ods-table-manifest` 和 `ods-source-table-structure` 确认可执行 ODS 表字段。
5. 再结合对应业务系统数据字典确认源系统字段含义。
6. 如果标准语义明确但 ODS 或源系统未确认落地，输出知识库缺口；不要直接臆造 SQL。

## 典型可复用逻辑

- 诊断编码值域匹配：如 `ICD-10.主诊断 ∈ {...}`。
- 明细存在性判断：如 `EXISTS(检查记录 WHERE 检查项目 ∈ {...})`。
- 检查/检验组合逻辑：如检查命中且检验项目命中。
- 时间窗口判断：如指定小时/分钟/天数内完成。
- 二值 FLAG 取值：`98175` 表示是/命中，`98176` 表示否/未命中或当前不可计算。

## Top 业务域

| 业务域 | FLAG 数 |
|---|---:|
"""
    for domain, count in top_domains:
        text += f"| {domain} | {count} |\n"
    text += "\n## Top 表\n\n| 表 | FLAG 数 |\n|---|---:|\n"
    for table, count in top_tables:
        text += f"| `{table}` | {count} |\n"
    out_dir.joinpath("README.md").write_text(text, encoding="utf-8")


def build(source: Path, out_dir: Path) -> dict[str, Any]:
    rows = read_rows(source)
    table_index, field_index, semantic_key_index = build_indexes(rows)
    out_dir.mkdir(parents=True, exist_ok=True)

    domain_counts = Counter(row["business_domain"] for row in rows)
    table_counts = Counter(row["table_name"] for row in rows)
    logic_pattern_counts = Counter(pattern for row in rows for pattern in row["logic_patterns"])
    semantic_key_counts = Counter(key for row in rows for key in row["semantic_map"].keys())
    overlap = target_overlap(rows)
    metadata: dict[str, Any] = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "row_count": len(rows),
        "business_domain_count": len(domain_counts),
        "table_count": len(table_counts),
        "field_count": len({(row["table_name"].lower(), row["field_name"].lower()) for row in rows}),
        "flag_field_count": sum(1 for row in rows if row["field_name"].upper().endswith("_FLAG") or "FLAG" in row["field_name"].upper()),
        "logic_pattern_distribution": dict(logic_pattern_counts.most_common()),
        "semantic_key_distribution": dict(semantic_key_counts.most_common()),
        "top_business_domains": dict(domain_counts.most_common(30)),
        "top_tables": dict(table_counts.most_common(30)),
        "target_overlap": overlap,
        "files": {
            "rows_jsonl": "hdw_flag_atomic_semantics.rows.jsonl",
            "table_index": "hdw_flag_atomic_semantics.table_index.json",
            "field_index": "hdw_flag_atomic_semantics.field_index.json",
            "semantic_key_index": "hdw_flag_atomic_semantics.semantic_key_index.json",
            "readme": "README.md",
        },
    }

    write_jsonl(out_dir / "hdw_flag_atomic_semantics.rows.jsonl", rows)
    write_json(out_dir / "hdw_flag_atomic_semantics.table_index.json", table_index)
    write_json(out_dir / "hdw_flag_atomic_semantics.field_index.json", field_index)
    write_json(out_dir / "hdw_flag_atomic_semantics.semantic_key_index.json", semantic_key_index)
    write_json(out_dir / "metadata.json", metadata)
    write_readme(out_dir, source, metadata, domain_counts.most_common(20), table_counts.most_common(20))
    return metadata


def main() -> int:
    parser = argparse.ArgumentParser(description="Build HDW FLAG atomic semantics KB from CSV")
    parser.add_argument("--source")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    args = parser.parse_args()

    source = Path(args.source) if args.source else default_source()
    metadata = build(source, Path(args.out_dir))
    print(json.dumps(metadata, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
