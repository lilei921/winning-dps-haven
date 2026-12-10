# surg_anes_vital_sign

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_anes_vital_sign` |
| 对象类型 | TABLE |
| 表注释 | 麻醉生命体征信息 |
| 字段数 | 33 |
| 主键 | `anes_vital_sign_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `anes_vital_sign_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `anes_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `source_record_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `element_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `element_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `element_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `element_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `element_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `element_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `element_result_value` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `element_result_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 25 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 27 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 30 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；33 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
