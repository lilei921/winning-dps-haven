# outp_qctag_rx_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_qctag_rx_dtl` |
| 对象类型 | TABLE |
| 表注释 | 门诊专项_处方明细 |
| 字段数 | 77 |
| 主键 | `cli_order_id`、`cli_order_item_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cli_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cli_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `recipe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `prescribing_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `prescribing_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `prescribing_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `long_rx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `infusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `pediatric_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `prescription_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `order_item_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 24 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `medicine_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `med_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `med_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `med_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `pack_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 32 | `dose_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `dose_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `dose_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `retail_price` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `prescribed_qty` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 37 | `retail_amount` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 38 | `prescribed_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `prescribed_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `prescribed_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `advice` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 42 | `dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `frequency_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `frequency_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `frequency_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `drip_rate` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 49 | `drip_rate_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `drip_rate_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `drip_rate_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `drip_rate_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `start_use_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `drug_usage_freq_days` | integer | — | — | — | 否 | 否 | — | — |
| 55 | `self_provided_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `self_admin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `major_psychosis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `gcp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `emerg_med_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `western_med_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `essential_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `antibiotic_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 67 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 69 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 70 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 72 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 73 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 74 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 75 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 76 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；77 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
