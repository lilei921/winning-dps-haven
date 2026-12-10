# neu_qctag_inp_ep_cse

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `neu_qctag_inp_ep_cse` |
| 对象类型 | TABLE |
| 表注释 | 神经系统专项_惊厥性癫痫持续状态 |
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
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `surg_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `surg_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `surg_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `seizure_onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `seizure_control_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `ep_diag_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `ep_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `ep_freq_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `ep_3m_aedstd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `ep_3m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `ep_aedsae_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `ep_etiex_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `ep_psyscr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `ep_wca_preg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `ep_wca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `ep_ele_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `ep_ele_surg_dth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `ep_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `ep_surg_comp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `ep_surg_path_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `ep_surg_aedcont_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `cse_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `cse_ctrl1h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `cse_initrx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `cse_eegmon_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `cse_nimg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `cse_csf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `cse_etiol_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `cse_dth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `rcse_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `rcse_anesrx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `rcse_intub_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `cse_dth30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 63 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 65 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 67 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；70 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
