# mahp_gestation

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_gestation` |
| 对象类型 | TABLE |
| 表注释 | 首页妊娠信息 |
| 字段数 | 63 |
| 主键 | `mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `parturient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `parturient_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `parturient_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `health_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `pregnancies_number` | smallint | — | — | — | 否 | 否 | — | — |
| 12 | `live_births_number` | smallint | — | — | — | 否 | 否 | — | — |
| 13 | `gestational_weeks` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `fetus_number_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `fetus_number_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `fetus_number_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `high_risk_pregnancy_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `high_risk_pregnancy_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `high_risk_pregnancy_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `delivery_place_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `delivery_place_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `delivery_place_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `delivered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `parturient_days` | smallint | — | — | — | 否 | 否 | — | — |
| 25 | `mat_perin_lacrt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `mat_perin_lacrt_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `mat_perin_lacrt_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `mat_blood_pressure_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `mat_blood_pressure_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `mat_blood_pressure_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `amn_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `amn_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `amn_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `gestational_syphilis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `gestational_syphilis_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `gestational_syphilis_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `postpartum_bleeding_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `postpartum_bleeding_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `postpartum_bleeding_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `postpartum_bleeding_volume` | numeric(8,2) | — | 8 | 2 | 否 | 否 | — | — |
| 41 | `first_nb_disease_rslt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `first_nb_disease_rslt_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `first_nb_disease_rslt_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `midwife_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `newborn_injury_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `newborn_injury_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `newborn_injury_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `delivery_vagina_injury_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `delivery_vagina_injury_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `delivery_vagina_injury_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `fetus_number` | smallint | — | — | — | 否 | 否 | — | — |
| 52 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 54 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 55 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 57 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
