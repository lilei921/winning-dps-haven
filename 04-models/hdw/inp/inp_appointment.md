# inp_appointment

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_appointment` |
| 对象类型 | TABLE |
| 表注释 | 住院预约 |
| 字段数 | 48 |
| 主键 | `inpat_appointment_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_appointment_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `bed_appointment_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `appointed_admission_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `appointed_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `appointed_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `appointed_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `appointed_adm_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `appointed_adm_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `appointed_adm_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `appointed_adm_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `appointed_adm_room_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `appointed_adm_room_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `appointed_bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `appointed_bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `appointed_bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `appointed_medical_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `appointed_medical_team_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `appointed_medical_team_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `appointed_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `appointed_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `appointed_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `operated_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `operated_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `operated_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `canceling_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `canceling_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `canceling_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `canceled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `cancel_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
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

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；48 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
