# inp_encounter

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_encounter` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊 |
| 字段数 | 113 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_cause` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `armymen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `armymen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `armymen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `age` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 22 | `med_insti_insur_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `prepaid_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 24 | `encounter_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `encounter_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `encounter_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `first_admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `admitted_to_ward_oper_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `admitted_to_ward_oper_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `admitted_to_ward_oper_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `admitted_to_ward_oper_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `admitted_to_ward_route_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `admitted_to_ward_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `admitted_to_ward_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `hospitalization_times` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `current_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `current_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `current_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `current_medical_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `current_medical_group_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `current_medical_group_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `current_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `current_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `current_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `planned_discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `discharged_from_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `discharged_from_ward_oper_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `discharged_from_ward_oper_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `discharged_from_ward_oper_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `discharge_outcome_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `discharge_outcome_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `discharge_outcome_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `clinical_pathway_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `medical_record_sealed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `digital_certificate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `discharged_from_hospital_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `discharged_from_hosp_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `discharged_from_hosp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `discharged_from_hosp_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `in_ward_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `on_leave_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `discharge_settlement_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `pre_discharge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `pre_discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `charge_checked_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `charge_checked_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `charge_checked_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `appointment_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `appointment_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `appointment_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `inpatient_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `inpatient_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `inpatient_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `current_nurse_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `current_nurse_group_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 78 | `current_nurse_group_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `inpat_enc_biz_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `inpat_enc_biz_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `inpat_enc_biz_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 82 | `imrn` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 83 | `admission_scene_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `bld_donation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `encounter_ext_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `secrecy_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `secrecy_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `responsible_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `responsible_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `responsible_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 92 | `incharge_physician_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `incharge_physician_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `incharge_physician_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 95 | `director_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `director_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `director_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 98 | `gcp_project_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `gcp_project_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 100 | `total_bill_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | 0 | — |
| 101 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 102 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 104 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 105 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 106 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 107 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 108 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 109 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 110 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 111 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 112 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `statistic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；113 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
