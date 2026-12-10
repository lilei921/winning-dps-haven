# ec3_patient_relation

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ec3_patient_relation` |
| 对象类型 | TABLE |
| 表注释 | 三中心患者业务关联表(质控) |
| 字段数 | 45 |
| 主键 | `ec_patient_relation_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ec_patient_relation_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `his_patient_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `record_number` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `card_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 5 | `card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `warehousing_type` | smallint | — | — | — | 否 | 否 | — | — |
| 7 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `center_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `patient_info_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `statistical_status_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `status_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `patient_source` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `admission_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `admission_mode_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `admission_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `diagnosis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `audit_status_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `reporting_status_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `patient_record_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `business_center_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `end_disposition` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `update_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `update_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `update_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `audit_reason` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `delete_reason` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `source_type` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `entry_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `doctor_or_nurse_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `doctor_or_nurse_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `call_help_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `entry_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 39 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 42 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；45 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
