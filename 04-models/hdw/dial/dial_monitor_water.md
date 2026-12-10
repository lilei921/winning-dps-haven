# dial_monitor_water

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dial_monitor_water` |
| 对象类型 | TABLE |
| 表注释 | 透析用水监测 |
| 字段数 | 35 |
| 主键 | `dial_monitor_water_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dial_monitor_water_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `dial_monitor_water_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `monitor_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `treat_room_location` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `monitor_period_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `monitor_period_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `monitor_period_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `monitor_note` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `monitor_speci_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `monitor_speci_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `monitor_speci_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `test_result_no` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 16 | `test_result_no_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `monitor_speci_size` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 18 | `avg_test_result_no` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 19 | `test_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `test_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `test_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `current_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `period_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 27 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 29 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 32 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；35 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
