# inp_qctag_vte_prev

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_qctag_vte_prev` |
| 对象类型 | TABLE |
| 表注释 | 住院VTE风险评估与预防事实表 |
| 字段数 | 30 |
| 主键 | `vte_assess_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `vte_assess_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `vte_assess_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `vte_risk_lvl_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `vte_risk_lvl_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `assess_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `high_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `prev_ent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 23 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 25 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 27 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；30 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
