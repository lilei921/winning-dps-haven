# medtech_lab_dict_charging_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lab_dict_charging_item` |
| 对象类型 | TABLE |
| 表注释 | 实验室字典收费项目 |
| 字段数 | 16 |
| 主键 | `lis_charging_item_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `lis_charging_item_no` | character varying(32) | 32 | — | — | 是 | 是 | — | — |
| 2 | `lis_charging_item_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `remark` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 6 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 7 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 10 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 13 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；16 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
