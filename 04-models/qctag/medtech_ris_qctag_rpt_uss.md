# medtech_ris_qctag_rpt_uss

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_qctag_rpt_uss` |
| 对象类型 | TABLE |
| 表注释 | 检查质量标签表_超声报告记录 |
| 字段数 | 54 |
| 主键 | `medtech_rpt_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `exam_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `exam_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `abnormal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `critical_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `critical_circulate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `critical_circulate_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `critical_circulate_in10m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `positive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `exam_complete_48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `breast_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `breast_lesion_flg` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `breast_birads_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `breast_birads_no` | smallint | — | — | — | 否 | 否 | 0 | — |
| 19 | `breast_birads_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `cdu_breastmass_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `cdu_breastmass_diag_valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `cdu_interpose_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `cdu_interpose_com_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `cdu_qualified_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `cdu_puerpera_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `cdu_fetal_abn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `cdu_cas50_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `cdu_cas50_diagfit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `us_gs_match_flg` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `gs_ref_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `us_path_match_flg` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `us_has_ref_diag_flg` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 41 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 43 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `cdu_thyr_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `cdu_thyr_nod_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `cdu_thyr_nod_path_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `cdu_thyr_dx_path_match_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `cdu_ov_adn_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `cdu_ov_adn_les_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `cdu_ov_adn_les_path_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `cdu_ov_adn_dx_path_match_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；54 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
