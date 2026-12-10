# pe_qctag_encounter

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_qctag_encounter` |
| 对象类型 | TABLE |
| 表注释 | 健康体检专项_体检就诊 |
| 字段数 | 37 |
| 主键 | `pe_encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pe_encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `exam_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 9 | `pe_appointed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `pe_appointed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `pe_registered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `gd_recovery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `init_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `pe_count_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `questionnaire_complete_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `stool_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `stool_specimen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `high_risk_abnormal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `high_risk_abnormal_notice_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `important_abnormal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `followup_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 30 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 32 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 34 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；37 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
