# dial_checkout

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dial_checkout` |
| 对象类型 | TABLE |
| 表注释 | 血透下机表 |
| 字段数 | 56 |
| 主键 | `dial_main_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dial_main_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `um_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 3 | `um_fail_reason_desc` | text | — | — | — | 否 | 否 | — | — |
| 4 | `um_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `checkout_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 6 | `checkout_fail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 7 | `notice_engineer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `avf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `avf_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `avf_fail_reason_desc` | text | — | — | — | 否 | 否 | — | — |
| 11 | `bld_leak_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `abnormal_sound_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `hematoma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `hematoma_desc` | text | — | — | — | 否 | 否 | — | — |
| 15 | `coagulation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `coagulation_reason_desc` | text | — | — | — | 否 | 否 | — | — |
| 17 | `coagulation_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `catheter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `catheter_length` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 20 | `catheter_site` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `longterm_catheter_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `crbsi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `checkout_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `dial_time` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `accident_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `comment` | text | — | — | — | 否 | 否 | — | — |
| 27 | `post_weight` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `post_weight_delta` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `post_dehydration` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 30 | `post_bp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `post_bt` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `post_hr` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `post_pr` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `post_rr` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `post_mind_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `post_condition_obs_desc` | text | — | — | — | 否 | 否 | — | — |
| 37 | `post_ar_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `post_ar_process_desc` | text | — | — | — | 否 | 否 | — | — |
| 39 | `post_et_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `dial_summary` | text | — | — | — | 否 | 否 | — | — |
| 41 | `nurse_avf_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `nurse_treat_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `nurse_checkout_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `nurse_change_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
