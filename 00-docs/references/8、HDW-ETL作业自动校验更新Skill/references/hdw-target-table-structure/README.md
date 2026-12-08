# HDW 目标表结构知识库

来源文件：`HDW目标表结构.xlsx`  
生成时间：`2026-06-12T21:43:11`

## 文件说明

- `hdw_target_table_structure.fields.jsonl`：逐字段知识库，一行一个字段记录，最适合模型按行检索和局部读取。
- `hdw_target_table_structure.table_index.json`：按 `table_name` 聚合的表级索引，适合先定位表，再回查字段明细。
- `metadata.json`：来源、生成时间、sheet、行数、字段说明。

## 数据规模

- Sheet 数：3
- 字段记录数：12985
- 表数量：201
- 业务域数量：41

## 原始 Sheet

| Sheet | 数据行数 | 列数 |
|---|---:|---:|
| HDW完整表结构 | 9590 | 11 |
| 非flag字段 | 2205 | 11 |
| flag字段 | 1190 | 10 |

## JSONL 字段说明

核心字段：

- `source_sheet` / `source_row`：来源 sheet 和 Excel 行号。
- `folder_name`：原始文件夹名，只有完整表结构 sheet 中有。
- `domain_name`：业务域中文名。
- `table_name` / `table_comment`：目标表名和表中文名。
- `column_name` / `column_comment`：字段名和原始字段描述。
- `column_description`：从字段描述第一行提取的简短描述。
- `term_or_enum`：从“术语或枚举”行提取的枚举信息。
- `note_or_example`：从“注释与示例”行提取的说明。
- `data_type`：字段类型和长度。
- `is_primary_key` / `is_required` / `needs_parse_bool`：布尔化标记。
- `hdw_semantic_mapping`：原始 HDW 语义映射文本。
- `mapping_entries` / `mapping_count`：按分号拆分后的映射条目和数量。
- `encounter_scope`：门诊/住院范围，仅部分 sheet 有。

## 建议检索方式

1. 需要查某张表有哪些字段：先读 `table_index.json`，按 `table_name` 精确匹配。
2. 需要查字段完整描述和语义映射：用 `rg '"table_name":"表名"' hdw_target_table_structure.fields.jsonl` 定位 JSONL 行。
3. 需要找某个字段在哪些表出现：用 `rg '"column_name":"字段名"' hdw_target_table_structure.fields.jsonl`。
4. 需要找 flag 字段：优先筛选 `source_sheet="flag字段"` 或 `column_name` 以 `_FLAG` 结尾。

## 业务域 Top 20

| 业务域 | 字段记录数 |
|---|---:|
| 服务能力与质量安全 | 1054 |
| 肿瘤专业 | 984 |
| 心血管科 | 977 |
| 神经系统专业 | 504 |
| 公共部分 | 492 |
| 麻醉专项 | 483 |
| 临床检验 | 479 |
| 病理检查 | 440 |
| 临床用血 | 426 |
| 门诊专项 | 382 |
| 核心制度专业质量标签 | 358 |
| 肾病专业 | 357 |
| 放射性粒子植入技术 | 322 |
| 肝脏移植 | 313 |
| 肿瘤消融治疗技术 | 308 |
| 药事管理 | 289 |
| 体外膜肺氧合技术 | 288 |
| 肺脏移植 | 287 |
| 院感专业 | 285 |
| 健康体检 | 278 |

## 字段数最多的表 Top 20

| 表名 | 表中文名 | 字段数 | 主键 |
|---|---|---:|---|
| INP_QCTAG_ENCOUNTER | 住院就诊事实记录表 | 484 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID, ENCOUNTER_ID, ENCOUNTER_ID, ENCOUNTER_ID |
| OPER_EXEC_QCTAG_RPT | 手术专项_手术执行统计 | 257 | OPER_EXEC_QCTAG_RPT_ID, HOSP_SCOPE_SOID, SYS_SOID, OPER_EXEC_QCTAG_RPT_ID, HOSP_SCOPE_SOID, SYS_SOID, OPER_EXEC_QCTAG_RPT_ID, HOSP_SCOPE_SOID, SYS_SOID |
| NEU_QCTAG_INP_CI | 神经系统专项_脑梗死 | 188 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID |
| OBS_QCTAG_MATERNAL_REC | 产科分娩_产妇记录表 | 180 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID, ENCOUNTER_ID |
| LTX_QCTAG_SURG_RPT | 肝脏移植技术_手术执行报告 | 173 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID |
| INP_QCTAG_DX | 住院诊断事实记录表 | 165 | DIAGNOSIS_ID, HOSP_SCOPE_SOID, SYS_SOID, DIAGNOSIS_ID |
| RAD_IMPL_QCTAG_SURG_RPT | 放射性粒子技术_植入手术报告 | 147 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID |
| MAHP_QCTAG_ARCHIVE | 病案管理_首页归档汇总 | 145 | MAHP_ID, HOSP_SCOPE_SOID, SYS_SOID, MAHP_ID |
| EMR_QCTAG_INP | 住院病历文书事实表 | 142 | MR_MANAGE_ID, HOSP_SCOPE_SOID, SYS_SOID, MR_MANAGE_ID, HOSP_SCOPE_SOID, SYS_SOID, MR_MANAGE_ID, MR_MANAGE_ID |
| LUTX_QCTAG_SURG_RPT | 肺脏移植技术_手术执行报告 | 141 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID |
| REN_QCTAG_HD_REC | 肾病专业_血液透析治疗记录 | 140 | PD_REC_ID, HOSP_SCOPE_SOID, SYS_SOID, PD_REC_ID, HOSP_SCOPE_SOID, SYS_SOID |
| SURG_EXEC_RECORD | 手术执行记录 | 139 | SURG_EXEC_ID, HOSPITAL_SOID, SYS_SOID |
| SURG_ANES_EXEC_RECORD | 麻醉执行记录 | 132 | ANES_EXEC_ID, HOSPITAL_SOID, SYS_SOID |
| RTX_QCTAG_SURG_RPT | 肾脏移植技术_手术执行报告 | 131 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID |
| HSCT_QCTAG_SURG_RPT | 异基因造血干细胞移植技术_手术执行报告 | 127 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID |
| ICU_QCTAG_ADM | 重症医学专项_入区就诊记录 | 126 | ICU_PATIENT_ID, HOSP_SCOPE_SOID, SYS_SOID, ICU_PATIENT_ID, HOSP_SCOPE_SOID, SYS_SOID |
| OUTP_QCTAG_AE_RPT | 不良事件报告(非护理专业 | 121 | OUTP_AE_RPT_ID, HOSP_SCOPE_SOID, SYS_SOID, OUTP_AE_RPT_ID, HOSP_SCOPE_SOID, SYS_SOID |
| NEU_QCTAG_INP_CAS | 神经系统专项_颈动脉支架置入术 | 119 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID |
| NEU_QCTAG_INP_EP_CSE | 神经系统专项_惊厥性癫痫持续状态 | 119 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID |
| TUM_ABLAT_QCTAG_TRT_RPT | 肿瘤消融治疗_执行记录 | 119 | PROCEDURE_ID, HOSP_SCOPE_SOID, SYS_SOID, PROCEDURE_ID |
