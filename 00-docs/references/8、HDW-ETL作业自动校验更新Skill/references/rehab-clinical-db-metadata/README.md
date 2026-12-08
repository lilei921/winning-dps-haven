# 卫宁康复临床生态软件数据字典知识库

来源文件：`C:\Users\Administrator\Desktop\卫宁康复临床生态软件V6.0.2507-数据字典.docx`  
生成时间：`2026-06-13T20:57:54`

## 用途

该知识库来自卫宁康复临床生态软件 V6.0.2507 Word 数据字典，用于生成、校验和修复康复、康复治疗、康复评估、患者随访、康复订单、确费记录、治疗师排班和康复闭环相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键、非空约束、默认值、备注和字段中文说明。

## 文件说明

- `rehab_clinical_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `rehab_clinical_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，最适合按表名/字段名检索。
- `rehab_clinical_db_metadata.table_index.json`：按 `wn_rehab.table_name` 建立的表级索引，包含字段列表。
- `rehab_clinical_db_metadata.column_index.json`：按字段名反查出现在哪些康复源系统表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：200
- 字段数量：2967
- 有字段中文名的字段：2873
- 有备注的字段：78
- source schema：`wn_rehab`

## 复用规则

1. 生成或修复康复临床相关逻辑前，先查 `rehab_clinical_db_metadata.table_index.json` 和 `rehab_clinical_db_metadata.fields.jsonl`。
2. 不要仅凭字段名猜逻辑；必须结合字段中文名、字段类型、主键、非空、默认值、备注、表中文名和业务域。
3. 该知识库证明康复临床源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果康复源系统有字段但 ODS/实际库未确认，需要报告“源系统有、ODS 未确认”的知识库缺口。
5. 遇到字段类型转换时，以这里的 `data_type` 为来源参考，并通过回滚执行校验确认转换不报错。

## 字段数最多的表 Top 20

| 表 | 业务域 | 注释 | 字段数 | 主键 |
|---|---|---|---:|---|
| `wn_rehab.RCEIS_RECIPEL_INFO` | 确费/记录/推荐方案/小结 | 医嘱处方 | 71 | recipel_id |
| `wn_rehab.RCEIS_SYNCHRO_PATIENT_TREAT_INFO` | 患者 | 患者就诊表 | 52 |  |
| `wn_rehab.RCEIS_SYS_USER` | RCEIS_SYS_PROTOCOL [] | 系统配置-用户表 | 48 | user_id |
| `wn_rehab.RCEIS_DOCTOR_ADVICE` | 确费/记录/推荐方案/小结 | 医嘱表 | 45 | advice_id |
| `wn_rehab.RCEIS_RESERVATION` | 预约排班 | 患者预约表 | 42 | reservation_id |
| `wn_rehab.RCEIS_CYCLE_NODE_HISTORY_DATA` | 患者 | 康复闭环操作历史 | 41 | id |
| `wn_rehab.CRC_DOC_ADVICE_ORIGINAL` | 申请单 | 医嘱原始表 | 40 | id |
| `wn_rehab.RCEIS_SCHEDULE` | 预约排班 | 排班表 | 39 | schedule_id |
| `wn_rehab.RCEIS_SYNCHRO_PATIENT_INFO` | 患者 | 患者信息表 | 37 | patient_id |
| `wn_rehab.REMR_RECORD` | 量表文书 | 表单记录表 | 36 | record_id |
| `wn_rehab.RCEIS_CONFIRM` | 确费/记录/推荐方案/小结 | 确费记录表 | 33 | confirm_id |
| `wn_rehab.RCEIS_ICF_DICT_INFO` | 系统表 | ICF字典信息表 | 33 | id |
| `wn_rehab.RCEIS_TREAT_NOTE_TEMPLATE` | RCEIS_SYS_PROTOCOL [] | 治疗记录模板表 | 33 | template_id |
| `wn_rehab.RCEIS_TREAT_NOTE` | 确费/记录/推荐方案/小结 | 治疗记录 | 32 | note_id |
| `wn_rehab.RCEIS_PRESCRIBE_ITEM` | 确费/记录/推荐方案/小结 | 补记账处方项目表 | 31 | id |
| `wn_rehab.RCEIS_DC_PATIENT_DOCUMENT` | 量表文书 | 患者量表文书表 | 31 | id |
| `wn_rehab.RCEIS_TREAT_NOTE_DEFAULT` | RCEIS_SYS_PROTOCOL [] | 治疗组项目默认记录配置表 | 29 | id |
| `wn_rehab.RCEIS_CONFIRM_SUMMARY` | 确费/记录/推荐方案/小结 | 阶段小结 | 27 | id |
| `wn_rehab.RCEIS_SCHEDULE_TEMPLATE` | 预约排班 | 排班模板表 | 27 | template_id |
| `wn_rehab.REMR_METADATA` | 量表文书 | 表单数据元 | 26 | metadata_id |

## Top 表业务域分布

| 业务域 | 表数量 |
|---|---:|
| 确费/记录/推荐方案/小结 | 6 |
| 患者 | 3 |
| RCEIS_SYS_PROTOCOL [] | 3 |
| 预约排班 | 3 |
| 量表文书 | 3 |
| 申请单 | 1 |
| 系统表 | 1 |
