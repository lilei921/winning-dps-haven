# mahp_clin_dx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_clin_dx` |
| 对象类型 | TABLE |
| 表注释 | 首页临床诊断列表 |
| 字段数 | 48 |
| 主键 | `mahp_clinical_diagnosis_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_clinical_diagnosis_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `diagnosis_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `diagnosis_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `diagnosis_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `diagnosis_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `diagnosis_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `diagnosis_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `doctor_diagnosis_str` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `doctor_diagnosis_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 11 | `additional_icd_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `additional_icd_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `additional_icd_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `admission_condition_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `admission_condition_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `admission_condition_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `discharge_condition_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `discharge_condition_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `discharge_condition_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `diagnosis_evidence_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `diagnosis_evidence_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `diagnosis_evidence_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `pathology_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `pathology_diagnosis_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 25 | `tpc_treatment_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `tpc_treatment_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `tpc_treatment_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `mahp_list_uuid` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 30 | `mahp_report_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `mahp_report_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `mahp_report_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `mahp_report_platforms_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `mahp_report_platforms_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 35 | `mahp_report_platforms_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 36 | `mahp_report_platforms_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 37 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 40 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 42 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 45 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；48 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
