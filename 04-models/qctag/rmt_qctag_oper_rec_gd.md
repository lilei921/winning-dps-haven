# rmt_qctag_oper_rec_gd

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `rmt_qctag_oper_rec_gd` |
| 对象类型 | TABLE |
| 表注释 | 限制类技术_手术过程全量事实表(广东) |
| 字段数 | 72 |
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
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `oper_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `oper_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `oper_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `oper_end_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `oper_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `oper_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `oper_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `oper_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `oper_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `oper_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `oper_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `oper_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `oper_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `oper_cmpl_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `oper_cmpl_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `incis_c1_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `oper_cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `cvd_intv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `neuro_vasc_intv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `peri_vasc_intv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `comp_intv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `spine_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `arthro_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `hip_repl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `knee_repl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `resp_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `nasal_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `lary_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `gi_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `thor_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `gyne_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `uro_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `gensurg_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `peds_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `peds_surg_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `peds_resp_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `peds_gi_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `gdrt_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `gdrt_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `unplan_re48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `unplan_re31d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 58 | `created_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `modified_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 60 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 62 | `local_created_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `local_modified_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `vad_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `islet_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `mskgrf_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `cornea_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `cmfd_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `omft_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `cornea_dx_match_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；72 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
