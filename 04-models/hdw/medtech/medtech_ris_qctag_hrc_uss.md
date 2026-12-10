# medtech_ris_qctag_hrc_uss

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_qctag_hrc_uss` |
| 对象类型 | TABLE |
| 表注释 | 检查质量标签表_超声人力统计 |
| 字段数 | 30 |
| 主键 | `report_detail_id`、`stat_date_at`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `report_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `stat_date_at` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 3 | `stat_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `stat_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `stat_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `stat_source_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `stat_dat_ver` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inspection_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `inspection_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `inspection_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `inspection_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 15 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 18 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `created_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `modified_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 23 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 25 | `local_created_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `local_modified_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `inspection_by_id` | character varying(64) | 64 | — | — | 否 | 否 | — | 检验/检查医生标识 |
| 30 | `doctor_count` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | 医师人次计数 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；30 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
