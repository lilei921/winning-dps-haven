# medtech_dna_report

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_dna_report` |
| 对象类型 | TABLE |
| 表注释 | 基因医技报告 |
| 字段数 | 74 |
| 主键 | `medtech_rpt_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `medtech_rpt_title` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 18 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `dx_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `clinical_summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 28 | `exam_purpose` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 29 | `labtest_barcode_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 30 | `speci_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `speci_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `speci_text` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 33 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `submitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `req_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `req_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `req_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `exec_org_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `exec_org_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `inspection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 44 | `medtech_rpt_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `image_ftp_address` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 46 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `clin_order_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 48 | `clin_order_item_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 49 | `cli_order_req_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `cli_order_req_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `cli_order_req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `charge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `exam_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `exam_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `exception_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `exam_result` | character varying(8000) | 8000 | — | — | 否 | 否 | — | — |
| 57 | `exam_conclusion` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 58 | `exam_extension_obj` | text | — | — | — | 否 | 否 | — | — |
| 59 | `ofd_release_url` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 60 | `dna_data_url` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 61 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 64 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 65 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 66 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 68 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 70 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 71 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；74 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
