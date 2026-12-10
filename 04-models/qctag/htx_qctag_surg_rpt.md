# htx_qctag_surg_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `htx_qctag_surg_rpt` |
| 对象类型 | TABLE |
| 表注释 | 心脏移植技术_手术执行报告 |
| 字段数 | 68 |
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
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `admit_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `admit_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `admit_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `disch_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `disch_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `disch_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `attending_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `attending_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `attending_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 30 | `surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `htx_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `ethics_aprv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `preop_inv_pap_mon_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `preop_cpet_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `don_ischemia_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 36 | `don_isch_le_6h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `ecmo_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `iabp_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `crrt_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `post_mv_hours` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 41 | `post_mv_le_48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `post_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `discharge_outcome_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `discharge_outcome_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `discharge_outcome_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `upload_recv_org` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `upload_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `data_compl_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 53 | `rpt_within_72h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 61 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；68 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
