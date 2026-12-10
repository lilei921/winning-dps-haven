# mahp_medtech

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_medtech` |
| 对象类型 | TABLE |
| 表注释 | 首页医技信息 |
| 字段数 | 64 |
| 主键 | `mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 3 | `hbsag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `hbsag_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `hbsag_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `hcvab_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `hcvab_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `hcvab_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `hcvag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `hcvag_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `hcvag_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `hivab_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `hivab_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `hivab_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `liver_function_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `liver_function_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `liver_function_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `renal_function_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `renal_function_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `renal_function_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `ct_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ct_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `ct_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `ct_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `petct_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `petct_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `petct_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `petct_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `dual_source_ct_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `dual_source_ct_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `dual_source_ct_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `dual_source_ct_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `b_ultrasonic_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `b_ultrasonic_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `b_ultrasonic_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `b_ultrasonic_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `x_ray_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `x_ray_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `x_ray_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `x_ray_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `ucg_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `ucg_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `ucg_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `ucg_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `mri_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `mri_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `mri_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `mri_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `isotopic_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `isotopic_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `isotopic_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `isotopic_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 54 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 56 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 58 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 60 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 61 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；64 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
