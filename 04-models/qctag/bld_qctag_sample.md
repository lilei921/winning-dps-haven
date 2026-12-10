# bld_qctag_sample

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_qctag_sample` |
| 对象类型 | TABLE |
| 表注释 | 输血专项_检验标本统计 |
| 字段数 | 57 |
| 主键 | `bld_qctag_sample_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_qctag_sample_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `barcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `specimen_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `specimen_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `specimen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `bld_dispense_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `recipient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `sampled_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `sampled_position_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `collect_source` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `collect_type` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `recheck_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `recheck_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `recheck_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `recheck_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `recheck_doc_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `recheck_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `unqual_spc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `speci_type_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `container_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `volumn_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `anticoagulant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `anticoagulant_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `hemoculture_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `hemoculture_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `bld_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 40 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 44 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 47 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 49 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 51 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `bld_donor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `cm_sample_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `outsrc_sample_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；57 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
