# cp_treatement_course

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cp_treatement_course` |
| 对象类型 | TABLE |
| 表注释 | 临床路径疗程 |
| 字段数 | 33 |
| 主键 | `cp_treat_course_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cp_treat_course_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cp_treat_course_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `treat_course_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `treat_course_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 5 | `clin_pathway_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `clin_pathway_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `clin_pathway_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `clinical_order_template_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `clinical_order_template_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `clinical_order_template_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `treat_course_days_min` | smallint | — | — | — | 否 | 否 | — | — |
| 12 | `treat_course_days_max` | smallint | — | — | — | 否 | 否 | — | — |
| 13 | `treat_course_cost_min` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 14 | `treat_course_cost_max` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 15 | `cli_path_verifi_rslt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `cli_path_verifi_rslt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `cli_path_verifi_rslt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `cli_path_verified_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `cli_path_verified_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `cli_path_verified_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `cli_path_verified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 25 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 27 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 30 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；33 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
