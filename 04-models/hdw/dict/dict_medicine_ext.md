# dict_medicine_ext

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_medicine_ext` |
| 对象类型 | TABLE |
| 表注释 | 字典-药品商品扩展属性 |
| 字段数 | 56 |
| 主键 | `medicine_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_medicine_ext_serial_no_seq'::regclass) | — |
| 2 | `medicine_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `commodity_name_chinese` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `commodity_name_english` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `nedl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `nation_monitored_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `prov_basic_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `prov_monitored_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `city_basic_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `city_monitored_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `dual_channel_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `selected_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `negotiation_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `outp_self_payment_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `hosp_self_payment_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `gcp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `gmp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `ogm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `patent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `herbal_extract_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `targeted_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `infusion_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `ext_prescription_med_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `special_medicine_in_hosp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `confusable_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `medicine_take_out_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `desensitizat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `allow_self_provided_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `allow_ext_provision_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `delivery_allowed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `temporary_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `out_of_cata_self_prepared_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `divide_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `separate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `valuable_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `small_pack_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `attr1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `attr2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `attr3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `attr4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
