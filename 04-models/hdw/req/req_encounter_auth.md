# req_encounter_auth

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `req_encounter_auth` |
| 对象类型 | TABLE |
| 表注释 | 患者就诊访问授权申请 |
| 字段数 | 39 |
| 主键 | `request_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `request_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `request_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `lis_auth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `ris_auth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `emr_auth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `clin_order_auth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `bill_auth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `mahp_auth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `req_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `req_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `req_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `access_auth_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `access_auth_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `access_auth_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `access_auth_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `access_auth_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `access_auth_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `access_auth_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `req_reject_reason` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 28 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
