# medtech_ris_report_picture

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_report_picture` |
| 对象类型 | TABLE |
| 表注释 | 检查报告医学图片 |
| 字段数 | 36 |
| 主键 | `medtech_rpt_picture_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_rpt_picture_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_rpt_picture_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `medtech_rpt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `pic_class_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `pic_class_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `pps_studyuid` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `study_description` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `image_study_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `pps_seriesuid` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `series_description` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `format_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `format_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `attach_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `attach_title` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `attach_desc` | text | — | — | — | 否 | 否 | — | — |
| 21 | `digital_image_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `simulated_image_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 30 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 33 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；36 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
