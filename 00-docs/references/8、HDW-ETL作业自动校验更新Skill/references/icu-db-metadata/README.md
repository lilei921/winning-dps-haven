# 重症 ICU 业务系统元数据知识库

来源文件：`C:\Users\Administrator\Desktop\重症表结构说明.csv`  
生成时间：`2026-06-13T17:01:05`

## 用途

该知识库来自重症 ICU 业务系统表结构说明，用于生成、校验和修复重症、ICU、危重症质控相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键、字段中文说明和直接关联关系。

## 文件说明

- `icu_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，最适合按表名/字段名检索。
- `icu_db_metadata.table_index.json`：按 `source_schema.table_name` 建立的表级索引。
- `icu_db_metadata.column_index.json`：按字段名反查出现在哪些 ICU 表。
- `icu_db_metadata.relation_index.json`：直接关联字段索引。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 字段记录数：4581
- 表数量：345
- source schema 数量：1
- 直接关联字段数：0
- AI 生成字段中文名数：0

## 复用规则

1. 生成或修复重症 ICU 相关逻辑前，先查 `icu_db_metadata.table_index.json` 和 `icu_db_metadata.fields.jsonl`。
2. 不要只凭字段名猜逻辑；必须结合字段中文说明、字段类型、主键、直接关联关系和业务上下文。
3. 该知识库证明 ICU 源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果 ICU 源系统有字段但 ODS/实际库未确认，需要报告“源系统有、ODS 未确认”的知识库缺口。
5. 遇到字段类型转换时，以这里的 `data_type` 为来源参考，并通过回滚执行校验确认转换不报错。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
| `ICIS.dbo.ICIS_BUSI_SKIN_RECORD` | 皮肤记录 | 112 | SKIN_RECORD_ID |
| `ICIS.dbo.ICIS_BUSI_SKIN_RECORD_DETAIL` | 皮肤记录详情 | 82 | DETAIL_ID |
| `ICIS.dbo.ICIS_BUSI_ICU_INFO` | 患者ICU信息 | 75 | ICU_RECORD_ID |
| `ICIS.dbo.ICIS_BUSI_ORDER` | 医嘱表 | 68 | ORDER_ID |
| `ICIS.dbo.ICIS_BUSI_CATHETER_RECORD` | 置管记录 | 57 | CATHETER_RECORD_ID |
| `ICIS.dbo.ICIS_HDW_ICU_DATA` | HDW-ICU病人信息表 | 57 | ICU_RECORD_ID |
| `ICIS.dbo.ICIS_BUSI_QUALITY_CONTROL` | 质控信息表 | 52 | ICU_RECORD_ID |
| `ICIS.dbo.ICIS_BUSI_TREATMENT_CRRT_ORDER` | CRRT医嘱表 | 48 | TREATMENT_CRRT_ORDER_ID |
| `ICIS.dbo.ICIS_BUSI_OUTPATIENT_DELIVERY` | 患者出区交接信息 | 45 | ICU_RECORD_ID |
| `ICIS.dbo.ICIS_BUSI_ORDER_PLAN` | 重症医嘱执行计划表(包含实际执行内容) | 43 | ORDER_PLAN_ID |
| `ICIS.dbo.ICIS_BUSI_TREATMENT_CRRT` |  | 43 | TREATMENT_ID |
| `ICIS.dbo.ICIS_BUSI_ARCHIVE_RECORD` | 归档记录表 | 41 | ID |
| `ICIS.dbo.ICIS_BUSI_DAQ_SIGN_RECORD` | 数据采集-患者体征数据表 | 39 | RECORD_ID |
| `ICIS.dbo.ICIS_SYS_USER` | 用户表 | 36 | USERNAME, BEID |
| `ICIS.dbo.ICIS_BUSI_PATIENT` | 患者基本信息 | 34 | PATIENT_ID |
| `ICIS.dbo.ICIS_BUSI_TREATMENT_CRRT_PRE` | CRRT治疗前评估表 | 33 | TREATMENT_ID |
| `ICIS.dbo.ICIS_HIS_DRUG` | HIS药品 | 33 | DRUG_ID |
| `ICIS.dbo.ICIS_BUSI_MONIITEM_RECORD` |  | 32 |  |
| `ICIS.dbo.ICIS_BUSI_MONIITEM_RECORD0716` |  | 31 |  |
| `ICIS.dbo.ICIS_BUSI_MONIITEM_RECORD_20250707_BAK` |  | 31 |  |
