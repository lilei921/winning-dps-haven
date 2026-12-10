# pe_company

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_company` |
| 对象类型 | TABLE |
| 表注释 | 体检单位 |
| 字段数 | 38 |
| 主键 | `org_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `org_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `parent_org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `company_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `company_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 5 | `company_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `company_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 9 | `company_shortcut` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 10 | `company_shortcut_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 11 | `company_logo_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `company_telephone` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `company_contact_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 14 | `company_contact_telephone` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 15 | `company_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 16 | `company_zip_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `company_industry_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `social_credit_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `opening_bank` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `opening_bank_account` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `company_email` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `company_channel_business_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `department_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
