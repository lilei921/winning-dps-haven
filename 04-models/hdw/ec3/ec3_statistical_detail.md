# ec3_statistical_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ec3_statistical_detail` |
| 对象类型 | TABLE |
| 表注释 | 三中心清洗数据详情表(质控) |
| 字段数 | 86 |
| 主键 | `id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `statistical_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 3 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `center_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `patient_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `hosp_door_arrive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `inhospital_way` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `yq_first_enc_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `yn_first_enc_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `yq_first_onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `yn_first_onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `first_onset_es` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `ed_arrival_es` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `ais_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `ais_taci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `mi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `stemi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `yq_first_ecg_dx_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `yn_first_ecg_dx_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `yq_first_ecg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `yn_first_ecg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `yq_diagnosis` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 24 | `jz_diagnosis` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 25 | `lg_cp_ccu_diagnosis` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 26 | `xn_diagnosis` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 27 | `cy_diagnosis` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 28 | `yj_direction` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 29 | `yqsf_xdt_transport_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `yqsf_xdt_transport_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `digital_hospital_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `yq_thrombolysis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `yq_repatency` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 34 | `yq_rsjs_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `yq_rshzy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `yn_thrombolysis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `repatency_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `yn_rsjs_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `yn_rshzy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `xn_repatency` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 41 | `nstecs_measures` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 42 | `stemi_measures` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 43 | `brain_ct_es` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `ivt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `ivt_start_es` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `dapt_aspirin_start_es` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `dapt_p2y12_start_es` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `beta_blockers_start_es` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `in24h_reperfusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `reperfusion_success_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `reperfusion_success_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `pci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `dgs_pciqdfs` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 54 | `treatment_pci_route` | character varying(500) | 500 | — | — | 否 | 否 | — | — |
| 55 | `to_conduit_room_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `start_conduit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `active_conduit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `dstg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `arterial_puncture_es` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `arterial_puncture_ef` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `balloon_dilation_ef` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `d2w_mtime` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 63 | `d2b_mtime` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 64 | `yn_jgdbcx_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `yn_jgdbcx_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `fc_jgdbcx_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `fc_jgdbcx_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `in6h_evt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `in24h_evt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `in24h_pre_evt_img_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `in24h_post_evt_rc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `in24h_labtest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `in45m_labtest_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `report_plat_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 76 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 77 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 78 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 80 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 82 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 83 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 84 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 85 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；86 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
