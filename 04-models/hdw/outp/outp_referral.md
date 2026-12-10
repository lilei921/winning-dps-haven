# outp_referral

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_referral` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊-院内转诊 |
| 字段数 | 58 |
| 主键 | `outp_referral_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_referral_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `origin_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `origin_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `origin_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `origin_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `origin_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `origin_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `origin_ess_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `origin_ess_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `origin_ess_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `origin_ess_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `origin_ess_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `origin_ess_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `discharged_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `discharged_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `discharged_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `destination_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `destination_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `destination_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `destination_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `destination_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `destination_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `destination_ess_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `destination_ess_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `destination_ess_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `destination_ess_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `destination_ess_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `destination_ess_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `admitted_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `admitted_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `admitted_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `referral_reason` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 42 | `referral_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `referral_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `referral_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `trans_encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 49 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 50 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 52 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 55 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；58 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
