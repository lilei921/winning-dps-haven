# vte_scale_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `vte_scale_rpt` |
| 对象类型 | TABLE |
| 表注释 | VTE量表报告信息 |
| 字段数 | 51 |
| 主键 | `vte_scale_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `vte_scale_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `inp_emr_set_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `admission_number` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `current_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `current_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `current_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `current_medical_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `current_medical_group_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `current_medical_group_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `current_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `current_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `current_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `vte_scale_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `vte_scale_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `assess_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `assess_doc_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `assess_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `assess_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `assess_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `vte_scale_assess_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 35 | `risk_assess_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `risk_assess_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 37 | `assess_result_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `release_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `record_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 48 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；51 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
