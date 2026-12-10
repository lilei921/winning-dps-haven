# pe_report

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_report` |
| 对象类型 | TABLE |
| 表注释 | 体检报告 |
| 字段数 | 68 |
| 主键 | `pe_report_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pe_report_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `pe_package_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `pe_package_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `fist_summary_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `pre_summary_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `pre_summary_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `pre_summary_doc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `summary_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `summary_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `summary_doc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `verify_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `verify_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `verify_doc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `verify_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `pe_summary` | text | — | — | — | 否 | 否 | — | — |
| 18 | `pe_suggestion` | text | — | — | — | 否 | 否 | — | — |
| 19 | `pe_summary_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `pe_verify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `pe_conclusion` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `report_print_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `report_print_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `report_print_operator_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `report_print_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `report_print_count` | smallint | — | — | — | 否 | 否 | — | — |
| 27 | `report_deliver_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `report_deliver_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `report_deliver_operator_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `report_deliver_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `report_upload_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `report_upload_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `report_upload_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `report_upload_operator_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `report_sign_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `report_sign_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `report_sign_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `report_sign_operator_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `report_need_print_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `report_need_express_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `pdf_release_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `format_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `format_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `content_desc` | text | — | — | — | 否 | 否 | — | — |
| 45 | `pdf_release_url` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 46 | `pdf_release_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `report_memo` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 48 | `ssap_by_acp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `heq_by_pt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `order_sre_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `collect_css_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `rpt_completion_time` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 53 | `her_car_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `her_carn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `her_csar_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `her_csar_fu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 60 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 62 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；68 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
