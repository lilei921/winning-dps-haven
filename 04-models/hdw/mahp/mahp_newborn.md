# mahp_newborn

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_newborn` |
| 对象类型 | TABLE |
| 表注释 | 首页婴儿列表 |
| 字段数 | 63 |
| 主键 | `mahp_newborn_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_newborn_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `mahp_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `newborn_gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `newborn_gender_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `newborn_gender_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `newborn_weight` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 13 | `newborn_height` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 14 | `newborn_birth_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `dlvr_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `dlvr_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `dlvr_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `dlvr_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dlvr_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `dlvr_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `newborn_diagnosis_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `newborn_diagnosis_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `newborn_diagnosis_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `newborn_discharge_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `newborn_discharge_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `newborn_discharge_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `newborn_respiration_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `newborn_respiration_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `newborn_respiration_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `newborn_infected_count` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `newborn_rescued_count` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `newborn_rescued_success_count` | smallint | — | — | — | 否 | 否 | — | — |
| 33 | `newborn_deceased_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `ch_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `ch_exam_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `ch_exam_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `pku_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `pku_exam_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `pku_exam_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `cah_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `cah_exam_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `cah_exam_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `g6pd_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `g6pd_exam_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `g6pd_exam_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `audition_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `audition_exam_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `audition_exam_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `apgar_score` | numeric(8,2) | — | 8 | 2 | 否 | 否 | — | — |
| 50 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `mahp_list_uuid` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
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
