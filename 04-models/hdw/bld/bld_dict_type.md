# bld_dict_type

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_dict_type` |
| 对象类型 | TABLE |
| 表注释 | 血类型字典表 |
| 字段数 | 43 |
| 主键 | `bld_breed_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_breed_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `bld_breed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `bld_breed_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `bld_breed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `unit_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 7 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `bld_breed_abbr` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `main_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `detail_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `external_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `lis_order_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `default_amount` | numeric(9,0) | — | 9 | 0 | 否 | 否 | — | — |
| 15 | `default_cross_match_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `cross_match_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `keep_time_unit` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `keep_time` | smallint | — | — | — | 否 | 否 | — | — |
| 19 | `alert_day_qty` | smallint | — | — | — | 否 | 否 | — | — |
| 20 | `bleach_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `radiate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `inactivate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `prepare_bld_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `check_bld_need_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `rh_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 26 | `rh_pos_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 27 | `rh_neg_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 28 | `rh_pos_out_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 29 | `rh_neg_out_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 30 | `bld_station_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 37 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 40 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；43 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
