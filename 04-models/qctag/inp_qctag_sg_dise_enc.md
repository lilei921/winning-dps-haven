# inp_qctag_sg_dise_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_qctag_sg_dise_enc` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊单病种就诊标签表 |
| 字段数 | 70 |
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
| 17 | `adm_stemi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `adm_hf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `adm_af_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `adm_stk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `adm_tia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `adm_ich_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `adm_cse_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `adm_pd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `adm_cap_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `adm_cap2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `adm_aecopd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `adm_cac_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `adm_cac2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `adm_ap_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `adm_dkd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `adm_hbips_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `sqc_pip_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `sqc_vte_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `stg_sepsis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `stg_all_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `stg_apl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `stg_esrd_hd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `stg_esrd_pd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `stg_hbv_block_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `inp_day_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 42 | `actual_inpat_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 43 | `total_cost` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 44 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `oper_sched_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `oper_cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 54 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 55 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 57 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 59 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `age_ge2y_lt18m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `age_ge18y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `stg_sap_init_tx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `stg_all_init_tx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `stg_apl_init_tx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `ddh_child_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `icu_vte_high_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `valid_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；70 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
