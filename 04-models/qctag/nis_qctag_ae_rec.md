# nis_qctag_ae_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `nis_qctag_ae_rec` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 57 |
| 主键 | `nis_ae_rec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `nis_ae_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `adverse_event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ae_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `ae_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `ae_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `ae_nursing_event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `ae_occurred_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `first_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `ae_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 21 | `injury_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `injury_level_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `fall_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `fall_injury_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `pressure_injury_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `pressure_injury_ge_stage2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `pressure_injury_stage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `pressure_injury_stage_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `unplanned_extub_tracheal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `unplanned_extub_gi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `unplanned_extub_urinary_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `unplanned_extub_cvc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `unplanned_extub_picc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `nurse_sharp_inj_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `new_ae_flg` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `diaper_der_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `diaper_mod_up_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `neo_diaper_der_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `neo_diaper_mod_up_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `ped_piv_infil_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `ped_piv_extrav_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `piv_infil_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `piv_extrav_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `piv_phlebitis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；57 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
