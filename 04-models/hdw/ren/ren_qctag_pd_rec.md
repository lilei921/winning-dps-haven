# ren_qctag_pd_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ren_qctag_pd_rec` |
| 对象类型 | TABLE |
| 表注释 | 肾病专业_腹膜透析治疗记录 |
| 字段数 | 60 |
| 主键 | `pd_rec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pd_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pd_cycle_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 6 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `pd_cycle_no` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `pd_dialysis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `pd_exec_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `pd_exec_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `pd_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `pd_active_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `ktv_weekly` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 19 | `total_ccr_weekly` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 20 | `pet_test_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `b2_microglobulin` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 22 | `hgb` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 23 | `serum_ca` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 24 | `serum_p` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 25 | `intact_pth` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 26 | `serum_alb` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 27 | `prealb` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 28 | `crp` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 29 | `serum_ferritin` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 30 | `transferrin_sat` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 31 | `sbp` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 32 | `dbp` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 33 | `pd_adq_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `pd_b2m_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `pd_pet_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `pd_blood_3m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `pd_biochem_3m_13_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `pd_ipth_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `pd_iron_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `pd_prealb_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `pd_crp_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `pd_bp_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `pd_ra_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `pd_ckdmbd_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `pd_alb_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 53 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 55 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 57 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；60 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
