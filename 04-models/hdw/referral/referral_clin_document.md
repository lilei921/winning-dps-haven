# referral_clin_document

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `referral_clin_document` |
| 对象类型 | TABLE |
| 表注释 | 转诊对应临床文书 |
| 字段数 | 49 |
| 主键 | `referral_clin_document_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `referral_clin_document_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `referral_req_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `referral_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `hospital_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `person_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `clin_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `clin_document_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `clin_document_version` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `source_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `source_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `clin_document_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `clin_document_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `pdf_exist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `text_section_exist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `structured_data_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `document_create_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `document_create_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `document_create_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `audit_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `audit_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `file_store_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `format_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `format_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `content_desc` | text | — | — | — | 否 | 否 | — | — |
| 34 | `display_seq_no` | integer | — | — | — | 否 | 否 | — | — |
| 35 | `emr_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `emr_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 43 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 46 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；49 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
