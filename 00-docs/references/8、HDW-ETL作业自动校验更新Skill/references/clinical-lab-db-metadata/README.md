# 临床检验业务系统元数据知识库

来源文件：`C:\Users\Administrator\Desktop\临床检验元数据字典.sql`  
生成时间：`2026-06-13T17:06:44`

## 用途

该知识库来自临床检验 SQL Server 元数据字典，用于生成、校验和修复临床检验、LIS、检验报告、标本、危急值、TAT、质控相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键和字段中文说明。

## 文件说明

- `clinical_lab_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `clinical_lab_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，最适合按表名/字段名检索。
- `clinical_lab_db_metadata.table_index.json`：按 `schema.table` 建立的表级索引，内含字段列表。
- `clinical_lab_db_metadata.column_index.json`：按字段名反查出现在哪些临床检验表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：21
- 字段数量：1310
- schema 数量：1
- 有表注释的表：8
- 有字段注释的字段：1150
- `ALTER TABLE ADD` 补充字段：0

## 复用规则

1. 生成或修复临床检验相关逻辑前，先查 `clinical_lab_db_metadata.table_index.json` 和 `clinical_lab_db_metadata.fields.jsonl`。
2. 不要仅凭字段名猜逻辑；必须结合字段中文说明、字段类型、主键、表说明和业务上下文。
3. 该知识库证明临床检验源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果临床检验源系统有字段但 ODS/实际库未确认，需要报告“源系统有、ODS 未确认”的知识库缺口。
5. 遇到字段类型转换时，以这里的 `data_type` 为来源参考，并通过回滚执行校验确认转换不报错。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
| `dbo.DV_QT_SAMPLE_LIST` |  | 150 | SERIALNO |
| `dbo.DV_QT_REPORT_LIST` |  | 132 | SERIALNO |
| `dbo.DV_QT_PANIC_LIST` |  | 123 | SERIALNO |
| `dbo.DV_RPT_WORKBI_ORDER` | 工作量-按收费项目 | 64 | SERIALNO |
| `dbo.DV_RPT_WORKBI_EXECDOC` | 工作量-按检验人员 | 64 | SERIALNO |
| `dbo.DV_RPT_WORKBI` | 报告工作量模型 | 62 | SERIALNO |
| `dbo.DV_RPT_WORKBI_ITEM` | 工作量-按检验项目 | 62 | SERIALNO |
| `dbo.DV_RPT_WORKBI_ORDER_V2` | 工作量-按收费项目(无临床信息） | 58 | SERIALNO |
| `dbo.DV_RPT_WORKBI_EXECDOC_V2` | 工作量-按检验人员 | 58 | SERIALNO |
| `dbo.DV_RPT_WORKBI_V2` | 报告工作量模型-无临床信息 | 56 | SERIALNO |
| `dbo.DV_RPT_WORKBI_ITEM_V2` | 工作量-按检验项目(无临床信息) | 56 | SERIALNO |
| `dbo.DV_RPT_COLLECTIONWORKBI_ORDER` |  | 50 | ID |
| `dbo.DV_RPT_COLLECTIONWORKBI_ITEM` |  | 50 | ID |
| `dbo.DV_RPT_COLLECTIONWORKBI` |  | 48 | ID |
| `dbo.DV_QT_TAT_LIST` |  | 47 | SERIALNO |
| `dbo.DV_QT_TAT_ITEM_LIST` |  | 47 | SERIALNO |
| `dbo.DV_RPT_COLLECTIONWORKBI_V2` |  | 46 | ID |
| `dbo.DV_RPT_COLLECTIONWORKBI_ORDER_V2` |  | 44 | ID |
| `dbo.DV_RPT_COLLECTIONWORKBI_ITEM_V2` |  | 44 | ID |
| `dbo.DV_QT_SAMPLE_STATIC` |  | 37 | SERIALNO |
