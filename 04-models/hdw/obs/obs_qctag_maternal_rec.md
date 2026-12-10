# obs_qctag_maternal_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `obs_qctag_maternal_rec` |
| 对象类型 | TABLE |
| 表注释 | 产科分娩_产妇记录表 |
| 字段数 | 56 |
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
| 14 | `gravidity` | smallint | — | — | — | 否 | 否 | — | — |
| 15 | `parity` | smallint | — | — | — | 否 | 否 | — | — |
| 16 | `gestational_week` | smallint | — | — | — | 否 | 否 | — | — |
| 17 | `gest_wk_ge28_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `primipara_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `preterm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `early_preterm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `delivery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `deliv_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `deliv_mode_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `deliv_mode_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `cesarean_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `vaginal_deliv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `conv_csec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `anes_method_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `anes_mode_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `anes_mode_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `spinal_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `blood_loss_24h_ml` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 33 | `severe_pph_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `blood_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `preg_hysterectomy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `unplan_reop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `maternal_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `plc_abrupt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `macrosomia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `puerp_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `puerp_grav_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
