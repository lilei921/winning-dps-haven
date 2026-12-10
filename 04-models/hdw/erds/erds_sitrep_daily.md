# erds_sitrep_daily

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `erds_sitrep_daily` |
| 对象类型 | TABLE |
| 表注释 | 突发应急日报记录 |
| 字段数 | 34 |
| 主键 | `erds_event_id`、`report_date`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `erds_event_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `erds_event_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `event_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `event_location` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `report_date` | character varying(16) | 16 | — | — | 是 | 是 | — | — |
| 6 | `first_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `event_time_period` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 8 | `newly_report_cases` | smallint | — | — | — | 否 | 否 | 0 | — |
| 9 | `active_report_cases` | smallint | — | — | — | 否 | 否 | 0 | — |
| 10 | `newly_fatality_cases` | smallint | — | — | — | 否 | 否 | 0 | — |
| 11 | `total_fatality_cases` | smallint | — | — | — | 否 | 否 | 0 | — |
| 12 | `exclude_cases` | smallint | — | — | — | 否 | 否 | 0 | — |
| 13 | `symptom_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 14 | `disease_cause` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 15 | `measures_taken` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 16 | `erds_rpt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `erds_rpt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `contact_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `contact_other` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `addition_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `org_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 26 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 28 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 31 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；34 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
