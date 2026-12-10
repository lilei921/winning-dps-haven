# inp_register

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_register` |
| 对象类型 | TABLE |
| 表注释 | 住院登记 |
| 字段数 | 56 |
| 主键 | `inpat_register_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_register_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `bed_appointment_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `outp_cert_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `admission_route_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `admission_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `admission_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `severity_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `severity_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `severity_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `adm_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `adm_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `adm_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `adm_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `adm_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `adm_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `adm_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `adm_room_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `adm_room_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `inpat_registered_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `inpat_registered_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `inpat_registered_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `inpat_registered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `outpat_diagnosis_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `outpat_diagnosis_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `outpat_diagnosis_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `outpat_diagnosis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `outpat_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `outpat_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `outpat_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 40 | `canceling_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `canceling_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `canceling_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `canceled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `cancel_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
