# bld_qctag_transfusion

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_qctag_transfusion` |
| 对象类型 | TABLE |
| 表注释 | 输血专项_输血用血统计 |
| 字段数 | 44 |
| 主键 | `bld_tranfusion_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_tranfusion_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `component_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `component_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `component_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `bld_dispense_unit_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 11 | `bld_dispense_ml_vol` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 12 | `bld_tranfusion_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `bld_tranfusion_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `trans_scene_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `trans_scene_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `bld_crossmatching_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `self_bld_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `bld_adverse_reaction_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `bld_adverse_reaction_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `adverse_report_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `surg_level_1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `surg_level_2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `surg_level_3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `surg_level_4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 30 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 32 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 34 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `rbc_component_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `abscr_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `bld_wd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `bld_rbc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `bld_plasma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `bld_plt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `bld_cryo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；44 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
