# stom_qctag_oper_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `stom_qctag_oper_rec` |
| 对象类型 | TABLE |
| 表注释 | 口腔医学综合诊疗操作事实表 |
| 字段数 | 68 |
| 主键 | `oper_exec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `oper_exec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 9 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `child_adolescent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `stom_trt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `stom_trt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `stom_trt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `endo_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `rcf_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `rcf_pain_1w_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `restor_fill_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `fill_loss_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `rubber_dam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `supra_scale_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `scale_bleed_2h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `perio_scale_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `perio_abscess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `tooth_ext_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `ext_bleed_2h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `ext_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `ext_wrong_tooth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `prosth_repair_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `prosth_rework_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `fix_prosth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `fpd_loss_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `rem_prosth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `rpd_dam_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `impl_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `impl_place_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `impl_prosth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `impl_post_bleed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `impl_post_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `peri_implantitis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `ortho_trt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `ortho_demineral_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `ortho_gingiv_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 61 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；68 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
