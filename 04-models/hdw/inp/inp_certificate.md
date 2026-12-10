# inp_certificate

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_certificate` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊单据 |
| 字段数 | 55 |
| 主键 | `inpat_certificate_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_certificate_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `inpat_cert_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inpat_cert_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `inpat_cert_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `inpat_cert_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `imrn` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 14 | `bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `admitted_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `admitted_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `admitted_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `tcm_diag_list` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 24 | `outp_diag_list` | character varying(7000) | 7000 | — | — | 否 | 否 | — | — |
| 25 | `illness_summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 26 | `treatment_suggestion` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 27 | `fill_in_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `issued_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `issued_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `issued_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `issued_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `issued_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `issued_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `printed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `ca_signature_ext_no` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 36 | `printed_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 37 | `inpat_cert_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `inpat_cert_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `inpat_cert_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `approval_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `approval_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `approval_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `reject_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 44 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 45 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 50 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 52 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；55 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
