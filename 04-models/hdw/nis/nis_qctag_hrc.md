# nis_qctag_hrc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `nis_qctag_hrc` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 47 |
| 主键 | `report_detail_id`、`stat_date_at`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `report_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `stat_date_at` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 3 | `stat_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `stat_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `stat_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `stat_source_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `stat_dat_ver` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `employee_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `employee_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `nursing_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `nursing_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `nursing_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `nursing_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `nursing_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `nursing_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `entry_date_at` | date | — | — | — | 否 | 否 | — | — |
| 27 | `working_years` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 28 | `nurse_cert_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `ward_nurse_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `pediatric_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `work_year_lt_5_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `work_year_ge_20_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 40 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；47 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
