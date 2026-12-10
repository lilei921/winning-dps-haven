# inp_insur_bill_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_insur_bill_detail` |
| 对象类型 | TABLE |
| 表注释 | 医保就诊的账单明细 |
| 字段数 | 70 |
| 主键 | `insur_inp_bill_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `insur_inp_bill_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `setl_insur_reim_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `insur_encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `insur_inp_bill_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `insur_bill_source_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `re_insur_bill_source_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `prescribed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `prescribed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `prescribed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `prescribing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `prescribing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `prescribing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `billed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `billed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `billed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `billing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `billing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `billing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `billing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `billing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `billing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `billed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `calculate_direction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `billing_resource_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `billing_resource_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `billing_resource_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `billing_resource_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `billing_resource_unit_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `billing_resource_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `retail_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 46 | `retail_qty` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 47 | `retail_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 48 | `retail_price_unit_factor` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 49 | `rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 50 | `med_insur_upload_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `un_upload_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 52 | `med_insur_upload_batch_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 53 | `selfpay_prop` | numeric(5,4) | — | 5 | 4 | 否 | 否 | — | — |
| 54 | `fulamt_ownpay_amount` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 55 | `overlmt_amount` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 56 | `preselfpay_amount` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 57 | `inscp_scp_amount` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 58 | `drt_reim_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 62 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 64 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 67 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；70 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
