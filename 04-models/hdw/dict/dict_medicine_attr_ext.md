# dict_medicine_attr_ext

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_medicine_attr_ext` |
| 对象类型 | TABLE |
| 表注释 | 药品商品属性扩展(纵表) |
| 字段数 | 19 |
| 主键 | `medicine_ext_attribute_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medicine_ext_attribute_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 4 | `medicine_attribute_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `medicine_attribute_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `medicine_attribute_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `medicine_attribute_value` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 8 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 9 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 10 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 13 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 16 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；19 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
