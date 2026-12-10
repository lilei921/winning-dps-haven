# dial_recipe

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dial_recipe` |
| 对象类型 | TABLE |
| 表注释 | 血透处方方案表 |
| 字段数 | 74 |
| 主键 | `dial_recipe_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dial_recipe_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `dial_recipe_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `dial_method_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `dial_method_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `dial_period` | smallint | — | — | — | 否 | 否 | — | — |
| 11 | `dial_freq_count` | smallint | — | — | — | 否 | 否 | — | — |
| 12 | `dial_freq_time` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dry_weight` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 14 | `spktv` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `urr` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `vascular_access_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `vascular_access_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `vascular_access_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `vascular_access_lr` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `vascular_access_site` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `vascular_access_other_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `vascular_access_comment` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `purifier_a_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `purifier_a_parameter` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `purifier_b_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `purifier_b_parameter` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `na_ion` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `k_ion` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `ca_ion` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `hco3` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `bld_flow_rate` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `dial_flow_rate` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `dial_temp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `substituate` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `pe_vol` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 36 | `pe_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `anticoagulant_therapy` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `dehydration_set_vol` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 39 | `dehydration_set_vol_text_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 40 | `dehydration_actual_vol` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 41 | `urine_vol` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 42 | `cl_ion` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `edema_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `heart_failure_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `bleed_tendency_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `doc_other_record_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 47 | `comment` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 48 | `hp_device_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hp_device_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `protamine` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 51 | `hd_device_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `hd_actual_time` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `special_unit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `weight_note` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hct` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 56 | `tp` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 57 | `adjust_uf_curve` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `special_clin_order` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `condition_assess_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `gcs_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `other_condition_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `avf_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 64 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 65 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 66 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 68 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 70 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 71 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；74 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
