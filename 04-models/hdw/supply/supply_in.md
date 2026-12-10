# supply_in

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_in` |
| 对象类型 | TABLE |
| 表注释 | 入库单 |
| 字段数 | 79 |
| 主键 | `supply_in_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `supply_in_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `supply_in_no` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 3 | `receipt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `receipt_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `invoice_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `invoice_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `invoice_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `tracking_no` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 9 | `accounting_period` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 10 | `purch_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `purch_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `purch_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `supplier_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `supplier_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `supplier_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `in_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `in_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 24 | `oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `oprt_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `safekeep_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `safekeep_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `safekeep_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `purch_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `purch_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `purch_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `oprt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `oprt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `oprt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `sign_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sign_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `sign_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `quit_audit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `quit_audit_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `generate_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `generate_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `return_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `print_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `fund_card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `update_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `update_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `update_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `update_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modify_timestamp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `record_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 58 | `fund_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `fund_source_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `special_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `direct_sell_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `centra_purch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `invoice_arrive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `invoice_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 65 | `take_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `take_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `take_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 68 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 69 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 70 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 71 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 73 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 76 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 77 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 78 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；79 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
