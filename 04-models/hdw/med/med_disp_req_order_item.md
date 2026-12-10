# med_disp_req_order_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `med_disp_req_order_item` |
| 对象类型 | TABLE |
| 表注释 | 药品发药申请医嘱项信息 |
| 字段数 | 54 |
| 主键 | `med_disp_req_order_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_disp_req_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_disp_req_recipe_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `cli_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `cli_order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `cli_order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `order_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `order_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `order_period_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `prescribing_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `prescribing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `prescribing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `prescribing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `advice` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 30 | `urgent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `freq_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `freq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `freq_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `dosage_route_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `dosage_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `dosage_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `drug_use_intention_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `drug_use_intention_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `drug_use_intention_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `express_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `service_purch_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `service_purch_order_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 44 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 45 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 46 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 48 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 51 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；54 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
