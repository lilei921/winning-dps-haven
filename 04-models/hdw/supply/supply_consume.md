# supply_consume

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_consume` |
| 对象类型 | TABLE |
| 表注释 | 消耗单 |
| 字段数 | 58 |
| 主键 | `supply_consume_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `supply_consume_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `supply_consume_no` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 3 | `bill_dtl_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `outp_bill_dtl_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `idcard_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 8 | `mahp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `exec_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `exec_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `exec_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `consume_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `doctor_sign_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `doctor_sign_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `doctor_sign_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `nurse_sign_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `nurse_sign_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `nurse_sign_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `consume_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `consume_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `consume_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `pat_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `pat_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `pat_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `return_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `consume_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `print_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `update_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `update_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `update_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `update_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `update_timestamp` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `record_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 47 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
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
