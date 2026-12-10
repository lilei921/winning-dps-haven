# hai_qctag_inp_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_qctag_inp_enc` |
| 对象类型 | TABLE |
| 表注释 | 院感专项_住院就诊记录表 |
| 字段数 | 52 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `newborn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 9 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `admit_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `admit_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `admit_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `disch_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `disch_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `disch_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `attending_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `attending_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `attending_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `key_abx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `key_abx_combi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `pre_etiology_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `discharge_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `discharge_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `discharge_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 40 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 42 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 44 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `incis_c1_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `antibact_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `abx_systemic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；52 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
