# cp_clinical_order_template

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cp_clinical_order_template` |
| 对象类型 | TABLE |
| 表注释 | 临床路径医嘱模板 |
| 字段数 | 51 |
| 主键 | `clinical_order_template_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `clinical_order_template_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `clinical_order_template_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `order_template_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `order_template_notes` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 5 | `order_template_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `app_scenes_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `app_scenes_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `app_scenes_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `app_scope_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `app_scope_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `app_scope_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `tmpl_second_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `tmpl_second_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `tmpl_second_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `enable_ctrl_rule_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `drug_template_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `herb_template_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `exam_template_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `labtest_template_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `treatment_template_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `outpatient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `inpatient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `order_template_ver` | smallint | — | — | — | 否 | 否 | — | — |
| 33 | `tpl_verifi_rslt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `tpl_verifi_rslt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `tpl_verifi_rslt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `tpl_verified_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `tpl_verified_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `tpl_verified_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `tpl_verified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 48 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；51 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
