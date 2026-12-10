# medtech_ris_qctag_rpt_gie

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_qctag_rpt_gie` |
| 对象类型 | TABLE |
| 表注释 | 检查质量标签表_消化内镜检查 |
| 字段数 | 60 |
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
| 14 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `gie_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `exam_count_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `endo_center_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `gie_rpt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `gie_rpt_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `tech_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `tech_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `gie_l3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `gie_l4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `withdrawal_time_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 25 | `withdrawal_ge6min_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `boston_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 27 | `ugi_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `ugi_exam_complete_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `eus_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `colo_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `mcce_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `capsule_complete_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `bowel_prep_good_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `cecal_intub_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `eus_exam_complete_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `sev_complic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `esoph_ca_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `early_esoph_ca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `gastric_ca_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `early_gastric_ca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `crc_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `early_crc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `adenoma_detect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 53 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 55 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `gie_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `painless_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；60 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
