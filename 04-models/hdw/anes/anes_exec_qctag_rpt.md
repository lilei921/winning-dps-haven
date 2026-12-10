# anes_exec_qctag_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `anes_exec_qctag_rpt` |
| 对象类型 | TABLE |
| 表注释 | 麻醉专项_麻醉执行统计 |
| 字段数 | 85 |
| 主键 | `anes_exec_qctag_rpt_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `anes_exec_qctag_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `anes_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `anes_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `anes_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `anes_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `pre_visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `anes_started_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `anes_completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `oper_room_entered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `oper_room_exited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `pacu_entered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `pacu_exited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `anes_method_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `anes_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `anes_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `anes_asa_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `anes_asa_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `anes_asa_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `anes_count_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `anes_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `outside_or_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `elective_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `craniotomy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `delivery_vaginal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `general_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `intubation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `regional_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `nerve_block_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `intraspinal_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `combined_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `other_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `pre_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `post_anes_cancel_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `temp_monitor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `active_warm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `hypothermia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `pacu_hypo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `intraop_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `autotrans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `pacu_delay_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `unplan_airway_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `extubation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `unplan_icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `cardiac_arrest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `severe_allergy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `allergy_epi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `aspiration_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `tooth_injury_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `awareness_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `neuro_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `hoarseness_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `coma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `analgesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `vas_value` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 62 | `vas_le3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `analgesia_sat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `anes_24h_arrest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `death_24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `labor_start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `anes_start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `delivery_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `labor_analgesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `spinal_labor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `nullipara_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `vaginal_delivery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 75 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 77 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 78 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 80 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 81 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 82 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 83 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 84 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；85 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
