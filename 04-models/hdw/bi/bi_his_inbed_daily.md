# bi_his_inbed_daily

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bi_his_inbed_daily` |
| 对象类型 | TABLE |
| 表注释 | 住院占床情况台账(日报) |
| 字段数 | 69 |
| 主键 | `his_inbed_rec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `his_inbed_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `rec_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `bed_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `bed_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `bed_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `bed_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `bed_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `bed_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `bed_occupancy_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `bed_occupancy_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `bed_occupancy_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `adm_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `adm_room_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `adm_room_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `bed_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `bed_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `bed_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `bed_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `bed_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `bed_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `charge_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `charge_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `charge_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `bed_service_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 34 | `occupancy_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 35 | `bed_occupy_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `bed_occupy_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `public_ward_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `bed_compile_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `bed_approve_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `bed_enable_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `bed_open_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `bed_vip_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `bed_icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `bed_tcm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `bed_rehab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `bed_pediat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `bed_pain_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `bed_infect_conv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `bed_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `bed_neg_press_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `bed_extra_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `bed_borrow_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `main_campus_bed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `hospital_area_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 62 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 64 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 65 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 66 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；69 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
