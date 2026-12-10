# crm_outp_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `crm_outp_record` |
| 对象类型 | TABLE |
| 表注释 | VIP客户门诊就诊记录 |
| 字段数 | 38 |
| 主键 | `encounter_premium_cust_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_premium_cust_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `customer_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `customer_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `premium_customer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 7 | `insurance_company_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `insurance_company_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `insurance_company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `family_relationship_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `family_relationship_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `family_relationship_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `family_idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `family_idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `family_idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `family_idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `family_member_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `enc_lag_pay_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `call_priority_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `custom_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `temporary_regist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `commercial_insurance_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `third_insurance_company_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `third_insurance_company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `third_insurance_pro_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `third_insurance_pro_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 30 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 32 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 35 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；38 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
