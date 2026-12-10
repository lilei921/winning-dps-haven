# outp_clinic_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_clinic_order` |
| 对象类型 | TABLE |
| 表注释 | 门诊临床医嘱 |
| 字段数 | 96 |
| 主键 | `cli_order_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('outp_clinic_order_serial_no_seq'::regclass) | — |
| 2 | `cli_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `cli_order_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `cli_order_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `cli_order_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `cli_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `cli_order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `cli_order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `cli_order_charge_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `cli_order_charge_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `cli_order_charge_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `prescribing_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `prescribing_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `prescribing_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `prescribing_doctor_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `prescribing_doctor_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `electronic_signature_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `tcm_rx_qty` | integer | — | — | — | 否 | 否 | — | — |
| 32 | `rx_day_qty` | integer | — | — | — | 否 | 否 | — | — |
| 33 | `drug_use_intention_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `drug_use_intention_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `drug_use_intention_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `frequency_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `frequency_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `frequency_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `drip_rate` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 40 | `drip_rate_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `drip_rate_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `drip_rate_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `drip_rate_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `long_rx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `ext_rx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `infusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `uremia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `tcm_labor_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `pediatric_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `chronic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `senile_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `excess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `herbal_extract_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `secret_prescription_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `external_processing_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `express_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `herb_order_copying_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `drgs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `prescription_name_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 63 | `prescription_rule_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `prescription_rule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `prescription_rule_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 66 | `start_use_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `drug_usage_freq_days` | integer | — | — | — | 否 | 否 | — | — |
| 68 | `drug_usage_freq_quantity` | integer | — | — | — | 否 | 否 | — | — |
| 69 | `decoction_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `decoction_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `decoction_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 72 | `served_decoction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `served_decoction_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `served_decoction_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 75 | `served_decoction_quantity` | integer | — | — | — | 否 | 否 | — | — |
| 76 | `processed_amount` | integer | — | — | — | 否 | 否 | — | — |
| 77 | `processed_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `processed_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `processed_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 80 | `advice` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 81 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `prescribed_hosp_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `exec_hosp_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `exec_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 86 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 87 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 88 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 89 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 90 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 92 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 93 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 94 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 95 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；96 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
