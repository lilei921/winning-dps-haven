# bdi_qctag_inp_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bdi_qctag_inp_enc` |
| 对象类型 | TABLE |
| 表注释 | 脑损伤专项_住院就诊记录表 |
| 字段数 | 55 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 8 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `stat_date` | date | — | — | — | 否 | 否 | — | — |
| 11 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `atnd_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `atnd_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `atnd_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `main_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `main_dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `main_dx_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 20 | `discharge_outcome_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `discharge_outcome_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `discharge_outcome_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `sich_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `mild_sich_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `tbi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `severe_tbi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `aci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `aci_first_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `ci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `cta_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `gcs_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `mrs_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `cvimg_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `followup_6m_gos_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `emerg_antihpn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `antihpn_effective_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `icp_monitor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `rehab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `followup_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 45 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 50 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 52 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；55 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
