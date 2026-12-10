# inp_qctag_bill_dtl

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_qctag_bill_dtl` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊账单明细记录表 |
| 字段数 | 72 |
| 主键 | `inpatient_bill_detail_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpatient_bill_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpatient_bill_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `produce_fee_encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `fee_encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `fee_encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `fee_encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `prescribed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `prescribed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `prescribed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `prescribing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `prescribing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `prescribing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `cli_order_item_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 27 | `standard_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 28 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 29 | `retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 30 | `standard_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 32 | `rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 33 | `ms_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `ms_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `ms_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `insur_high_price_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `wm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `tcmpat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `tcmherb_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `essential_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `medical_service_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `use_tcm_treat_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `clin_diag_reagent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `matl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `surg_matl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `op_matl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `op_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `icu_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `herb_prepa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `statistic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 59 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 61 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 62 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 63 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `lab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `charging_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `charging_item_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `charging_item_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 72 | `keymon_drug_fee_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；72 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
