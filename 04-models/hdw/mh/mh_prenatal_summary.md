# mh_prenatal_summary

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mh_prenatal_summary` |
| 对象类型 | TABLE |
| 表注释 | 孕产妇产检-产检小结记录 |
| 字段数 | 46 |
| 主键 | `prenatal_care_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `prenatal_care_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `prenatal_care_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pregnancy_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `healthcare_manual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `summary_title` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `summary_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `dbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 8 | `sbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 9 | `recheck_dbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 10 | `recheck_sbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 11 | `fetal_position01_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `fetal_fhr01_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 13 | `fetal_position02_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `fetal_fhr02_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 15 | `fetal_position03_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `fetal_fhr03_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 17 | `fetal_position04_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `fetal_fhr04_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 19 | `est_fetal_weight` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `exp_deliver_mode_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `exp_deliver_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `exp_deliver_mode_other` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `ipcs_note` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 24 | `vte_ra` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `pregnancy_risk_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `complication_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 27 | `purple_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `assessment_summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 29 | `deliver_direction_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 30 | `deliver_direction_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `reason_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 32 | `rec_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `rec_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `rec_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 38 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 40 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 43 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；46 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
