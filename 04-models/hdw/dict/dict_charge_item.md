# dict_charge_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_charge_item` |
| 对象类型 | TABLE |
| 表注释 | 字典-收费项目 |
| 字段数 | 60 |
| 主键 | `charge_item_id`、`charge_item_category_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_charge_item_serial_no_seq'::regclass) | — |
| 2 | `charge_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `charge_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `charge_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `cinid_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 6 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `charge_item_category_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 9 | `charge_item_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `charge_item_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `outp_invoice_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `outp_invoice_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `outp_invoice_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `inp_invoice_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `inp_invoice_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `inp_invoice_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `outp_accounting_subject_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `outp_accounting_subject_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `outp_accounting_subject_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `inp_accounting_subject_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `inp_accounting_subject_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `inp_accounting_subject_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `outp_accounting_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `outp_accounting_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `outp_accounting_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `inp_accounting_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `inp_accounting_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `inp_accounting_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `medical_record_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `medical_record_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `medical_record_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `item_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `item_spec` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `item_price` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `national_med_insur_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `med_insur_internal_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `price_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `is_register_charge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `tag_herb_item_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `hvc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `material_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `special_demand_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `national_therapy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 45 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 52 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 54 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 57 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；60 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
