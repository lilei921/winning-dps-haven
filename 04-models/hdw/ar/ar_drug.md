# ar_drug

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ar_drug` |
| 对象类型 | TABLE |
| 表注释 | 药品不良反应 |
| 字段数 | 59 |
| 主键 | `ar_drug_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ar_drug_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `ar_drug_rpt_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 4 | `original_disea` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 5 | `past_ar_drug_or_event` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `past_ar_drug_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `family_ar_drug_or_event` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `family_ar_patient` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `family_ar_drug_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `relevant_information` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `ar_drug_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `ar_drug_desc` | text | — | — | — | 否 | 否 | — | — |
| 13 | `ar_drug_result` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `death_reason` | text | — | — | — | 否 | 否 | — | — |
| 16 | `accident_pregnancy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `sequela_desc` | text | — | — | — | 否 | 否 | — | — |
| 18 | `tysfjq_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `zsyywfy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `sffhyzblfy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `yy_blsj_hl_sjgx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `sfkybyydzy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `original_disea_affect` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `rpt_by_evaluation` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 25 | `rpt_by_org_evaluation` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 26 | `rpt_by_org_signature` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 27 | `rpt_by_phone` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 28 | `rpt_by_occupation` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 29 | `rpt_by_email` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `rpt_by_signature` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 31 | `rpt_by_org_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `rpt_by_org_contact_person` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 33 | `rpt_by_org_phone` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 34 | `rpt_by_org_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 35 | `rpt_by_org_other_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `ar_source` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 37 | `ar_other_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `ar_drug_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `ar_drug_vital_sign` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 40 | `lab_test_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 41 | `drug_stop_or_reduce_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `process_measure` | text | — | — | — | 否 | 否 | — | — |
| 43 | `return_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `return_condition_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 45 | `comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 46 | `tracking_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `tracking_rpt_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 49 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 53 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 56 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；59 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
