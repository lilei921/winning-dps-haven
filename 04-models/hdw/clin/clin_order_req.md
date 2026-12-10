# clin_order_req

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `clin_order_req` |
| 对象类型 | TABLE |
| 表注释 | 临床医嘱申请单 |
| 字段数 | 53 |
| 主键 | `clinical_order_requisition_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `clinical_order_requisition_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `cli_order_requisition_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `order_template_app_scenes_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `order_template_app_scenes_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `order_template_app_scenes_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `cli_order_req_template_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `mrn` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 16 | `clinical_summary` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 17 | `exam_purpose` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `notes` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 19 | `chief_complaint` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 20 | `hpi` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 21 | `req_expired_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `blood_req_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `blood_req_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `blood_req_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `blood_overdose_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `blood_req_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `blood_req_summary` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `cli_order_req_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `cli_order_req_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `cli_order_req_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `cli_order_req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `cli_order_req_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `cli_order_req_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `cli_order_req_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `appointment_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `appointment_date_time_period` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 37 | `transport_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `prescribed_hosp_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `exec_hosp_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `exec_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 43 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 44 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 45 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 47 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 50 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；53 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
