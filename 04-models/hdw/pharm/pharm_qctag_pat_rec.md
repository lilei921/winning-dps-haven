# pharm_qctag_pat_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pharm_qctag_pat_rec` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 45 |
| 主键 | `pharm_pat_rec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pharm_pat_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `rec_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `newborn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `census_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `admitted_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `admitted_to_ward_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `discharge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `attending_doc_by_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `attending_doc_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `attending_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `ivf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `ivf_volume_ml` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 26 | `ddd_value` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 27 | `ddd_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `ddd_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `ddd_unit_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `ddd_count` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 31 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 38 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；45 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
