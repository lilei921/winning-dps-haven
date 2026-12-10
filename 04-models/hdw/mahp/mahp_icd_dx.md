# mahp_icd_dx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_icd_dx` |
| 对象类型 | TABLE |
| 表注释 | 首页疾病分类列表 |
| 字段数 | 58 |
| 主键 | `mahp_icd_diagnosis_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_icd_diagnosis_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_icd_diagnosis_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `mahp_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `diagnosis_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `diagnosis_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `diagnosis_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `diagnosis_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `diagnosis_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `diagnosis_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 15 | `doctor_diagnosis_str` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `doctor_diagnosis_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 17 | `additional_icd_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `additional_icd_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `additional_icd_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `admission_condition_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `admission_condition_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `admission_condition_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `discharge_condition_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `discharge_condition_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `discharge_condition_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `diagnosis_evidence_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `diagnosis_evidence_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `diagnosis_evidence_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `injury_psn_ex_rsn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `injury_psn_ex_rsn_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `pathology_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `pathology_diagnosis_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `pathology_diagnosis_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `pathology_diagnosis_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 35 | `tpc_treatment_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `tpc_treatment_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `tpc_treatment_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `mahp_list_uuid` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 40 | `mahp_report_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `mahp_report_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `mahp_report_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `mahp_report_platforms_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 44 | `mahp_report_platforms_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 45 | `mahp_report_platforms_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 46 | `mahp_report_platforms_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 47 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 49 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 50 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 52 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 55 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；58 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
