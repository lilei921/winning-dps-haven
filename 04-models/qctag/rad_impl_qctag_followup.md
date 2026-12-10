# rad_impl_qctag_followup

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `rad_impl_qctag_followup` |
| 对象类型 | TABLE |
| 表注释 | 放射性粒子技术_植入随访报告 |
| 字段数 | 52 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `procedure_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `procedure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `followup_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `followup_id` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `followup_source` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `followup_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `followup_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `recist_result_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `bseed_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `bseed_fup_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `bseed_eff_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `fup_30d_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `death_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `fup_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `fup_2m_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `surv_2m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `fup_6m_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `surv_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `fup_1y_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `surv_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `effect_follow_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `lost_follow_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `upload_recv_org` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `upload_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 44 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 45 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 47 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 49 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；52 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
