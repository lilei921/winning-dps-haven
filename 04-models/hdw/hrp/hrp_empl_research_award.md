# hrp_empl_research_award

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hrp_empl_research_award` |
| 对象类型 | TABLE |
| 表注释 | 职工科研获奖 |
| 字段数 | 22 |
| 主键 | `research_award_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `research_award_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `empl_id` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 3 | `empl_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 4 | `empl_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `award_project_name` | character varying(200) | 200 | — | — | 否 | 否 | — | — |
| 6 | `award_level_name` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 7 | `first_completer_name` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 8 | `other_completer_name` | character varying(200) | 200 | — | — | 否 | 否 | — | — |
| 9 | `award_datetime` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `sjjbjbz_flag` | integer | — | — | — | 否 | 否 | — | — |
| 11 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 12 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 13 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 16 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 19 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；22 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
