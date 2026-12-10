# surg_statistic

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_statistic` |
| 对象类型 | TABLE |
| 表注释 | 手术登记统计信息 |
| 字段数 | 78 |
| 主键 | `surg_statistic_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_statistic_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `clin_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `surgeon_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `surgeon_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `surgeon_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `reg_date_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `reg_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `reg_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `req_date_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `schedule_date_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `schedule_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `schedule_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `surg_oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `surg_oprt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `anes_mode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `anes_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `surg_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `surg_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `surg_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `surg_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `surg_area_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `surg_room_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `surg_room_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `operation_count` | integer | — | — | — | 否 | 否 | — | — |
| 42 | `condition_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `quarantine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `surgical_incision_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `incision_healing_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `incision_healing_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `incision_healing_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `surg_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `surg_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `surg_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `surg_pos_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `surg_pos_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `surg_pos_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `success_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `surg_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `surg_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 59 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 60 | `surg_notice_date_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `surg_notice_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `surg_notice_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 63 | `special_instru_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 64 | `special_infect_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 65 | `et_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `mini_invasive_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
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
