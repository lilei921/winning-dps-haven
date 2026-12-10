# erds_sitrep_person

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `erds_sitrep_person` |
| 对象类型 | TABLE |
| 表注释 | 突发应急患者记录 |
| 字段数 | 61 |
| 主键 | `erds_record_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `erds_record_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `erds_event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `erds_event_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 14 | `init_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `scheduled_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `scheduled_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `scheduled_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `scheduled_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `enc_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `enc_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `erds_report_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `fcc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `pef_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `pef_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `dead_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `dead_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `temp` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 31 | `symptom_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 32 | `continued_hours` | numeric(8,2) | — | 8 | 2 | 否 | 否 | — | — |
| 33 | `cbc_abnormalities` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 34 | `pcr_test_result` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 35 | `chest_ct_findings` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 36 | `vaccination_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 37 | `measures_taken` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 38 | `med_prescribe` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 39 | `community_collaboration` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 40 | `report_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `report_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `report_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `contact_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `contact_other` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `addition_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `org_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `org_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 53 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 55 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 58 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；61 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
