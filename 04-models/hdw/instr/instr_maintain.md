# instr_maintain

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `instr_maintain` |
| 对象类型 | TABLE |
| 表注释 | 保养登记 |
| 字段数 | 49 |
| 主键 | `instr_maintain_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `instr_maintain_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `instr_maintain_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `accounting_period` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 9 | `maintain_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `maintain_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `maintain_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `maintain_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `maintain_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `maintain_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `maintain_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `maintain_level_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `maintain_level_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `maintain_time` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 19 | `maintain_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 20 | `maintain_part_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `part_qty` | integer | — | — | — | 否 | 否 | — | — |
| 22 | `part_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 23 | `part_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 24 | `oprt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `oprt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `oprt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `record_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `quit_audit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `quit_audit_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `print_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `modify_timestamp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 38 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 43 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
