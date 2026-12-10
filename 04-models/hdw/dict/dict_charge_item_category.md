# dict_charge_item_category

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_charge_item_category` |
| 对象类型 | TABLE |
| 表注释 | 字典-收费项目分类 |
| 字段数 | 56 |
| 主键 | `charge_item_category_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_charge_item_category_serial_no_seq'::regclass) | — |
| 2 | `charge_item_category_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `charge_item_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `charge_item_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 8 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
| 29 | `accounting_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `accounting_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `accounting_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `medical_record_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `medical_record_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `medical_record_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `nurse_calculate_subject_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `nurse_calculate_subject_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `nurse_calculate_subject_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `outp_insurace_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `outp_insurace_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `outp_insurace_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `inp_insurace_item_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `inp_insurace_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `inp_insurace_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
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
