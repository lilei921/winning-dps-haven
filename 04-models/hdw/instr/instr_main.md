# instr_main

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `instr_main` |
| 对象类型 | TABLE |
| 表注释 | 设备登记卡 |
| 字段数 | 91 |
| 主键 | `instr_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `instr_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `card_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `asset_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `storage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `instr_type_code` | character varying(64) | 64 | — | — | 否 | 否 | 127 | — |
| 7 | `instr_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `instr_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `batch_no` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 10 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `bill_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `bill_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `bill_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `card_create_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `card_create_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `card_create_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `card_create_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `take_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `take_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `take_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `safekeep_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `safekeep_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `safekeep_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `asset_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `asset_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `asset_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `buy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `use_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `depreciation_rule_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `depreciation_rule_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `depreciation_rule_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `service_life_time` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 35 | `initial_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 36 | `net_value` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 37 | `salvage_value` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 38 | `net_salvage_rate` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 39 | `net_salvage_value` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 40 | `depreciation_finish_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `workload_unit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `workload_unit_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `rating_workload_value` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 44 | `cumulative_workload_value` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 45 | `cumulative_depreciation_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 46 | `cumulative_repair_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 47 | `cumulative_maintain_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 48 | `rent_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `rent_time_unit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `rent_time_unit_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `cumulative_rent_time` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 127 | — |
| 52 | `cumulative_rent_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 53 | `mfg_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `mfg_year_month` | character varying(6) | 6 | — | — | 否 | 否 | — | — |
| 55 | `warrenty_exp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `record_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `record_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `record_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 60 | `supply_out_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `supply_out_dtl_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `supply_in_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `supply_in_dtl_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `attachment_out_write_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `main_part_out_write_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `supplier_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `supplier_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `supplier_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 69 | `origin_card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `sn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `under_warrenty_flag` | character varying(8) | 8 | — | — | 否 | 否 | 127 | — |
| 72 | `exp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `eff_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 74 | `instr_category_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `instr_category_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `decommission_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 77 | `major_repair_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 78 | `major_repair_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `invoice_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 80 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 81 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 82 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 83 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 84 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 85 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 87 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 88 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 89 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 90 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；91 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
