# oper_exec_qctag_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `oper_exec_qctag_rpt` |
| 对象类型 | TABLE |
| 表注释 | 手术专项_手术执行统计 |
| 字段数 | 106 |
| 主键 | `oper_exec_qctag_rpt_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `oper_exec_qctag_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `anes_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `surg_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `surg_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `surg_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `surg_applied_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `surg_scheduled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `surg_count` | smallint | — | — | — | 否 | 否 | — | — |
| 16 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `preop_prep_dur_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 19 | `oper_dur_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 20 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `surg_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `surg_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `surg_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `surg_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `surg_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `surg_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `surg_pos_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `surg_pos_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `surg_pos_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `surg_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `surg_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `surg_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `surgical_incision_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `statistic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `oper_apply_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `oper_inhosp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `oper_sched_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `day_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `first_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `on_time_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `add_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `cancel_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `anes_surg_cancel_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `delay_finish_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `oper_l1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `oper_l2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `oper_l3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `oper_l4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `incis_c1_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `incis_c2_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `general_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `major_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `mini_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `clinic_path_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `back_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `plan_reop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `unplan_reop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `oper_success_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `sur_d0_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `post24h_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `post48h_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `plan_icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `blood_prep_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `auto_blood_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `use_anti_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `oper_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `major_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `unplan_reintub_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `cvp_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `spinal_comp_72h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `intraop_dev_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `airt_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `airt_conv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 80 | `organ_txpl_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 81 | `donation_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `don_organ_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `organ_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `organ_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `organ_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 86 | `dbd_donor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `dcd_donor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 88 | `dbcd_donor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `pnf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `dgf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `army_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `workday_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `ped_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 96 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 98 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 99 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 100 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 101 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 102 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 103 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 104 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 105 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；106 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
