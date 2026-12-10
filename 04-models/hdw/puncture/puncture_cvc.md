# puncture_cvc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `puncture_cvc` |
| 对象类型 | TABLE |
| 表注释 | 中央血管导管置入操作表 |
| 字段数 | 45 |
| 主键 | `puncture_cvc_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `puncture_cvc_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `req_ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `req_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `req_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `req_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `req_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `req_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `puncture_oprt_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `puncture_oprt_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `puncture_oprt_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `puncture_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `puncture_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `puncture_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `puncture_oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `picc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `subclavianvein_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `internaljugularvein_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `femoralvein_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `othervein_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `veinport_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `umbilicalvein_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `hospital_area_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 39 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 42 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；45 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
