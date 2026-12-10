# outp_emr_content

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_emr_content` |
| 对象类型 | TABLE |
| 表注释 | 门诊电子病历内容 |
| 字段数 | 39 |
| 主键 | `outp_emr_content_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_emr_content_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_emr_content_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `outpatient_emr_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `outpatient_emr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `emr_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `emr_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `emr_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `emr_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `major_version` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `minor_version` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `fix_version` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `omrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `record_json_text` | text | — | — | — | 否 | 否 | — | — |
| 21 | `emr_resource_location` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 22 | `cd_format` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `cd_content` | text | — | — | — | 否 | 否 | — | — |
| 24 | `cd_content_source` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 25 | `ofd_release_url` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 26 | `es_id` | integer | — | — | — | 否 | 否 | — | — |
| 27 | `es_no` | integer | — | — | — | 否 | 否 | — | — |
| 28 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 33 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 36 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；39 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
