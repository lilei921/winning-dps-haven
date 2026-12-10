# inp_qctag_sg_dise_surg

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_qctag_sg_dise_surg` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊单病种手术标签表 |
| 字段数 | 61 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 8 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `single_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `single_disease_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `single_disease_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `judge_dt` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `judge_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `judge_method_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `judge_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `surg_cabg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `surg_avr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `surg_mvr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `surg_asd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `surg_vsd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `surg_men_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `surg_gli_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `surg_pa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `surg_asah_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `surg_thr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `surg_tkr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `surg_lc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `surg_tc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `surg_bc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `surg_gc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `surg_tn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `surg_cs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `surg_ep_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `surg_um_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `surg_ddh_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `surg_coc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `surg_pacg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `surg_rd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `surg_pt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `surg_tcss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `surg_oit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `surg_cc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `surg_evar_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `oper_sched_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `oper_cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 56 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 58 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；61 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
