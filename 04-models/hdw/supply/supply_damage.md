# supply_damage

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_damage` |
| 对象类型 | TABLE |
| 表注释 | 报损单 |
| 字段数 | 50 |
| 主键 | `supply_damage_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `supply_damage_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `supply_damage_no` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 3 | `accounting_period` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 4 | `storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `damage_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `damage_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `damage_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `damage_rpt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `damage_rpt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `damage_rpt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `damage_rpt_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 16 | `amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 17 | `oprt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `oprt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `oprt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `sign_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `sign_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `sign_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `quit_audit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `quit_audit_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `print_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `update_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `update_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `update_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `update_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `modify_timestamp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `record_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 39 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 42 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 44 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 47 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；50 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
