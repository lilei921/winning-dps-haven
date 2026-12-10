# medtech_ris_req

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_req` |
| 对象类型 | TABLE |
| 表注释 | 医技检查申请单 |
| 字段数 | 59 |
| 主键 | `medtech_ris_req_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_ris_req_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `medtech_ris_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `req_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `req_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `req_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `req_ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `req_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `req_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `req_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `req_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `req_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `ms_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `ms_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `clinical_summary` | character varying(7000) | 7000 | — | — | 否 | 否 | — | — |
| 35 | `exam_position` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 36 | `exam_purpose` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 37 | `pathology_type_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `notes` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 39 | `urgent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `req_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `req_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `req_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `void_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `void_by_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `void_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `void_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 49 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 53 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 56 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；59 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
