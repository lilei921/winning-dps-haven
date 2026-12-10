# enc_scale_asmt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `enc_scale_asmt` |
| 对象类型 | TABLE |
| 表注释 | 量表评估记录 |
| 字段数 | 68 |
| 主键 | `enc_scale_asmt_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `enc_scale_asmt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `enc_scale_asmt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `assess_sheet_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `assess_sheet_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `assess_sheet_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 12 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `enc_stage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `enc_stage_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `dx_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `assess_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `assess_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `assess_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `assess_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `assess_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `assess_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `assess_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `complete_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `audit_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `audit_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `released_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `assess_score` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 48 | `level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `level_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `asmt_result` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 51 | `format_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `format_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `content_desc` | text | — | — | — | 否 | 否 | — | — |
| 54 | `pdf_release_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 55 | `pdf_release_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 60 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 62 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；68 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
