# outp_schedule

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_schedule` |
| 对象类型 | TABLE |
| 表注释 | 门诊排班 |
| 字段数 | 52 |
| 主键 | `outp_sched_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_sched_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_date_spec_sched_dtl_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `outp_weekly_sched_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `ess_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `ess_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `ess_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `temporary_schedule_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `ess_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `ess_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `ess_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `clinic_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `ess_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `ess_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `ess_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `enc_charge_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `enc_charge_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `enc_charge_service_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `schedule_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `scheduled_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `day_of_week_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `noon_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `noon_start_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 26 | `noon_end_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 27 | `resource_qty` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `backup_allowed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `register_number_limit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `res_pool_dist_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `schedule_operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `schedule_operated_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `schedule_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `schedule_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `schedule_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `holiday_schedule_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `holiday_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `outp_svc_closed_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 39 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 40 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 43 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 44 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 46 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 49 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；52 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
