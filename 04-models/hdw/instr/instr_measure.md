# instr_measure

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `instr_measure` |
| 对象类型 | TABLE |
| 表注释 | 计量登记 |
| 字段数 | 39 |
| 主键 | `instr_measure_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `instr_measure_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `instr_measure_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `storage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `accounting_period` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 9 | `certificate_no` | character varying(64) | 64 | — | — | 否 | 否 | 127 | — |
| 10 | `measure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `measure_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `measure_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `measure_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 14 | `oprt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `oprt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `oprt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `record_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `quit_audit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `quit_audit_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `print_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `modify_timestamp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 33 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
