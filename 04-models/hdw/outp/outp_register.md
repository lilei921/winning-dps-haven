# outp_register

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_register` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊-登记 |
| 字段数 | 53 |
| 主键 | `register_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `register_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `appointment_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `biz_resource_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `cs_channel_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `cs_channel_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `cs_channel_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `ess_channel_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `registered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `enc_free_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `enc_free_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `enc_free_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `encounter_charge_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `encounter_charge_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `encounter_charge_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `enc_lag_pay_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `registering_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `registering_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `registering_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `cancel_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `cancel_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `cancel_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `canceling_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `canceling_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `canceling_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `canceled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `cancel_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 33 | `additional_number_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `registered_expired_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `biz_resource_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `ess_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `ess_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `ess_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `init_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `visit_location` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 41 | `free_charge_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 42 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 43 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 45 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 46 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 48 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 50 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；53 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
