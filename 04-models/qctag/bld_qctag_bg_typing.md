# bld_qctag_bg_typing

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_qctag_bg_typing` |
| 对象类型 | TABLE |
| 表注释 | 输血专项_血型鉴定业务事实表 |
| 字段数 | 39 |
| 主键 | `bld_qctag_bg_typing_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_qctag_bg_typing_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `barcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `specimen_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `specimen_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `specimen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `recipient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `bld_donor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `age_month` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `ge4m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `bg_typing_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `bg_typing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `bg_typing_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `bg_typing_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `bty_recheck_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `abo_fr_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `abo_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `abo_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `abo_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `rhd_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `rhd_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `rhd_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
