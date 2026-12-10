# medtech_pis_qctag_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_pis_qctag_rpt` |
| 对象类型 | TABLE |
| 表注释 | 病理质量标签表_病理报告统计 |
| 字段数 | 42 |
| 主键 | `pis_qctag_rpt_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pis_qctag_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_ris_pathol_exam_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `req_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `req_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `req_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `surg_quick_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `hpd_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `cpd_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `mpd_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `release_on_time_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `pathol_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `pathol_dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `pathol_dx_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `surg_quick_dx_x_paraffin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `pathol_dx_x_clin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `lab_sqc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `lab_sqc_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `pathol_dx_full_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `pathol_dx_code_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 36 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 38 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `lab_sqc_diag_cons_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；42 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
