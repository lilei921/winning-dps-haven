# ren_qctag_hd_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ren_qctag_hd_rec` |
| 对象类型 | TABLE |
| 表注释 | 肾病专业_血液透析治疗记录 |
| 字段数 | 82 |
| 主键 | `pd_rec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pd_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 5 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `no_hd_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `hd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `hd_comp_dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `hd_comp_dx_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `pd_dialysis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `hd_mode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `hd_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `hd_exec_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `hd_exec_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `pd_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `pd_active_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `dly_freq_week_avg` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 29 | `vessel_access_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `vessel_access_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `vessel_access_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `sp_ktv` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 33 | `urr` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 34 | `b2_mg` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 35 | `hgb` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 36 | `serum_ca` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 37 | `serum_p` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 38 | `intact_pth` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 39 | `serum_alb` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 40 | `prealb` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 41 | `crp` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 42 | `serum_ferr` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 43 | `transf_sat` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 44 | `pre_dly_sbp` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 45 | `pre_dly_dbp` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 46 | `body_wt_kg` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 47 | `wt_gain_kg` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 48 | `idwg_ratio` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 49 | `hd_biom_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `mhd_active_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `hd_biom_6m_4item_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `hd_hbv_hcv_inc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `hd_adq_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `hd_b2m_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `hd_idwg_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `hd_avf_long_term_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `hd_blood_3m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `hd_biochem_3m_13item_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `hd_ipth_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `hd_iron_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `hd_prealb_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `hd_crp_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `hd_bp_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `hd_ra_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `hd_ckdmbd_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `hd_alb_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 71 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 73 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 74 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 75 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 76 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 77 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 78 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 80 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `hd_management_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 本次血液透析管理实际结束时间。按hospital_soid、sys_soid、person_id、pd_start_at对应管理过程；明确退出时填写，重新管理按新的实际pd_start_at起算。NULL不单独代表仍管理，需结合hd_exec_status_no及历史记录；不得用末次透析、记录修改或统计截止时间回填。 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；82 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
