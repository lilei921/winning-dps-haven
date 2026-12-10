# child_guardian

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `child_guardian` |
| 对象类型 | TABLE |
| 表注释 | 儿童监护人信息 |
| 字段数 | 27 |
| 主键 | `child_guardian_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `child_guardian_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `child_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `child_guardian_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `child_guardian_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `child_guardian_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `identity_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 11 | `telephone_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `first_guardian_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `first_guardian_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `first_guardian_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 17 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 18 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 19 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 21 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 24 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；27 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
