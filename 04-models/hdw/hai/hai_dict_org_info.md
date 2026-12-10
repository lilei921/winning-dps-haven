# hai_dict_org_info

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_dict_org_info` |
| 对象类型 | TABLE |
| 表注释 | HAI组织机构信息表 |
| 字段数 | 30 |
| 主键 | `hai_dict_org_info_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hai_dict_org_info_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `py` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `wb` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `org_cls` | integer | — | — | — | 否 | 否 | — | — |
| 7 | `parent_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `created_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `modified_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 12 | `has_delete` | integer | — | — | — | 否 | 否 | — | — |
| 13 | `has_used` | integer | — | — | — | 否 | 否 | — | — |
| 14 | `third_num` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `org_range` | integer | — | — | — | 否 | 否 | — | — |
| 16 | `org_type` | integer | — | — | — | 否 | 否 | — | — |
| 17 | `api_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `icu_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 19 | `nicu_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 20 | `has_modify` | integer | — | — | — | 否 | 否 | — | — |
| 21 | `data_timestamp` | bigint | — | — | — | 否 | 否 | — | — |
| 22 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 27 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；30 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
