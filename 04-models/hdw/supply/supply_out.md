# supply_out

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_out` |
| 对象类型 | TABLE |
| 表注释 | 出库单 |
| 字段数 | 64 |
| 主键 | `supply_out_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `supply_out_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `supply_out_no` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 3 | `receipt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `receipt_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `accounting_period` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 6 | `storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `out_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `out_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `receive_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `receive_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `receive_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `receive_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `receive_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `receive_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 20 | `oprt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `oprt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `oprt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | 127 | — |
| 27 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `origin_receipt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `quit_audit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `quit_audit_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `quit_storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `quit_storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `update_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `update_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `update_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `update_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `print_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `work_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `work_group_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sign_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sign_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `sign_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `accept_by` | character varying(64) | 64 | — | — | 否 | 否 | 127 | — |
| 45 | `accept_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `accept_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `accept_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `modify_timestamp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `record_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 56 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 59 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `estimate_amt` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 64 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；64 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
