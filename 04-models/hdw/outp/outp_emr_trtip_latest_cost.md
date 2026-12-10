# outp_emr_trtip_latest_cost

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_emr_trtip_latest_cost` |
| 对象类型 | TABLE |
| 表注释 | 门急诊诊疗信息页费用信息 |
| 字段数 | 48 |
| 主键 | `outp_emr_trtip_latest_cost_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_emr_trtip_latest_cost_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_emr_trtip_latest_cost_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `outp_emr_trtip_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `outp_emr_trtip_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `total_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 6 | `co_pay_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 7 | `self_pay_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 8 | `other_pay_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 9 | `medsvc_general_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 10 | `medsvc_general_treatoper_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 11 | `medsvc_nursing_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 12 | `medsvc_other_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 13 | `pathology_diagnosis_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 14 | `laboratory_diagnosis_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 15 | `imaging_diagnosis_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 16 | `clinical_diagnosis_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 17 | `none_oper_therapy_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 18 | `clinical_physical_therapy_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 19 | `oper_therapy_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 20 | `anaesthesia_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 21 | `operation_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 22 | `rehabilitation_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 23 | `tcm_treatment_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 24 | `western_medicine_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 25 | `antibiotics_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 26 | `tcm_patent_medicine_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 27 | `tcm_herbal_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 28 | `blood_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 29 | `albumin_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 30 | `globulin_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 31 | `coagulation_factor_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 32 | `cell_factor_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 33 | `examination_material_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 34 | `treatment_material_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 35 | `operation_material_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 36 | `other_cost` | numeric(12,4) | — | 12 | 4 | 否 | 否 | 0 | — |
| 37 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 40 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 42 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 45 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；48 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
