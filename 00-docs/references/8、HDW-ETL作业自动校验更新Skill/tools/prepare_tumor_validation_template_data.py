import csv
import json
import sys
from pathlib import Path


def clean(value):
    if value is None:
        return ""
    value = str(value).strip()
    return "" if value == "/" else value


def main():
    if len(sys.argv) != 3:
        raise SystemExit("usage: prepare_tumor_validation_template_data.py <source_csv> <output_json>")

    source_csv = Path(sys.argv[1])
    output_json = Path(sys.argv[2])

    rows = []
    with source_csv.open("r", encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        for index, row in enumerate(reader, start=1):
            indicator_name = clean(row.get("指标中文名")) or clean(row.get("发文指标名称"))
            source_system = clean(row.get("源系统/源主题表"))
            dependent_dict = clean(row.get("依赖数据字典 DICT"))
            dependent_terms = clean(row.get("依赖标准术语 TERM"))
            source_fields = []
            for key in ["源系统/源主题表", "事件时间字段", "主实体", "事实粒度", "唯一键"]:
                value = clean(row.get(key))
                if value:
                    source_fields.append(f"{key}: {value}")

            rows.append(
                {
                    "序号": index,
                    "专业": clean(row.get("专业")) or "肿瘤专业",
                    "指标编码": clean(row.get("指标编码")),
                    "指标名称": indicator_name,
                    "指标类型": clean(row.get("指标类型")),
                    "发文指标名称": clean(row.get("发文指标名称")),
                    "政策要求": clean(row.get("定义（原文）")),
                    "政策计算公式": clean(row.get("计算公式（原文）")),
                    "政策说明": clean(row.get("说明（原文）")),
                    "指标意义": clean(row.get("意义（原文）")),
                    "业务规范": clean(row.get("业务口径-业务逻辑")) or clean(row.get("标签需求")) or "待质控科结合医院业务流程确认",
                    "业务计算标准": clean(row.get("业务口径-计算方式")),
                    "业务筛选条件": clean(row.get("业务口径-筛选条件（三段式）")),
                    "统计口径": clean(row.get("业务口径-计算方式")) or clean(row.get("计算公式（原文）")),
                    "统计时间": clean(row.get("业务口径-统计时间")),
                    "事件时间字段": clean(row.get("事件时间字段")),
                    "数据来源系统": source_system or "需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名",
                    "数据来源明细字段": "\n".join(source_fields) if source_fields else "待结合实际SQL依赖、ODS落地字段补充",
                    "依赖的数据字典": dependent_dict or "待确认",
                    "依赖标准术语": dependent_terms or "待确认",
                    "标签需求": clean(row.get("标签需求")),
                    "主实体": clean(row.get("主实体")),
                    "事实粒度": clean(row.get("事实粒度")),
                    "唯一键": clean(row.get("唯一键")),
                    "是否出数": "否：未完成现场数据库HDW_FLAG出数查询；需按HDW表和HDW_FLAG字段统计98175命中数、98176未命中数和其他非空异常值数后填写是或否；只有98175计为命中。",
                    "ADS结果": "",
                    "DWS结果": "",
                    "HDW结果": "",
                    "数据质量问题": "待执行 ADS/DWS/HDW/ODS 分层校验后填写",
                    "是否需要改造": "待判断",
                    "改造类型": "待判断",
                    "改造方式": "待结合数据质量原因确认",
                    "协同建议": "先由质控科核对政策口径和业务计算标准，再联合医务科确认数据质量问题和改造方案。",
                    "质控科核对状态": "待核对",
                    "医务科核对状态": "待核对",
                    "流水线核对状态": "待校验",
                    "分析维度": clean(row.get("分析维度")),
                    "Gap标志": clean(row.get("Gap 标志")),
                    "备注": clean(row.get("备注")),
                }
            )

    output_json.parent.mkdir(parents=True, exist_ok=True)
    output_json.write_text(
        json.dumps({"source_csv": str(source_csv), "record_count": len(rows), "rows": rows}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(json.dumps({"output_json": str(output_json), "record_count": len(rows)}, ensure_ascii=False))


if __name__ == "__main__":
    main()
