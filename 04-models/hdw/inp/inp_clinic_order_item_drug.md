# inp_clinic_order_item_drug

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_clinic_order_item_drug` |
| 对象类型 | TABLE |
| 表注释 | 住院临床医嘱项西成药 |
| 字段数 | 65 |
| 主键 | `cli_order_id`、`cli_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('inp_clinic_order_item_drug_serial_no_seq'::regclass) | — |
| 2 | `cli_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `cli_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `order_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `order_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `order_period_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `cs_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `cs_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `cs_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 10 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `medicine_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `med_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `med_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `med_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `pharmacy_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `pharmacy_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `pharmacy_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `medicine_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `retail_price` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `dose` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 22 | `dose_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `dose_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `dose_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `secondary_dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `secondary_dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `secondary_dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `drug_use_intention_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `drug_use_intention_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `drug_use_intention_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `self_provided_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `ast_needed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `self_administration_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `dispensing_recipe_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `major_psychosis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `ast_free_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `reserved_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `shared_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `for_skin_test_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `outsourced_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `antibactrl_over_level_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `drip_rate` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 46 | `drip_rate_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `drip_rate_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `drip_rate_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `drip_rate_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 50 | `advice` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 51 | `ast_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `ast_result_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `med_disp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 57 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 59 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 62 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；65 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
