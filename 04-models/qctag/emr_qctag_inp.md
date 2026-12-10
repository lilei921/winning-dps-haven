# emr_qctag_inp

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `emr_qctag_inp` |
| 对象类型 | TABLE |
| 表注释 | 住院病历文书事实表 |
| 字段数 | 49 |
| 主键 | `mr_manage_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mr_manage_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `request_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `mr_submit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `handover_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `mr_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `mr_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `mr_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 14 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `bld_tranfusion_id` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `adm_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `disch_sum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `blood_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `blood_eval_norm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `op_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `op_day_hand_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `preop_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `surg_in_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `plan_op_match_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `surg_match_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `surg_overlap_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `anes_overlap_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `preop_mdt_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `preop_l4_mdt_disc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `surg_l4_mdt_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `key_rec_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `key_act_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 43 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 45 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `discharged_from_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；49 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
