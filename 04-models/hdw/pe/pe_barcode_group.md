# pe_barcode_group

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_barcode_group` |
| 对象类型 | TABLE |
| 表注释 | 体检条码分组 |
| 字段数 | 31 |
| 主键 | `barcode_group_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `barcode_group_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `barcode_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `barcode_group_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `barcode_group_desc` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 5 | `barcode_group_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 9 | `speci_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `speci_type_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 11 | `container_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `barcode_notice` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 13 | `barcode_color` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 14 | `barcode_sec_color` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 15 | `barcode_print_count` | smallint | — | — | — | 否 | 否 | — | — |
| 16 | `barcode_prefix` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 17 | `barcode_signle_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `need_antifreezing_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 21 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 23 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 25 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 28 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；31 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
