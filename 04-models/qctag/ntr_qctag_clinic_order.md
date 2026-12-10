# ntr_qctag_clinic_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ntr_qctag_clinic_order` |
| 对象类型 | TABLE |
| 表注释 | 营养学专项_膳食医嘱执行记录表 |
| 字段数 | 49 |
| 主键 | `cli_order_item_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cli_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `order_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `order_start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `order_stop_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `order_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `order_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `order_period_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `diet_order_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `service_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `order_item_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 20 | `diet_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `diet_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `diet_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `order_exec_day_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 24 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `prescribing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `prescribing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `prescribing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `prescribed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `prescribed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `prescribed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `long_term_order_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `same_day_stop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 42 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 44 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 46 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；49 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
