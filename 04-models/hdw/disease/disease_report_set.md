# disease_report_set

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `disease_report_set` |
| 对象类型 | TABLE |
| 表注释 | 疾病上报组套 |
| 字段数 | 75 |
| 主键 | `id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `card_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `card_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `template_define_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `signature_record_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `sys_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `pat_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `pat_id_card` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `visit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `user_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `user_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `record_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `report_user_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `report_user_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `report_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `submit_user_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `submit_user_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `submit_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `exam_user_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `exam_user_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `exam_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `exam_memo` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 28 | `has_upload` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `upload_user_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `upload_user_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `upload_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `upload_memo` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 33 | `card_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `diag_class_major_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `diag_class_major_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `diag_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `diag_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `icd_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `icd_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `miss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `late_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `repeat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `has_delete` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `extend_first` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `invalid_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 46 | `recheck_user_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `recheck_user_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `recheck_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `medical_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `pat_belong` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `print_num` | smallint | — | — | — | 否 | 否 | — | — |
| 52 | `card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `inpat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `outpat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `temp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `pat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `card_escalation_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `memo` | character varying(1000) | 1000 | — | — | 否 | 否 | — | — |
| 59 | `main_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `back_reason` | character varying(1000) | 1000 | — | — | 否 | 否 | — | — |
| 61 | `diag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `diag_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 63 | `report_user_ca` | text | — | — | — | 否 | 否 | — | — |
| 64 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 65 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 66 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 67 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 69 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 71 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 72 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 74 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；75 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
