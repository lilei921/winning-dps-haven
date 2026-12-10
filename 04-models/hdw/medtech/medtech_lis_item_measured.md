# medtech_lis_item_measured

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lis_item_measured` |
| 对象类型 | TABLE |
| 表注释 | 检验质量标签表_项目测量记录 |
| 字段数 | 32 |
| 主键 | `item_measured_id`、`test_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `item_measured_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `inst_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `inst_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `inst_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `qc_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `test_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 13 | `lab_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `target_value` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 15 | `cv_value` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 16 | `cv_need_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `cv_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 25 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 27 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 29 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；32 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
