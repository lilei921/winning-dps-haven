# mahp_main

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_main` |
| 对象类型 | TABLE |
| 表注释 | 首页住院主信息 |
| 字段数 | 145 |
| 主键 | `mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 3 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `inpat_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `mahp_archived_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `patient_inpat_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `patient_inpat_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `patient_inpat_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `mahp_medical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `paperless_archived_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `paperless_archived_flag_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `paperless_archived_flag_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `mahp_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `mahp_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `mahp_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `admitted_path_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `admitted_path_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `admitted_path_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `admitted_transfer_hosp_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `admitted_transfer_hosp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `admitted_transfer_hosp_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `admitted_transfer_hosp_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `admitted_severity_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `admitted_severity_grade_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `admitted_severity_grade_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `admitted_date` | date | — | — | — | 否 | 否 | — | — |
| 39 | `admitted_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 40 | `admitted_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `admitted_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `admitted_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `admitted_area_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `admitted_area_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `admitted_area_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `admitted_ward` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `admitted_bed` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `discharged_date` | date | — | — | — | 否 | 否 | — | — |
| 49 | `discharged_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 50 | `discharged_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `discharged_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `discharged_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `discharged_area_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `discharged_area_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `discharged_area_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `discharged_ward` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `discharged_bed` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `actual_inpat_days` | smallint | — | — | — | 否 | 否 | — | — |
| 59 | `discharge_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `discharge_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `discharge_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `discharge_accept_hospital` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `discharge_accept_community` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `payment_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `payment_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `payment_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `tcm_treatment_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `tcm_treatment_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 69 | `tcm_treatment_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `outpat_doct_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `outpat_doct_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 72 | `outpat_doct_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `dept_director_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `dept_director_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `dept_director_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `director_physician_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `director_physician_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 78 | `director_physician_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `incharge_physician_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `incharge_physician_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 81 | `incharge_physician_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `house_physician_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `house_physician_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 84 | `house_physician_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `attending_doct_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `attending_doct_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 87 | `attending_doct_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `resp_nurse_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `resp_nurse_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 90 | `resp_nurse_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `studying_doct_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `studying_doct_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 93 | `studying_doct_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `graduate_intern_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `graduate_intern_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 96 | `graduate_intern_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `intern_doct_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `intern_doct_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 99 | `intern_doct_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 100 | `med_team_leader_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `med_team_leader_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 102 | `med_team_leader_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `coder_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 104 | `coder_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 105 | `coder_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `inputer_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `inputer_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 108 | `inputer_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 109 | `collater_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `collater_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 111 | `collater_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 112 | `qc_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `qc_doctor_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 114 | `qc_doctor_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 115 | `qc_nurse_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 116 | `qc_nurse_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 117 | `qc_nurse_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 118 | `qc_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 119 | `coder_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 120 | `inputer_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 121 | `first_submit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 122 | `collater_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 123 | `mahp_lock_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 124 | `mahp_lock_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 125 | `mahp_lock_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 126 | `inner_hospital_str` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 127 | `doctor_mahp_sign` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 128 | `doctor_mahp_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 129 | `electr_medical_record_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 130 | `out_zone_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 131 | `opertion_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 132 | `opertion_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 133 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 134 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 135 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 136 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 137 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 138 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 139 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 140 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 141 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 142 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 143 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 144 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 145 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；145 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
