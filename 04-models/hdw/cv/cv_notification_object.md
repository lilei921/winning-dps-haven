# cv_notification_object

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cv_notification_object` |
| 对象类型 | TABLE |
| 表注释 | 危急值通知对象 |
| 字段数 | 32 |
| 主键 | `cv_notification_object_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cv_notification_object_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cv_report_action_log_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `cv_notified_party_role_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `cv_notified_party_role_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `cv_notified_party_role_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `cv_notifi_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `sys_catalog_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `sys_catalog_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `sys_catalog_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `version_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `supplier_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `supplier_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `supplier_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 15 | `employee_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `employee_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `bu_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 29 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；32 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
