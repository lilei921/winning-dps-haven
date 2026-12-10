# pis_registration

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pis_registration` |
| 对象类型 | TABLE |
| 表注释 | 病理检查登记 |
| 字段数 | 70 |
| 主键 | `pis_registration_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pis_registration_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pathol_exam_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `pis_exam_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `pis_exam_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `pis_exam_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 23 | `hosp_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `ward_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 26 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `send_hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `send_hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `apply_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `apply_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `apply_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `apply_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `apply_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `apply_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `apply_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `send_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `send_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `send_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `send_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `send_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `send_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `clinic_diag_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 44 | `operation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `register_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `register_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `register_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `registered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `specimen_used_up_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `specimen_location_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `drawn_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `exam_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `exam_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `exam_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `item_charge_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `item_charge_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `item_charge_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `remark` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 59 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 62 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 64 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 67 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；70 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
