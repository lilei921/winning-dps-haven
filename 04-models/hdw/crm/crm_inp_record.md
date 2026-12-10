# crm_inp_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `crm_inp_record` |
| 对象类型 | TABLE |
| 表注释 | VIP客户住院就诊记录 |
| 字段数 | 41 |
| 主键 | `inpat_enc_customer_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_enc_customer_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `customer_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `customer_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `customer_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `customer_source_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `customer_rights_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `customer_rights_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `premium_customer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `vip_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `insurance_company_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `insurance_company_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `insurance_company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `family_relationship_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `family_relationship_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `family_relationship_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `family_idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `family_idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `family_idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `family_idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `family_member_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `custom_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `call_priority_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `commercial_insurance_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `third_insurance_company_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `third_insurance_company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `third_insurance_pro_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `third_insurance_pro_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 33 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 35 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 38 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；41 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
