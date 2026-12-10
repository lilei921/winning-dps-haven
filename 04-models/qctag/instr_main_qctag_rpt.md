# instr_main_qctag_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `instr_main_qctag_rpt` |
| 对象类型 | TABLE |
| 表注释 | 设备物资_设备登记运营统计 |
| 字段数 | 61 |
| 主键 | `instr_id`、`stat_date_at`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `instr_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `stat_date_at` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 3 | `stat_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `stat_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `card_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `asset_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `instr_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `instr_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `instr_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `instr_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `over_10k_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `fault_instr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `bill_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `bill_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `bill_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `card_create_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `asset_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `asset_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `asset_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `buy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `service_life_time` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 25 | `initial_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 26 | `net_value` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 27 | `salvage_value` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 28 | `net_salvage_rate` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 29 | `net_salvage_value` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 30 | `period_depr_amt` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 31 | `cum_depr_amt` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 32 | `depr_finish_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `period_rated_workload_val` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 34 | `period_act_workload_val` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 35 | `cum_workload_value` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 36 | `workload_unit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `workload_unit_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `period_income_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 39 | `period_cost_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 40 | `period_repair_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 41 | `cum_repair_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 42 | `period_maintain_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 43 | `cum_maintain_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 44 | `rent_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `period_rent_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 46 | `cum_rent_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 47 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 56 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 58 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；61 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
