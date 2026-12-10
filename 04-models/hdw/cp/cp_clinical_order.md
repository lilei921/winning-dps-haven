# cp_clinical_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cp_clinical_order` |
| 对象类型 | TABLE |
| 表注释 | 临床路径医嘱组套 |
| 字段数 | 78 |
| 主键 | `tpl_clinical_order_order_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `tpl_clinical_order_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cli_order_elec_requisition_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `clinical_order_template_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `clinical_order_template_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `group_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `group_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `requisition_group_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `cli_order_scenario_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `cli_order_scenario_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `cli_order_scenario_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `order_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `order_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `order_period_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `recommend_exec_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `recommend_exec_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `recommend_exec_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `repeat_exec_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `repeat_exec_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `repeat_exec_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `coll_diagn_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `coll_diagn_treat_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `coll_diagn_treat_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `coll_diagn_treat_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `coll_diagn_treat_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `coll_diagn_treat_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `coll_diagn_treat_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `days_of_use` | integer | — | — | — | 否 | 否 | — | — |
| 34 | `freq_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `freq_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `freq_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `dosage_route_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `dosage_route_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `dosage_route_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `drip_rate` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 41 | `drip_rate_h` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 42 | `drip_rate_unit_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `drip_rate_unit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `drip_rate_unit_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `drip_rate_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 46 | `usage_desc_type_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `usage_desc_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `usage_desc_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `prescription_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `prescription_rule_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `prescription_rule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `prescription_rule_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `decoction_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `decoction_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `decoction_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `served_decoction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `served_decoction_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `served_decoction_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 59 | `served_decoction_quantity` | integer | — | — | — | 否 | 否 | — | — |
| 60 | `processed_amount` | integer | — | — | — | 否 | 否 | — | — |
| 61 | `processed_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `herbal_extract_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `secret_prescription_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `external_processing_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `pulse_case` | text | — | — | — | 否 | 否 | — | — |
| 66 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 67 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 68 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 69 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 70 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 72 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 74 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 75 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 76 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 77 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；78 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
