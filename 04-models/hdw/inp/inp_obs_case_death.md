# inp_obs_case_death

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_case_death` |
| 对象类型 | TABLE |
| 表注释 | 住院产科孕产妇死亡记录 |
| 字段数 | 66 |
| 主键 | `maternal_death_record_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `maternal_death_record_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpat_obs_case_survey_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `death_gestational_weeks` | integer | — | — | — | 否 | 否 | — | — |
| 6 | `death_gestational_days` | smallint | — | — | — | 否 | 否 | — | — |
| 7 | `discharge_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `discharge_status_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 9 | `discharge_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `death_special_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `shock_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `cardiac_arrest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `lactic_acidosis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `vasoactive_drugs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `cardio_resusci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `cyanosis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `shortness_breath_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `bradycardia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `hypoxemia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `endotracheal_intubation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `oliguria_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `acute_azotemia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `dialysis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `blood_clot_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `platelet_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `massive_transfusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `jaundice_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `hyperbilirubinemia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `eclampsia_convulsion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `coma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `cerebral_apoplexy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `persistent_convulsions_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `hysterectomy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `inhospital_special_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `inhospital_death_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `switch_to_other_organ_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `pass_to_higher_organ_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `pass_to_same_organ_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `card_build_gestational_weeks` | integer | — | — | — | 否 | 否 | — | — |
| 40 | `card_build_gestational_days` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `card_building_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `first_risk_assess_gesta_weeks` | integer | — | — | — | 否 | 否 | — | — |
| 43 | `first_risk_assess_gesta_days` | smallint | — | — | — | 否 | 否 | — | — |
| 44 | `first_risk_assess_colour_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `first_risk_assess_colour_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 46 | `first_risk_assess_colour_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `inhos_risk_assess_gesta_weeks` | integer | — | — | — | 否 | 否 | — | — |
| 48 | `inhos_risk_assess_gesta_days` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `inhos_risk_assess_colour_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `inhos_risk_assess_colour_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 51 | `inhos_risk_assess_colour_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `outhos_risk_assess_colour_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `outhos_risk_assess_colour_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 54 | `outhos_risk_assess_colour_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 58 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 60 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 62 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 63 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；66 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
