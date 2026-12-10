# instr_repair

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `instr_repair` |
| 对象类型 | TABLE |
| 表注释 | 维修登记 |
| 字段数 | 58 |
| 主键 | `instr_repair_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `instr_repair_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `instr_repair_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `storage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `accounting_period` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 9 | `receipt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `receipt_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `req_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `req_dtl_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `asset_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `asset_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `instr_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `card_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `req_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `req_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `req_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `req_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `req_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `failure_phen_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `failure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `ext_repair_req_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `ext_repair_req_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `ext_repair_req_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `ext_repair_req_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `ext_repair_req_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `ext_repair_req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `ext_repair_req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `ext_repair_reason_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `ext_repair_reason_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `repair_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `repair_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `repair_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `repair_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `repair_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `repair_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `repair_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `repair_process_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 43 | `repair_time` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 44 | `repair_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 45 | `ext_repair_company_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `ext_repair_company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | 127 | — |
| 48 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 49 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 50 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 52 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 55 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；58 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
