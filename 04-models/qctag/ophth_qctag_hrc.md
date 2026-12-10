# ophth_qctag_hrc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ophth_qctag_hrc` |
| 对象类型 | TABLE |
| 表注释 | 眼科人力统计表 |
| 字段数 | 38 |
| 主键 | `report_detail_id`、`stat_date_at`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `report_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `stat_date_at` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 3 | `stat_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `stat_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `stat_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `stat_source_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `stat_dat_ver` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `employee_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `employee_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `empl_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `empl_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `empl_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `oph_doctor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `oph_nurse_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `oph_optometrist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `cert_valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `oph_orbit_spec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `on_duty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `fixed_duty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 33 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 35 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；38 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
