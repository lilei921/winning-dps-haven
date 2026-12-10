# medtech_lis_speci_dlvr

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lis_speci_dlvr` |
| 对象类型 | TABLE |
| 表注释 | 检验标本签收 |
| 字段数 | 76 |
| 主键 | `medtech_lis_speci_dlvr_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_lis_speci_dlvr_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `lis_speci_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `card_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `clin_order_req_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `medtech_lis_speci_dlvr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `clin_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `clin_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `barcode` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `req_ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `req_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `req_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `req_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `req_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `req_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `lis_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `lis_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `lis_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `his_charging_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `his_charging_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `his_charging_item_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 37 | `lis_charging_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `lis_charging_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `lis_charging_item_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 40 | `charging_item_count` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `charging_item_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `appt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `sampled_point_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `sampled_point_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `sampled_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `sampled_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `sampled_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `sign_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `sign_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sign_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `fail_rsn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `return_rsn_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `speci_type_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `container_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `volumn_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `hemoculture_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `hemoculture_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `anticoagulant_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `anticoagulant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `sign_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 66 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 67 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 68 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 70 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 72 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 73 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 74 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 75 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；76 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
