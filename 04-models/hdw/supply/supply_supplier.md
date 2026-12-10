# supply_supplier

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_supplier` |
| 对象类型 | TABLE |
| 表注释 | 字典生产厂商 |
| 字段数 | 40 |
| 主键 | `supplier_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `supplier_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `supplier_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `supplier_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `company_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `company_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `district_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `district_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `tax_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `zip_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `contact_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `contact_phone_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `contact_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `email_address` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `bank_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `bank_account_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `oprt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `oprt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `oprt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `enable_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `pinyin` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `wubi` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `note` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `pay_period` | numeric(12,0) | — | 12 | 0 | 否 | 否 | — | — |
| 25 | `contact_id_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `icp_dealer_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `legal_person_email_address` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `certificate_three_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 34 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 37 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；40 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
