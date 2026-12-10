# triage_waitlist_scope

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `triage_waitlist_scope` |
| 对象类型 | TABLE |
| 表注释 | 分诊候诊队列业务范围 |
| 字段数 | 18 |
| 主键 | `waitlist_triage_scope_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `waitlist_triage_scope_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `waitlist_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `waitlist_triage_scope_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `waitlist_triage_scope_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `waitlist_triage_scope_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `waitlist_triage_scope_value` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 8 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 9 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 12 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 15 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；18 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
