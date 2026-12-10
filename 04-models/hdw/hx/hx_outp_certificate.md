# hx_outp_certificate

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hx_outp_certificate` |
| 对象类型 | TABLE |
| 表注释 | 历史门诊凭证 |
| 字段数 | 72 |
| 主键 | `outp_cert_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_cert_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `ext_outp_cert_id` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 3 | `src_system` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `ext_encounter_id` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `outp_cert_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `outp_cert_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `outp_cert_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `outpat_cert_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `ext_patient_id` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `patient_card_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `idcard_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `omrn` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 23 | `addr_country_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `addr_country_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `addr_country_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `addr_town_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `addr_village` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `addr_house_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `postal_code` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 42 | `telephone_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `scheduled_date` | date | — | — | — | 否 | 否 | — | — |
| 45 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `visited_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `visited_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `visited_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `fill_in_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `issued_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `issued_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `issued_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `printed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `ca_signature_ext_no` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 57 | `printed_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 58 | `outpat_cert_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `outpat_cert_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `outpat_cert_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 63 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 64 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 66 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 68 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 69 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；72 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
