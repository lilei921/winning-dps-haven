# WiNEX 体检中心元数据知识库

来源文件：`C:\Users\Administrator\Desktop\WiNEX-WiNEX体检中心-数据字典.docx`  
生成时间：`2026-06-13T17:12:10`

## 用途

该知识库来自 WiNEX 体检中心 Word 数据字典，用于生成、校验和修复体检、健康体检、体检报告、体检套餐、导检、危急值、医技报告、体检检验/检查相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键和字段中文说明。

## 文件说明

- `winex_pe_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `winex_pe_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，最适合按表名/字段名检索。
- `winex_pe_db_metadata.table_index.json`：按 `winex_pe.table_name` 建立的表级索引，内含字段列表。
- `winex_pe_db_metadata.column_index.json`：按字段名反查出现在哪些体检中心表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：199
- 字段数量：3371
- 有字段中文名的字段：3371
- 有备注的字段：1525
- source schema：`winex_pe`

## 复用规则

1. 生成或修复体检中心相关逻辑前，先查 `winex_pe_db_metadata.table_index.json` 和 `winex_pe_db_metadata.fields.jsonl`。
2. 不要仅凭字段名猜逻辑；必须结合字段中文名、字段类型、主键、备注、表中文名和业务上下文。
3. 该知识库证明 WiNEX 体检中心源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果体检中心源系统有字段但 ODS/实际库未确认，需要报告“源系统有、ODS 未确认”的知识库缺口。
5. 遇到字段类型转换时，以这里的 `data_type` 为来源参考，并通过回滚执行校验确认转换不报错。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
| `winex_pe.PE_REPORT` | 体检报告 | 78 | PE_REPORT_ID |
| `winex_pe.PE_ENCOUNTER` | 体检就诊 | 67 | ENCOUNTER_ID |
| `winex_pe.PE_CARD` | 体检卡 | 58 | PE_CARD_ID |
| `winex_pe.PE_ORDER_ITEM` | 体检就诊项目 | 53 | PE_ORDER_ITEM_ID |
| `winex_pe.PE_PERSON_MED_HISTORY` | 体检人员病史 | 52 | PERSON_ID |
| `winex_pe.PE_COMPANY` | 体检单位 | 51 | ORG_ID |
| `winex_pe.PE_APPOINTMENT` | 体检预约信息 | 47 | PE_APPOINTMENT_ID |
| `winex_pe.PE_PERSON` | 体检档案信息 | 44 | PERSON_ID |
| `winex_pe.PE_PERSON_MED_HISTORY_RECORD` | 体检人员病史记录 | 42 | PE_PERSON_MED_HISTORY_RECORD_ID |
| `winex_pe.PE_COMPANY_GROUP` | 体检单位分组 | 37 | PE_COMPANY_GROUP_ID |
| `winex_pe.PE_ITEM` | 体检项目 | 36 | PE_ITEM_ID |
| `winex_pe.PE_MEDTECH_REPORT` | 体检医技报告 | 35 | MEDTECH_RPT_ID |
| `winex_pe.PE_PACKAGE` | 体检套餐 | 34 | PE_PACKAGE_ID |
| `winex_pe.PE_CRITICAL_REPORT` | 体检危急值报告 | 33 | PE_CRITICAL_REPORT_ID |
| `winex_pe.PE_SERVICE` | 体检服务 | 33 | PS_ID |
| `winex_pe.PE_BARCODE` | 体检条码 | 32 | PE_BARCODE_ID |
| `winex_pe.PE_ITEM_NODE` | 体检项目结果节点 | 31 | PE_ITEM_NODE_ID |
| `winex_pe.PE_REPORT_DISEASE` | 体检报告异常疾病 | 31 | PE_REPORT_DISEASE_ID |
| `winex_pe.PE_RIS_REPORT` | 体检检查报告 | 30 | PE_RIS_REPORT_ID |
| `winex_pe.PE_COMPANY_APP_CONFIG` | 单位预约配置 | 30 | PE_COMPANY_APP_CONFIG_ID |
