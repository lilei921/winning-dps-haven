# inp_qctag_bill_sum

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_qctag_bill_sum` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊账单汇总记录表 |
| 字段数 | 63 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `inp_med_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 7 | `wm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `tcmpat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `tcmherb_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `essential_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `nos_ess_solvent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `essential_drug_var_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 13 | `tcm_inject_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `use_tcm_treat_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `tcm_comp_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `tcm_prev_health_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `ab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `ab_use_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 19 | `ab_non_restrict_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `ab_restrict_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `ab_special_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `carbapenem_abx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `key_abx_combi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `ab_var_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 25 | `ab_non_restrict_var_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 26 | `ab_restrict_var_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 27 | `ab_special_var_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 28 | `ceph_g1g2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `ppi_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `hbig_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `med_var_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 32 | `inj_med_var_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 33 | `iv_fluid_var_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 34 | `specimen_submit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `hiv_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `syphilis_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `hep_b_test_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `special_demand_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `cons_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `hvc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `bed_fee_amt` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 43 | `ivf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `ivpump_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `iv_transf_bag_cnt` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 46 | `iv_transf_total_vol_ml` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 47 | `consult_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `statistic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 56 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 58 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 60 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；63 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
