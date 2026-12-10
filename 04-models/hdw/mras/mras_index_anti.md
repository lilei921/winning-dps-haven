# mras_index_anti

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mras_index_anti` |
| 对象类型 | TABLE |
| 表注释 | 抗菌药物使用事实 |
| 字段数 | 70 |
| 主键 | `mras_index_anti_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mras_index_anti_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mras_dim_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `mras_dim_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `mras_dim_professor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `mras_dim_branch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `mras_dim_day_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `mras_dim_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `prescribing_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `anti_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `anti_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `anti_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `anti_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `anti_level_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `anti_level_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `use_purpose_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `use_purpose_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `anti_ls` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `med_cost` | numeric(19,6) | — | 19 | 6 | 否 | 否 | — | — |
| 31 | `cli_order_class` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 32 | `cli_order_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `cli_order_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `cli_order_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `order_group_id` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 36 | `use_count` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 37 | `use_count_unit` | character varying(50) | 50 | — | — | 否 | 否 | — | — |
| 38 | `dddz` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 39 | `dddjl` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 40 | `anti_amount` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 41 | `is_add` | integer | — | — | — | 否 | 否 | — | — |
| 42 | `cli_order_seq_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `use_method` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `use_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `dosage_route_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `ext_use` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `current_branch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `current_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `current_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `antibact_therapy_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `antibact_prev_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `antibact_surg_prev_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `surgery_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `emerg_med_admin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `days_of_use` | integer | — | — | — | 否 | 否 | — | — |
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

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；70 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
