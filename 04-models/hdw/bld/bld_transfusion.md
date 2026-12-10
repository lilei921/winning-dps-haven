# bld_transfusion

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_transfusion` |
| 对象类型 | TABLE |
| 表注释 | 输血报告 |
| 字段数 | 90 |
| 主键 | `bld_tranfusion_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_tranfusion_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `bld_tranfusion_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `bt_hx` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 15 | `clin_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `clin_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `cli_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `cli_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `rhe_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `rhe_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `rhe_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `rhc_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `rhc_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `rhc_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `abo_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `abo_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `abo_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `rhd_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `rhd_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `rhd_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `bld_donation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `bld_component_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `bld_component_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `bld_tran_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 36 | `bld_tran_vol_unit` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 37 | `bld_receive_check_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `bld_receive_check_1_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `bld_receive_check_1_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `bld_receive_check_1_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `bld_receive_check_2_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `bld_receive_check_2_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `bld_receive_check_2_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `bld_tranfusion_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `bld_tranfusion_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `bld_tranfusion_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `bld_tranfusion_check_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `bld_tranfusion_check_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `bld_tranfusion_check_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `bld_tranfusion_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `bld_tranfusion_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `end_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `end_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `end_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `bld_tranfusion_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `bld_tranfusion_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `bld_tranfusion_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `drip_rate` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `bld_tranfusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `bld_tranfusion_nature_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `bld_tranfusion_nature_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `bld_tranfusion_count` | integer | — | — | — | 否 | 否 | — | — |
| 63 | `bld_tranfusion_reason_desc` | character varying(100) | 100 | — | — | 否 | 否 | — | — |
| 64 | `bld_tranfusion_process_desc` | character varying(200) | 200 | — | — | 否 | 否 | — | — |
| 65 | `bld_bags_barcode_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 66 | `bld_tran_react_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `bld_tran_indicator_desc` | character varying(200) | 200 | — | — | 否 | 否 | — | — |
| 68 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 69 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 70 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 71 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 73 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 76 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 77 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 78 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `bld_tranfusion_mode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `bld_tranfusion_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 82 | `intraop_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `bld_tran_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `bld_tran_eval_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 85 | `attending_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `attending_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `attending_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 88 | `director_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `director_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `director_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；90 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
