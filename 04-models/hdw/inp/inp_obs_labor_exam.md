# inp_obs_labor_exam

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_labor_exam` |
| 对象类型 | TABLE |
| 表注释 | 住院产科产程检查 |
| 字段数 | 114 |
| 主键 | `inpat_obs_exam_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_obs_exam_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `inpat_obs_exam_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `record_interval_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `first_labor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `antenatal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `delivery_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `fetus_num` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `estimated_fetal_weight` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `fetal_heart_rate` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 16 | `upper_left_fetal_heart_rate` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 17 | `upper_right_fetal_heart_rate` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 18 | `lower_left_fetal_heart_rate` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 19 | `lower_right_fetal_heart_rate` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 20 | `fetal_heart_rate_interval` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 21 | `fetal_heart_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `fetal_heart_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `fetal_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `second_fetal_heart_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `second_heart_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `second_fetal_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `third_fetal_heart_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `third_heart_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `third_fetal_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `fetal_movement_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `fetal_membranes_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `membrane_rupture_dur` | integer | — | — | — | 否 | 否 | — | — |
| 33 | `uterus_height` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 34 | `cervical_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `cervical_texture_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `dilatation_length` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `cervical_receptivity` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 38 | `uterine_thickness_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `uterine_tightness_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `miyaguchi_expand_size` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 41 | `contraction_intensity_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `contraction_duration` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 43 | `contraction_interval` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `contraction_interval_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `uterine_contractility_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `presentation_part` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 47 | `reveal_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `fetal_presentatio_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `fetal_pelvic_relationship` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 50 | `labor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `check_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `anus_vagina_exam_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `amn_vol` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `amn_fluid_color` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 55 | `amn_fluid_sharp_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `pulse` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 57 | `sp_o2` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 58 | `phy_exam_temp` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 59 | `phy_exam_respir_rate` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 60 | `phy_exam_dbp` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 61 | `phy_exam_sbp` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 62 | `ecg_monitor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `heart_rate` | smallint | — | — | — | 否 | 否 | — | — |
| 64 | `abdominal_circum` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 65 | `edema_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `edema_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `urine_protein_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `bladder_filling_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 69 | `intestinal_distension_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 70 | `sacroiliac_external_dia` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 71 | `pelvis_outlet_dia` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 72 | `outlet_transverse_dia` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 73 | `cooperate_degree_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `pain_score` | smallint | — | — | — | 否 | 否 | — | — |
| 75 | `position_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 76 | `pain_assess_site_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 77 | `non_drug_analgesia_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 78 | `drug_analgesia_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 79 | `effective_analgesia_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 80 | `delivery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 81 | `breech_presentation` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 82 | `forceps_assisted_birth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `oxytocin_use_indications_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 84 | `oxytocin_diluent_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 85 | `oxytocin_concentration` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 86 | `oxytocin_drop_rate` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 87 | `mgso_dose` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 88 | `other_medication_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 89 | `input_volume_type_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 90 | `input_volume_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 91 | `output_volume_type_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 92 | `output_volume_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 93 | `midwife_companion_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 94 | `nursing_management_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 95 | `spec_handle_note` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 96 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 97 | `created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `revision_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 99 | `revised_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 100 | `revised_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `committed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 102 | `committed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 104 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 105 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 106 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 107 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 108 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 109 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 110 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 111 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 112 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 113 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；114 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
