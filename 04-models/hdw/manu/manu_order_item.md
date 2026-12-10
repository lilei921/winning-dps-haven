# manu_order_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `manu_order_item` |
| 对象类型 | TABLE |
| 表注释 | 手工处方明细 |
| 字段数 | 46 |
| 主键 | `manu_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `manu_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `manuscript_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `linkage_manu_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 5 | `ms_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `ms_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `ms_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `ms_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `ms_set_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `prescribed_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 11 | `prescribed_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `prescribed_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `prescribed_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `pack_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `manu_order_item_content` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 16 | `manu_order_generate_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `linkage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `prescribing_system_dtl_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `ms_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `prescribed_unit_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `manu_order_gnrt_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ast_free_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `injection_in_hospital_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `order_insurance_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `advice` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 26 | `dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 27 | `dose_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `dose_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `dose_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `freq_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `freq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `freq_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `supply_days_per_dispense` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `days_of_use` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 38 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 40 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 43 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；46 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
