# outp_clinic_order_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_clinic_order_item` |
| 对象类型 | TABLE |
| 表注释 | 门诊临床医嘱项 |
| 字段数 | 56 |
| 主键 | `cli_order_id`、`cli_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('outp_clinic_order_item_serial_no_seq'::regclass) | — |
| 2 | `cli_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `cli_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `linkage_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `linkage_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `service_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `service_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `service_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `service_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `service_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `service_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `service_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `order_item_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 19 | `retail_price` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 20 | `prescribed_qty` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 21 | `retail_amount` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 22 | `prescribed_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `prescribed_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `prescribed_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `prescribed_unit_conv_factor` | integer | — | — | — | 否 | 否 | — | — |
| 26 | `advice` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 27 | `linkage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `urgent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `clinical_trial_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `day_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `special_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `do_not_charge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `self_payment_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `gcp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `recipe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `inusr_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `inusr_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `purch_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `settled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `gcp_project_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `gcp_project_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
