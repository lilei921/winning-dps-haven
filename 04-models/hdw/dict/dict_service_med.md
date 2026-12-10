# dict_service_med

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_service_med` |
| 对象类型 | TABLE |
| 表注释 | 字典-开立药品 |
| 字段数 | 61 |
| 主键 | `med_adn_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_service_med_serial_no_seq'::regclass) | — |
| 2 | `med_adn_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `med_adn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `med_adn_chinese_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `med_adn_english_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `med_chemical_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `service_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `service_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `service_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `med_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `med_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `med_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `med_pharm_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `med_pharm_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `med_pharm_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `med_dosage_form_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `med_dosage_form_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `med_dosage_form_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `med_dosage_route_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `med_dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `med_dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `medicine_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `dosage_conv_factor` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 26 | `dosage_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `dosage_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `dosage_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `basic_pack_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `basic_pack_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `basic_pack_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `psychotropics_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `psychotropics_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `psychotropics_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `antibactrl_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `antibactrl_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `antibactrl_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `ast_reqired_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `solvent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `compound_presc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `slow_release_prep_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `biologic_agent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `injection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `lactation_prudent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `national_med_insur_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 53 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 55 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 58 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；61 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
