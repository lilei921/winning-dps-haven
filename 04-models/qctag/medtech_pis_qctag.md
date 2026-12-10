# medtech_pis_qctag

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_pis_qctag` |
| 对象类型 | TABLE |
| 表注释 | 病理质量标签表_抽查质控统计 |
| 字段数 | 48 |
| 主键 | `lab_sqc_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `lab_sqc_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `iqc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 3 | `sqc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 4 | `eqc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 5 | `qc_complete_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `qc_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 7 | `qc_diag_cons_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `medtech_ris_pathol_exam_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `req_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `req_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `req_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `pathol_exam_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `pathol_exam_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `pis_specimen_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `pis_section_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `surg_quick_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `hpd_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `cpd_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `mpd_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `slice_qualified_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `slice_excellent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `stain_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `stain_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `stain_ihc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `stain_he_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `stain_qualified_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `stain_excellent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 43 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 45 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；48 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
