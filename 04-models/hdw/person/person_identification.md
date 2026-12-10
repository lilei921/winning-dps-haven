# person_identification

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `person_identification` |
| 对象类型 | TABLE |
| 表注释 | 患者证件信息 |
| 字段数 | 23 |
| 主键 | `personal_identification_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `personal_identification_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pat_scope_id` | smallint | — | — | — | 否 | 否 | 127 | — |
| 4 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `identification_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `identification_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `identification_source_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `identification_expired_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 13 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 14 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 15 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 17 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 20 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；23 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
