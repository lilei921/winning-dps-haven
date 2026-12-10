# obs_qctag_neo_rec_ext

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `obs_qctag_neo_rec_ext` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 18 |
| 主键 | `encounter_id`、`newborn_sno`、`sys_soid`、`hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `newborn_sno` | smallint | — | — | — | 是 | 是 | — | — |
| 3 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 5 | `is_del` | numeric(4,0) | — | 4 | 0 | 否 | 否 | — | — |
| 6 | `newborn_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `gestational_age_weeks` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 8 | `birth_weight_grams` | numeric(19,2) | — | 19 | 2 | 否 | 否 | — | — |
| 9 | `apgar_5min_score` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 10 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；18 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
