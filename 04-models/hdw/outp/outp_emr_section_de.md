# outp_emr_section_de

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_emr_section_de` |
| 对象类型 | TABLE |
| 表注释 | 门诊电子病历数据元 |
| 字段数 | 27 |
| 主键 | `out_emr_data_element_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `out_emr_data_element_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_emr_data_element_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `out_emr_section_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `outp_emr_section_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `outpatient_emr_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `outpatient_emr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `emr_data_element_concept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `emr_data_element_win_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `emr_data_element_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `emr_data_element_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `emr_data_element_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `emr_dev_value_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `emr_data_element_value_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `emr_data_element_value` | text | — | — | — | 否 | 否 | — | — |
| 16 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 17 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 18 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 19 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 21 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 24 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；27 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
