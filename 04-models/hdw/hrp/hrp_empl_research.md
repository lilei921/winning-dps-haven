# hrp_empl_research

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hrp_empl_research` |
| 对象类型 | TABLE |
| 表注释 | 职工科研项目 |
| 字段数 | 32 |
| 主键 | `research_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `research_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `empl_id` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 3 | `empl_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 4 | `empl_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `bill_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 6 | `project_name` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 7 | `project_no` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 8 | `cost_no` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 9 | `leader_no` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 10 | `project_type_code` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 11 | `project_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `est_project_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `project_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `req_amount` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 15 | `actual_amount` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 16 | `admin_cost` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 17 | `used_amount` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 18 | `available_amount` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 19 | `nation_research_flag` | integer | — | — | — | 否 | 否 | — | — |
| 20 | `province_research_flag` | integer | — | — | — | 否 | 否 | — | — |
| 21 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
