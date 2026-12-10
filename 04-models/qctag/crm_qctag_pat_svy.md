# crm_qctag_pat_svy

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `crm_qctag_pat_svy` |
| 对象类型 | TABLE |
| 表注释 | 满意度患者调查事实表 |
| 字段数 | 35 |
| 主键 | `psq_form_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `psq_form_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `psq_form_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `survey_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `survey_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `survey_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `survey_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `form_score` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 20 | `psq_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 21 | `total_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 22 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `remark` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 24 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 30 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 32 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；35 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
