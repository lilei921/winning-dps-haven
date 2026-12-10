# sys_operation_logs

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `sys_operation_logs` |
| 对象类型 | TABLE |
| 表注释 | 系统操作日志记录表 |
| 字段数 | 31 |
| 主键 | `log_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `log_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `log_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `log_time` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 4 | `log_level` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `app_result` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 6 | `security_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 7 | `latency` | integer | — | — | — | 否 | 否 | — | — |
| 8 | `cup_usage` | smallint | — | — | — | 否 | 否 | — | — |
| 9 | `sql_query` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 10 | `user_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `user_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `session_id` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `ip_address` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `mac_address` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `device_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `app_module` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `app_endpoint` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `app_desc` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 19 | `error_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 21 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 23 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 25 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 28 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；31 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
