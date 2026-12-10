# mahp_cost

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_cost` |
| 对象类型 | TABLE |
| 表注释 | 首页费用信息 |
| 字段数 | 74 |
| 主键 | `mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `total_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 8 | `co_pay_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 9 | `self_pay_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 10 | `other_pay_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 11 | `medsvc_general_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 12 | `medsvc_tcm_difftreat_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 13 | `medsvc_tcm_difftreat_cons_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 14 | `medsvc_general_treatoper_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 15 | `medsvc_nursing_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 16 | `medsvc_other_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 17 | `pathology_diagnosis_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 18 | `laboratory_diagnosis_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 19 | `imaging_diagnosis_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 20 | `clinical_diagnosis_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 21 | `none_oper_therapy_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 22 | `clinical_physical_therapy_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 23 | `oper_therapy_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 24 | `anaesthesia_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 25 | `operation_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 26 | `rehabilitation_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 27 | `tcm_diagnosis_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 28 | `tcm_treatment_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 29 | `tcm_external_treatment_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 30 | `tcm_bone_injury_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 31 | `tcm_acup_moxi_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 32 | `tcm_massage_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 33 | `tcm_anorectal_treatment_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 34 | `tcm_special_treatment_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 35 | `tcm_other_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 36 | `tcm_special_preparation_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 37 | `tcm_diff_diet_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 38 | `western_medicine_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 39 | `antibiotics_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 40 | `tcm_patent_medicine_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 41 | `tcm_preparation_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 42 | `tcm_herbal_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 43 | `blood_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 44 | `albumin_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 45 | `globulin_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 46 | `coagulation_factor_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 47 | `cell_factor_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 48 | `examination_material_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 49 | `treatment_material_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 50 | `operation_material_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 51 | `other_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 52 | `bed_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 53 | `tcm_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 54 | `radiation_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 55 | `laboratory_test_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 56 | `oxygen_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 57 | `diag_treat_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 58 | `midwifery_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 59 | `examination_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 60 | `infant_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 61 | `bedside_accompany_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 62 | `implant_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 63 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 64 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 65 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 66 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 68 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 70 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 71 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；74 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
