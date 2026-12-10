# vte_scale_rpt_result

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `vte_scale_rpt_result` |
| 对象类型 | TABLE |
| 表注释 | VTE量表报告结果信息 |
| 字段数 | 26 |
| 主键 | `vte_scale_result_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `vte_scale_result_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `vte_scale_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `entry_group_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `entry_group_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `entry_group_item_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `entry_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `entry_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `entry_item_abbr` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 9 | `entry_item_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `entry_result_value` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `entry_result_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `entry_result_ref_value_qual` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `entry_result_ref_value_low` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `entry_result_ref_value_high` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 16 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 17 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 18 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 20 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 23 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；26 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
