# surg_anes_pre_visit

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_anes_pre_visit` |
| 对象类型 | TABLE |
| 表注释 | 麻醉术前访视记录 |
| 字段数 | 72 |
| 主键 | `surg_anes_pre_visit_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_anes_pre_visit_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `anes_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `clin_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `weight` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 27 | `abo_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `abo_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `abo_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `rh_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `rh_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `rh_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `pre_surg_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `pre_surg_dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `pre_surg_dx_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `pre_surg_complication` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 37 | `disease_hx_summary` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 38 | `ecg_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 39 | `chest_xray_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 40 | `ct_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 41 | `b_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 42 | `mri_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 43 | `lung_func_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 44 | `bld_routine_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 45 | `urine_routine_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 46 | `bld_coagul_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 47 | `liver_func_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 48 | `bg_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 49 | `mental_normal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `heart_ausc_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 51 | `lung_ausc_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 52 | `limb_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 53 | `spine_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 54 | `abdom_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 55 | `trachea_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 56 | `tooth_result` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 57 | `anesthesiologist_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `anesthesiologist_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `anesthesiologist_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 60 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 63 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 64 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 66 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 68 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 69 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；72 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
