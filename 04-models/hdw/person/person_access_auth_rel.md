# person_access_auth_rel

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `person_access_auth_rel` |
| 对象类型 | TABLE |
| 表注释 | 患者信息亲属访问授权 |
| 字段数 | 37 |
| 主键 | `access_auth_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `access_auth_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `access_auth_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `access_auth_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `access_auth_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `access_auth_type_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `access_auth_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `access_auth_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `pat_scope_id` | smallint | — | — | — | 否 | 否 | 127 | — |
| 10 | `full_name_pat` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `identity_type_pat_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `identity_type_pat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `identity_type_pat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `identity_no_pat` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 15 | `rel_person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `rel_pat_scope_id` | smallint | — | — | — | 否 | 否 | 127 | — |
| 17 | `full_name_rel` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `identity_type_rel_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `identity_type_rel_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `identity_type_rel_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `identity_no_rel` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 22 | `family_relationship_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `family_relationship_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 30 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 32 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 34 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；37 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
