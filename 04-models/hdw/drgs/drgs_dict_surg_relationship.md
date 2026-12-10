# drgs_dict_surg_relationship

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `drgs_dict_surg_relationship` |
| 对象类型 | TABLE |
| 表注释 | DRGS手术组对照信息 |
| 字段数 | 20 |
| 主键 | `drgs_type_code`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `drgs_type_code` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `surg_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `surg_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `surg_type_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `surg_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `surg_level_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `surg_level_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `use_status_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 9 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 10 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 11 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 14 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 17 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；20 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
