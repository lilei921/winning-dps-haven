# supply_dict_category

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_dict_category` |
| 对象类型 | TABLE |
| 表注释 | 字典物资分类 |
| 字段数 | 42 |
| 主键 | `category_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `category_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `parent_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `orig_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `nmpa_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `category_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `category_level_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `system_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `leaf_node_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `install_accept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `gen_card_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `dep_accural_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `quality_verify_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `medical_equip_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `meter_equip_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `house_property_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `fixed_asset_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `use_life_year` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 20 | `acct_use_life_year` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 21 | `use_life_year_max` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 22 | `rated_work_capacity` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 23 | `net_salvage_rate` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 24 | `dep_rule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `dep_rule_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `fund_source` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `seq_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `version_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `enable_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `remark` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 31 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 36 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 39 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；42 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
