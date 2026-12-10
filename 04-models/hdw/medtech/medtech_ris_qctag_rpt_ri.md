# medtech_ris_qctag_rpt_ri

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_qctag_rpt_ri` |
| 对象类型 | TABLE |
| 表注释 | 检查质量标签表_放射报告记录 |
| 字段数 | 47 |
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
| 15 | `report_within_2h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `ri_report_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `exam_count_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `ri_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `ri_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `emergency_order_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `artifact_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `writing_standard_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `enhanced_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `contrast_extravasation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `prostate_mri_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `pi_rads_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `pi_rads_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `mammography_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `bi_rads_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `bi_rads_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `prostate_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `breast_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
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
