# outp_emr_section

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_emr_section` |
| 对象类型 | TABLE |
| 表注释 | 门诊病历段落 |
| 字段数 | 35 |
| 主键 | `outp_emr_section_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_emr_section_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_emr_section_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `outpatient_emr_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `outpatient_emr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `emr_section_display_name` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 6 | `emr_section_name` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 7 | `emr_section_win_id` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 8 | `emr_section_level` | smallint | — | — | — | 否 | 否 | — | — |
| 9 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `emr_section_concept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `emr_section_content` | text | — | — | — | 否 | 否 | — | — |
| 12 | `emr_section_plain_text` | text | — | — | — | 否 | 否 | — | — |
| 13 | `emr_section_format` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `natural_lang_content` | text | — | — | — | 否 | 否 | — | — |
| 15 | `emr_section_disp_order` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 16 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `omrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 27 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 29 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 32 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；35 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
