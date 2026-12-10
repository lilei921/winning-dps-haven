# rtx_qctag_surg_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `rtx_qctag_surg_rpt` |
| 对象类型 | TABLE |
| 表注释 | 肾脏移植技术_手术执行报告 |
| 字段数 | 76 |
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
| 31 | `rtx_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `warm_isch_mins` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 33 | `cold_isch_hours` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 34 | `donor_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `donor_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `donor_rela_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `donor_rela_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `postop_crea_1w_umol_l` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 39 | `warm_isch_le_10m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `cold_isch_le_24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `liv_rela_donor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `donor_maj_comp_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `dgf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `vasc_comp_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `acute_rej_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `inf_100d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `discharge_outcome_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `discharge_outcome_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `discharge_outcome_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `death_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `upload_recv_org` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `upload_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `data_compl_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 58 | `case_auth_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 59 | `filled_param_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 60 | `require_param_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 61 | `rpt_within_72h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 66 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 68 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 69 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 71 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 72 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 73 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 74 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 75 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；76 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
