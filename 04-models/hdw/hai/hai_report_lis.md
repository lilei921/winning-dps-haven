# hai_report_lis

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_report_lis` |
| 对象类型 | TABLE |
| 表注释 | 院感报告卡检验信息表 |
| 字段数 | 32 |
| 主键 | `hai_report_lis_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hai_report_lis_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `report_fill_main_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `visit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `has_result_flag` | smallint | — | — | — | 否 | 否 | — | — |
| 6 | `has_result_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `lis_type` | smallint | — | — | — | 否 | 否 | — | — |
| 8 | `apply_num_unique` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `submit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `item_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `item_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `specimen_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `specimen_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `has_pathogene_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `bacteria_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `bacteria_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `has_bacteria_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `resis_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `bacteria_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 29 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；32 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
