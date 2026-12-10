# manu_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `manu_order` |
| 对象类型 | TABLE |
| 表注释 | 手工处方 |
| 字段数 | 41 |
| 主键 | `manuscript_order_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `manuscript_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `manu_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `manu_order_generate_purch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `manu_order_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `prescribing_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `temporary_storage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `prescribing_system_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `encounter_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `manu_order_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `manu_order_source_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `created_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `pos_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `manu_order_source_display` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 33 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 35 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 38 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；41 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
