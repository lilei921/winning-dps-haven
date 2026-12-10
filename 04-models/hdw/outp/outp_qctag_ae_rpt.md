# outp_qctag_ae_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_qctag_ae_rpt` |
| 对象类型 | TABLE |
| 表注释 | 不良事件报告(非护理专业) |
| 字段数 | 71 |
| 主键 | `outp_ae_rpt_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_ae_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `ae_main_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `event_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `event_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `event_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `event_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `event_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `event_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `event_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `event_place` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `event_subject` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 21 | `ae_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ae_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `event_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `event_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `event_severity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `event_severity_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `rpt_by_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 28 | `rpt_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `rpt_by_dept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 30 | `rpt_by_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `party_by_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `anon_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `proact_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `party_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `party_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `party_by_title_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 37 | `party_by_title_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `party_by_dept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 39 | `party_by_dept_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `outp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `emer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `iv_adr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `ae_ntr_category_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `pn_ae_source_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `en_ae_source_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `dn_ae_source_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `mae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `med_error_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `med_ncc_merp_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `med_ncc_merp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `med_ncc_merp_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `med_error_ci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `mae_ser_adr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `reported_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 60 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 62 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 63 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 64 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `stom_md_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `endo_file_fract_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `first_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `iol_ae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；71 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
