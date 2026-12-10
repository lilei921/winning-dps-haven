# outp_certificate

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_certificate` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊单据 |
| 字段数 | 77 |
| 主键 | `outp_cert_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_cert_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `outp_cert_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `outp_cert_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `outp_cert_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `outpat_cert_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `idcard_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `omrn` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 17 | `addr_country_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `addr_country_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `addr_country_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `addr_town_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `postal_code` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 36 | `telephone_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `scheduled_date` | date | — | — | — | 否 | 否 | — | — |
| 39 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `visited_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `visited_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `visited_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `fill_in_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `issued_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `issued_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `issued_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `tcm_diag_list` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 50 | `outp_diag_list` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 51 | `chief_complaint` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 52 | `illness_summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 53 | `other_suggestion` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 54 | `leave_days` | numeric(5,1) | — | 5 | 1 | 否 | 否 | 0 | — |
| 55 | `leave_start_date` | date | — | — | — | 否 | 否 | — | — |
| 56 | `leave_end_date` | date | — | — | — | 否 | 否 | — | — |
| 57 | `printed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `ca_signature_ext_no` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 59 | `printed_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 60 | `outpat_cert_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `outpat_cert_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `outpat_cert_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `cert_audited_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `cert_audited_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `cert_audited_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 67 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 69 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 70 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 72 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 73 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 74 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 75 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 76 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；77 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
