# outp_number_pool

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_number_pool` |
| 对象类型 | TABLE |
| 表注释 | 门诊号源池 |
| 字段数 | 42 |
| 主键 | `biz_resource_pool_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `biz_resource_pool_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_sched_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `ess_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `ess_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `ess_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `ess_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `ess_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `ess_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `ess_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `ess_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `ess_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `scheduled_date` | date | — | — | — | 否 | 否 | — | — |
| 16 | `noon_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `noon_start_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 18 | `noon_end_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 19 | `resource_qty` | smallint | — | — | — | 否 | 否 | — | — |
| 20 | `backup_allowed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `register_number_limit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `res_pool_dist_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `day_of_week_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `biz_resource_pool_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `clinic_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `clinic_area_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `enc_charge_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `enc_charge_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `enc_charge_service_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `visit_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 36 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 39 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；42 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
