# ltx_qctag_followup

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ltx_qctag_followup` |
| 对象类型 | TABLE |
| 表注释 | 肝脏移植技术_术后随访报告 |
| 字段数 | 47 |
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
| 11 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `followup_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `followup_id` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `ltx_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `hcc_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `liv_benign_diag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `fu_window_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `fu_window_3y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `fu_window_5y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `survival_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `survival_3y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `survival_5y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `dfs_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `dfs_3y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `dfs_5y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `effect_follow_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `lost_follow_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `upload_recv_org` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `upload_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `data_compl_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 33 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 40 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 42 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 44 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；47 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
