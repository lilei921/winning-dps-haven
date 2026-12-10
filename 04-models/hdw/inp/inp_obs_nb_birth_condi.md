# inp_obs_nb_birth_condi

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_nb_birth_condi` |
| 对象类型 | TABLE |
| 表注释 | 住院产科新生儿出生情况 |
| 字段数 | 98 |
| 主键 | `newborn_birth_situation_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `newborn_birth_situation_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `drug_analgesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 5 | `non_drug_analgesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 6 | `delivery_mode_memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `live_birth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `pre_delivery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `newborn_mature_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `macerate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `recovery_way_content` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `transfer_newborn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `transfer_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `birth_amniotic_fluid_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `breath_cry_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `muscle_tension_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `grasp_reflex_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `moro_reflex_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `asphyxiation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `asphyxiation_mins` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `vd_5min_apgar_le7_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `vd_dcc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `early_touch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `early_touch_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `early_touch_duration` | smallint | — | — | — | 否 | 否 | — | — |
| 26 | `immed_earlt_touch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `postp_early_touch_mins` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `early_suck_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `early_suck_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `early_suck_duration` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `postp_early_suck_mins` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `birth_diag_content` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 33 | `other_unguided_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `breathe_way_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `ett_times` | character varying(50) | 50 | — | — | 否 | 否 | — | — |
| 36 | `ett_after_birth_minute` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `suction_color_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `suction_amount` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `aspirate_shape` | character varying(50) | 50 | — | — | 否 | 否 | — | — |
| 40 | `aspirate_amount` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `aspirate_mucus_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `aspirate_yellow_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `aspirate_fetal_stool_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `aspirate_thick_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `artificial_respiration_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `bitrh_situation_memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 47 | `resuscitation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `resuscitation_measures_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `transfer_newborn_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `transfer_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 51 | `suck_nums` | smallint | — | — | — | 否 | 否 | — | — |
| 52 | `suck_power_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `breast_feed_memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 54 | `foraging_reflex_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `feces_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `meconium_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `not_analgesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `unguided_reason_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `blood_gas_analy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `recovery_rescue_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `airbag_mask_oxy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `endotra_intub_oxy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `ext_chest_compression_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `recovery_rescue_ext_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `recovery_rescue_ext_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 66 | `rescue_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `naloxone_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `adrenaline_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `ext_rescue_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `ext_rescue_drug_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 71 | `ret_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 72 | `early_touch_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 73 | `early_suck_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 74 | `drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `drug_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 76 | `shit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `shit_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 78 | `urine_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `urine_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 80 | `birth_amniotic_fluid_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 81 | `early_touch_suck_thirty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `full_term_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `expire_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `transfer_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `skin_contact_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 86 | `skin_no_contact_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 87 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 88 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 89 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 90 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 91 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 92 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 94 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 95 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 96 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 97 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；98 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
