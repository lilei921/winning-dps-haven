# mh_outp_followup

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mh_outp_followup` |
| 对象类型 | TABLE |
| 表注释 | 孕产妇随访记录 |
| 字段数 | 68 |
| 主键 | `followup_rec_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `followup_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `followup_rec_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pregnancy_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `healthcare_manual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `followup_at` | date | — | — | — | 否 | 否 | — | — |
| 6 | `followup_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `followup_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `followup_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `pregnancy_followup_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `pregnancy_followup_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `pregnancy_followup_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `pregnancy_chief_complaint` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 13 | `edema_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `vagina_bleeding_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `weight` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 16 | `dbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 17 | `sbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 18 | `fetal_heart_rate_one` | smallint | — | — | — | 否 | 否 | — | — |
| 19 | `fetal_heart_rate_two` | smallint | — | — | — | 否 | 否 | — | — |
| 20 | `fetal_heart_rate_three` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `last_prenatal_followup_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `diagnosis_treatment_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `diagnosis_treatment_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `diagnosis_treatment_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `disease_evaluation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `disease_evaluation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `disease_evaluation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `followup_condition_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `followup_condition_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `followup_condition_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `diet_condition_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `diet_condition_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `diet_condition_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `physical_condition_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `physical_condition_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `physical_condition_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `abnormal_condition` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 38 | `other_condition` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 39 | `health_advice` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 40 | `followup_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `followup_result_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `followup_result_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `next_followup_at` | date | — | — | — | 否 | 否 | — | — |
| 44 | `next_prenatal_exam_date` | date | — | — | — | 否 | 否 | — | — |
| 45 | `followup_handle_advice` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 46 | `postpartum_visit_app_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `postpartum_visit_reason_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `postpartum_visit_reason_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `postpartum_visit_reason_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `transfer_treatment_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `transfer_treatment_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 52 | `treatment_plan_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 53 | `pregnancy_outcome_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `pregnancy_outcome_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `pregnancy_outcome_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `close_case_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 60 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 62 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；68 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
