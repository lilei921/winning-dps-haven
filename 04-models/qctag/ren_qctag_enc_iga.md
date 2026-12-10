# ren_qctag_enc_iga

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ren_qctag_enc_iga` |
| 对象类型 | TABLE |
| 表注释 | 肾病专业_IgA肾病就诊记录 |
| 字段数 | 54 |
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
| 17 | `ren_biopsy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `ren_pis_rpt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `med_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `iga_main_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `lee_grade` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `haas_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `oxford_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `bsl_24h_urp_g` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 27 | `bsl_crea_umol` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 28 | `ren_biopsy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `iga_preop_chk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `iga_path_stain_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `iga_path_stain_norm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `iga_path_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `iga_path_type_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `iga_ras_ind_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `iga_ras_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `iga_biopsy_sev_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `iga_immsup_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `iga_immsup_sev_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 43 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 45 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 46 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 48 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 50 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `iga_confirmed_scope_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | 原发性IgA肾病确诊范围：医生已确诊、有同一患者肾活检病理依据，并已排除继发性IgA及合并其他肾小球疾病。98175是，98176否，NULL未确认。既往有效病理可证明诊断；不能以主诊断编码或固定是替代。 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；54 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
