# bld_qctag_dispense

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_qctag_dispense` |
| 对象类型 | TABLE |
| 表注释 | 输血专项_输血发血统计 |
| 字段数 | 36 |
| 主键 | `bld_dispense_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_dispense_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `recheck_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `recheck_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `recheck_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `bld_crossmatching_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `bld_crossmatching_test_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `bld_disp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `component_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `component_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `component_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `bld_dispense_unit_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 17 | `bld_dispense_ml_vol` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 18 | `bld_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 21 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 26 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 28 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `bld_wd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `bld_rbc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `bld_plasma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `bld_plt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `bld_cryo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；36 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
