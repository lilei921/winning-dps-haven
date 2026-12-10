# inp_qctag_clinic_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_qctag_clinic_order` |
| 对象类型 | TABLE |
| 表注释 | 住院医嘱事实记录表 |
| 字段数 | 61 |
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
| 12 | `order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `order_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `order_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `order_period_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `service_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `order_item_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 22 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `prescribing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `prescribing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `prescribing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `prescribed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `prescribed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `prescribed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `medicine_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `med_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `med_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `med_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `antibactrl_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `antibactrl_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `antibactrl_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `non_antiba_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `antiba_rest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `antiba_unrest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `antiba_spec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `antiba_cons_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `long_term_order_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `same_day_stop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 56 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 58 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；61 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
