# outp_followup_internet

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_followup_internet` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊-互联网就诊随访 |
| 字段数 | 60 |
| 主键 | `followup_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `followup_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `encounter_cause` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 7 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 13 | `birth_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 14 | `nation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `encounter_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `encounter_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `encounter_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `ess_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `ess_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `ess_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `ess_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ess_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `ess_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `scheduled_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `scheduled_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `scheduled_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `scheduled_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `scheduled_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 32 | `scheduled_time_period` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 33 | `first_visited_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `first_visited_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `first_visited_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `first_visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `visited_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `visited_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `visited_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 42 | `diagnosis_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `diagnosis_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 44 | `diagnosis_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 45 | `diagnosis_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 46 | `followup_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `consultation` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 48 | `summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 49 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 52 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 54 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 57 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；60 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
