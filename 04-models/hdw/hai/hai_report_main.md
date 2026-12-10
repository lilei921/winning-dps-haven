# hai_report_main

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_report_main` |
| 对象类型 | TABLE |
| 表注释 | 报告卡填报信息主表 |
| 字段数 | 59 |
| 主键 | `report_fill_main_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `report_fill_main_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `group_id` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `card_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `card_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `template_define_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `sys_code` | smallint | — | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id_card` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `visit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `dept_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `ward_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `user_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `user_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `report_user_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `report_user_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `submit_user_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `submit_user_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `submit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `exam_user_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `exam_user_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `exam_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `exam_memo` | text | — | — | — | 否 | 否 | — | — |
| 31 | `has_upload_flag` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `upload_user_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `upload_user_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `upload_memo` | text | — | — | — | 否 | 否 | — | — |
| 36 | `card_status` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `diag_class_major_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `diag_class_major_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 39 | `diag_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `diag_class_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 41 | `icd_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `icd_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `miss_flag` | smallint | — | — | — | 否 | 否 | — | — |
| 44 | `late_flag` | smallint | — | — | — | 否 | 否 | — | — |
| 45 | `repeat_flag` | smallint | — | — | — | 否 | 否 | — | — |
| 46 | `advisory_comment` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 47 | `extend_first` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 49 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 53 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 56 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；59 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
