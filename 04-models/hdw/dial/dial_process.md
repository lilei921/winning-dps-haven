# dial_process

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dial_process` |
| 对象类型 | TABLE |
| 表注释 | 血透执行过程明细 |
| 字段数 | 37 |
| 主键 | `dial_process_no`、`dial_main_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dial_process_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `dial_main_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `dial_date_at` | date | — | — | — | 否 | 否 | — | — |
| 11 | `dial_time_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `record_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `vp` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 14 | `tmp` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 15 | `ec` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 16 | `bld_flow_rate` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 17 | `uf_flow_rate` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 18 | `uf_vol` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 19 | `temp` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 20 | `sbp` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `dbp` | smallint | — | — | — | 否 | 否 | — | — |
| 22 | `pr` | smallint | — | — | — | 否 | 否 | — | — |
| 23 | `hr` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `rr` | smallint | — | — | — | 否 | 否 | — | — |
| 25 | `sao2` | smallint | — | — | — | 否 | 否 | — | — |
| 26 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 31 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 34 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；37 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
