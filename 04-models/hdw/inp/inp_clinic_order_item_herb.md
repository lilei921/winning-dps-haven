# inp_clinic_order_item_herb

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_clinic_order_item_herb` |
| 对象类型 | TABLE |
| 表注释 | 住院临床医嘱项草药 |
| 字段数 | 66 |
| 主键 | `cli_order_id`、`cli_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('inp_clinic_order_item_herb_serial_no_seq'::regclass) | — |
| 2 | `cli_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `cli_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `order_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `order_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `order_period_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `prescription_name_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `prescription_name_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `prescription_rule_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `prescription_rule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `prescription_rule_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `medicine_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `pharmacy_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `pharmacy_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `pharmacy_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `pack_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `retail_price` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 21 | `dose_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `dose_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `dose_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `start_use_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `drug_usage_freq_days` | integer | — | — | — | 否 | 否 | — | — |
| 29 | `drug_usage_freq_quantity` | integer | — | — | — | 否 | 否 | — | — |
| 30 | `days_of_use` | integer | — | — | — | 否 | 否 | — | — |
| 31 | `decoction_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `decoction_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `decoction_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `served_decoction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `served_decoction_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `served_decoction_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `served_decoction_quantity` | integer | — | — | — | 否 | 否 | — | — |
| 38 | `processed_amount` | integer | — | — | — | 否 | 否 | — | — |
| 39 | `processed_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `processed_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `processed_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `special_decoct_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `special_decoct_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `special_decoct_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `tcm_prescription_order_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `tcm_prescription_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `tcm_prescription_order_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `herbal_extract_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `secret_prescription_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `external_processing_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `express_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `herb_order_copying_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `drgs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 55 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 58 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 60 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 62 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 63 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；66 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
