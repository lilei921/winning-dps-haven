# inp_invoice

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_invoice` |
| 对象类型 | TABLE |
| 表注释 | 住院票据 |
| 字段数 | 60 |
| 主键 | `invoice_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `invoice_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `invoice_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `invoice_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `invoice_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `invoice_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `invoice_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `invoice_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `invoice_issue_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `invoice_issue_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `invoice_issue_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `invoice_media_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `invoice_media_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `invoice_media_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `invoice_title_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `invoice_title_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `invoice_title_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `invoice_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `invoice_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `invoice_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `invoice_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `invoice_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `invoice_prefix` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `invoice_display_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `issue_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `settlement_period` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 26 | `invoice_cipher` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 27 | `qr_code_picture` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 28 | `invoice_generated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `electronic_check_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `security_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `terminal_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `invoice_biz_seq_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `invoice_link` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 34 | `invoice_external_link` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 35 | `invoice_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 36 | `invoice_rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 37 | `discount_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 38 | `insur_reim_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 39 | `over_insurance_limit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `third_party_request_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `merge_issue_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `paper_printed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `hide_idcard_no_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `source_issued_invoice_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `refund_invoice_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 47 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 48 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 52 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 54 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 57 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；60 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
