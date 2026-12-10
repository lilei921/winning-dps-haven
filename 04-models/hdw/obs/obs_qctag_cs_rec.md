# obs_qctag_cs_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `obs_qctag_cs_rec` |
| 对象类型 | TABLE |
| 表注释 | 产科分娩_剖宫产住院质控表 |
| 字段数 | 65 |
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
| 11 | `los_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 12 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `gravidity` | smallint | — | — | — | 否 | 否 | — | — |
| 16 | `parity` | smallint | — | — | — | 否 | 否 | — | — |
| 17 | `gest_wk_ge28_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `primipara_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `cs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `peval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `mat_req_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `fd_ind_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `vag_fail_cs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `scar_ut_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `pph_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `blood_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `deliv_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `hys_rem_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 32 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `surgical_incision_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `incis_c2_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `wound_heal_a_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `newborn_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 38 | `neonat_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `newborn_death_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 40 | `neonat_trauma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `neonat_trauma_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 42 | `nb1_apgar_5min_lt7_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `nb2_apgar_5min_lt7_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `nb3_apgar_5min_lt7_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `nb4_apgar_5min_lt7_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `unplan_reop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `unplan_readmit31d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 58 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 60 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 62 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；65 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
