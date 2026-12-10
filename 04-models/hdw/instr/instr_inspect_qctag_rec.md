# instr_inspect_qctag_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `instr_inspect_qctag_rec` |
| 对象类型 | TABLE |
| 表注释 | 设备物资_设备日常巡检记录 |
| 字段数 | 34 |
| 主键 | `instr_inspect_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `instr_inspect_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `instr_inspect_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `accounting_period` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 7 | `inspect_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `inspect_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inspect_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `inspect_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inspect_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `inspect_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `inspect_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `instr_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `card_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `work_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `oprt_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `result_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `inspect_quali_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 27 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 29 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 31 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；34 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
