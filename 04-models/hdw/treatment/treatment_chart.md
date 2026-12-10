# treatment_chart

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `treatment_chart` |
| 对象类型 | TABLE |
| 表注释 | 治疗文书 |
| 字段数 | 32 |
| 主键 | `treatment_chart_id`、`treat_category_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `treatment_chart_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `treatment_record_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `treat_category_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `treat_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `treat_assess_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `treat_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `treat_oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `treat_oprt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `item_detail_seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 19 | `file_format_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `file_content_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 21 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 29 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；32 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
