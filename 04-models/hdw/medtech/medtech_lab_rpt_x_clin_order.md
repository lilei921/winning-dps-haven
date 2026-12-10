# medtech_lab_rpt_x_clin_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lab_rpt_x_clin_order` |
| 对象类型 | TABLE |
| 表注释 | 实验室报告与医嘱对应关系 |
| 字段数 | 18 |
| 主键 | `medtech_rpt_id`、`medtech_rpt_type_no`、`encounter_type_no`、`clin_order_item_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_rpt_type_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `clin_order_item_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 5 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 8 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 9 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 12 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 15 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；18 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
