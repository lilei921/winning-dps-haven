# outp_clinic_order_item_herb

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_clinic_order_item_herb` |
| 对象类型 | TABLE |
| 表注释 | 门诊临床医嘱项草药 |
| 字段数 | 39 |
| 主键 | `cli_order_id`、`cli_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('outp_clinic_order_item_herb_serial_no_seq'::regclass) | — |
| 2 | `cli_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `cli_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `recipe_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `recipe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `special_decoct_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `special_decoct_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `special_decoct_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `tcm_prescription_order_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `tcm_prescription_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `tcm_prescription_order_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `medicine_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `pack_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `retail_price` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 20 | `dose_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `dose_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `dose_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `service_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `prescribed_qty` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 27 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 28 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 33 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 36 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；39 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
