# person_access_auth

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `person_access_auth` |
| 对象类型 | TABLE |
| 表注释 | 患者信息访问授权 |
| 字段数 | 21 |
| 主键 | `person_id`、`pat_scope_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `person_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pat_scope_id` | smallint | — | — | — | 是 | 是 | 127 | — |
| 3 | `access_auth_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `access_auth_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `access_auth_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `access_auth_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `access_auth_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `inp_encounter_id_list` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 9 | `valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 11 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 12 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 13 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 15 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 18 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；21 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
