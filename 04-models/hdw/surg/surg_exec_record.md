# surg_exec_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_exec_record` |
| 对象类型 | TABLE |
| 表注释 | 手术执行记录 |
| 字段数 | 153 |
| 主键 | `surg_exec_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_exec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `clin_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `surg_applied_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `surg_scheduled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `surg_count` | smallint | — | — | — | 否 | 否 | — | — |
| 22 | `surg_room_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `main_surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `main_surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `main_surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `surg_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `surg_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `surg_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `anes_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `anes_mode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `anes_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `surg_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `surg_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `surg_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `surg_pos_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `surg_pos_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `surg_pos_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `surg_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `surg_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `surg_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `surgical_incision_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `incision_healing_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `incision_healing_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `incision_healing_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `surg_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `surg_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `surg_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `pre_surg_diag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `pre_surg_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `pre_surg_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `post_surg_diag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `post_surg_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `post_surg_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 61 | `fasting_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `pre_surg_spec_cond_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 63 | `surg_success_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `post_surg_destination_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `post_surg_destination_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `post_surg_destination_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `instructor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `instructor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `instructor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 70 | `surgeon_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `surgeon_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `surgeon_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 73 | `surg_assistant1_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `surg_assistant1_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `surg_assistant1_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 76 | `surg_assistant2_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `surg_assistant2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `surg_assistant2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 79 | `surg_assistant3_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `surg_assistant3_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `surg_assistant3_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 82 | `surg_assistant4_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `surg_assistant4_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `surg_assistant4_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 85 | `instrument_nurse_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `instrument_nurse_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `instrument_nurse_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 88 | `instrument_nurse2_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `instrument_nurse2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `instrument_nurse2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 91 | `instrument_nurse3_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `instrument_nurse3_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `instrument_nurse3_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 94 | `circuit_nurse_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `circuit_nurse_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `circuit_nurse_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 97 | `circuit_nurse2_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `circuit_nurse2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `circuit_nurse2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 100 | `circuit_nurse3_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `circuit_nurse3_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 102 | `circuit_nurse3_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 103 | `anes_exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 104 | `anes_exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 105 | `anes_exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `anesthesiologist_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `anesthesiologist_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `anesthesiologist_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 109 | `anes_assistant1_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `anes_assistant1_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `anes_assistant1_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 112 | `anes_assistant2_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `anes_assistant2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `anes_assistant2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 115 | `surg_plan_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 116 | `surg_plan_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 117 | `surg_plan_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 118 | `post_surg_condition_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 119 | `surg_scheduled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 120 | `day_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 121 | `surg_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 122 | `surg_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 123 | `surg_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 124 | `surg_plan_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 125 | `surg_plan_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 126 | `surg_plan_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 127 | `pat_entry_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 128 | `pat_exit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 129 | `query_path_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 130 | `query_path_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 131 | `query_path_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 132 | `outp_surg_location` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 133 | `operating_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 134 | `mini_invasive_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 135 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 136 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 137 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 138 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 139 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 140 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 141 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 142 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 143 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 144 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 145 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 146 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 147 | `major_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 148 | `plan_reop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 149 | `unplan_reop_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 150 | `infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 151 | `infect_type_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 152 | `oper_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 153 | `oper_cmpl_type_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；153 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
