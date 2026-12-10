# manu_order_item_clin_ext

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `manu_order_item_clin_ext` |
| 对象类型 | TABLE |
| 表注释 | 手工单项临床扩展信息 |
| 字段数 | 30 |
| 主键 | `manu_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `manu_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `urgent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 3 | `clinical_summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 4 | `exam_purpose` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 5 | `notes` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 6 | `speci_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `speci_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `speci_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `past_diagnosis` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `operation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `operation_findings` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `infectious_disease_history` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `imaging_studies_result` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 14 | `summary_disease_history` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 16 | `dose_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `dose_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `dose_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 21 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 22 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
