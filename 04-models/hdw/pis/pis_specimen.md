# pis_specimen

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pis_specimen` |
| 对象类型 | TABLE |
| 表注释 | 病理标本 |
| 字段数 | 42 |
| 主键 | `pis_specimen_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pis_specimen_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pis_registration_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `sepcimen_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `specimen_qty` | integer | — | — | — | 否 | 否 | — | — |
| 5 | `speci_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `speci_barcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `body_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `speci_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `speci_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `surg_quick_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `histopathology_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `cytopathology_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `qc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `collected_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `fix_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `fix_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `fixed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `standard_fix_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `fixative_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `fixative_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `fixative_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `specimen_size_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `specimen_size_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `specimen_size_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `receipt_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `receipt_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `receipt_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `rejection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `rejection_reason` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `receipted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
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
