# inp_obs_mat_dlvr

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_mat_dlvr` |
| 对象类型 | TABLE |
| 表注释 | 住院产科分娩记录 |
| 字段数 | 62 |
| 主键 | `inpat_obs_delivery_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_obs_delivery_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `regular_contractions_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `membrane_rupture_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `cervix_fullopen_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `membrane_rupture_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `membrane_rupture_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 8 | `membrane_rupture_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `first_labor_minute` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `first_labor_hour` | smallint | — | — | — | 否 | 否 | — | — |
| 11 | `check_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `checker_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `midwife_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `midwife_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `midwifr_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `midwife_doctor_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `instructor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `instructor_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `babysitter_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `babysitter_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `fetus_appendage_check_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `fetus_appendage_check_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `record_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `record_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `mw_attendance_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `mw_episiotomy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `sev_oasis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `non_drug_analgesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `drug_analgesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `epidural_anesthesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `not_analgesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `pain_assess_cnt` | smallint | — | — | — | 否 | 否 | — | — |
| 33 | `mod_pain_cnt` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `sev_pain_cnt` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `pain_analg_cnt` | smallint | — | — | — | 否 | 否 | — | — |
| 36 | `precipitate_labor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `unknown_memb_rup_date_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `no_emerg_one_hour_deli_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `cervix_no_fullopen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `first_cesarean_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `labor_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `delivery_gravidity` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `delivery_parity` | smallint | — | — | — | 否 | 否 | — | — |
| 44 | `hemato_secretion_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `internal_rotation_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 46 | `external_rotation_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 47 | `artifi_rupture_membrane_indi` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 48 | `other_artifi_rupt_memb_indi` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 49 | `record_memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 50 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 56 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 59 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；62 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
