# rh_outp_appt_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `rh_outp_appt_order` |
| 对象类型 | TABLE |
| 表注释 | 区域协同门诊号源预约记录 |
| 字段数 | 40 |
| 主键 | `rh_outp_appt_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `rh_outp_appt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `patient_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `sex` | character varying(1) | 1 | — | — | 否 | 否 | — | — |
| 5 | `idcard_type` | character varying(2) | 2 | — | — | 否 | 否 | — | — |
| 6 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `birthday` | date | — | — | — | 否 | 否 | — | — |
| 8 | `telephone_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `contact_address` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `apply_org_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `apply_org_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `apply_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `apply_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `apply_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `apply_doctor_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `apply_time` | date | — | — | — | 否 | 否 | — | — |
| 17 | `org_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `org_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `doctor_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `visit_date` | date | — | — | — | 否 | 否 | — | — |
| 24 | `visit_time` | character varying(50) | 50 | — | — | 否 | 否 | — | — |
| 25 | `register_fee` | character varying(50) | 50 | — | — | 否 | 否 | — | — |
| 26 | `appointment_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `status` | character varying(1) | 1 | — | — | 否 | 否 | — | — |
| 29 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 34 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 37 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；40 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
