# cvd_qctag_inp_stemi

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cvd_qctag_inp_stemi` |
| 对象类型 | TABLE |
| 表注释 | 心血管-急性ST段抬高型心肌梗死业务表 |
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
| 25 | `stemi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `stemi_ecg10_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `stemi_asp1h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `stemi_p2y12_1h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `stemi_24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `stemi_24h_repf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `stemi_24h_throm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `stemi_24h_dtd90_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `stemi_24h_throm_dtn30_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `stemi_bb24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `stemi_ucg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `stemi_asp_dc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `stemi_p2y12_dc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `stemi_bb_dc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `stemi_statin_dc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `stemi_acei_dc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `stemi_arb_dc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `disch_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `fu_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `stemi_30d_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `stemi_30d_readmit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 54 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 55 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 57 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 59 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `arrival_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `stemi_dtd_min` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 65 | `stemi_dtn_min` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 66 | `stemi_throm_win_elig_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `stemi_pci_win_elig_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `stemi_throm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；68 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
