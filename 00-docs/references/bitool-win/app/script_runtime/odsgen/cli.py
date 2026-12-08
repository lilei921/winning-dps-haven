"""CLI: generate a v2 ODS SQL from a detail CSV row."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path

from .model import OdsRequest, OdsgenError
from .pipeline import generate_from_ods, generate_from_source_sql


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="odsgen v2：从明细行生成最小 ODS SQL")
    parser.add_argument("--detail", required=True, help="*_指标四层脚本明细.csv")
    parser.add_argument("--code", required=True, help="原子指标代码")
    parser.add_argument("--output", default="", help="输出 SQL 路径；不传则打印")
    parser.add_argument("--source-sql-file", default="", help="DataFactory source_sql 文件（Phase 2a）")
    args = parser.parse_args(argv)

    detail = Path(args.detail)
    with detail.open("r", encoding="utf-8-sig", newline="") as handle:
        row = next((item for item in csv.DictReader(handle) if str(item.get("原子指标代码") or "").strip() == args.code), None)
    if row is None:
        print(f"未找到指标: {args.code}")
        return 2
    hdw_sql = str(row.get("HDW脚本信息") or "")
    ods_sql = str(row.get("ODS脚本信息") or "")
    indicator = {
        "caliber_code": args.code,
        "indicator_name": str(row.get("原子指标名称") or ""),
        "fact_table": str(row.get("事实表") or ""),
    }
    try:
        request = OdsRequest(indicator=indicator, hdw_sql=hdw_sql)
        if args.source_sql_file:
            result = generate_from_source_sql(request, Path(args.source_sql_file).read_text(encoding="utf-8"))
        else:
            result = generate_from_ods(request, ods_sql)
    except OdsgenError as exc:
        print(f"回退: {exc}")
        return 3
    if not result.ok:
        print(f"回退: {result.fallback_reason}")
        return 3
    if args.output:
        Path(args.output).parent.mkdir(parents=True, exist_ok=True)
        Path(args.output).write_text(result.sql, encoding="utf-8")
        print(f"已生成: {args.output} ({result.line_count} 行)")
    else:
        print(result.sql)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
