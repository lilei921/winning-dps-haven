# medtech_ris_appt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_appt` |
| 对象类型 | TABLE |
| 表注释 | 医技检查预约 |
| 字段数 | 56 |
| 主键 | `medtech_ris_appt_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_ris_appt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_ris_appt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `clin_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `appt_exam_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `appt_time_period` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `appt_device_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `appt_device_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `appt_resource_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `appt_resource_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `self_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `req_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `req_area_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `req_area_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `appt_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `exam_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `exam_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `exam_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `cs_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `cs_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `cs_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `exam_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `exam_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `exam_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `appt_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `appt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `appt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `appt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
