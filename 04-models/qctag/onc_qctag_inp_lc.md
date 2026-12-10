# onc_qctag_inp_lc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `onc_qctag_inp_lc` |
| 对象类型 | TABLE |
| 表注释 | 肿瘤专业_肺癌住院报告表 |
| 字段数 | 63 |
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
| 12 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `clin_tnm_code` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `clin_tnm_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `path_tnm_code` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `path_tnm_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `lc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `first_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `first_nonsurg_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `first_trt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `first_tumor_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `first_tumor_drug_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `line1_plan_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `onc_surg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `path_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `init_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `surg_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `comp_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `pre_nonsurg_path_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `pre_trt_clin_tnm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `pre_trt_tnm_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `onc_qc_007_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `onc_qc_008_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `onc_qc_009_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `onc_qc_010_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `onc_qc_012_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `onc_qc_013_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `onc_qc_014_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `onc_qc_015_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `onc_qc_018_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `onc_qc_019_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `onc_qc_020_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `onc_qc_021_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `r0_resection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 56 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 58 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 60 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；63 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
