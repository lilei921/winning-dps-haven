# chart_main

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `chart_main` |
| 对象类型 | TABLE |
| 表注释 | 护理文书主信息 |
| 字段数 | 91 |
| 主键 | `chart_main_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `chart_main_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `chart_main_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `chart_template_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `chart_template_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `chart_template_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `chart_template_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `chart_template_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `chart_template_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `chart_template_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `chart_template_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `chart_template_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `current_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `current_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `current_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `current_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `current_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `current_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `current_bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `business_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `business_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `business_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `chart_main_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `chart_main_date_at` | date | — | — | — | 否 | 否 | — | — |
| 30 | `chart_main_time_at` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 31 | `chart_main_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `chart_main_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `chart_main_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `chart_main_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `chart_item_exist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `chart_resource_location` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 37 | `sign1_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `sign2_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `sign3_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sign4_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sign5_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `sign6_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `sign7_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `sign1_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `sign2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `sign3_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `sign4_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `sign5_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `sign6_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `sign7_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sign1_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `sign2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `sign3_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `sign4_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `sign5_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `sign6_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `sign7_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `sign1_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `sign2_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `sign3_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `sign4_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `sign5_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `sign6_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `sign7_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `chart_main_audit_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `chart_main_archive_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `chart_write_audit_flow_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `chart_write_audit_node_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `chart_assess_sheet_total_point` | numeric(9,1) | — | 9 | 1 | 否 | 否 | — | — |
| 70 | `chart_main_data_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `new_template_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `format_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 73 | `format_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 74 | `content_desc` | text | — | — | — | 否 | 否 | — | — |
| 75 | `pdf_release_url` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 76 | `ofd_release_url` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 77 | `chart_assess_risk_level_color` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 78 | `chart_assess_risk_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 79 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 81 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 82 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 83 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 84 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 85 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 87 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 88 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 89 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 90 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；91 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
