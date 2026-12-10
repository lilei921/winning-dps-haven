# outp_bill_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_bill_detail` |
| 对象类型 | TABLE |
| 表注释 | 门诊账单明细 |
| 字段数 | 71 |
| 主键 | `bill_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bill_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `service_purch_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `service_purch_order_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `self_paying_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `commodity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `commodity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `commodity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `commodity_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `commodity_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `commodity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `commodity_pack_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `commodity_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `commodity_pack_unit_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `commodity_spec` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `commodity_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `commodity_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `commodity_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `charging_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `charging_item_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `charging_item_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 30 | `retail_price_numerator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `retail_price_denominator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 32 | `retail_price_unit_factor` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 33 | `retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 34 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 35 | `refund_bill_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `refundable_retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 37 | `standard_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 38 | `standard_price_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 40 | `pre_fulfilled_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 41 | `fulfilled_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 42 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `ms_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `ms_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `ms_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `insurance_limit_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 49 | `insurance_limit_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 50 | `min_pack_unit_conv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `outp_invoice_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `outp_invoice_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `outp_accounting_subject_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `outp_accounting_subject_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `outp_accounting_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `outp_accounting_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `medical_record_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `medical_record_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 62 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 64 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 67 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `billed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；71 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
