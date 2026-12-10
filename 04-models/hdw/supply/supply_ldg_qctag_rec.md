# supply_ldg_qctag_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_ldg_qctag_rec` |
| 对象类型 | TABLE |
| 表注释 | 设备物资_库存会计台账记录 |
| 字段数 | 44 |
| 主键 | `supply_ledger_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `supply_ledger_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `supply_ledger_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `tenant_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `tenant_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `accounting_period` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 6 | `voucher_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `voucher_line_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `voucher_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `summary` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 10 | `transaction_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `transaction_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `src_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `src_doc_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `src_doc_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `supply_in_galg` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `supply_out_galg` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `location` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `asset_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `asset_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `asset_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `cons_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `hvc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `debit_credit` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 26 | `debit_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 27 | `credit_qty` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 28 | `debit_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 29 | `credit_amt` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 30 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 39 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 41 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；44 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
