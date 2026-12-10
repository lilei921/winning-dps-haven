# nis_nurs_fall

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `nis_nurs_fall` |
| 对象类型 | TABLE |
| 表注释 | 护理跌倒坠床 |
| 字段数 | 37 |
| 主键 | `nurs_fall_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `nurs_fall_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `mr_nurs_fall_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `mr_nurs_fall_dtl_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `record_time_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `record_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `record_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `inp_adm_high_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `fall_reason_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `fall_reason_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `fall_reason_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `injury_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `injury_level_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `injury_level_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `fall_again_no` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `inp_day_count` | smallint | — | — | — | 否 | 否 | — | — |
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
