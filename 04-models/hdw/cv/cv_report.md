# cv_report

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cv_report` |
| 对象类型 | TABLE |
| 表注释 | 危急值报告 |
| 字段数 | 61 |
| 主键 | `cv_report_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cv_report_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `svc_req_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `cv_report_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `cv_process_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `cv_process_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `cv_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `cv_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `cv_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `sys_catalog_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `sys_catalog_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `sys_catalog_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `version_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `supplier_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `supplier_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `supplier_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `retest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `inst_lose_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `cv_activity_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `cv_activity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `cv_activity_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `critical_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `critical_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `critical_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `cv_content` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 31 | `cli_accepted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `cvnt_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 33 | `cv_pub_overtime_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `specimen_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `specimen_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `specimen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `specimen_collect_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `speci_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `speci_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 40 | `instrument_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `exam_service_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `exam_device_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `inpatient_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `inpatient_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `inpatient_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `inpatient_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `inpatient_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `inpatient_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 53 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 55 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
