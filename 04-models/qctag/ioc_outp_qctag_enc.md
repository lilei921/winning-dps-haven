# ioc_outp_qctag_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ioc_outp_qctag_enc` |
| 对象类型 | TABLE |
| 表注释 | 互联网_线上就诊事实表 |
| 字段数 | 61 |
| 主键 | `encounter_id`、`sys_soid`、`hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 10 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `emr_record_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `std_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `register_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `register_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `reg_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `reg_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `reg_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `reg_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `reg_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `reg_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `ioc_reg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `ioc_reg_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 1 | — |
| 35 | `ioc_reg_amt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 36 | `timeout_no_resp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `succ_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `visit_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 1 | — |
| 39 | `off_hour_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `senior_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `ioc_phar_serv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `ioc_pres_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `drug_deliv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `satisfact_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `complaint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `chg_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `chg_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `chg_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `online_pay_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `pay_amount` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 1 | — |
| 51 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
