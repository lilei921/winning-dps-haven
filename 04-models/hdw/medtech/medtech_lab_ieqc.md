# medtech_lab_ieqc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lab_ieqc` |
| 对象类型 | TABLE |
| 表注释 | 实验室室内室间质控 |
| 字段数 | 26 |
| 主键 | `dept_no`、`test_date`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dept_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 3 | `test_date` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 4 | `test_time_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `iqc_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 6 | `iqc_yoy_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 7 | `iqc_var_high_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 8 | `iqc_var_high_yoy_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 9 | `eqc_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 10 | `eqc_yoy_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 11 | `eqc_fail_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 12 | `eqc_yoy_in_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 13 | `eqc_exec_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 14 | `eqc_no_exec_qty` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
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
