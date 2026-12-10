# et_qctag_trauma

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `et_qctag_trauma` |
| 对象类型 | TABLE |
| 表注释 | 急诊急救专项_急诊创伤记录 |
| 字段数 | 34 |
| 主键 | `et_trauma_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `et_trauma_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `department_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `department_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `department_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `trauma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `trauma_adm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `trauma_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `trauma_eval_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 14 | `sev_trauma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `sev_trauma_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `trauma_adm_to_surg_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 19 | `survive_24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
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
