# inp_emr_de

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_emr_de` |
| 对象类型 | TABLE |
| 表注释 | 住院病历数据元 |
| 字段数 | 41 |
| 主键 | `inp_mrt_data_element_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_mrt_data_element_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inp_mrt_de_system_class_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `inp_mrt_de_standard_class_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inp_mrt_de_biz_class_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `inp_mrt_data_element_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `data_element_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 7 | `inp_mrt_data_element_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `inp_emr_de_type_bind_ctrl_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `inp_mrt_data_elemet_value_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `inp_mrt_data_element_win_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `data_element_win_id` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `data_element_win_class` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `concept_domain_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `data_element_version` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `data_element_uid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `concept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `concept_domain_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `inp_mrt_de_datetime_format` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `inp_mrt_de_comp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `inp_mrt_de_comp_value` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `inp_mrt_de_displayed_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `inp_mrt_data_element_length` | integer | — | — | — | 否 | 否 | — | — |
| 23 | `data_element_numeric_min` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 24 | `data_element_numeric_max` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `inp_mrt_de_numeric_format` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `inp_mrt_de_image_path` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `inp_mrt_data_element_valueset` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `inp_mrt_de_code_system_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 33 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 35 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 38 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；41 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
