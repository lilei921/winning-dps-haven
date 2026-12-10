# medtech_lab_dict_test_charge_set

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lab_dict_test_charge_set` |
| 对象类型 | TABLE |
| 表注释 | 实验室专项_HIS收费项目集合 |
| 字段数 | 17 |
| 主键 | `his_charging_item_group_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `his_charging_item_group_id` | character varying(512) | 512 | — | — | 是 | 是 | — | — |
| 2 | `his_charging_item_group_no` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 3 | `his_charging_item_group_name` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 4 | `remark` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 5 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 7 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 9 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 12 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 14 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；17 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
