# cvd_qctag_inp_pci

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cvd_qctag_inp_pci` |
| 对象类型 | TABLE |
| 表注释 | 心内-冠脉介入治疗业务表 |
| 字段数 | 61 |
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
| 11 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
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
| 25 | `surgery_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `surgery_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `surgery_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `device_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `pci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `stemi_ppci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `pci_dtd_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 33 | `nste_acs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `angio_success_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `clin_success_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `pci_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `pre_dapt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `inp_statin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `elect_pci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `onset_12h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `ppci_12h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `nste_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `stent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `stent_implant_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 45 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 56 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 58 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；61 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
