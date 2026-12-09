# 输血映射生成摘要

## 输入文件

- 来源表结构：`C:\Users\shiyi\Desktop\天津一中心\source_输血信息管理系统数据库结构_ocr.md`
- 目标表结构：`C:\Users\shiyi\Desktop\天津一中心\target_HDW表结构说明_输血.md`
- 输出目录：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\transfusion_mapping`

## 输出文件

- 映射 SQL：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\transfusion_mapping\transfusion_mapping_result.sql`
- 映射明细 CSV：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\transfusion_mapping\transfusion_mapping_detail.csv`
- 源结构 JSON：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\transfusion_mapping\transfusion_source_struct.json`
- 源结构 Markdown 归档：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\transfusion_mapping\source_输血信息管理系统数据库结构_ocr.md`
- 目标结构 Markdown 归档：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\transfusion_mapping\target_HDW表结构说明_输血.md`

## 总体覆盖

- 目标字段总数：625
- 已匹配字段：342
- 未匹配字段：283
- 总映射率：54.7%

## 分表映射率

| 目标表 | 表名 | 映射率 | 已匹配/总数 | 未匹配 |
| --- | --- | ---: | ---: | ---: |
| `BLD_TRANSFUSION_REQ` | 输血申请单 | 57.5% | 46/80 | 34 |
| `BLD_TRANSFUSION_REQ_ITEM` | 输血申请项目 | 62.2% | 23/37 | 14 |
| `BLD_TRANSFUSION` | 输血报告 | 76.1% | 54/71 | 17 |
| `BLD_GROUP_TEST` | 血型鉴定 | 65.2% | 43/66 | 23 |
| `BLD_CROSSMATCHING` | 交叉配血 | 82.7% | 43/52 | 9 |
| `BLD_DISPENSE` | 发血 | 80.6% | 50/62 | 12 |
| `BLD_IN_OUT` | 血袋出入库 | 28.1% | 52/185 | 133 |
| `BLD_TRANSFUSION_AR` | 输血不良反应 | 58.3% | 21/36 | 15 |
| `BLD_DICT_TYPE` | 血类型字典表 | 27.8% | 10/36 | 26 |

## 关联补充说明

- 已在每段 SQL 头部增加 `主源表`、`候选源表`、`表关联` 和 `映射率`。
- SQL 正文同步写入显式 `LEFT JOIN ... ON ...`，不再缺失表间关联。
- `Employee`、`BloodType` 两张表在 OCR 中疑似漏识别主键/名称字段，脚本已标注待确认，不直接当作高置信度。
- `BLD_TRANSFUSION_AR` 不良反应表源结构缺少专表，映射率会明显偏低，建议补充不良反应业务表或接口文档。
- `BLD_IN_OUT` 目标字段非常宽，源文档仅覆盖库存/操作记录基础字段，流程扩展字段多为待补充。
