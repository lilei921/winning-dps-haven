# mh_prenatal_past_hx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mh_prenatal_past_hx` |
| 对象类型 | TABLE |
| 表注释 | 孕产妇产检-既往史 |
| 字段数 | 69 |
| 主键 | `prenatal_care_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `prenatal_care_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `prenatal_care_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pregnancy_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `healthcare_manual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `gravidity` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 6 | `births` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 7 | `vaginals` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 8 | `c_sections` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 9 | `last_births_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `last_births_type_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `term_births` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 12 | `preterm_births` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 13 | `abortion_sab` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 14 | `abortion_tab` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 15 | `living_children` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 16 | `living_boy` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 17 | `living_girl` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 18 | `last_births_date` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 19 | `fetal_deaths` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 20 | `stillbirths` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 21 | `neonatal_deaths` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 22 | `perinatal_mortality_date` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 23 | `perinatal_mortality_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 24 | `aoh_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `aoh_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `aoh_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 27 | `abnormal_pregnancies` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `harmful_substances_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `harmful_substances_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `harmful_substances_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `fever_gestation_week` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 32 | `fever_medications` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 33 | `postpartum_hemorrhage_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `blood_transfusion_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `postpartum_infection_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `postpartum_infection_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 37 | `obstetric_hx` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 38 | `bleeding_bruising` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `pmh_chief_complaint` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 40 | `past_medical_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `past_medical_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 42 | `family_history_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `fh_hereditary_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 44 | `fh_inf_dis_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 45 | `family_history_other` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 46 | `genetic_history_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `genetic_history_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 48 | `inf_dis_hx` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 49 | `past_psychiatric_hx` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 50 | `fh_past_psychiatric` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 51 | `gynecological_surgery` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 52 | `other_surgery` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 53 | `allergy_hx_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `allergy_hx_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 55 | `entry_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `entry_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 61 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 63 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 65 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 66 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；69 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
