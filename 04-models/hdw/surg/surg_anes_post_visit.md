# surg_anes_post_visit

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_anes_post_visit` |
| 对象类型 | TABLE |
| 表注释 | 麻醉术后访视记录 |
| 字段数 | 64 |
| 主键 | `surg_anes_post_visit_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_anes_post_visit_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `anes_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `clin_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `weight` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 28 | `abo_blood_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `abo_blood_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `abo_blood_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `rh_blood_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `rh_blood_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `rh_blood_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `gnrl_cond_exam_result_desc` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 35 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `surg_oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `surg_oprt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `anes_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `anes_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `anes_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `anes_recover_desc` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 42 | `anes_recover_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `trachea_extubation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `anes_indication_desc` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 45 | `doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `anesthesiologist_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `anesthesiologist_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `anesthesiologist_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `post_surg_vas_value` | integer | — | — | — | 否 | 否 | — | — |
| 53 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 54 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 56 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 58 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 60 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 61 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；64 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
