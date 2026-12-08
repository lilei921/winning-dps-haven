from __future__ import annotations

import argparse
import json
from datetime import datetime
from pathlib import Path
from typing import Any, Callable

from .core.datasource_config import load_config
from .core.layer_executor import build_layer_consistency_rows, run_layer_checks
from .core.project_paths import TOOL_PROJECT_ROOT, normalize_project_root, resolve_optional_project_path, resolve_project_path
from .core.sql_files import index_sql_files


TOOL_ROOT = TOOL_PROJECT_ROOT
DEFAULT_CONFIG_PATH = TOOL_ROOT / "config" / "datasource.json"
DEFAULT_OUTPUT_ROOT = TOOL_ROOT / "output"


def split_indicator_codes(values: list[str] | None) -> list[str]:
    codes: list[str] = []
    for value in values or []:
        for item in str(value or "").split(","):
            code = item.strip()
            if code and code not in codes:
                codes.append(code)
    return codes


def load_params(params_json: str = "", params_file: str | Path | None = None, project_root: str | Path | None = None) -> dict[str, Any]:
    params: dict[str, Any] = {}
    if params_file:
        params.update(json.loads(resolve_project_path(params_file, project_root).read_text(encoding="utf-8")))
    if params_json:
        params.update(json.loads(params_json))
    return params


def default_output_dir(project_root: str | Path | None = None) -> Path:
    return resolve_project_path("output", project_root) / f"layer-consistency-{datetime.now().strftime('%Y%m%d-%H%M%S')}"


def run_layer_value_consistency(
    sql_dir: str | Path,
    config_path: str | Path = DEFAULT_CONFIG_PATH,
    output_dir: str | Path | None = None,
    params: dict[str, Any] | None = None,
    indicator_codes: list[str] | None = None,
    connect_func: Callable[..., Any] | None = None,
    project_root: str | Path | None = None,
) -> dict[str, Any]:
    project_root_path = normalize_project_root(project_root)
    config_path = resolve_project_path(config_path, project_root_path)
    sql_dir = resolve_project_path(sql_dir, project_root_path)
    config = load_config(config_path)
    sql_index = index_sql_files(sql_dir, project_root=project_root_path)
    if not sql_index:
        raise ValueError(f"未找到可识别的四层 SQL 文件: {sql_dir}")

    requested_codes = split_indicator_codes(indicator_codes)
    if requested_codes:
        missing_codes = [code for code in requested_codes if code not in sql_index]
        if missing_codes:
            raise ValueError(f"未找到指定指标四层 SQL: {', '.join(missing_codes)}")
        sql_index = {code: sql_index[code] for code in requested_codes}

    output_path = resolve_optional_project_path(output_dir, project_root_path) or default_output_dir(project_root_path)
    layer_results = run_layer_checks(
        sql_index,
        config=config,
        output_dir=output_path,
        params=params or {},
        connect_func=connect_func,
    )
    consistency_rows = build_layer_consistency_rows(layer_results)
    consistent_count = sum(1 for row in consistency_rows if row.get("is_consistent") == "是")

    return {
        "output_dir": str(output_path),
        "indicator_count": len(sql_index),
        "layer_count": len(layer_results),
        "consistent_count": consistent_count,
        "inconsistent_count": len(consistency_rows) - consistent_count,
        "layer_results_path": str(output_path / "layer_check_results.json"),
        "consistency_json_path": str(output_path / "layer_consistency_results.json"),
        "consistency_csv_path": str(output_path / "layer_consistency_results.csv"),
        "consistency_markdown_path": str(output_path / "layer_consistency_results.md"),
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="基于指标四层计算 SQL 校验 ADS/DWS/HDW/ODS 结果值是否一致")
    parser.add_argument("--sql-dir", required=True, help="包含 *_four_end_sql.md/.sql 的目录")
    parser.add_argument("--config", default="config/datasource.json", help="独立数据库数据源配置 JSON，默认 config/datasource.json")
    parser.add_argument("--output", help="输出目录，默认写入 output/layer-consistency-时间戳")
    parser.add_argument("--indicator-code", action="append", default=[], help="只校验指定指标，可重复传入")
    parser.add_argument("--indicator-codes", action="append", default=[], help="逗号分隔的指标代码列表")
    parser.add_argument("--start", default="", help="@kssj 开始日期")
    parser.add_argument("--end", default="", help="@jssj 结束日期")
    parser.add_argument("--hospital-key", default="-1", help="@hospital_key，默认 -1")
    parser.add_argument("--hospital-soid", default="-1", help="@hospital_soid，多个值用逗号分隔，默认 -1")
    parser.add_argument("--params-json", default="", help="补充 SQL 参数 JSON，会覆盖同名默认参数")
    parser.add_argument("--params-file", help="补充 SQL 参数 JSON 文件，会先于 --params-json 读取")
    parser.add_argument("--project-root", default=str(TOOL_ROOT), help="工具项目路径，相对文件路径都基于该目录解析")
    return parser


def main(argv=None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    params = {
        "start": args.start,
        "end": args.end,
        "hospital_key": args.hospital_key,
        "hospital_soid": args.hospital_soid,
    }
    params.update(load_params(args.params_json, args.params_file, project_root=args.project_root))
    result = run_layer_value_consistency(
        sql_dir=args.sql_dir,
        config_path=args.config,
        output_dir=args.output,
        params=params,
        indicator_codes=[*args.indicator_code, *args.indicator_codes],
        project_root=args.project_root,
    )
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
