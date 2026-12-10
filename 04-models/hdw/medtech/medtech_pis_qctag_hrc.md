# medtech_pis_qctag_hrc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_pis_qctag_hrc` |
| 对象类型 | TABLE |
| 表注释 | 病理质量标签表_专职人力统计 |
| 字段数 | 31 |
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
| 11 | `pis_tech_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `pis_tech_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `pis_tech_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `full_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `full_doctor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 23 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 25 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 27 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `path_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；31 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
