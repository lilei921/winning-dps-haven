# inp_transfer

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_transfer` |
| 对象类型 | TABLE |
| 表注释 | 住院流转 |
| 字段数 | 64 |
| 主键 | `inpat_transfer_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_transfer_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `bed_appointment_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inpat_transfer_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `inpat_transfer_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inpat_transfer_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `inpat_transfer_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `inpat_transfer_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `inpat_transfer_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `inpat_transfer_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `origin_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `origin_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `origin_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `origin_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `origin_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `origin_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `origin_bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `origin_bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `origin_bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `destination_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `destination_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `destination_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `destination_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `destination_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `destination_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `duty_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `duty_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `duty_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `medical_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `medical_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `medical_team_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `destination_bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `destination_bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `destination_bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `appointed_bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `appointed_bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `appointed_bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `destination_reject_reason` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 44 | `destination_rejected_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `destination_rejected_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `destination_rejected_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `operated_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `operated_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `operated_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `origin_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `dest_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 54 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 57 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
