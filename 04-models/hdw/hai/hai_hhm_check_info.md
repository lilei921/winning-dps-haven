# hai_hhm_check_info

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_hhm_check_info` |
| 对象类型 | TABLE |
| 表注释 | 手卫生调查数据 |
| 字段数 | 44 |
| 主键 | `hai_hhm_check_info_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hai_hhm_check_info_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `data_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `check_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `check_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `check_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `check_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `check_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `object_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `object_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `object_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `object_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `object_area_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `object_area_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `profession_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `profession_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `rank_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `rank_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `period` | integer | — | — | — | 否 | 否 | — | — |
| 19 | `start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `end_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `indication_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `indication_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `measure_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 24 | `measure_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `result` | integer | — | — | — | 否 | 否 | — | — |
| 26 | `problem_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `problem_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `has_question` | integer | — | — | — | 否 | 否 | — | — |
| 29 | `answer` | integer | — | — | — | 否 | 否 | — | — |
| 30 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `data_source` | integer | — | — | — | 否 | 否 | — | — |
| 32 | `state` | integer | — | — | — | 否 | 否 | — | — |
| 33 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 36 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 38 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
