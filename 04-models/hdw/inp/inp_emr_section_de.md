# inp_emr_section_de

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_emr_section_de` |
| 对象类型 | TABLE |
| 表注释 | 住院电子病历数据元 |
| 字段数 | 33 |
| 主键 | `inp_emr_data_element_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_emr_data_element_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inp_emr_data_element_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `inp_emr_section_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inp_emr_section_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `inp_emr_data_elem_concept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `inp_emr_data_element_win_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `inpatient_emr_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inp_emr_data_element_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `inp_emr_data_element_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 11 | `emr_data_element_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `emr_data_element_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `inp_emr_dev_concept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `inp_emr_data_element_value` | text | — | — | — | 否 | 否 | — | — |
| 15 | `emr_data_element_value_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `emr_data_element_value` | text | — | — | — | 否 | 否 | — | — |
| 17 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 18 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `inp_emr_set_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `inp_emr_class_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 25 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 27 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 30 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；33 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
