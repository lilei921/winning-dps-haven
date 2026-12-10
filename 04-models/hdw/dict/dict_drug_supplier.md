# dict_drug_supplier

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_drug_supplier` |
| 对象类型 | TABLE |
| 表注释 | 字典-药品供应商 |
| 字段数 | 47 |
| 主键 | `drug_supplier_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_drug_supplier_serial_no_seq'::regclass) | — |
| 2 | `drug_supplier_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `drug_supplier_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `drug_supplier_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `bank_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `bank_account` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `address` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `zipcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `contact_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `contact_phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `contact_email` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 15 | `assignee_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `assignee_id_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `purchase_company_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `purchase_company_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `purchase_platform_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `purchase_platform_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `fax` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `client_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `business_scope` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 24 | `permit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `permit_valid_period` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `tax_reg_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `assign_period` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `assign_date` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `license_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `license_valid_period` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `qa_agreement` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 32 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 41 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 44 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；47 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
