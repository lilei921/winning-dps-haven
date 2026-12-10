# hai_inp_microbial_result_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_inp_microbial_result_dtl` |
| 对象类型 | TABLE |
| 表注释 | 住院微生物结果明细表 |
| 字段数 | 28 |
| 主键 | `inp_microbial_result_dtl_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_microbial_result_dtl_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `apply_num_unique` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `apply_num` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `ris_item_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 8 | `bacteria_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `bacteria_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `colony_count` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `has_pathogene_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 13 | `has_bacteria_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 14 | `bacteria_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `data_timestamp` | bigint | — | — | — | 否 | 否 | — | — |
| 16 | `third_num` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 18 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 19 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 20 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 22 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 25 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；28 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
