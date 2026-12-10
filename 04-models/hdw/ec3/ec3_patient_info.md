# ec3_patient_info

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ec3_patient_info` |
| 对象类型 | TABLE |
| 表注释 | 三中心患者基本信息表(质控) |
| 字段数 | 37 |
| 主键 | `patient_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `patient_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `ec_patient_relation_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `empi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `sex` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 6 | `sex_name` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 7 | `age` | smallint | — | — | — | 否 | 否 | — | — |
| 8 | `nation` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 9 | `nation_name` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 10 | `card_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 11 | `card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `id_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 13 | `job` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 14 | `job_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `phone` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 16 | `birthday` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `is_new_bron` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `create_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `create_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `insurance` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 21 | `insurance_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `create_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `address` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 24 | `in_hospital_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `out_patient_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 31 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 34 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；37 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
