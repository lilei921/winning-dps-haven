# pis_section

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pis_section` |
| 对象类型 | TABLE |
| 表注释 | 病理切片 |
| 字段数 | 43 |
| 主键 | `pis_section_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pis_section_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pis_registration_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pis_wax_block_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `pis_wax_block_list` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `section_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `section_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `section_source_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `section_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `section_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `section_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `section_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `section_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `section_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `sliced_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `pis_slide_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `slide_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `stain_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `stain_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `stain_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `stained_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `seal_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `seal_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `seal_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `sealed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `stain_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `stain_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `section_quality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `section_quality_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `stain_ihc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `stain_he_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 37 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 40 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；43 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
