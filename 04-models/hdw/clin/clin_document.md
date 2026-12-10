# clin_document

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `clin_document` |
| 对象类型 | TABLE |
| 表注释 | 临床文档 |
| 字段数 | 36 |
| 主键 | `clin_document_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `clin_document_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `clin_document_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `newborn_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `source_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `source_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `source_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `clin_document_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `clin_document_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `doc_activity_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `doc_activity_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `document_create_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `document_create_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `document_create_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `audit_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `audit_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 30 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 33 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；36 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
