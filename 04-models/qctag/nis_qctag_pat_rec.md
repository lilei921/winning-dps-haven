# nis_qctag_pat_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `nis_qctag_pat_rec` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 53 |
| 主键 | `nis_pat_rec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `nis_pat_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `rec_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `shift_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `shift_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `shift_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `newborn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `admitted_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `admitted_to_ward_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `discharge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `nurs_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `nurs_level_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `nurs_level_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `nurse_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `nurse_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `nurse_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `cvc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `picc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `catheter_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `ventilator_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `tracheal_tube_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `gastro_catheter_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `gi_tube_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `physical_restraint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 42 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `age_le6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `adm_breast_feed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `hosp_breast_feed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `pva_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；53 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
