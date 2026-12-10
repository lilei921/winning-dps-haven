# derm_outp_qctag_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `derm_outp_qctag_enc` |
| 对象类型 | TABLE |
| 表注释 | 皮肤科门诊就诊事实表 |
| 字段数 | 73 |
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
| 12 | `visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `emr_record_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `std_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `outp_med_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `derm_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `derm_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `derm_scopy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `derm_rcm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `derm_histopath_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `derm_le_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `derm_sle_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `derm_dle_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `derm_cle_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `derm_le_unspec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `derm_le_gcs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `derm_le_isa2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `derm_le_bio_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `derm_le_hcq_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `derm_le_thal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `derm_psor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `derm_psor_plaq_ms_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `derm_psor_eryth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `derm_psor_arth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `derm_psor_pust_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `derm_psor_bio_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `derm_psor_trad_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `derm_psor_uv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `derm_syph12l_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `derm_syph12l_bpg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `derm_syph12l_ctrx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `derm_syph12l_doxy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `derm_ad_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `derm_ad_mild_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `derm_ad_ms_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `derm_ad_comorbid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `derm_ad_isa_jak_lab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `derm_ad_ms_lab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `derm_ad_ms_bio_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `derm_ad_ms_isa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `derm_ad_ms_gcs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `derm_ad_ms_jak_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 63 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 65 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 66 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 68 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 69 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 70 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；73 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
