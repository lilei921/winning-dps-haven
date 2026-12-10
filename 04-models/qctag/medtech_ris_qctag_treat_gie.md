# medtech_ris_qctag_treat_gie

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_qctag_treat_gie` |
| 对象类型 | TABLE |
| 表注释 | 检查质量标签表_消化内镜治疗 |
| 字段数 | 47 |
| 主键 | `procedure_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `procedure_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `procedure_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `procedure_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `procedure_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `procedure_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `gie_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `exam_count_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `endo_center_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `tech_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `tech_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `gie_l3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `gie_l4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `ercp_proc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `ercp_deep_cannul_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `esd_proc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `esd_r0_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `eusfna_proc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `fna_path_pos_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `bile_duct_stone_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `bile_duct_stone_clear_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `pancreatic_ca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `early_digest_ca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `sev_complic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 40 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 42 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 44 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；47 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
