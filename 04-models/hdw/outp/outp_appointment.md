# outp_appointment

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_appointment` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊-预约 |
| 字段数 | 61 |
| 主键 | `appointment_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `appointment_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `register_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `ess_channel_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `biz_resource_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `cs_channel_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `cs_channel_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `cs_channel_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `appointment_payment_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `appointment_payment_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `appointment_payment_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `appointing_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `appointing_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `appointing_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `appointment_person_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `appointment_person_mobile` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `appointed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `appointment_notice` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `cancel_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `cancel_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `cancel_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `canceling_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `canceling_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `canceling_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `canceled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `cancel_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 32 | `biz_resource_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `appointment_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `ess_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `ess_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `ess_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `init_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `clinic_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `clinic_area_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `clinic_area_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `schedule_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `schedule_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `schedule_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `union_company_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `union_company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `union_province_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `union_city_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `union_county_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `appointment_break_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
