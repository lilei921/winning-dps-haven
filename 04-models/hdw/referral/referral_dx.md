# referral_dx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `referral_dx` |
| 对象类型 | TABLE |
| 表注释 | 转诊对应诊断信息 |
| 字段数 | 37 |
| 主键 | `referral_dx_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `referral_dx_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `referral_req_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `referral_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `hospital_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `person_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `diagnosis_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `diagnosis_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `diagnosis_pri_sec_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `diagnosis_pri_sec_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `diagnosis_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `diagnosis_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `diagnosis_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 20 | `diagnosis_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `diagnosis_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `diagnosis_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `infect_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `pending_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 31 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
