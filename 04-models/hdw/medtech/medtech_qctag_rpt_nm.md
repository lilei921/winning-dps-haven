# medtech_qctag_rpt_nm

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_qctag_rpt_nm` |
| 对象类型 | TABLE |
| 表注释 | 核医学质量标签_检查报告 |
| 字段数 | 61 |
| 主键 | `medtech_rpt_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 10 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `exam_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `exam_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `exam_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `nm_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `nm_fdg_petct_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `nm_petct_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `nm_spect_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `nm_bone_scint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `exam_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `exam_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `abnormal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `critical_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `critical_circulate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `critical_circulate_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `critical_circulate_in10m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `positive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `emg_order_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `emg_2h_complete_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `rpt_write_std_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `nm_hosp_first_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `nm_deauville_score_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `nm_spect_img_qc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `nm_petct_img_qc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `nm_petct_rpt_elem_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `nm_path_exist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `nm_rpt_path_concord_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `nm_lymphoma_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `nm_rad_pharm_extrav_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
