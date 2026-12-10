# outer_medtech_ris_result

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outer_medtech_ris_result` |
| 对象类型 | TABLE |
| 表注释 | 外院检查报告结果 |
| 字段数 | 34 |
| 主键 | `outer_medtech_ris_result_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outer_medtech_ris_result_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outer_medtech_report_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `report_serial_number` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `inspect_number` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `inspect_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `exam_type_number` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `body_part_code_std` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `body_part_name_std` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `exam_position_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `exam_position` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `exam_result` | text | — | — | — | 否 | 否 | — | — |
| 13 | `exam_findings` | text | — | — | — | 否 | 否 | — | — |
| 14 | `check_diagnosis` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 15 | `image_no` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 16 | `image_no_url` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 17 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 18 | `project_mutual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `project_mutual_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `recognition_status_no` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `reason` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 22 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
