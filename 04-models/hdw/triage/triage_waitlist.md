# triage_waitlist

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `triage_waitlist` |
| 对象类型 | TABLE |
| 表注释 | 分诊候诊队列 |
| 字段数 | 29 |
| 主键 | `waitlist_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `waitlist_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `nurse_reception_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `nurse_reception_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `nurse_reception_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `waitlist_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `waitlist_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `waitlist_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `waitlist_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `waitlist_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `waitlist_priority` | integer | — | — | — | 否 | 否 | — | — |
| 11 | `triage_service_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `triage_service_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `triage_service_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `waitlist_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `outp_clinic_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `outp_clinic_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `outp_clinic_area_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 19 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 23 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 26 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；29 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
