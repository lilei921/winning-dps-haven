# surg_anes_qc_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_anes_qc_record` |
| 对象类型 | TABLE |
| 表注释 | 手术麻醉质控信息 |
| 字段数 | 81 |
| 主键 | `surg_anes_qc_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_anes_qc_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `surgery_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `anes_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `surg_anes_pre_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `surg_anes_nora_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `bfr_anes_surg_cancel_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `post_anes_surg_cancel_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `intra_cct_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `intra_ioh_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `active_warming_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `pacu_transfer_delay_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `pacu_entry_body_temp` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 24 | `icu_unplan_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `unplanned_airway_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `unplanned_endotra_intubat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `intra_idi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `intra_ica_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `intra_aaga_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `intra_ioa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `anes_in24_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `anes_in24_cardiacarrest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `anes_crit_allergy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `vc_complication_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `rba_complication_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `cvp_complication_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `ei_hoarseness_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `anes_new_coma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `analgesia_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `analgesia_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `analgesia_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `post_surg_vas_value` | integer | — | — | — | 否 | 否 | — | — |
| 43 | `self_bld_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `surg_coeff` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 45 | `surg_coeff_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `tpv_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `pat_entry_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `pat_exit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `pre_anes_prepare_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `pre_anes_prepare_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `anes_oprt_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `anes_orpt_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `colloid_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 54 | `crystalloids_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 55 | `bleed_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 56 | `red_cell_suspension_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 57 | `self_bld_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 58 | `blood_plasma_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 59 | `platelet_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 60 | `full_bld_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 61 | `urine_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 62 | `prep_room_enter_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `iv_drip_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `incision_close_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `pacu_enter_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `pacu_exit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `total_out_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 68 | `total_in_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 69 | `real_in_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 70 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 71 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 72 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 73 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 74 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 75 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 77 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 78 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 80 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；81 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
