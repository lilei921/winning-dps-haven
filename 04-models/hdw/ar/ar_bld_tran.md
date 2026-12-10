# ar_bld_tran

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ar_bld_tran` |
| 对象类型 | TABLE |
| 表注释 | 输血不良反应 |
| 字段数 | 71 |
| 主键 | `ar_bld_tran_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ar_bld_tran_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `bld_tran_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 5 | `gest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 6 | `bld_tran_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `bld_tran_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `bfr_bld_tran_body_temp` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 9 | `bfr_bld_tran_med` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 10 | `bfr_bld_tran_med_comment` | text | — | — | — | 否 | 否 | — | — |
| 11 | `massive_bld_tran` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `abo_bld_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 13 | `rh_bld_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 14 | `in_abo_bld_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 15 | `in_rh_bld_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 16 | `bld_tran_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 17 | `bld_tran_type_comment` | text | — | — | — | 否 | 否 | — | — |
| 18 | `bld_tran_vol` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 19 | `bld_bag_bar_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `adverse_reaction_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `symptom_vital_sign` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `symptom_vital_sign_comment` | text | — | — | — | 否 | 否 | — | — |
| 23 | `bld_tran_diag` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `cli_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `bld_tran_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `bld_crossmatching_instruction` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `nurse_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `treat_doc_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `cli_dept_principal_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `bld_tran_dept_principal_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `cli_diag` | text | — | — | — | 否 | 否 | — | — |
| 32 | `event_consequence_comment` | text | — | — | — | 否 | 否 | — | — |
| 33 | `gestation_gravidity_count` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `gestation_parity_count` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `process_result` | text | — | — | — | 否 | 否 | — | — |
| 36 | `bld_tran_count` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `bld_provide_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `factor_work_process` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 39 | `factor_work_process_comment` | text | — | — | — | 否 | 否 | — | — |
| 40 | `factor_personal` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 41 | `factor_personal_comment` | text | — | — | — | 否 | 否 | — | — |
| 42 | `factor_comm` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 43 | `factor_comm_comment` | text | — | — | — | 否 | 否 | — | — |
| 44 | `intervention_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `intervention_no_comment` | text | — | — | — | 否 | 否 | — | — |
| 46 | `intervention_med` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `intervention_med_comment` | text | — | — | — | 否 | 否 | — | — |
| 48 | `intervention_other` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `intervention_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `intervention_batch_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `intervention_mfr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `return_desc` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 53 | `bld_tran_general_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `bld_tran_vol_rbc` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `bld_tran_vol_plas` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `bld_tran_vol_plat` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `bld_tran_vol_cpp` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `bld_tran_vol_other` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `bld_tran_hx_parity_count` | smallint | — | — | — | 否 | 否 | — | — |
| 60 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 63 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 65 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 67 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 68 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；71 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
