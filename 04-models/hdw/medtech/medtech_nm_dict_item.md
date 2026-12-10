# medtech_nm_dict_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_nm_dict_item` |
| 对象类型 | TABLE |
| 表注释 | 核医学质量标签_检查项目 |
| 字段数 | 33 |
| 主键 | `inst_id`、`item_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inst_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inst_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `inst_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 5 | `item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `nm_exm_item_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `nm_lab_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `iqc_req_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `iqc_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `eqa_join_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `eqa_offered_eligible_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `bt_compat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `interlab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `target_value` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `cv_need_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `eqa_spec_org_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 26 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 28 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 30 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；33 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
