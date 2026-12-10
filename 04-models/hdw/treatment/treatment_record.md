# treatment_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `treatment_record` |
| 对象类型 | TABLE |
| 表注释 | 治疗记录 |
| 字段数 | 67 |
| 主键 | `treat_record_id`、`treat_category_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `treat_record_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `treat_category_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `treat_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `enc_card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `treat_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `treat_appt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `treat_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `treat_oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `treat_oprt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `treat_time_period` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 24 | `treat_duration` | smallint | — | — | — | 否 | 否 | — | — |
| 25 | `treat_duration_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `treat_duration_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `treat_content_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 28 | `treat_process_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 29 | `trauma_oprt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `direction_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `treat_oprt_qty` | integer | — | — | — | 否 | 否 | — | — |
| 32 | `treat_oprt_dose` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `treat_oprt_unit` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `treat_oprt_rate` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `treat_oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `treat_oprt_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `treat_oprt_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `treat_oprt_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `treat_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `treat_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `treat_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `treat_adverse_reaction_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 43 | `precaution_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 44 | `treat_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `treat_result_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `treat_result_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `treat_future_plan_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 48 | `followup_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `followup_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `followup_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `followup_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `propose_followup_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `propose_followup_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `propose_followup_period_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 56 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 59 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 61 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 63 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 64 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；67 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
