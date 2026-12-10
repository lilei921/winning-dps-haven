# person_med_allergy_test_hx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `person_med_allergy_test_hx` |
| 对象类型 | TABLE |
| 表注释 | 患者药品皮试历史 |
| 字段数 | 70 |
| 主键 | `medicine_allergy_test_his_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medicine_allergy_test_his_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `personal_allergy_history_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `medicine_allergy_test_his_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `medicine_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `commodity_name_english` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `cadn_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `cadn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `cadn_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `cadn_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `cadn_english` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `allergy_test_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `allergy_result_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `allergy_symptom` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `allergy_test_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `allergy_test_result_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `allergy_test_result_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `allergy_test_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `allergy_test_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `allergy_test_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `allergy_test_execution_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `allergy_test_execution_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `allergy_test_execution_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `second_allergy_test_exe_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `second_allergy_test_exe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `second_allergy_test_exe_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `allergy_test_expired_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `allergy_test_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `operated_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `operated_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `operated_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `allergy_test_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `allergy_test_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `allergy_test_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `allergy_test_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `first_checked_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `first_checked_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `first_checked_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `second_checked_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `second_checked_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `second_checked_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `allergy_test_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `allergy_test_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `allergy_test_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `medicine_mfr_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `indurate_avg_diam` | numeric(6,0) | — | 6 | 0 | 否 | 否 | — | — |
| 54 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `cli_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `allergy_test_checked_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `skin_test_symptoms` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 58 | `source_hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 62 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 64 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
