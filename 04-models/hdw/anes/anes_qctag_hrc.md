# anes_qctag_hrc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `anes_qctag_hrc` |
| 对象类型 | TABLE |
| 表注释 | 麻醉专项_麻醉人力统计 |
| 字段数 | 33 |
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
| 14 | `anes_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `anes_doctor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `anes_nurse_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `cert_valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `on_duty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `fixed_duty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 26 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 28 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 30 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；33 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
