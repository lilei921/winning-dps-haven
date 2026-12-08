# 三方业务数据字典知识库

来源文件：`C:\Users\Administrator\Desktop\三方业务数据字典.xlsx`  
生成时间：`2026-06-13T20:00:16`

## 用途

该知识库来自桌面 `三方业务数据字典.xlsx`。当 HDW 抽取逻辑涉及三方业务系统时，应优先查看本知识库，并优先从三方业务结果表取数；只有结果表缺失必要字段或语义证据不足时，才回退到原始业务过程表，并在交付说明中写明原因。

## 文件说明

- `third_party_business_metadata.fields.jsonl`：逐字段明细，一行一个字段。
- `third_party_business_metadata.tables.jsonl`：逐表概要，一行一张表。
- `third_party_business_metadata.table_index.json`：按 `schema.table` 建立表索引。
- `third_party_business_metadata.column_index.json`：按字段名反查字段出现位置。
- `third_party_business_metadata.relation_index.json`：直接关联字段索引，记录三方字段到目标 ODS/表/字段的关系。
- `third_party_business_metadata.result_table_index.json`：按表名/表注释规则识别出的三方结果表索引。
- `metadata.json`：来源、生成时间、表/字段规模、结果表数量等元数据。

## 复用规则

1. 涉及三方业务系统时，先查 `third_party_business_metadata.result_table_index.json`，优先选择三方结果表。
2. 结果表字段不足时，再查 `fields.jsonl` 和 `column_index.json` 寻找字段证据；不要仅凭字段名猜测映射。
3. `direct_relation_index.json` 里的三方到 ODS 关系可作为落地链路证据，但不能替代字段语义核对。
4. 三方表都来自中间库 `public` schema；写 HDW SQL 时仍需按实际落地库/schema 使用完整限定名。
5. 如果选择非结果表作为来源，必须说明结果表为什么不可用。

## 数据规模

- 表数量：280
- 字段数量：13270
- 结果表数量：201
- 直接关联字段数量：0
- 有字段中文说明的字段数量：8449

## Schema 分布

| schema | 表数量 |
|---|---:|
| `public` | 280 |

## 字段数最多的表 Top 20

| 表 | 中文说明 | 字段数 | 主键 | 是否结果表 |
|---|---|---:|---|---|
| `public.DRGS_MAIN` | DRGS 首页信息 | 245 | DRGS_MAIN_ID, HOSPITAL_SOID, SYS_SOID | 是 |
| `public.DRGS_ICD_SURG` | DRGS 首页手术及操作分类列表 | 212 | DRGS_ICD_OPERATION_ID, HOSPITAL_SOID, SYS_SOID | 是 |
| `public.BLD_IN_OUT` | 血袋出入库 | 192 | BLD_IN_OUT_ID, HOSPITAL_SOID, SYS_SOID | 否 |
| `public.MEDTECH_RIS_REPORT` | 检查医技报告 | 129 |  | 是 |
| `public.ONC_QCTAG_INP_CC` |  | 123 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID | 是 |
| `public.MEDTECH_LIS_QCTAG_SAMPLE` |  | 122 | LIS_QCTAG_SAMPLE_ID, HOSP_SCOPE_SOID, SYS_SOID | 是 |
| `public.MEDTECH_LIS_QCTAG_PANIC` |  | 120 | LIS_QCTAG_PANIC_ID, HOSP_SCOPE_SOID, SYS_SOID | 是 |
| `public.MEDTECH_RIS_PATHOL_EXAM` | 病理检查报告 | 106 | MEDTECH_RIS_PATHOL_EXAM_ID, HOSPITAL_SOID, SYS_SOID | 是 |
| `public.NEU_QCTAG_INP_CI` | 神经系统专项_脑梗死 | 106 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID | 是 |
| `public.IDMS_CDR_REPORT` | 传染病报告卡 | 105 | CDR_REPORT_ID | 是 |
| `public.MEDTECH_LIS_REPORT` |  | 104 | MEDTECH_RPT_ID, HOSPITAL_SOID, SYS_SOID | 是 |
| `public.MEDTECH_MIS_REPORT` |  | 103 | MEDTECH_RPT_ID, HOSPITAL_SOID, SYS_SOID | 是 |
| `public.OPER_EXEC_QCTAG_RPT` |  | 101 | OPER_EXEC_QCTAG_RPT_ID, HOSP_SCOPE_SOID, SYS_SOID | 是 |
| `public.ET_IN_PATIENT` | 急诊入科患者表 | 100 | ID, HOSPITAL_SOID, SYS_SOID | 否 |
| `public.LTX_QCTAG_SURG_RPT` |  | 97 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID | 是 |
| `public.MEDTECH_LIS_QCTAG_RPT` |  | 95 | LIS_QCTAG_RPT_ID, HOSP_SCOPE_SOID, SYS_SOID | 是 |
| `public.HRP_EMPL` | 职工信息表 | 88 | EMPL_ID, HOSPITAL_SOID, SYS_SOID | 否 |
| `public.BLD_TRANSFUSION_REQ` | 输血申请单 | 87 | BLD_TRANSFUSION_REQ_ID, HOSPITAL_SOID, SYS_SOID | 否 |
| `public.EC3_STATISTICAL_DETAIL` | 三中心清洗数据详情表(质控 | 86 | ID, HOSPITAL_SOID, SYS_SOID | 是 |
| `public.RAD_IMPL_QCTAG_SURG_RPT` |  | 84 | ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID | 是 |

## 结果表样例 Top 30

| 表 | 中文说明 | 字段数 | 识别原因 |
|---|---|---:|---|
| `public.ANES_EXEC_QCTAG_RPT` |  | 83 | table_name_pattern |
| `public.ANES_QCTAG_HRC` | 麻醉专项_麻醉人力统计 | 33 | table_name_pattern,table_comment_pattern |
| `public.BDI_QCTAG_INP_ENC` |  | 55 | table_name_pattern |
| `public.BLD_QC` | 输血质控 | 25 | table_comment_pattern |
| `public.BLD_QCTAG_DISPENSE` | 输血专项_输血发血统计 | 31 | table_name_pattern,table_comment_pattern |
| `public.BLD_QCTAG_HRC` | 输血专项_专职人力统计 | 28 | table_name_pattern,table_comment_pattern |
| `public.BLD_QCTAG_REQ` | 输血专项_输血申请统计 | 28 | table_name_pattern,table_comment_pattern |
| `public.BLD_QCTAG_SAMPLE` | 输血专项_检验标本统计 | 54 | table_name_pattern,table_comment_pattern |
| `public.BLD_QCTAG_TRANSFUSION` | 输血专项_输血用血统计 | 37 | table_name_pattern,table_comment_pattern |
| `public.BLD_TRANSFUSION` | 输血报告 | 79 | table_comment_pattern |
| `public.COOP_QCTAG_MT_RECOG` |  | 43 | table_name_pattern |
| `public.CRV_QCTAG_RPT` | 闭环管理_危急值报告 | 45 | table_name_pattern,table_comment_pattern |
| `public.CVD_QCTAG_INP_AF` | 心血管-心房颤动业务表 | 48 | table_name_pattern |
| `public.CVD_QCTAG_INP_ARA` |  | 57 | table_name_pattern |
| `public.CVD_QCTAG_INP_AVS` |  | 53 | table_name_pattern |
| `public.CVD_QCTAG_INP_CABG` |  | 57 | table_name_pattern |
| `public.CVD_QCTAG_INP_CHD` |  | 54 | table_name_pattern |
| `public.CVD_QCTAG_INP_EVAR` |  | 56 | table_name_pattern |
| `public.CVD_QCTAG_INP_HF` | 心血管-心力衰竭业务表 | 56 | table_name_pattern |
| `public.CVD_QCTAG_INP_HTN` |  | 45 | table_name_pattern |
| `public.CVD_QCTAG_INP_MVS` |  | 55 | table_name_pattern |
| `public.CVD_QCTAG_INP_PCI` |  | 61 | table_name_pattern |
| `public.CVD_QCTAG_INP_STEMI` | 心血管-急性 ST 段抬高型心肌梗死业务表 | 62 | table_name_pattern |
| `public.DISEASE_REPORT_ITEM` | 疾病上报明细 | 17 | table_name_pattern |
| `public.DRGS_ICD_SURG` | DRGS 首页手术及操作分类列表 | 212 | table_comment_pattern |
| `public.DRGS_MAIN` | DRGS 首页信息 | 245 | table_name_pattern,table_comment_pattern |
| `public.EC3_STATISTICAL_DETAIL` | 三中心清洗数据详情表(质控 | 86 | table_comment_pattern |
| `public.ECMO_QCTAG_DEV_REC` |  | 39 | table_name_pattern |
| `public.ECMO_QCTAG_FOLLOWUP` | ECMO 治疗_随访报告 | 46 | table_name_pattern,table_comment_pattern |
| `public.ECMO_QCTAG_FU_PLAN` | ECMO 治疗_随访计划 | 38 | table_name_pattern,table_comment_pattern |
