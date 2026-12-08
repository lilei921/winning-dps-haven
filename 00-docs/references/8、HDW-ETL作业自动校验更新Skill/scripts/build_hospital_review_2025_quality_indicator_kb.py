#!/usr/bin/env python3
"""Build a local JSONL knowledge base from the 2025 hospital review indicator CSV."""

from __future__ import annotations

from collections import Counter, defaultdict
from datetime import datetime
import argparse
import csv
import json
from pathlib import Path
from typing import Any


DEFAULT_OUT_DIR = Path(__file__).resolve().parents[1] / "references" / "hospital-review-2025-quality-indicators"

COLUMN_MAP = {
    "专业": "specialty",
    "发文指标名称": "published_indicator_name",
    "定义（原文）": "definition_original",
    "计算公式（原文）": "formula_original",
    "说明（原文）": "explanation_original",
    "意义（原文）": "meaning_original",
    "业务域代码": "business_domain_code",
    "业务域中文名": "business_domain_name",
    "业务场景代码": "business_scenario_code",
    "业务场景中文名": "business_scenario_name",
    "业务活动代码": "business_activity_code",
    "业务活动中文名": "business_activity_name",
    "度量对象代码": "measure_object_code",
    "度量对象名称": "measure_object_name",
    "度量方式代码": "measure_method_code",
    "度量方式名称": "measure_method_name",
    "修饰词后缀": "modifier_suffix_code",
    "修饰词后缀名称": "modifier_suffix_name",
    "指标编码": "indicator_code",
    "指标中文名": "indicator_name",
    "原子指标名称": "atomic_indicator_name",
    "指标类型": "indicator_type",
    "分子指标编码": "numerator_indicator_code",
    "分母指标编码": "denominator_indicator_code",
    "单位（UNIT_CODE）": "unit_code",
    "单位名称": "unit_name",
    "业务口径-统计时间": "biz_stat_time",
    "事件时间字段": "event_time_field",
    "业务口径-业务逻辑": "biz_logic",
    "业务口径-计算方式": "biz_calculation",
    "业务口径-筛选条件（三段式）": "biz_filter_condition",
    "标签需求": "tag_requirement",
    "依赖标准术语 TERM": "dependent_terms",
    "依赖数据字典 DICT": "dependent_dicts",
    "Gap 标志": "gap_flag",
    "主实体": "main_entity",
    "事实粒度": "fact_grain",
    "唯一键": "unique_key",
    "源系统/源主题表": "source_system_or_subject_table",
    "分析维度": "analysis_dimensions",
    "实时属性": "realtime_attribute",
    "备注": "remark",
    "NLP修饰词后缀代码": "nlp_modifier_suffix_code",
    "数据获取方式": "data_acquisition_method",
    "NLP修饰词中文名/说明": "nlp_modifier_name_or_desc",
}

SLASH_NULLS = {"", "/", "／", "无", "null", "NULL", "None"}


def clean(value: Any) -> str | None:
    if value is None:
        return None
    if isinstance(value, str):
        value = value.replace("\r\n", "\n").replace("\r", "\n").strip()
        return value if value else None
    return str(value)


def normalized_value(value: Any) -> str | None:
    value = clean(value)
    if value is None:
        return None
    return None if value in SLASH_NULLS else value


def is_yes(value: Any) -> bool:
    return clean(value) == "是"


def split_list(value: Any) -> list[str]:
    value = normalized_value(value)
    if not value:
        return []
    parts = []
    for chunk in str(value).replace("\n", ";").replace("；", ";").split(";"):
        chunk = chunk.strip()
        if chunk and chunk not in SLASH_NULLS:
            parts.append(chunk)
    return parts


def read_csv_rows(source: Path) -> list[dict[str, Any]]:
    with source.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        rows = []
        for source_row, raw in enumerate(reader, start=2):
            normalized = {COLUMN_MAP.get(key, key): clean(value) for key, value in raw.items()}
            record = {
                "source_row": source_row,
                "specialty": normalized.get("specialty"),
                "published_indicator_name": normalized.get("published_indicator_name"),
                "definition_original": normalized.get("definition_original"),
                "formula_original": normalized.get("formula_original"),
                "explanation_original": normalized.get("explanation_original"),
                "meaning_original": normalized.get("meaning_original"),
                "business_domain_code": normalized.get("business_domain_code"),
                "business_domain_name": normalized.get("business_domain_name"),
                "business_scenario_code": normalized.get("business_scenario_code"),
                "business_scenario_name": normalized.get("business_scenario_name"),
                "business_activity_code": normalized.get("business_activity_code"),
                "business_activity_name": normalized.get("business_activity_name"),
                "measure_object_code": normalized.get("measure_object_code"),
                "measure_object_name": normalized.get("measure_object_name"),
                "measure_method_code": normalized.get("measure_method_code"),
                "measure_method_name": normalized.get("measure_method_name"),
                "modifier_suffix_code": normalized.get("modifier_suffix_code"),
                "modifier_suffix_name": normalized.get("modifier_suffix_name"),
                "indicator_code": normalized.get("indicator_code"),
                "indicator_name": normalized.get("indicator_name"),
                "atomic_indicator_name": normalized.get("atomic_indicator_name"),
                "indicator_type": normalized.get("indicator_type"),
                "numerator_indicator_code": normalized_value(normalized.get("numerator_indicator_code")),
                "denominator_indicator_code": normalized_value(normalized.get("denominator_indicator_code")),
                "unit_code": normalized_value(normalized.get("unit_code")),
                "unit_name": normalized_value(normalized.get("unit_name")),
                "biz_stat_time": normalized_value(normalized.get("biz_stat_time")),
                "event_time_field": normalized_value(normalized.get("event_time_field")),
                "biz_logic": normalized_value(normalized.get("biz_logic")),
                "biz_calculation": normalized_value(normalized.get("biz_calculation")),
                "biz_filter_condition": normalized_value(normalized.get("biz_filter_condition")),
                "tag_requirement": normalized_value(normalized.get("tag_requirement")),
                "dependent_terms": normalized_value(normalized.get("dependent_terms")),
                "dependent_term_entries": split_list(normalized.get("dependent_terms")),
                "dependent_dicts": normalized_value(normalized.get("dependent_dicts")),
                "dependent_dict_entries": split_list(normalized.get("dependent_dicts")),
                "gap_flag": normalized_value(normalized.get("gap_flag")),
                "has_gap": normalized_value(normalized.get("gap_flag")) is not None,
                "main_entity": normalized_value(normalized.get("main_entity")),
                "fact_grain": normalized_value(normalized.get("fact_grain")),
                "unique_key": normalized_value(normalized.get("unique_key")),
                "source_system_or_subject_table": normalized_value(normalized.get("source_system_or_subject_table")),
                "source_entries": split_list(normalized.get("source_system_or_subject_table")),
                "analysis_dimensions": normalized_value(normalized.get("analysis_dimensions")),
                "analysis_dimension_entries": split_list(normalized.get("analysis_dimensions")),
                "realtime_attribute": normalized.get("realtime_attribute"),
                "is_realtime": is_yes(normalized.get("realtime_attribute")),
                "remark": normalized_value(normalized.get("remark")),
                "nlp_modifier_suffix_code": normalized_value(normalized.get("nlp_modifier_suffix_code")),
                "data_acquisition_method": normalized_value(normalized.get("data_acquisition_method")),
                "nlp_modifier_name_or_desc": normalized_value(normalized.get("nlp_modifier_name_or_desc")),
            }
            rows.append(record)
    return rows


def build_indicator_index(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    by_code: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        by_code[row.get("indicator_code") or f"<NO_CODE_ROW_{row['source_row']}>"].append(row)

    index = []
    for code, items in sorted(by_code.items()):
        first = items[0]
        index.append(
            {
                "indicator_code": code,
                "indicator_name": first.get("indicator_name"),
                "published_indicator_names": sorted(
                    {item.get("published_indicator_name") for item in items if item.get("published_indicator_name")}
                ),
                "specialties": sorted({item.get("specialty") for item in items if item.get("specialty")}),
                "indicator_types": sorted({item.get("indicator_type") for item in items if item.get("indicator_type")}),
                "business_domains": sorted(
                    {item.get("business_domain_name") for item in items if item.get("business_domain_name")}
                ),
                "business_domain_codes": sorted(
                    {item.get("business_domain_code") for item in items if item.get("business_domain_code")}
                ),
                "measure_object": first.get("measure_object_name"),
                "measure_method": first.get("measure_method_name"),
                "unit_code": first.get("unit_code"),
                "unit_name": first.get("unit_name"),
                "numerator_indicator_codes": sorted(
                    {item.get("numerator_indicator_code") for item in items if item.get("numerator_indicator_code")}
                ),
                "denominator_indicator_codes": sorted(
                    {item.get("denominator_indicator_code") for item in items if item.get("denominator_indicator_code")}
                ),
                "dependent_terms": sorted({term for item in items for term in item.get("dependent_term_entries", [])}),
                "dependent_dicts": sorted({term for item in items for term in item.get("dependent_dict_entries", [])}),
                "main_entities": sorted({item.get("main_entity") for item in items if item.get("main_entity")}),
                "source_entries": sorted({source for item in items for source in item.get("source_entries", [])}),
                "analysis_dimensions": sorted({dim for item in items for dim in item.get("analysis_dimension_entries", [])}),
                "row_count": len(items),
                "source_rows": [item["source_row"] for item in items],
            }
        )
    return index


def dependency_index(rows: list[dict[str, Any]]) -> dict[str, list[dict[str, Any]]]:
    terms: dict[str, list[dict[str, Any]]] = defaultdict(list)
    dicts: dict[str, list[dict[str, Any]]] = defaultdict(list)
    sources: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        ref = {
            "indicator_code": row.get("indicator_code"),
            "indicator_name": row.get("indicator_name"),
            "published_indicator_name": row.get("published_indicator_name"),
            "specialty": row.get("specialty"),
            "source_row": row.get("source_row"),
        }
        for term in row.get("dependent_term_entries", []):
            terms[term].append(ref)
        for item in row.get("dependent_dict_entries", []):
            dicts[item].append(ref)
        for source in row.get("source_entries", []):
            sources[source].append(ref)
    return {
        "terms": [{"name": key, "indicator_count": len(value), "indicators": value} for key, value in sorted(terms.items())],
        "dicts": [{"name": key, "indicator_count": len(value), "indicators": value} for key, value in sorted(dicts.items())],
        "sources": [{"name": key, "indicator_count": len(value), "indicators": value} for key, value in sorted(sources.items())],
    }


def write_json(path: Path, value: Any) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def write_jsonl(path: Path, rows: list[dict[str, Any]]) -> None:
    with path.open("w", encoding="utf-8", newline="\n") as handle:
        for row in rows:
            handle.write(json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n")


def readme_text(source: Path, metadata: dict[str, Any], rows: list[dict[str, Any]], index: list[dict[str, Any]]) -> str:
    specialty_counts = Counter(row.get("specialty") for row in rows if row.get("specialty")).most_common(30)
    type_counts = Counter(row.get("indicator_type") for row in rows if row.get("indicator_type")).most_common()
    domain_counts = Counter(row.get("business_domain_name") for row in rows if row.get("business_domain_name")).most_common(20)
    source_counts = Counter(source for row in rows for source in row.get("source_entries", [])).most_common(20)

    text = f"""# 三级医院评审（2025年版）质量指标知识库

来源文件：`{source.name}`  
生成时间：`{metadata["generated_at"]}`

## 文件说明

- `hospital_review_2025_quality_indicators.records.jsonl`：逐指标记录知识库，一行一个 CSV 记录。
- `hospital_review_2025_quality_indicators.indicator_index.json`：按 `indicator_code` 聚合的指标索引。
- `hospital_review_2025_quality_indicators.dependency_index.json`：按依赖术语、依赖字典、来源系统/主题表聚合的依赖索引。
- `metadata.json`：来源、生成时间、规模统计和字段说明。

## 数据规模

- CSV 记录数：{metadata["row_count"]}
- 指标编码数：{metadata["indicator_count"]}
- 专业/章节数：{metadata["specialty_count"]}
- 业务域数：{metadata["business_domain_count"]}
- 依赖术语项数：{metadata["term_dependency_count"]}
- 依赖字典项数：{metadata["dict_dependency_count"]}
- 来源项数：{metadata["source_dependency_count"]}

## JSONL 字段说明

核心字段：

- `specialty`：专业/章节。
- `published_indicator_name`：发文指标名称。
- `definition_original` / `formula_original` / `explanation_original` / `meaning_original`：原文定义、公式、说明、意义。
- `business_domain_code/name`、`business_scenario_code/name`、`business_activity_code/name`：业务域、场景、活动。
- `measure_object_code/name`、`measure_method_code/name`：度量对象和度量方式。
- `modifier_suffix_code/name`：修饰词后缀。
- `indicator_code` / `indicator_name`：指标编码和指标中文名。
- `atomic_indicator_name` / `indicator_type`：原子指标名称、指标类型。
- `numerator_indicator_code` / `denominator_indicator_code`：分子、分母指标编码。
- `unit_code` / `unit_name`：单位。
- `biz_stat_time` / `event_time_field` / `biz_logic` / `biz_calculation` / `biz_filter_condition`：业务口径。
- `dependent_term_entries` / `dependent_dict_entries`：拆分后的依赖术语和数据字典。
- `main_entity` / `fact_grain` / `unique_key`：主实体、事实粒度、唯一键。
- `source_entries`：拆分后的源系统/源主题表。
- `analysis_dimension_entries`：拆分后的分析维度。
- `is_realtime`：实时属性是否为“是”。

## 建议检索方式

1. 查某个指标：先读 `indicator_index.json`，按 `indicator_code` 或 `indicator_name` 定位。
2. 查原文定义/公式/口径：用 `rg '"indicator_code":"指标编码"' hospital_review_2025_quality_indicators.records.jsonl`。
3. 查某个来源表服务哪些指标：读 `dependency_index.json` 的 `sources`，或用 `rg '来源表名' records.jsonl`。
4. 查依赖字典或术语：读 `dependency_index.json` 的 `dicts` / `terms`。

## 指标类型分布

| 指标类型 | 记录数 |
|---|---:|
"""
    for item, count in type_counts:
        text += f"| {item} | {count} |\n"

    text += "\n## 专业/章节 Top 30\n\n| 专业/章节 | 记录数 |\n|---|---:|\n"
    for item, count in specialty_counts:
        text += f"| {item} | {count} |\n"

    text += "\n## 业务域 Top 20\n\n| 业务域 | 记录数 |\n|---|---:|\n"
    for item, count in domain_counts:
        text += f"| {item} | {count} |\n"

    text += "\n## 来源系统/主题表 Top 20\n\n| 来源 | 记录数 |\n|---|---:|\n"
    for item, count in source_counts:
        text += f"| {item} | {count} |\n"

    text += "\n## 指标索引样例\n\n| 指标编码 | 指标名称 | 类型 | 专业/章节 |\n|---|---|---|---|\n"
    for item in index[:20]:
        text += (
            f"| {item['indicator_code']} | {item.get('indicator_name') or ''} | "
            f"{';'.join(item.get('indicator_types') or [])} | {';'.join(item.get('specialties') or [])} |\n"
        )
    return text


def build(source: Path, out_dir: Path) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    rows = read_csv_rows(source)
    index = build_indicator_index(rows)
    deps = dependency_index(rows)

    records_path = out_dir / "hospital_review_2025_quality_indicators.records.jsonl"
    index_path = out_dir / "hospital_review_2025_quality_indicators.indicator_index.json"
    deps_path = out_dir / "hospital_review_2025_quality_indicators.dependency_index.json"
    metadata_path = out_dir / "metadata.json"
    readme_path = out_dir / "README.md"

    metadata = {
        "source_file": str(source),
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "format_version": 1,
        "encoding": "utf-8-sig",
        "delimiter": ",",
        "row_count": len(rows),
        "indicator_count": len(index),
        "specialty_count": len({row.get("specialty") for row in rows if row.get("specialty")}),
        "business_domain_count": len({row.get("business_domain_name") for row in rows if row.get("business_domain_name")}),
        "term_dependency_count": len(deps["terms"]),
        "dict_dependency_count": len(deps["dicts"]),
        "source_dependency_count": len(deps["sources"]),
        "columns": list(rows[0].keys()) if rows else [],
        "files": {
            "records_jsonl": str(records_path),
            "indicator_index_json": str(index_path),
            "dependency_index_json": str(deps_path),
            "readme_md": str(readme_path),
        },
    }

    write_jsonl(records_path, rows)
    write_json(index_path, index)
    write_json(deps_path, deps)
    write_json(metadata_path, metadata)
    readme_path.write_text(readme_text(source, metadata, rows, index), encoding="utf-8")

    return {
        "source": str(source),
        "out_dir": str(out_dir),
        "rows": metadata["row_count"],
        "indicators": metadata["indicator_count"],
        "specialties": metadata["specialty_count"],
        "business_domains": metadata["business_domain_count"],
        "terms": metadata["term_dependency_count"],
        "dicts": metadata["dict_dependency_count"],
        "sources": metadata["source_dependency_count"],
        "files": [path.name for path in sorted(out_dir.iterdir())],
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Build 2025 hospital review quality-indicator local knowledge base")
    parser.add_argument("--source", help="source csv; defaults to Desktop/*2025*.csv")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT_DIR))
    return parser


def main() -> int:
    args = build_parser().parse_args()
    if args.source:
        source = Path(args.source)
    else:
        source = next(path for path in (Path.home() / "Desktop").glob("*.csv") if "2025" in path.name)
    result = build(source, Path(args.out_dir))
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
