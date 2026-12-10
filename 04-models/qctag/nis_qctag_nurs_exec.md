# nis_qctag_nurs_exec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `nis_qctag_nurs_exec` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 63 |
| 主键 | `nis_nurs_exec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `nis_nurs_exec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `prescribing_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `service_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `service_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `service_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `order_item_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 26 | `billing_resource_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `billing_resource_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `billing_resource_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `billing_resource_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `retail_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 32 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 33 | `executed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `exec_nurse_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `exec_nurse_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `exec_nurse_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `quantity` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 38 | `special_care_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `level1_care_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `level2_care_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `level3_care_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `physical_restraint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `cvc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `picc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `catheter_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `ventilator_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `tracheal_tube_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `gastro_catheter_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `gi_tube_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 54 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 55 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `pva_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；63 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
