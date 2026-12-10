# treatment_appointment

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `treatment_appointment` |
| 对象类型 | TABLE |
| 表注释 | 治疗预约 |
| 字段数 | 66 |
| 主键 | `treat_appt_id`、`treat_category_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `treat_appt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `treat_category_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `treat_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `enc_card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `treat_appt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `cli_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `cli_order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `cli_order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `treat_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `treat_oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `treat_oprt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `req_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `req_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `req_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `exec_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `appt_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `appt_start_at` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 38 | `appt_end_at` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 39 | `appt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `appt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `appt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `appt_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `appt_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `appt_status_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `precaution_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 46 | `device_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `device_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `device_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `bedside_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `checkin_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `checkin_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `checkin_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `checkin_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 58 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 60 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 62 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 63 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；66 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
