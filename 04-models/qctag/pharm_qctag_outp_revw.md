# pharm_qctag_outp_revw

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pharm_qctag_outp_revw` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 53 |
| 主键 | `pharm_outp_revw_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pharm_outp_revw_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `recipe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
| 13 | `scheduled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `recipe_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `recipe_doc_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `recipe_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `recipe_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `recipe_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `recipe_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `recipe_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `recipe_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `recipe_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `med_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `med_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `med_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `pharmacy_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `pharmacy_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `pharmacy_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `reviewer_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `reviewer_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `reviewer_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `review_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `stat_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `op_rx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `emg_rx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `reviewed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `reasonable_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 44 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 45 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `qualified_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；53 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
