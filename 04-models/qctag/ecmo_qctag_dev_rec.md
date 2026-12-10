# ecmo_qctag_dev_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ecmo_qctag_dev_rec` |
| 对象类型 | TABLE |
| 表注释 | ECMO设备组件使用记录 |
| 字段数 | 39 |
| 主键 | `ecmo_run_id`、`component_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ecmo_run_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `component_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 9 | `comp_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `comp_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `comp_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `comp_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `comp_lot_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `comp_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `comp_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `dev_event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `dev_event_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `ecmo_comp_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `oxyg_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `pump_hd_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `cir_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `oxyg_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `pump_hd_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `cir_dislod_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 34 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 36 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；39 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
