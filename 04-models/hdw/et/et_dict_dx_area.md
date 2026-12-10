# et_dict_dx_area

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `et_dict_dx_area` |
| 对象类型 | TABLE |
| 表注释 | 急诊诊疗区字典表 |
| 字段数 | 24 |
| 主键 | `id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `input_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `location` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `description` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 8 | `template_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `register_expire_time` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `status` | smallint | — | — | — | 否 | 否 | — | — |
| 11 | `sort_index` | smallint | — | — | — | 否 | 否 | — | — |
| 12 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 14 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 15 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 16 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 18 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 21 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；24 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
