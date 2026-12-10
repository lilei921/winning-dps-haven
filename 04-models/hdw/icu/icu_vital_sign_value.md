# icu_vital_sign_value

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `icu_vital_sign_value` |
| 对象类型 | TABLE |
| 表注释 | ICU体征记录结果值 |
| 字段数 | 42 |
| 主键 | `icu_vital_sign_value_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `icu_vital_sign_value_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `icu_vital_sign_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `icu_vital_sign_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `icu_vital_sign_value_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `input_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `collect_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `collect_time_at` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 18 | `collect_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `collect_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `collect_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `input_by_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `input_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `input_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `vital_sign_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `vital_sign_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `vital_sign_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `vital_sign_result_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `vital_sign_value` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 29 | `vital_sign_value_unit` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 30 | `source_type` | character varying(50) | 50 | — | — | 否 | 否 | — | — |
| 31 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 36 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 39 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；42 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
