# 手麻业务系统数据库元数据知识库

来源文件：`C:\Users\Administrator\Desktop\手麻数据库元数据字典.sql`  
生成时间：`2026-06-13T16:54:42`

## 用途

该知识库来自手麻业务系统 SQL Server 元数据字典，用于生成、校验和修复麻醉/手术/手麻相关 HDW 抽取 SQL 时查证源表、字段、字段类型、主键和字段中文说明。

## 文件说明

- `shouma_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `shouma_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，最适合按表名/字段名检索。
- `shouma_db_metadata.table_index.json`：按 `schema.table` 建立的表级索引。
- `shouma_db_metadata.column_index.json`：按字段名反查出现在哪些表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：320
- 字段数量：6148
- schema 数量：1
- 有表注释的表：105
- 有字段注释的字段：3361

## 复用规则

1. 生成或修复手麻相关逻辑前，先查 `shouma_db_metadata.table_index.json` 和 `shouma_db_metadata.fields.jsonl`。
2. 不要仅凭字段名猜逻辑；必须结合字段中文说明、字段类型、主键和业务上下文。
3. SQL Server 源表字段名大小写保留原始写法；写 PostgreSQL/ODS 脚本时再按实际落地 ODS 字段名转换。
4. 如果该知识库只能证明手麻源库存在某字段，但 ODS 知识库/实际库未落地该字段，需要报告“源系统有、ODS 未确认”的知识库缺口。
5. 遇到字段类型转换时，以这里的 `data_type` 为来源参考，并通过回滚执行校验确认转换不报错。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
| `dbo.TH_BUSI_DOC_ANAES_REC` | 麻醉记录单 | 214 | ANARECORDID |
| `dbo.TH_BUSI_OPERATION_INFO` | 手术信息表 | 181 | REGOPTID |
| `dbo.TH_BUSI_DOC_ANAES_PACU_REC` | 复苏室记录单 | 148 | ID |
| `dbo.TH_BUSI_ANAES_QUALITY_CONTROL` | 麻醉质控表 | 128 | REGOPTID |
| `dbo.TH_BUSI_NOAPPLY_OPERATION_INFO` |  | 112 | REGOPTID |
| `dbo.OP_COST_DTL` |  | 107 | COST_ID |
| `dbo.OP_COST_DTL_YEAR` |  | 107 | COST_ID |
| `dbo.OP_COST_DTL202512022142bak` |  | 105 |  |
| `dbo.TH_BUSI_DOC_NURSE_QUALITY_CONTROL` |  | 101 | REGOPTID |
| `dbo.OP_ORDER_DTL` |  | 99 | ORDER_ID |
| `dbo.OP_ORDER_DTL_YEAR` |  | 99 | ORDER_ID |
| `dbo.OP_COST_DTL_250719` |  | 97 |  |
| `dbo.DT_DRUG_CATALOG` |  | 80 | DRUG_ID |
| `dbo.DT_DRUG_CATALOG_BAK20250718` |  | 76 |  |
| `dbo.TH_BUSI_EVT_DRUG` | 麻醉事件表 | 69 | MEDEVENTID |
| `dbo.TH_BUSI_EVT_DRUG_YEAR` |  | 69 | MEDEVENTID |
| `dbo.TH_BASIC_SYS_PATIENTINFO` |  | 67 | ID |
| `dbo.DT_CHARGE_ITEM` |  | 59 | ITEM_ID, BEID |
| `dbo.TH_BUSI_EVT_IN` | 入量药品事件 | 58 | INEVENTID |
| `dbo.TH_BUSI_EVT_IN_YEAR` |  | 58 | INEVENTID |
